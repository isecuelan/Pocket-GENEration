extends RefCounted
## Local, versioned two-generation save. No executable object deserialization.
const Model=preload("res://city_model.gd")
const VERSION=1
const MAGIC="PGSAVE01"
const MAX_BYTES=16*1024*1024
const FIELDS=["coins","capacity","roads","terrain","buildings","clones","known","creature_discovered","creature_inventory","card_claims","active_survey","survey_serial","exchange_history","exchange_transactions","name_edit_unlocked","ready_count","remaining","pending_splices","roads_unlocked","expansion_count","duplicate_unlocked","reproduction_unlocked","maintenance_wait","gene_shards","premium_pack_count","daily_claim_count","daily_last_day","achievement_claims","energize_cooldown","phenomenon_tier","phenomenon_wait","active_phenomenon"]
var directory:String
var generation:int=0
var current_slot:int=-1
var watermark:float=0.0
var blocked:bool=false

func _init(path:String="user://pocket_generation"):
 directory=path

static func _digest(bytes:PackedByteArray)->PackedByteArray:
 var ctx=HashingContext.new()
 ctx.start(HashingContext.HASH_SHA256);ctx.update(bytes)
 return ctx.finish()

func path(slot:int)->String:
 return directory.path_join("city_%d.pgsave"%slot)

static func _number(v:Variant,minimum:float=0.0,maximum:float=1.0e15)->bool:
 return (v is int or v is float) and is_finite(float(v)) and v>=minimum and v<=maximum

static func _integer(v:Variant,minimum:int=0,maximum:int=1000000000)->bool:
 return v is int and v>=minimum and v<=maximum

static func capture(city:Model)->Dictionary:
 var state={}
 for k in FIELDS:
  var v=city.get(k)
  state[k]=v.duplicate(true) if v is Dictionary or v is Array else v
 return state

## Validate all persisted structures before applying them to a fresh model.
static func restore(state:Variant)->Model:
 if not state is Dictionary:return null
 # Version 1 saves from before Engineering Center had no duplication flag.
 if not state.has("duplicate_unlocked"):
  state=state.duplicate(true);state["duplicate_unlocked"]=false
 if not state.has("maintenance_wait"):
  state=state.duplicate(true);state["maintenance_wait"]=Model.INCIDENT_FIRST
 # Rename legacy education/recycling structures without changing footprint or workers.
 state=state.duplicate(true)
 if state.get("buildings") is Array:
  for b in state.buildings:
   if not b is Dictionary:continue
   if b.get("kind")=="School":b.kind=Model.REPRODUCTION_BUILDING
   if b.get("kind")=="Clone Recycling Center":b.kind=Model.RECYCLE_BUILDING
 if not state.has("reproduction_unlocked"):
  state.reproduction_unlocked=false
  if state.get("buildings") is Array:
   for b in state.buildings:
    if b is Dictionary and b.get("kind")==Model.REPRODUCTION_BUILDING and _number(b.get("remaining"),0,0):state.reproduction_unlocked=true
 # Optional additions to existing schema 1. New fields migrate without affecting balances.
 var reward_defaults={"gene_shards":0,"daily_claim_count":0,"daily_last_day":-1,"achievement_claims":{},"energize_cooldown":0.0,"pending_splices":[],"premium_pack_count":0,"phenomenon_tier":0,"phenomenon_wait":0.0,"active_phenomenon":{}}
 for key in reward_defaults:
  if not state.has(key):
   state=state.duplicate(true);state[key]=reward_defaults[key]
 if not _integer(state.gene_shards) or not _integer(state.premium_pack_count) or not _integer(state.daily_claim_count) or not _integer(state.daily_last_day,-1,1000000000):return null
 if (state.daily_claim_count==0)!=(state.daily_last_day==-1) or state.daily_claim_count>state.daily_last_day+1:return null
 if not state.achievement_claims is Dictionary:return null
 for k in FIELDS:
  if not state.has(k):return null
 if not _integer(state.phenomenon_tier,0,3) or not _number(state.phenomenon_wait,0,Model.PHENOMENON_MAX_WAIT) or not state.active_phenomenon is Dictionary:return null
 var event=state.active_phenomenon
 if state.phenomenon_tier==0 and (state.phenomenon_wait!=0 or not event.is_empty()):return null
 if not event.is_empty():
  if not event.get("id") is String or not Model.PHENOMENON_WEIGHTS[state.phenomenon_tier].has(event.id):return null
  if not _number(event.get("remaining"),0,Model.PHENOMENA[event.id].seconds) or event.remaining<=0:return null
  if not _integer(event.get("affected"),0,Model.MAX_SAVED_STRUCTURES) or (event.id=="cyberattack")!=(event.affected>0):return null
 if not _number(state.maintenance_wait,0,Model.INCIDENT_MAX_GAP) or not _number(state.energize_cooldown,0,Model.ENERGY_COOLDOWN):return null
 if not _number(state.coins) or not _integer(state.capacity,30) or not _integer(state.expansion_count) or state.capacity!=30+state.expansion_count*10:return null
 if not state.pending_splices is Array or not _integer(state.ready_count,0,3) or not _number(state.remaining,0,7200):return null
 var lab_total:int=state.ready_count+state.pending_splices.size()
 if lab_total>3:return null
 var capsule_slots={}
 if not state.roads_unlocked is bool or not state.duplicate_unlocked is bool or not state.reproduction_unlocked is bool or not state.name_edit_unlocked is bool or not _integer(state.survey_serial):return null
 for k in ["roads","terrain","known","creature_discovered","creature_inventory","card_claims","active_survey","exchange_history","exchange_transactions"]:
  if not state[k] is Dictionary:return null
 if not state.buildings is Array or not state.clones is Array or state.buildings.size()>Model.MAX_SAVED_STRUCTURES or state.clones.size()>Model.MAX_SAVED_STRUCTURES*4+6:return null
 var city=Model.new()
 city.expansion_count=state.expansion_count # capacity only; signed grid independent of expansions
 var occupied={}
 for p in state.roads:
  if not p is Vector2i or not city.inside(p) or state.roads[p]!=true:return null
  occupied[p]=true
 if state.roads.size()<16:return null
 var kinds={}
 var used=0
 for b in state.buildings:
  if not b is Dictionary:return null
  for key in ["kind","pos","size","face","remaining","paid"]:
   if not b.has(key):return null
  if not b.kind is String or not Model.SPECS.has(b.kind) or not b.pos is Vector2i or not b.size is Vector2i or not _integer(b.face,2,3):return null
  var spec=Model.SPECS[b.kind]
  if b.size!=city.footprint(b.kind,b.face) or not _number(b.remaining,0,spec.time) or not _integer(b.paid):return null
  for p in city.building_cells(b):
   if not city.inside(p) or occupied.has(p):return null
   occupied[p]=true;used+=1
  if not Model.is_decoration_kind(b.kind):
   if not city.has_road_access(b,state.roads):return null
   if not spec.has("beds") and kinds.has(b.kind) and (not state.duplicate_unlocked or b.kind in ["Town Hall","Genesis Lab"] or spec.get("utility",false)):return null
  if b.kind==Model.REPRODUCTION_BUILDING and b.remaining==0 and not state.reproduction_unlocked:return null
  kinds[b.kind]=true
  if spec.has("beds"):
   if not _integer(b.get("level"),1,8) or not _integer(b.get("upgrade_spent")):return null
  if not spec.slots.is_empty() and not _number(b.get("work_left"),0,Model.WORK_SECONDS.get(b.kind,3600)):return null
  if b.has("maintenance"):
   var issue=b.maintenance
   if not issue is Dictionary or not spec.has("issues") or b.remaining>0:return null
   if (not issue.get("issue") in spec.issues and issue.get("issue")!=Model.HACKED_ISSUE) or not _integer(issue.get("workers"),1,city.workplace_slot_total(b.kind)) or not _integer(issue.get("fee")):return null
   if issue.fee!=city.repair_fee(b.kind,issue.workers) or not issue.get("paid") is bool or not _number(issue.get("remaining"),0,Model.REPAIR_SECONDS):return null
   if (issue.paid and issue.remaining<=0) or (not issue.paid and issue.remaining!=0):return null
 if used>state.capacity or not kinds.has("Town Hall") or not kinds.has("Genesis Lab"):return null
 for p in state.terrain:
  if not p is Vector2i or not city.inside(p) or occupied.has(p) or not state.terrain[p] in ["dirt","grass"]:return null
 for job in state.known:
  if not job is String or not city.profession_categories.has(job) or state.known[job]!=true:return null
 if not state.known.has("Mayor") or not state.known.has("Secretary"):return null
 var homes={};var seats={};var slots={}
 for c in state.clones:
  if not c is Dictionary:return null
  for key in ["job","building","home","name"]:
   if not c.has(key):return null
  if not c.job is String or not state.known.has(c.job) or not _integer(c.home,Model.LAB_HOME,state.buildings.size()-1) or not _integer(c.building,-1,state.buildings.size()-1):return null
  if not c.name is String or c.name.is_empty() or c.name.length()>32:return null
  for n in range(c.name.length()):
   if c.name.unicode_at(n)<32 or c.name.unicode_at(n)==127:return null
  if c.home==Model.LAB_HOME:
   if c.building!=-1 or c.has("shuttle_seat") or not _integer(c.get("lab_slot"),0,2) or capsule_slots.has(c.lab_slot) or not _integer(c.get("reserved_home"),0,state.buildings.size()-1):return null
   capsule_slots[c.lab_slot]=true;lab_total+=1
   var h=state.buildings[c.reserved_home]
   homes[c.reserved_home]=int(homes.get(c.reserved_home,0))+1
   if h.remaining>0 or homes[c.reserved_home]>Model.SPECS[h.kind].get("beds",0):return null
  elif c.home==-1:
   if c.has("lab_slot") or c.has("reserved_home"):return null
   if c.building!=-1 or not _integer(c.get("shuttle_seat"),0,5) or seats.has(c.shuttle_seat):return null
   seats[c.shuttle_seat]=true
  else:
   var h=state.buildings[c.home]
   var beds=Model.SPECS[h.kind].get("beds",0)
   homes[c.home]=int(homes.get(c.home,0))+1
   if h.remaining>0 or homes[c.home]>beds:return null
   if c.has("shuttle_seat") or c.has("lab_slot") or c.has("reserved_home"):return null
  if c.building!=-1:
   var b=state.buildings[c.building]
   var req=Model.SPECS[b.kind].slots
   if b.remaining>0 or not req.has(c.job):return null
   var key=str(c.building)+":"+c.job
   slots[key]=int(slots.get(key,0))+1
   if slots[key]>req[c.job][0]:return null
 # Optional per-clone treatment state; old saves have no service records.
 var services={};var surviving={}
 for c in state.clones:
  if not c.has("service"):
   surviving[c.job]=int(surviving.get(c.job,0))+1;continue
  var treatment=c.service
  if not treatment is Dictionary or c.building!=-1 or c.home==Model.LAB_HOME:return null
  var kind=treatment.get("kind","")
  if not kind is String or not Model.CLONE_SERVICE_BUILDINGS.has(kind) or services.has(kind):return null
  services[kind]=true
  if not _number(treatment.get("remaining"),0,Model.CLONE_SERVICE_SECONDS[kind]) or treatment.remaining<=0:return null
  var target=treatment.get("target")
  if not target is String:return null
  if kind=="recycle" and target!="":return null
  if kind=="therapy":
   if target==c.job or not state.known.has(target) or not city.profession_formulas.has(target):return null
   var formula=city.profession_formulas[target]
   if not state.known.has(formula.a) or not state.known.has(formula.b):return null
  var facility=false
  for b in state.buildings:
   if b.kind==Model.CLONE_SERVICE_BUILDINGS[kind] and b.remaining<=0:facility=true;break
  if not facility:return null
 for c in state.clones:
  if c.has("service") and int(surviving.get(c.job,0))<1:return null
 if state.clones.size()<2:return null
 # Legacy v1 pending tasks had no slot identity; the old layout put them after ready blanks.
 state=state.duplicate(true)
 var legacy_index=0
 for task in state.pending_splices:
  if not task is Dictionary or not task.get("job") is String or not city.profession_formulas.has(task.job):return null
  if not task.has("slot"):task.slot=state.ready_count+legacy_index
  legacy_index+=1
  if not _integer(task.slot,0,2) or capsule_slots.has(task.slot):return null
  capsule_slots[task.slot]=true
  var formula=city.profession_formulas[task.job]
  if not state.known.has(formula.a) or not state.known.has(formula.b):return null
  if not _number(task.get("remaining"),0,city.splice_seconds(task.job)) or task.remaining<=0 or not _integer(task.get("home"),0,state.buildings.size()-1):return null
  var h=state.buildings[task.home]
  homes[task.home]=int(homes.get(task.home,0))+1
  if h.remaining>0 or homes[task.home]>Model.SPECS[h.kind].get("beds",0):return null
 if lab_total>3 or (lab_total==3 and state.remaining!=0) or (lab_total<3 and state.remaining<=0):return null
 for id in state.creature_discovered:
  if not city.creature_catalog.has(id) or not state.creature_discovered[id] is String:return null
 for id in state.creature_inventory:
  if not state.creature_discovered.has(id) or not _integer(state.creature_inventory[id]):return null
 for id in state.exchange_history:
  if not city.exchange_catalog.has(id) or not _integer(state.exchange_history[id]):return null
 for key in ["card_claims","exchange_transactions"]:
  for id in state[key]:
   if not id is String or id.is_empty() or state[key][id]!=true:return null
 for id in state.achievement_claims:
  var achievement=city.achievement_data(id)
  if achievement.is_empty() or state.achievement_claims[id]!=true:return null
  if achievement.card!="" and not state.card_claims.has("achievement-"+id):return null
 # The daily claim count and latest calendar day together guard coins/shards,
 # and the shared card ledger must contain exactly the corresponding card grants.
 var daily_cards=0;var premium_cards=0
 for key in state.card_claims:
  if key.begins_with("daily-"):
   var serial_text=key.trim_prefix("daily-")
   if not serial_text.is_valid_int():return null
   var serial=int(serial_text)
   if serial_text!=str(serial) or serial<0 or serial>=state.daily_claim_count or Model.Rewards.DAILY[serial%7].card=="":return null
   daily_cards+=1
  elif key.begins_with("premium-"):
   var parts=key.split("-")
   if parts.size()!=3 or not parts[1].is_valid_int() or not parts[2].is_valid_int():return null
   var serial=int(parts[1]);var draw=int(parts[2])
   if serial<1 or serial>state.premium_pack_count or draw<0 or draw>=Model.SHARD_PACK_SIZE or key!="premium-%d-%d"%[serial,draw]:return null
   premium_cards+=1
  elif key.begins_with("achievement-"):
   var id=key.trim_prefix("achievement-")
   if not state.achievement_claims.has(id) or city.achievement_data(id).card=="":return null
 var cycles=int(state.daily_claim_count/7.0)
 var expected_daily_cards=cycles*2+(1 if state.daily_claim_count%7>=3 else 0)
 if daily_cards!=expected_daily_cards or premium_cards!=state.premium_pack_count*Model.SHARD_PACK_SIZE:return null
 var survey=state.active_survey
 if not survey.is_empty():
  if not city.creature_catalog.has(survey.get("id")) or not _integer(survey.get("serial"),1,state.survey_serial) or not _number(survey.get("remaining"),0,city.creature_catalog[survey.id].seconds):return null
  if state.card_claims.has("survey-%d"%survey.serial):return null
 for k in FIELDS:
  var v=state[k]
  if k=="buildings":city.buildings.assign(v.duplicate(true))
  elif k=="clones":city.clones.assign(v.duplicate(true))
  elif k=="pending_splices":city.pending_splices.assign(v.duplicate(true))
  else:city.set(k,v.duplicate(true) if v is Dictionary or v is Array else v)
 return city

func _read(file:String)->Dictionary:
 if not FileAccess.file_exists(file):return {"status":"missing"}
 var f=FileAccess.open(file,FileAccess.READ)
 if f==null or f.get_length()<41 or f.get_length()>MAX_BYTES:return {"status":"invalid"}
 var magic=f.get_buffer(8).get_string_from_ascii()
 var expected=f.get_buffer(32)
 var bytes=f.get_buffer(f.get_length()-40)
 if magic!=MAGIC or _digest(bytes)!=expected:return {"status":"invalid"}
 var envelope=bytes_to_var(bytes)
 if not envelope is Dictionary or not envelope.get("version") is int:return {"status":"invalid"}
 if envelope.version!=VERSION:return {"status":"unsupported"}
 if not _integer(envelope.get("generation"),1,2147483647) or not _number(envelope.get("saved_at")) or not envelope.get("meta") is Dictionary:return {"status":"invalid"}
 var meta=envelope.meta
 if not meta.get("seen") is Dictionary or not _integer(meta.get("exchange_serial")) or not _integer(meta.get("debug_serial")):return {"status":"invalid"}
 for id in meta.seen:
  if not id is String or meta.seen[id]!=true:return {"status":"invalid"}
 var city=restore(envelope.get("state"))
 if city==null:return {"status":"invalid"}
 return {"status":"valid","generation":envelope.generation,"saved_at":envelope.saved_at,"city":city,"meta":meta}

func write(city:Model,meta:Dictionary,now:float)->bool:
 if blocked:return false
 if DirAccess.make_dir_recursive_absolute(directory)!=OK:return false
 var slot=0 if current_slot!=0 else 1
 var next=generation+1
 var stamp=maxf(watermark,now)
 var bytes=var_to_bytes({"version":VERSION,"generation":next,"saved_at":stamp,"state":capture(city),"meta":meta})
 if bytes.size()+40>MAX_BYTES:return false
 var target=path(slot)
 var temp=target+".tmp"
 var f=FileAccess.open(temp,FileAccess.WRITE)
 if f==null:return false
 f.store_buffer(MAGIC.to_ascii_buffer());f.store_buffer(_digest(bytes));f.store_buffer(bytes);f.flush()
 var err=f.get_error();f.close()
 if err!=OK or _read(temp).status!="valid":return false
 # Replace only the older slot; the newest valid generation stays intact on failure.
 if DirAccess.rename_absolute(temp,target)!=OK:
  return false
 current_slot=slot;generation=next;watermark=stamp
 return true

func load_city(now:float)->Dictionary:
 var a=_read(path(0));var b=_read(path(1))
 if a.status=="unsupported" or b.status=="unsupported":
  blocked=true
  return {"status":"unsupported"}
 var slot=-1
 if a.status=="valid":slot=0
 if b.status=="valid" and (slot==-1 or b.generation>a.generation):slot=1
 if slot==-1:
  if a.status=="missing" and b.status=="missing":return {"status":"new"}
  blocked=true;return {"status":"invalid"}
 var chosen=a if slot==0 else b
 current_slot=slot;generation=chosen.generation;watermark=chosen.saved_at
 var elapsed=maxf(0.0,now-watermark)
 var recovered=a.status=="invalid" or b.status=="invalid"
 var city:Model=chosen.city
 # Settle on a separate model and checkpoint before making the outcome visible.
 var updated=restore(capture(city))
 var earned=updated.advance_offline(elapsed)
 if not write(updated,chosen.meta,now):
  blocked=true
  return {"status":"write_failed","city":city,"meta":chosen.meta}
 return {"status":"recovered" if recovered else "loaded","city":updated,"meta":chosen.meta,"elapsed":elapsed,"earned":earned,"blanks":updated.ready_count-city.ready_count}

func reset_files(city:Model,meta:Dictionary,now:float)->bool:
 # Explicit destructive reset only. Publish fresh valid state in both slots.
 # Keep generation monotonic if a prior valid generation was loaded.
 blocked=false
 watermark=0.0
 if not write(city,meta,now):blocked=true;return false
 # Once the new city is safely published, reset is committed. If refreshing
 # the backup fails, remove only the obsolete slot (explicit reset authorization).
 if not write(city,meta,now):
  var obsolete=path(1-current_slot)
  if FileAccess.file_exists(obsolete):DirAccess.remove_absolute(obsolete)
 return true
