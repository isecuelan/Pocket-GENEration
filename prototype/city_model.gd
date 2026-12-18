extends RefCounted
class_name CityModel

const SIZE = 8 # initial side length
const MAX_GRID_COORD=1024 # technical coordinate guard, never tied to capacity purchases
const MAX_EXPANSIONS=56 # preserve existing prototype capacity/price ceiling
const MAX_SAVED_STRUCTURES=4096
const SHUTTLE_CAPACITY=6
const LAB_HOME=-2
const ENERGY_BUILDING="Energy Control Center"
const RECYCLE_BUILDING="Memorial Park"
const REPRODUCTION_BUILDING="Academy"
const THERAPY_BUILDING="Gene Therapy Center"
const CLONE_SERVICE_BUILDINGS={"recycle":RECYCLE_BUILDING,"therapy":THERAPY_BUILDING}
const CLONE_SERVICE_SECONDS={"recycle":60.0,"therapy":120.0}
const THERAPY_COST=1000
const ENERGY_COOLDOWN=3600.0
const SHARD_SKIP_SECONDS=1800.0
const SHARD_EXPANSION_COST=10
const SHARD_PACK_COST=10
const SHARD_PACK_SIZE=5
const SHARD_CONVERSION_SECONDS=300
const SHARD_CONVERSION_MINIMUM=2000
const PREMIUM_ODDS=[45,35,17,3] # four ordinary draws
const PREMIUM_GUARANTEE_ODDS=[0,0,90,10] # fifth draw
const PACK_RARITIES=["Common","Uncommon","Rare","Legendary"]
const NAME_UNLOCK_BUILDING="Civil Registry"
const DUPLICATE_UNLOCK_BUILDING="Engineering Center"
# Approved duration range; individual timings are owner-delegated trial balancing values.
const Rewards=preload("res://reward_catalog.gd")
const Catalog=preload("res://building_catalog.gd")
const WORK_SECONDS=Catalog.WORK_SECONDS
const OFFLINE_RATE=0.7
const WORKPLACE_REFUND_RATE=0.5
const UNREPAIRED_RATE=0.25
const REPAIRING_RATE=0.4
const REPAIR_RATE=0.002
const REPAIR_SECONDS=60.0
const INCIDENT_FIRST=600.0
# Strictly greater than half the 900s window: no three incidents in any rolling 15 minutes.
const INCIDENT_MIN_GAP=451.0
const INCIDENT_MAX_GAP=900.0
const PHENOMENON_MIN_WAIT=1200.0
const PHENOMENON_MAX_WAIT=2400.0
const HACKED_ISSUE="Hacked system"
# Cyberattack is instantaneous; its 10-second announcement is not the repair duration.
const PHENOMENA={
 "productivity":{"title":"Productivity Surge","effect":"+1 coin/sec per employed clone","seconds":300.0,"buff":true},
 "genetic_acceleration":{"title":"Genetic Acceleration","effect":"Clone production and splicing 50% faster","seconds":300.0,"buff":true},
 "construction_boom":{"title":"Construction Boom","effect":"Construction progresses twice as fast","seconds":300.0,"buff":true},
 "wildlife_migration":{"title":"Wildlife Migration","effect":"Wildlife surveys progress twice as fast","seconds":600.0,"buff":true},
 "recession":{"title":"Economic Recession","effect":"−1 coin/sec per employed clone","seconds":600.0,"buff":false},
 "energy_shortage":{"title":"Energy Shortage","effect":"Work timers drain 50% faster","seconds":300.0,"buff":false},
 "genetic_instability":{"title":"Genetic Instability","effect":"Blank clone production paused; splicing continues","seconds":300.0,"buff":false},
 "cyberattack":{"title":"Cyberattack","effect":"Hacked workplaces cannot energize until repaired","seconds":10.0,"buff":false}
}
const PHENOMENON_WEIGHTS=[{},{"productivity":20,"genetic_acceleration":15,"construction_boom":15,"wildlife_migration":10},{"productivity":20,"genetic_acceleration":15,"construction_boom":15,"wildlife_migration":10,"recession":15,"energy_shortage":10,"genetic_instability":10,"cyberattack":5},{"productivity":17,"genetic_acceleration":12,"construction_boom":12,"wildlife_migration":9,"recession":18,"energy_shortage":13,"genetic_instability":13,"cyberattack":6}]
const FIRST_NAMES=["Ari","Alex","Amara","Asa","Ava","Bea","Cai","Cora","Dara","Eli","Emi","Ira","Isla","Jules","Kai","Lina","Luca","Mika","Mira","Niko","Nova","Ren","Rin","Sam","Tala","Theo","Yara","Zia"]
const LAST_NAMES=["Aster","Bello","Cedar","Cruz","Dawn","Eden","Ferrer","Flores","Gale","Hart","Ito","Jade","Kim","Lane","Lin","Lopez","Mori","Nova","Ortega","Reed","Rivera","Santos","Sol","Stone","Uy","Vale","Wren","Yu"]
const BASIC_UPGRADE_COSTS=[3000,6000,12000,24000,48000,96000,192000] # provisional documented balance values
const DIRS = [Vector2i(-1,0), Vector2i(0,-1), Vector2i(1,0), Vector2i(0,1)] # NW NE SE SW
const ROAD_FILES = {5:"01_NW_SE",10:"02_NE_SW",9:"03_NW_SW",3:"04_NW_NE",6:"05_NE_SE",12:"06_SW_SE",13:"07_NW_SE_SW",7:"08_NW_NE_SE",11:"09_NW_NE_SW",14:"10_NE_SE_SW",15:"11_ALL"}
const SPECS = Catalog.SPECS
var coins:float = 50000.0
var capacity:int = 30
var roads:Dictionary = {}
var terrain:Dictionary = {} # sparse dirt and exterior grass; initial 8×8 defaults to grass
var buildings:Array[Dictionary] = []
var clones:Array[Dictionary] = []
var known:Dictionary = {"Mayor":true,"Secretary":true}
var recipes:Dictionary = {}
var profession_records:Dictionary={}
var profession_formulas:Dictionary={}
var pending_splices:Array[Dictionary]=[]
var creature_catalog:Dictionary={}
var exchange_catalog:Dictionary={}
var creature_discovered:Dictionary={}
var creature_inventory:Dictionary={}
var card_claims:Dictionary={}
var gene_shards:int=0
var premium_pack_count:int=0
var pack_rng=RandomNumberGenerator.new()
var daily_claim_count:int=0
var daily_last_day:int=-1
var achievement_claims:Dictionary={}
var active_survey:Dictionary={}
var survey_serial:int=0
var exchange_history:Dictionary={}
var exchange_transactions:Dictionary={}
var profession_categories:Dictionary={}
var name_rng=RandomNumberGenerator.new()
var name_edit_unlocked=false
var duplicate_unlocked:bool=false
var reproduction_unlocked:bool=false
var energize_cooldown:float=0.0
var maintenance_wait:float=INCIDENT_FIRST
var maintenance_revision:int=0 # transient UI checkpoint signal
var maintenance_rng=RandomNumberGenerator.new()
var phenomenon_rng=RandomNumberGenerator.new()
var phenomenon_tier:int=0
var phenomenon_wait:float=0.0
var active_phenomenon:Dictionary={}
var phenomenon_revision:int=0
var phenomenon_started:int=0
var latest_phenomenon_event:Dictionary={}

var clone_service_revision:int=0 # transient completion signal for UI index invalidation
var ready_count:int = 0
var remaining:float = 30.0
var roads_unlocked:bool = false
var expansion_count:int = 0

func _init():
 name_rng.randomize();maintenance_rng.randomize();pack_rng.randomize();phenomenon_rng.randomize()
 profession_categories=JSON.parse_string(FileAccess.get_file_as_string("res://data/profession_categories.json"))
 var rows = JSON.parse_string(FileAccess.get_file_as_string("res://data/recipes.json"))
 for r in rows:
  recipes[pair_key(r.a,r.b)] = r.job
  profession_records[r.id]=r
  profession_formulas[r.job]=r
 var collection=JSON.parse_string(FileAccess.get_file_as_string("res://data/collection.json"))
 for card in collection.creatures:creature_catalog[card.id]=card
 for exchange in collection.exchanges:exchange_catalog[exchange.id]=exchange
 for x in range(8): roads[Vector2i(x,3)] = true
 for y in range(8): roads[Vector2i(3,y)] = true
 roads[Vector2i(2,2)] = true
 _add("Town Hall",Vector2i(4,1),3,true)
 _add("Basic Residence",Vector2i(1,2),3,true)
 _add("Genesis Lab",Vector2i(1,4),2,true)
 clones.append({"job":"Mayor","building":0,"home":1,"name":random_tenant_name()})
 clones.append({"job":"Secretary","building":0,"home":1,"name":random_tenant_name()})

static func pair_key(a:String,b:String)->String:
 var v = [a,b]
 v.sort()
 return "|".join(v)

func expansion_available()->bool:
 return expansion_count<MAX_EXPANSIONS

func inside(p:Vector2i)->bool:
 return absi(p.x)<=MAX_GRID_COORD and absi(p.y)<=MAX_GRID_COORD

func starter_tile(p:Vector2i)->bool:
 return p.x>=0 and p.y>=0 and p.x<SIZE and p.y<SIZE

func terrain_kind(p:Vector2i)->String:
 return terrain.get(p,"grass" if starter_tile(p) else "")

func footprint(kind:String,face:int)->Vector2i:
 var s:Vector2i = SPECS[kind].size
 return Vector2i(s.y,s.x) if face==2 else s

# Three-tile ∧ is the rear apex plus one cell SW and one SE.
# Both facings retain the same symmetric footprint; only entrance changes.
func footprint_cells(kind:String,p:Vector2i,face:int)->Array[Vector2i]:
 var result:Array[Vector2i]=[]
 var bounds=footprint(kind,face)
 for x in range(bounds.x):
  for y in range(bounds.y):
   if SPECS[kind].get("vee",false) and x==1 and y==1:continue
   result.append(p+Vector2i(x,y))
 return result

func building_cells(b:Dictionary)->Array[Vector2i]:
 return footprint_cells(b.kind,b.pos,b.face)

func footprint_area(kind:String)->int:
 var spec=SPECS[kind]
 return 3 if spec.get("vee",false) else spec.size.x*spec.size.y

func door_tile(b:Dictionary)->Vector2i:
 var p:Vector2i=b.pos
 var s:Vector2i=b.size
 return p+Vector2i(s.x-1,0) if b.face==2 else p+Vector2i(0,s.y-1)

func entrance_road(b:Dictionary)->Vector2i:
 return door_tile(b)+DIRS[b.face]

# Access is distinct from the visible door connection. Any shared edge of the
# actual occupied footprint can reach a road, including rear/side edges.
func road_access_cells(b:Dictionary,network:Dictionary)->Array[Vector2i]:
 var result:Array[Vector2i]=[]
 var cells=building_cells(b)
 for p in cells:
  for direction in DIRS:
   var q:Vector2i=p+direction
   if not cells.has(q) and network.has(q) and not result.has(q):result.append(q)
 return result

func has_road_access(b:Dictionary,network:Dictionary)->bool:
 return not road_access_cells(b,network).is_empty()

func building_at(p:Vector2i)->int:
 for i in range(buildings.size()):
  var b=buildings[i]
  if Rect2i(b.pos,b.size).has_point(p) and (not SPECS[b.kind].get("vee",false) or p!=b.pos+Vector2i.ONE): return i
 return -1

func road_mask(p:Vector2i)->int:
 var mask:int=0
 for i in range(4):
  if roads.has(p+DIRS[i]): mask |= 1<<i
 for b in buildings:
  if not is_decoration_kind(b.kind) and entrance_road(b)==p: mask |= 1<<((b.face+2)%4)
 return mask

func tile_used()->int:
 var total=0
 for b in buildings: total+=footprint_area(b.kind)
 return total

func housing()->int:
 var n=0
 for b in buildings:
  if b.remaining<=0: n+=SPECS[b.kind].get("beds",0)
 return n

func _add(kind:String,p:Vector2i,face:int,done:bool)->void:
 var b={"kind":kind,"pos":p,"size":footprint(kind,face),"face":face,"remaining":0.0 if done else float(SPECS[kind].time),"paid":0 if done else SPECS[kind].cost}
 if not SPECS[kind].slots.is_empty():b.work_left=float(WORK_SECONDS.get(kind,3600))
 if SPECS[kind].has("beds"):b.merge({"level":1,"upgrade_spent":0})
 buildings.append(b)
 if done and kind==DUPLICATE_UNLOCK_BUILDING:duplicate_unlocked=true
 if done and kind==REPRODUCTION_BUILDING:reproduction_unlocked=true
 if done and kind==NAME_UNLOCK_BUILDING:name_edit_unlocked=true

func is_residence(i:int)->bool:
 return i>=0 and i<buildings.size() and SPECS[buildings[i].kind].has("beds")

func residents(i:int)->Array[int]:
 var result:Array[int]=[]
 if not is_residence(i):return result
 for j in range(clones.size()):
  if clones[j].get("home",-1)==i:result.append(j)
 return result

func reserved_beds(i:int)->int:
 var count=0
 for splice_job in pending_splices:
  if splice_job.home==i:count+=1
 for c in clones:
  if c.home==LAB_HOME and c.get("reserved_home",-1)==i:count+=1
 return count

func free_home(exclude:int=-1)->int:
 for i in range(buildings.size()):
  if i!=exclude and is_residence(i) and buildings[i].remaining<=0 and residents(i).size()+reserved_beds(i)<SPECS[buildings[i].kind].beds:return i
 return -1

func housing_bonus(c:Dictionary)->int:
 var i:int=c.get("home",-1)
 if not is_residence(i) or buildings[i].remaining>0:return 0
 return int(buildings[i].level)-1

func upgrade_price(i:int)->int:
 if not is_residence(i) or buildings[i].level>=8:return 0
 return BASIC_UPGRADE_COSTS[int(buildings[i].level)-1]*int(SPECS[buildings[i].kind].get("upgrade_mult",1))

func upgrade_error(i:int)->String:
 if not is_residence(i):return "Select a residence."
 if buildings[i].remaining>0:return "Construction in progress."
 if buildings[i].level>=8:return "Maximum level reached."
 if coins<upgrade_price(i):return "Not enough coins."
 return ""

func upgrade_residence(i:int)->String:
 var err=upgrade_error(i)
 if err!="":return err
 var price=upgrade_price(i)
 coins-=price
 buildings[i].upgrade_spent+=price
 buildings[i].level+=1
 return ""

func residence_refund(i:int)->int:
 if not is_residence(i):return 0
 return floori(buildings[i].upgrade_spent*0.5)

func shuttle_passengers()->Array[int]:
 var result:Array[int]=[]
 for j in range(clones.size()):
  if clones[j].get("home",-1)==-1:result.append(j)
 return result

func shuttle_occupant(seat:int)->int:
 for j in shuttle_passengers():
  if clones[j].get("shuttle_seat",-1)==seat:return j
 return -1

func clone_in_service(j:int)->bool:
 return j>=0 and j<clones.size() and clones[j].has("service")

func clone_service_index(kind:String)->int:
 for j in range(clones.size()):
  if clones[j].get("service",{}).get("kind","")==kind:return j
 return -1

func available_profession_clones(job:String)->int:
 # Pending departures cannot protect another departure, even across facilities.
 var count=0
 for c in clones:
  if c.job==job and not c.has("service"):count+=1
 return count

func clone_service_error(j:int,kind:String,target:String="")->String:
 if not CLONE_SERVICE_BUILDINGS.has(kind):return "Unknown clone service."
 if not completed_building(CLONE_SERVICE_BUILDINGS[kind]):return "Complete "+CLONE_SERVICE_BUILDINGS[kind]+" first."
 if clone_service_index(kind)>=0:return "Facility is busy."
 if j<0 or j>=clones.size():return "Select a clone."
 var c=clones[j]
 if clone_in_service(j):return "Clone is already in treatment."
 if c.building>=0:return "Resign from work first."
 if c.home==LAB_HOME:return "Assign a residence from Genesis Lab first."
 if available_profession_clones(c.job)<=1:return "Keep at least one clone of every discovered profession."
 if kind=="therapy" and target!="":
  if target==c.job or not known.has(target) or not profession_formulas.has(target):return "Select a different discovered profession."
  var formula=profession_formulas[target]
  if not known.has(formula.a) or not known.has(formula.b):return "Discover both formula ingredients first."
  if coins<THERAPY_COST:return "Not enough coins."
 return ""

func start_clone_service(j:int,kind:String,target:String="")->String:
 if kind=="therapy" and target=="":return "Select a discovered profession."
 if kind=="recycle" and target!="":return "Retirement has no target profession."
 var err=clone_service_error(j,kind,target)
 if err!="":return err
 if kind=="therapy":coins-=THERAPY_COST
 clones[j].service={"kind":kind,"target":target,"remaining":CLONE_SERVICE_SECONDS[kind]}
 return ""

func _clone_service_boundary(step:float)->float:
 for c in clones:
  if c.has("service"):step=minf(step,c.service.remaining)
 return step

func _advance_clone_services(step:float):
 # Descending removals preserve other clone indices until this boundary finishes.
 for j in range(clones.size()-1,-1,-1):
  var c=clones[j]
  if not c.has("service"):continue
  c.service.remaining=maxf(0.0,c.service.remaining-step)
  if c.service.remaining>0:continue
  # Defensive protection against invalid external state.
  if available_profession_clones(c.job)<1:
   c.erase("service");clone_service_revision+=1;continue
  if c.service.kind=="recycle":clones.remove_at(j)
  else:
   c.job=c.service.target;c.erase("service")
  clone_service_revision+=1

func transfer_error(j:int,destination:int)->String:
 if j<0 or j>=clones.size():return "Select a tenant."
 if clone_in_service(j):return "Clone is undergoing treatment."
 var home:int=clones[j].get("home",-1)
 if home==destination:return "Already at this destination."
 if destination==-1:
  if home==LAB_HOME:return "Assign a residence from the Genesis Lab first."
  if workplace_issue_error(clones[j].building)!="":return workplace_issue_error(clones[j].building)
  if shuttle_passengers().size()>=SHUTTLE_CAPACITY:return "Shuttle is full."
  return ""
 if not is_residence(destination):return "Select a residence."
 if buildings[destination].remaining>0:return "Residence is under construction."
 var own_reservation=1 if home==LAB_HOME and clones[j].get("reserved_home",-1)==destination else 0
 if residents(destination).size()+reserved_beds(destination)-own_reservation>=SPECS[buildings[destination].kind].beds:return "Residence is full."
 return ""

func transfer_tenant(j:int,destination:int,seat:int=-1)->String:
 var err=transfer_error(j,destination)
 if err!="":return err
 if destination==-1:
  if seat==-1:
   for n in range(SHUTTLE_CAPACITY):
    if shuttle_occupant(n)<0:seat=n;break
  if seat<0 or seat>=SHUTTLE_CAPACITY or shuttle_occupant(seat)>=0:return "Shuttle seat is unavailable."
  clones[j].shuttle_seat=seat
  # Boarding the shuttle releases the job slot; passengers cannot earn or be assigned.
  clones[j].building=-1
 else:clones[j].erase("shuttle_seat")
 var from_lab=clones[j].home==LAB_HOME
 clones[j].home=destination
 if from_lab:
  clones[j].erase("reserved_home");clones[j].erase("lab_slot")
  if lab_occupied()<3 and remaining<=0:remaining=clone_seconds()
 return ""

func removal_error(i:int)->String:
 if not is_residence(i):return "Select a residence."
 if buildings[i].remaining>0:return "Construction in progress."
 if not residents(i).is_empty():return "Move all tenants out before removing this house."
 if reserved_beds(i)>0:return "A bed is reserved for a Genesis Lab clone."
 return ""

func remove_residence(i:int)->String:
 var err=removal_error(i)
 if err!="":return err
 coins+=residence_refund(i)
 buildings.remove_at(i)
 for c in clones:
  if c.get("home",-1)>i:c.home-=1
  if c.get("reserved_home",-1)>i:c.reserved_home-=1
  if c.building>i:c.building-=1
 for splice_job in pending_splices:
  if splice_job.home>i:splice_job.home-=1
 return ""


static func is_decoration_kind(kind:String)->bool:
 return SPECS.has(kind) and SPECS[kind].has("happiness")

func is_decoration(i:int)->bool:
 return i>=0 and i<buildings.size() and is_decoration_kind(buildings[i].kind)

func decoration_count(kind:String)->int:
 var count=0
 for b in buildings:
  if b.kind==kind and is_decoration_kind(kind):count+=1
 return count

func placed_happiness()->int:
 var total=0
 for b in buildings:total+=int(SPECS[b.kind].get("happiness",0))
 return total

func happiness_cap()->int:
 return roundi(capacity*0.4)

func happiness_discount()->float:
 return minf(0.2,0.2*placed_happiness()/maxi(1,happiness_cap()))

func discounted_price(base:int)->int:
 return roundi(base*(1.0-happiness_discount()))

func build_price(kind:String)->int:
 if not SPECS.has(kind):return 0
 var base:int=SPECS[kind].cost
 return base if is_decoration_kind(kind) else discounted_price(base)

func decoration_move_error(i:int,p:Vector2i,face:int)->String:
 if not is_decoration(i):return "Select a decoration."
 var size=footprint(buildings[i].kind,face)
 for x in range(size.x):
  for y in range(size.y):
   var q=p+Vector2i(x,y);var occupant=building_at(q)
   if not inside(q) or roads.has(q) or (occupant>=0 and occupant!=i):return "Footprint is blocked or outside map."
 return ""

func move_decoration(i:int,p:Vector2i,face:int)->String:
 var err=decoration_move_error(i,p,face)
 if err!="":return err
 var b=buildings[i];b.pos=p;b.face=face;b.size=footprint(b.kind,face)
 for x in range(b.size.x):
  for y in range(b.size.y):terrain.erase(p+Vector2i(x,y))
 return ""

func remove_decoration(i:int)->String:
 if not is_decoration(i):return "Select a decoration."
 buildings.remove_at(i)
 for c in clones:
  if c.get("home",-1)>i:c.home-=1
  if c.get("reserved_home",-1)>i:c.reserved_home-=1
  if c.building>i:c.building-=1
 for splice_job in pending_splices:
  if splice_job.home>i:splice_job.home-=1
 return ""

func build_unlock_error(kind:String)->String:
 if not SPECS.has(kind) or kind in ["Town Hall","Genesis Lab"]: return "Not buildable in prototype."
 var spec=SPECS[kind]
 if kind==RECYCLE_BUILDING and not reproduction_unlocked:return "Complete Academy first."
 if spec.job!="" and not known.has(spec.job): return "Discover "+spec.job+" first."
 if clones.size()<spec.pop: return "Population required: "+str(spec.pop)
 if not spec.has("beds") and not is_decoration_kind(kind) and (not duplicate_unlocked or spec.get("utility",false)):
  for b in buildings:
   if b.kind==kind: return "Only one copy of "+kind+"." if spec.get("utility",false) else "Complete Engineering Center to unlock duplicates."
 return ""

func placement_error(kind:String,p:Vector2i,face:int)->String:
 if face not in [2,3]:return "Choose SW or SE orientation."
 var err=build_unlock_error(kind)
 if err!="":return err
 if coins<build_price(kind): return "Not enough coins."
 var s=footprint(kind,face)
 if tile_used()+footprint_area(kind)>capacity: return "Not enough deployable capacity."
 for q in footprint_cells(kind,p,face):
  if not inside(q) or roads.has(q) or building_at(q)>=0: return "Footprint is blocked or outside map."
 if not is_decoration_kind(kind) and not has_road_access({"kind":kind,"pos":p,"size":s,"face":face},roads): return "Building must share a side with a road."
 return ""

func build(kind:String,p:Vector2i,face:int)->String:
 var err=placement_error(kind,p,face)
 if err!="": return err
 var price=build_price(kind)
 coins-=price
 _add(kind,p,face,is_decoration_kind(kind))
 buildings.back().paid=price
 for q in footprint_cells(kind,p,face):terrain.erase(q)
 return ""

func add_road(p:Vector2i)->String:
 if not roads_unlocked: return "Complete Construction Office to unlock roads."
 if not inside(p) or roads.has(p) or building_at(p)>=0: return "Road placement blocked."
 if coins<250: return "Not enough coins."
 coins-=250
 roads[p]=true
 terrain.erase(p)
 return ""

func move_road(src:Vector2i,dst:Vector2i)->String:
 if not roads.has(src) or not inside(dst) or roads.has(dst) or building_at(dst)>=0: return "Invalid road move."
 var after=roads.duplicate();after.erase(src);after[dst]=true
 for b in buildings:
  if not is_decoration_kind(b.kind) and not has_road_access(b,after):return "Keep every building connected to a road."
 roads.erase(src)
 roads[dst]=true
 terrain.erase(dst)
 return ""

func paint_terrain(kind:String,p:Vector2i)->String:
 if kind=="New road":return add_road(p)
 if kind not in ["Grass","Plains"]:return "Unknown terrain."
 if not inside(p) or roads.has(p) or building_at(p)>=0:return "Terrain requires an empty tile."
 if kind=="Grass" and starter_tile(p):terrain.erase(p)
 else:terrain[p]="grass" if kind=="Grass" else "dirt"
 return ""

func slot_count(i:int,job:String)->int:
 var n=0
 for c in clones:
  if c.building==i and c.job==job and is_residence(c.get("home",-1)): n+=1
 return n

func assigned_workers(i:int,job:String)->Array[int]:
 var result:Array[int]=[]
 for j in range(clones.size()):
  if clones[j].building==i and clones[j].job==job and is_residence(clones[j].get("home",-1)):result.append(j)
 return result

func assignment_error(i:int,j:int,job:String)->String:
 if i<0 or i>=buildings.size():return "Select a workplace."
 if j<0 or j>=clones.size():return "Select a clone."
 if clone_in_service(j):return "Clone is undergoing treatment."
 var b=buildings[i];var c=clones[j];var slots=SPECS[b.kind].slots
 if workplace_issue_error(i)!="":return workplace_issue_error(i)
 if b.remaining>0:return "Construction is in progress."
 if not is_residence(c.get("home",-1)):return "Assign a residence first." if c.get("home",-1)==LAB_HOME else "Shuttle passengers cannot work."
 if c.building!=-1:return "Clone already has a workplace."
 if c.job!=job or not slots.has(job):return "Wrong profession for this slot."
 if slot_count(i,job)>=slots[job][0]:return "Profession slots are full."
 return ""

func assign_worker(i:int,j:int,job:String)->String:
 var err=assignment_error(i,j,job)
 if err!="":return err
 clones[j].building=i
 return ""

func employment_error(j:int,i:int)->String:
 if j<0 or j>=clones.size():return "Select a clone."
 if clone_in_service(j):return "Clone is undergoing treatment."
 if i<0 or i>=buildings.size():return "Select a workplace."
 var c=clones[j];var b=buildings[i];var slots=SPECS[b.kind].slots
 if workplace_issue_error(i)!="":return workplace_issue_error(i)
 if workplace_issue_error(c.building)!="":return workplace_issue_error(c.building)
 if not is_residence(c.get("home",-1)):return "Assign a residence first." if c.get("home",-1)==LAB_HOME else "Shuttle passengers cannot work."
 if not slots.has(c.job):return "Profession not required."
 if c.building==i:return "Current workplace."
 if b.remaining>0:return "Construction in progress."
 if slot_count(i,c.job)>=slots[c.job][0]:return "No vacancy."
 return ""

func workplace_slot_total(kind:String)->int:
 var total=0
 for entry in SPECS[kind].slots.values():total+=int(entry[0])
 return total

func workplace_label(i:int,copies:int=-1)->String:
 var b=buildings[i]
 if copies<0:
  copies=0
  for other in buildings:
   if other.kind==b.kind:copies+=1
 return b.kind+(" (%d,%d)"%[b.pos.x+1,b.pos.y+1] if copies>1 else "")

func employment_options(j:int)->Array[Dictionary]:
 var result:Array[Dictionary]=[]
 if j<0 or j>=clones.size():return result
 var job:String=clones[j].job
 for i in range(buildings.size()):
  var b=buildings[i];var slots=SPECS[b.kind].slots
  if not slots.has(job):continue
  result.append({"building":i,"name":b.kind,"location":workplace_label(i).trim_prefix(b.kind),"vacant":int(slots[job][0])-slot_count(i,job),"rate":slots[job][1],"maintenance":not maintenance_state(i).is_empty(),"error":employment_error(j,i)})
 return result

func apply_or_transfer(j:int,i:int)->String:
 var err=employment_error(j,i)
 if err!="":return err
 # Single assignment field: replacing it is atomic; failed checks preserve the old job.
 clones[j].building=i
 return ""

func resign_worker(i:int,j:int)->String:
 if j<0 or j>=clones.size() or clones[j].building!=i or i<0:return "Select an assigned worker."
 if workplace_issue_error(i)!="":return workplace_issue_error(i)
 clones[j].building=-1
 return ""

func assign_one(i:int)->String:
 if workplace_issue_error(i)!="":return workplace_issue_error(i)
 for j in range(clones.size()):
  if assignment_error(i,j,clones[j].job)=="":
   assign_worker(i,j,clones[j].job)
   return "Assigned "+clones[j].job+"."
 return "No free compatible clone/slot."

func unassign_one(i:int)->String:
 if workplace_issue_error(i)!="":return workplace_issue_error(i)
 for j in range(clones.size()):
  if clones[j].building==i:
   resign_worker(i,j)
   return "Unassigned "+clones[j].job+"."
 return "No assigned staff."

# Relocation edits only the footprint of the existing building. Its index,
# staff assignments and construction/work clocks remain intact. Damaged workplaces cannot move.
func is_relocatable_workplace(i:int)->bool:
 if i<0 or i>=buildings.size():return false
 var spec=SPECS[buildings[i].kind]
 return not spec.slots.is_empty() or spec.get("utility",false)

func workplace_move_error(i:int,p:Vector2i,face:int)->String:
 if not is_relocatable_workplace(i):return "Select a workplace."
 if workplace_issue_error(i)!="":return workplace_issue_error(i)
 if face not in [2,3]:return "Choose SW or SE orientation."
 var b=buildings[i]
 for q in footprint_cells(b.kind,p,face):
  var occupant=building_at(q)
  if not inside(q) or roads.has(q) or (occupant>=0 and occupant!=i):return "Footprint is blocked or outside map."
 if not has_road_access({"kind":b.kind,"pos":p,"size":footprint(b.kind,face),"face":face},roads):return "Building must share a side with a road."
 return ""

func move_workplace(i:int,p:Vector2i,face:int)->String:
 var err=workplace_move_error(i,p,face)
 if err!="":return err
 var b=buildings[i]
 b.pos=p;b.face=face;b.size=footprint(b.kind,face)
 for q in building_cells(b):terrain.erase(q)
 return ""

func rotate_workplace(i:int)->String:
 if i<0 or i>=buildings.size() or (SPECS[buildings[i].kind].slots.is_empty() and not SPECS[buildings[i].kind].get("utility",false)):return "Select a workplace."
 var b=buildings[i]
 if workplace_issue_error(i)!="":return workplace_issue_error(i)
 if b.remaining>0:return "Construction is in progress."
 var face:int=2 if b.face==3 else 3
 var size:Vector2i=footprint(b.kind,face)
 for x in range(size.x):
  for y in range(size.y):
   var p:Vector2i=b.pos+Vector2i(x,y)
   if not inside(p) or roads.has(p) or (building_at(p)>=0 and building_at(p)!=i):return "Rotated footprint is blocked."
 if not has_road_access({"kind":b.kind,"pos":b.pos,"size":size,"face":face},roads):return "Building must share a side with a road."
 b.face=face;b.size=size
 for x in range(size.x):
  for y in range(size.y):terrain.erase(b.pos+Vector2i(x,y))
 return ""

func workplace_sale_error(i:int)->String:
 if i<0 or i>=buildings.size():return "Select a workplace."
 if workplace_issue_error(i)!="":return workplace_issue_error(i)
 var b=buildings[i]
 if b.kind in ["Town Hall","Genesis Lab"] or (SPECS[b.kind].slots.is_empty() and not SPECS[b.kind].get("utility",false)):return "Starting building cannot be sold."
 if b.remaining>0:return "Construction is in progress."
 for kind in CLONE_SERVICE_BUILDINGS:
  if b.kind==CLONE_SERVICE_BUILDINGS[kind] and clone_service_index(kind)>=0:return "Finish the active clone treatment first."
 for c in clones:
  if c.building==i:return "All workers must resign before sale."
 return ""

func workplace_refund(i:int)->int:
 if i<0 or i>=buildings.size():return 0
 return floori(buildings[i].get("paid",0)*WORKPLACE_REFUND_RATE)

func sell_workplace(i:int)->String:
 var err=workplace_sale_error(i)
 if err!="":return err
 coins+=workplace_refund(i);buildings.remove_at(i)
 for c in clones:
  if c.get("home",-1)>i:c.home-=1
  if c.get("reserved_home",-1)>i:c.reserved_home-=1
  if c.building>i:c.building-=1
 for splice_job in pending_splices:
  if splice_job.home>i:splice_job.home-=1
 return ""

func random_tenant_name()->String:
 return FIRST_NAMES[name_rng.randi_range(0,FIRST_NAMES.size()-1)]+" "+LAST_NAMES[name_rng.randi_range(0,LAST_NAMES.size()-1)]

func tenant_name(j:int)->String:
 if j<0 or j>=clones.size():return ""
 return clones[j].get("name",clones[j].job)

func profession_category(job:String)->String:
 return profession_categories.get(job,"Uncategorized")

func rename_unlocked()->bool:
 if not name_edit_unlocked:
  for b in buildings:
   if b.kind==NAME_UNLOCK_BUILDING and b.remaining<=0:name_edit_unlocked=true;break
 return name_edit_unlocked

func rename_tenant(j:int,new_name:String)->String:
 if not rename_unlocked():return "Complete the Civil Registry to unlock names."
 if j<0 or j>=clones.size():return "Select a tenant."
 var clean=new_name.strip_edges()
 if clean.is_empty() or clean.length()>32:return "Use 1–32 characters."
 for i in range(clean.length()):
  if clean.unicode_at(i)<32 or clean.unicode_at(i)==127:return "Use a single-line name."
 clones[j].name=clean
 return ""

func maintenance_state(i:int)->Dictionary:
 if i<0 or i>=buildings.size():return {}
 return buildings[i].get("maintenance",{})

func workplace_issue_error(i:int)->String:
 var issue=maintenance_state(i)
 if issue.is_empty():return ""
 return "Wait for the repair to finish." if issue.paid else "Repair the workplace first."

func is_hacked(i:int)->bool:
 return maintenance_state(i).get("issue","")==HACKED_ISSUE

func hacked_count()->int:
 var count=0
 for b in buildings:
  if b.get("maintenance",{}).get("issue","")==HACKED_ISSUE:count+=1
 return count

func _cyber_targets()->Array[int]:
 var result:Array[int]=[]
 for i in range(buildings.size()):
  var b=buildings[i]
  if SPECS[b.kind].has("issues") and b.remaining<=0 and maintenance_state(i).is_empty() and workplace_income(i,true,true)>0:result.append(i)
 return result

func _start_cyberattack()->int:
 var targets=_cyber_targets()
 if targets.is_empty():return 0
 var count=phenomenon_rng.randi_range(maxi(1,roundi(targets.size()/15.0)),maxi(1,roundi(targets.size()/10.0)))
 for n in range(count):
  var pick=phenomenon_rng.randi_range(0,targets.size()-1)
  var i=targets[pick];targets.remove_at(pick)
  var b=buildings[i];var workers=0
  for job in SPECS[b.kind].slots:workers+=slot_count(i,job)
  b.maintenance={"issue":HACKED_ISSUE,"workers":workers,"fee":repair_fee(b.kind,workers),"paid":false,"remaining":0.0}
 maintenance_revision+=1
 return count

func _sync_phenomenon_tier():
 var pop=clones.size()
 var tier=3 if pop>=100 else (2 if pop>=25 else (1 if pop>=10 else 0))
 if tier<=phenomenon_tier:return
 if phenomenon_tier==0:phenomenon_wait=phenomenon_rng.randf_range(PHENOMENON_MIN_WAIT,PHENOMENON_MAX_WAIT)
 phenomenon_tier=tier
 phenomenon_revision+=1

func phenomenon_weights()->Dictionary:
 return PHENOMENON_WEIGHTS[phenomenon_tier].duplicate()

func phenomenon_is(id:String)->bool:
 return active_phenomenon.get("id","")==id

func _phenomenon_start(id:String)->bool:
 if not active_phenomenon.is_empty() or not PHENOMENA.has(id) or not phenomenon_weights().has(id):return false
 var affected=0
 if id=="cyberattack":
  affected=_start_cyberattack()
  if affected==0:return false
 active_phenomenon={"id":id,"remaining":PHENOMENA[id].seconds,"affected":affected}
 latest_phenomenon_event=active_phenomenon.duplicate(true)
 phenomenon_wait=phenomenon_rng.randf_range(PHENOMENON_MIN_WAIT,PHENOMENON_MAX_WAIT)
 phenomenon_started+=1;phenomenon_revision+=1
 return true

func _roll_phenomenon():
 if phenomenon_tier==0 or phenomenon_wait>0 or not active_phenomenon.is_empty():return
 var weights=phenomenon_weights()
 if _cyber_targets().is_empty():weights.erase("cyberattack")
 var sum=0
 for value in weights.values():sum+=value
 if sum<=0:return
 var roll=phenomenon_rng.randi_range(1,sum)
 for id in weights:
  roll-=weights[id]
  if roll<=0:
   _phenomenon_start(id)
   return

func _phenomenon_boundary(step:float,online:bool)->float:
 if not active_phenomenon.is_empty():step=minf(step,active_phenomenon.remaining)
 if online and phenomenon_tier>0 and phenomenon_wait>0:step=minf(step,phenomenon_wait)
 return step

func _advance_phenomenon(step:float,online:bool):
 if online and phenomenon_tier>0:phenomenon_wait=maxf(0.0,phenomenon_wait-step)
 if not active_phenomenon.is_empty():
  active_phenomenon.remaining=maxf(0.0,active_phenomenon.remaining-step)
  if active_phenomenon.remaining<=0:
   active_phenomenon.clear()
   phenomenon_revision+=1

func _gene_speed()->float:
 return 1.5 if phenomenon_is("genetic_acceleration") else 1.0

func _construction_speed()->float:
 return 2.0 if phenomenon_is("construction_boom") else 1.0

func _survey_speed()->float:
 return 2.0 if phenomenon_is("wildlife_migration") else 1.0

func _work_drain()->float:
 return 1.5 if phenomenon_is("energy_shortage") else 1.0

func maintenance_factor(i:int)->float:
 var issue=maintenance_state(i)
 return 1.0 if issue.is_empty() else (REPAIRING_RATE if issue.paid else UNREPAIRED_RATE)

func repair_fee(kind:String,workers:int)->int:
 return roundi(float(SPECS[kind].cost)*REPAIR_RATE*workers)

func _maintenance_eligible(i:int)->bool:
 if i<0 or i>=buildings.size():return false
 var b=buildings[i]
 return SPECS[b.kind].has("issues") and b.remaining<=0 and maintenance_state(i).is_empty() and work_remaining(i)>0 and workplace_income(i)>0

func _schedule_next_incident():
 maintenance_wait=maintenance_rng.randf_range(INCIDENT_MIN_GAP,INCIDENT_MAX_GAP)

func _raise_issue(i:int,issue:String)->String:
 # Internal scheduler path; no gameplay control can force an incident.
 if maintenance_wait>0:return "Incident cooldown active."
 if not _maintenance_eligible(i):return "Workplace not eligible."
 var b=buildings[i]
 if issue not in SPECS[b.kind].issues:return "Unknown issue for this workplace."
 var workers=0
 for job in SPECS[b.kind].slots:workers+=slot_count(i,job)
 if workers<=0:return "Workplace has no workers."
 b.maintenance={"issue":issue,"workers":workers,"fee":repair_fee(b.kind,workers),"paid":false,"remaining":0.0}
 _schedule_next_incident()
 maintenance_revision+=1
 return ""

func _roll_incident():
 if maintenance_wait>0:return
 var eligible:Array[int]=[]
 for i in range(buildings.size()):
  if _maintenance_eligible(i):eligible.append(i)
 if eligible.is_empty():_schedule_next_incident();return
 var i=eligible[maintenance_rng.randi_range(0,eligible.size()-1)]
 var issues=SPECS[buildings[i].kind].issues
 _raise_issue(i,issues[maintenance_rng.randi_range(0,issues.size()-1)])

func repair_error(i:int)->String:
 var issue=maintenance_state(i)
 if issue.is_empty():return "No maintenance issue."
 if issue.paid:return "Repair already in progress."
 if coins<issue.fee:return "Not enough coins."
 return ""

func start_repair(i:int)->String:
 var err=repair_error(i)
 if err!="":return err
 var issue=maintenance_state(i)
 coins-=issue.fee
 issue.paid=true;issue.remaining=REPAIR_SECONDS
 maintenance_revision+=1
 return ""

func _repair_boundary(step:float)->float:
 for b in buildings:
  var issue=b.get("maintenance",{})
  if not issue.is_empty() and issue.paid:step=minf(step,issue.remaining)
 return step

func _advance_repairs(step:float):
 for b in buildings:
  var issue=b.get("maintenance",{})
  if issue.is_empty() or not issue.paid:continue
  issue.remaining=maxf(0.0,issue.remaining-step)
  if issue.remaining<=0:
   b.erase("maintenance")
   maintenance_revision+=1

func workplace_multiplier(i:int)->float:
 if i<0 or i>=buildings.size():return 1.0
 var slots=SPECS[buildings[i].kind].slots
 var capacity_sum=0
 var staffed=0
 for job in slots:
  capacity_sum+=slots[job][0]
  staffed+=slot_count(i,job)
 return 1.5 if capacity_sum>0 and staffed==capacity_sum else 1.0

func tenant_earnings(j:int,multiplier:float=-1.0,ignore_timer:bool=false,ignore_maintenance:bool=false)->Dictionary:
 var result={"base":0.0,"housing":0.0,"full_staff":0.0,"total":0.0}
 if j<0 or j>=clones.size():return result
 var c=clones[j];var i:int=c.building
 if not is_residence(c.get("home",-1)) or i<0 or i>=buildings.size():return result
 var b=buildings[i]
 if b.remaining>0 or not has_road_access(b,roads) or (not ignore_timer and work_remaining(i)<=0):return result
 var slots=SPECS[b.kind].slots
 if not slots.has(c.job):return result
 result.base=float(slots[c.job][1])
 result.housing=float(housing_bonus(c))
 var factor=workplace_multiplier(i) if multiplier<0 else multiplier
 result.full_staff=(result.base+result.housing)*(factor-1.0)
 if not ignore_maintenance:
  if phenomenon_is("productivity"):result.base+=1.0
  elif phenomenon_is("recession"):result.base=maxf(0.0,result.base-1.0)
 var health=1.0 if ignore_maintenance else maintenance_factor(i)
 result.base*=health;result.housing*=health;result.full_staff*=health
 result.total=result.base+result.housing+result.full_staff
 return result

func work_remaining(i:int)->float:
 if i<0 or i>=buildings.size():return 0.0
 return float(buildings[i].get("work_left",0.0))

func workplace_income(i:int,ignore_timer:bool=false,ignore_maintenance:bool=false)->float:
 if i<0 or i>=buildings.size():return 0.0
 var result=0.0
 var factor=workplace_multiplier(i)
 for j in range(clones.size()):
  if clones[j].building==i:result+=tenant_earnings(j,factor,ignore_timer,ignore_maintenance).total
 return result

func income()->float:
 var result=0.0
 for i in range(buildings.size()):result+=workplace_income(i)
 return result

func max_cps()->float:
 var total=0.0
 # Only completed connected workplaces and valid assigned housed workers;
 # transient work timers and maintenance do not affect potential earnings.
 for i in range(buildings.size()):
  total+=workplace_income(i,true,true)
 return total

func energize_targets()->Array[int]:
 var targets:Array[int]=[]
 for i in range(buildings.size()):
  var b=buildings[i]
  if not is_hacked(i) and workplace_income(i,true,true)>0 and work_remaining(i)<float(WORK_SECONDS.get(b.kind,3600)):
   targets.append(i)
 return targets

func energize_error()->String:
 if not completed_building(ENERGY_BUILDING):return "Complete "+ENERGY_BUILDING+" first."
 if energize_cooldown>0:return "Citywide energize is cooling down."
 if energize_targets().is_empty():return "All staffed workplaces already energized."
 return ""

func energize_all()->String:
 var err=energize_error()
 if err!="":return err
 for i in energize_targets():
  buildings[i].work_left=float(WORK_SECONDS.get(buildings[i].kind,3600))
 energize_cooldown=ENERGY_COOLDOWN
 return ""

func advance_energize(seconds:float)->void:
 energize_cooldown=maxf(0.0,energize_cooldown-maxf(0.0,seconds))

func restart_work(i:int)->String:
 if i<0 or i>=buildings.size() or SPECS[buildings[i].kind].slots.is_empty():return "Select a workplace."
 # Energizing is the maintenance-lock exception except for hacked systems.
 if is_hacked(i):return "Repair hacked system before energizing."
 if work_remaining(i)>0:return "Work session still active."
 if workplace_income(i,true)<=0:return "Assign workers and connect the building first."
 buildings[i].work_left=float(WORK_SECONDS.get(buildings[i].kind,3600))
 return ""

func _earn_for(seconds:float,factor:float)->float:
 var earned=0.0
 var drain=_work_drain()
 for i in range(buildings.size()):
  var left=work_remaining(i)
  if left<=0:continue
  var rate=workplace_income(i)
  if rate<=0:continue
  var active=minf(seconds,left/drain)
  earned+=rate*active*factor
  buildings[i].work_left=maxf(0.0,left-active*drain)
 coins+=earned
 return earned

func advance_offline(elapsed:float)->float:
 # Event boundaries rather than frame-by-frame simulation: even years away are cheap.
 # Unfinished habitats become eligible only after their construction completes.
 var left=maxf(0.0,elapsed)
 advance_energize(left)
 var earned=0.0
 while left>0.0:
  var step=left
  for b in buildings:
   if b.remaining>0:step=minf(step,b.remaining/_construction_speed())
  step=_phenomenon_boundary(_clone_service_boundary(_splice_boundary(_repair_boundary(step))),false)
  earned+=_earn_for(step,OFFLINE_RATE)
  _advance_simulation_timers(step)
  _advance_phenomenon(step,false)
  left-=step
 return earned

func _advance_construction(step:float):
 for b in buildings:
  if b.remaining>0:
   b.remaining=maxf(0.0,b.remaining-step)
   if b.remaining==0:_complete_construction(b)

func _complete_construction(b:Dictionary):
 b.remaining=0.0
 if b.kind=="Construction Office":roads_unlocked=true
 if b.kind==NAME_UNLOCK_BUILDING:name_edit_unlocked=true
 if b.kind==DUPLICATE_UNLOCK_BUILDING:duplicate_unlocked=true
 if b.kind==REPRODUCTION_BUILDING:reproduction_unlocked=true

func _advance_blanks(step:float):
 while lab_occupied()<3 and step>=remaining:
  step-=remaining
  ready_count+=1
  remaining=0.0 if lab_occupied()==3 else clone_seconds()
 if lab_occupied()<3:remaining-=step

func clone_seconds()->float:
 var p=clones.size()
 if p<10:return 30
 if p<20:return 60
 if p<30:return 120
 if p<50:return 300
 if p<75:return 600
 if p<100:return 900
 if p<150:return 1800
 return 2700 if p<200 else (3600 if p<300 else (5400 if p<500 else 7200))

func blank_error()->String:
 if ready_count<=0:return "Wait for a ready blank clone."
 if clones.size()+pending_splices.size()>=housing() or free_home()<0:return "Build another residence first."
 return ""

func profession_stats(job:String)->Dictionary:
 var count=0;var employed=0;var shuttle=0
 for clone in clones:
  if clone.job!=job:continue
  count+=1
  if clone.building>=0:employed+=1
  if clone.get("home",-1)==-1:shuttle+=1
 return {"count":count,"employed":employed,"unemployed":count-employed,"shuttle":shuttle}

func profession_workplaces(job:String)->Array:
 var result:Array=[]
 for kind in SPECS:
  if SPECS[kind].slots.has(job):
   var req=SPECS[kind].slots[job]
   result.append({"name":kind,"count":req[0],"rate":req[1]})
 return result

func completed_building(kind:String)->bool:
 for b in buildings:
  if b.kind==kind and b.remaining<=0:return true
 return false

func survey_requirements(id:String)->Array[String]:
 var unmet:Array[String]=[]
 if not creature_catalog.has(id):return ["Unknown survey."]
 var data=creature_catalog[id]
 if not completed_building("Farm"):unmet.append("Complete Farm")
 if clones.size()<int(data.population):unmet.append("Population %d/%d"%[clones.size(),int(data.population)])
 for kind in data.decorations:
  var count=decoration_count(kind)
  if count<int(data.decorations[kind]):unmet.append("%s %d/%d"%[kind,count,int(data.decorations[kind])])
 for kind in data.buildings:
  if not completed_building(kind):unmet.append("Complete "+kind)
 return unmet

func survey_start_error(id:String)->String:
 if not active_survey.is_empty():return "One survey at a time."
 return "; ".join(survey_requirements(id))

func start_survey(id:String)->String:
 var err=survey_start_error(id)
 if err!="":return err
 survey_serial+=1
 active_survey={"id":id,"remaining":float(creature_catalog[id].seconds),"serial":survey_serial}
 return ""

func survey_state()->String:
 if active_survey.is_empty():return "idle"
 if active_survey.remaining<=0:return "ready"
 if not survey_requirements(active_survey.id).is_empty():return "paused"
 return "running"

func advance_survey(seconds:float)->void:
 if survey_state()=="running":active_survey.remaining=maxf(0.0,active_survey.remaining-maxf(0.0,seconds))

func claim_survey(serial:int)->String:
 if active_survey.is_empty() or int(active_survey.serial)!=serial:return "No matching survey."
 if survey_state()!="ready":return "Survey is not finished."
 var id:String=active_survey.id
 var err=grant_card(id,"survey-%d"%serial)
 if err!="":return err
 active_survey.clear()
 return ""

func cancel_survey(serial:int)->String:
 if active_survey.is_empty() or int(active_survey.serial)!=serial:return "No matching survey."
 if survey_state()=="ready":return "Claim the finished survey instead."
 active_survey.clear()
 return ""

# UTC calendar days, independent of simulation speed and work-session timers.
static func reward_day(unix:float)->int:
 return floori(unix/86400.0)

func daily_reward_index()->int:
 return daily_claim_count%Rewards.DAILY.size()

func daily_available(day:int)->bool:
 return day>=0 and day>daily_last_day

func daily_reward(index:int,rate:float=-1.0)->Dictionary:
 var reward=Rewards.DAILY[index].duplicate()
 if reward.get("cps_seconds",0)>0:
  var potential=max_cps() if rate<0 else rate
  reward.coins=roundi(potential*int(reward.cps_seconds))
 return reward

func _apply_reward(reward:Dictionary,token:String)->String:
 var card:String=reward.card
 if card!="":
  var err=grant_card(card,token)
  if err!="":return err
 coins+=int(reward.coins)
 gene_shards+=int(reward.shards)
 return ""

func claim_daily(day:int,expected_count:int)->String:
 if expected_count!=daily_claim_count or not daily_available(day):return "Daily reward already claimed or expired."
 var reward=daily_reward(daily_reward_index())
 if reward.get("cps_seconds",0)>0 and reward.coins<=0:return "Assign a worker to earn a coin reward."
 var err=_apply_reward(reward,"daily-%d"%daily_claim_count)
 if err!="":return err
 daily_claim_count+=1;daily_last_day=day
 return ""

func achievement_progress(metric:String)->int:
 match metric:
  "population":return clones.size()
  "professions":return known.size()
  "roads":return int(roads_unlocked)
  "duplicates":return int(duplicate_unlocked)
  "expansions":return expansion_count
  "creatures":return creature_discovered.size()
  "exchanges":
   var total=0
   for n in exchange_history.values():total+=int(n)
   return total
 return 0

func achievement_data(id:String)->Dictionary:
 for item in Rewards.ACHIEVEMENTS:
  if item.id==id:return item
 return {}

func achievement_status(id:String)->String:
 var item=achievement_data(id)
 if item.is_empty():return "unknown"
 if achievement_claims.has(id):return "claimed"
 return "ready" if achievement_progress(item.metric)>=int(item.target) else "locked"

func claim_achievement(id:String)->String:
 if achievement_status(id)!="ready":return "Achievement not claimable."
 var err=_apply_reward(achievement_data(id),"achievement-"+id)
 if err!="":return err
 achievement_claims[id]=true
 return ""

func card_quantity(id:String)->int:
 return int(creature_inventory.get(id,0))

func collection_total()->int:
 var total=0
 for n in creature_inventory.values():total+=int(n)
 return total

func grant_card(id:String,claim_id:String,quantity:int=1)->String:
 # Shared in-memory grant API for future validated acquisition sources.
 if not creature_catalog.has(id) or claim_id.strip_edges()=="" or quantity<=0:return "Invalid card grant."
 if card_claims.has(claim_id):return "Reward already claimed."
 card_claims[claim_id]=true
 if not creature_discovered.has(id):creature_discovered[id]=Time.get_date_string_from_system()
 creature_inventory[id]=card_quantity(id)+quantity
 return ""

func exchange_error(id:String)->String:
 if not exchange_catalog.has(id):return "Unknown set."
 for card in exchange_catalog[id].requires:
  if card_quantity(card)<int(exchange_catalog[id].requires[card]):return "Not enough card copies."
 return ""

func redeem_exchange(id:String,transaction_id:String="")->String:
 if transaction_id!="" and exchange_transactions.has(transaction_id):return "Exchange already redeemed."
 var err=exchange_error(id)
 if err!="":return err
 var exchange=exchange_catalog[id]
 for card in exchange.requires:creature_inventory[card]=card_quantity(card)-int(exchange.requires[card])
 coins+=int(exchange.reward)
 exchange_history[id]=int(exchange_history.get(id,0))+1
 if transaction_id!="":exchange_transactions[transaction_id]=true
 return ""

func splice_available(job:String,partner:String="")->bool:
 # Availability concerns only discovered ingredients and a valid recipe, not housing or ready blanks.
 if not known.has(job):return false
 if partner!="":return known.has(partner) and recipes.has(pair_key(job,partner))
 for other in known:
  if recipes.has(pair_key(job,other)):return true
 return false

# Discovery hints are separate from recipe validity and reproduction unlock.
func splice_discovery_available(job:String)->bool:
 if not known.has(job):return false
 for partner in known:
  var result:String=recipes.get(pair_key(job,partner),"")
  if result!="" and not known.has(result) and reproduction_error(result)=="":return true
 return false

func splice_category_discovery_available(category:String)->bool:
 for job in splice_category_jobs(category):
  if splice_discovery_available(job):return true
 return false

func splice_categories()->Array:
 var groups:Dictionary={}
 for job in profession_categories:groups[profession_categories[job]]=true
 var categories=groups.keys();categories.sort()
 return categories

func splice_category_jobs(category:String)->Array:
 var jobs:Array=[]
 for job in known:
  if profession_category(job)==category:jobs.append(job)
 jobs.sort()
 return jobs

func splice_category_available(category:String,partner:String="")->bool:
 for job in splice_category_jobs(category):
  if splice_available(job,partner):return true
 return false

func splice_seconds(job:String)->float:
 return float(profession_formulas.get(job,{}).get("seconds",0))

func lab_waiting_count()->int:
 var count=0
 for c in clones:
  if c.home==LAB_HOME:count+=1
 return count

func lab_occupied()->int:
 return ready_count+pending_splices.size()+lab_waiting_count()

# Stable capsule identity for in-progress and completed clones. Ready blanks
# fill the remaining free capsules; a completed clone retains its splice slot.
func lab_slots()->Array[Dictionary]:
 var slots:Array[Dictionary]=[{},{},{}]
 for j in range(clones.size()):
  var c=clones[j]
  if c.home==LAB_HOME:slots[c.lab_slot]={"status":"housing","clone":j}
 for i in range(pending_splices.size()):
  var task=pending_splices[i]
  var slot:int=task.get("slot",-1)
  if slot<0 or slot>=3 or not slots[slot].is_empty():
   for n in range(3):
    if slots[n].is_empty():slot=n;break
  if slot>=0 and slot<3:slots[slot]={"status":"splicing","index":i}
 var blanks=ready_count
 var growing=false
 for i in range(3):
  if not slots[i].is_empty():continue
  if blanks>0:slots[i]={"status":"ready"};blanks-=1
  elif not growing:slots[i]={"status":"growing"};growing=true
  else:slots[i]={"status":"empty"}
 return slots

func lab_slot_ready(slot:int)->bool:
 return slot>=0 and slot<3 and lab_slots()[slot].status=="ready"

func genesis_lab_index()->int:
 for i in range(buildings.size()):
  if buildings[i].kind=="Genesis Lab":return i
 return -1


func reproduction_error(job:String)->String:
 if job=="Caretaker" and not known.has(job) and not reproduction_unlocked:return "Complete Academy to unlock this discovery."
 if reproduction_unlocked:return ""
 if known.has(job):return "Complete Academy to unlock profession reproduction."
 for task in pending_splices:
  if task.job==job:return "This profession is already being discovered."
 return ""

func splice_preview(a:String,b:String)->Dictionary:
 # Unknown results are deliberately not exposed to the display.
 if not known.has(a) or not known.has(b):return {"status":"locked","job":"","error":"Discover both genes first."}
 var job:String=recipes.get(pair_key(a,b),"")
 if job=="":return {"status":"invalid","job":"","error":"No compatible gene combination."}
 return {"status":"known" if known.has(job) else "new","job":job if known.has(job) else "","error":reproduction_error(job) if reproduction_error(job)!="" else blank_error(),"seconds":splice_seconds(job)}

func splice(a:String,b:String,slot:int=-1)->String:
 if not known.has(a) or not known.has(b):return "Discover both genes first."
 var job:String=recipes.get(pair_key(a,b),"")
 if job=="":return "No compatible gene combination."
 var error=reproduction_error(job)
 if error!="":return error
 error=blank_error()
 if error!="":return error
 if slot<0:
  for n in range(3):
   if lab_slot_ready(n):slot=n;break
 if not lab_slot_ready(slot):return "Select a ready clone slot."
 var home=free_home()
 ready_count-=1
 pending_splices.append({"job":job,"home":home,"remaining":splice_seconds(job),"slot":slot})
 return "Splicing started."

func _splice_boundary(step:float)->float:
 for splice_job in pending_splices:
  step=minf(step,splice_job.remaining/_gene_speed())
 return step

func _advance_splices(step:float):
 for i in range(pending_splices.size()-1,-1,-1):
  var task=pending_splices[i]
  task.remaining=maxf(0.0,task.remaining-step)
  if task.remaining>0:continue
  _complete_splice(i)
 # Completed clones retain their capsule until manually housed.
 if lab_occupied()<3 and remaining<=0:remaining=clone_seconds()

func _complete_splice(i:int):
 var task=pending_splices[i]
 known[task.job]=true
 var slot:int=task.get("slot",-1)
 if slot<0:
  var slots=lab_slots()
  for n in range(3):
   if slots[n].get("index",-1)==i:slot=n;break
 clones.append({"job":task.job,"building":-1,"home":LAB_HOME,"reserved_home":task.home,"lab_slot":slot,"name":random_tenant_name()})
 pending_splices.remove_at(i)
 _sync_phenomenon_tier()

func _advance_simulation_timers(step:float):
 advance_survey(step*_survey_speed())
 _advance_construction(step*_construction_speed())
 if not phenomenon_is("genetic_instability"):_advance_blanks(step*_gene_speed())
 _advance_splices(step*_gene_speed())
 _advance_repairs(step)
 _advance_clone_services(step)

func advance(delta:float)->void:
 # Tiny slices preserve online boundaries. Phenomena split at their exact expiry.
 _sync_phenomenon_tier()
 while delta>0.00001:
  if maintenance_wait<=0:_roll_incident()
  _roll_phenomenon()
  var step:float=_phenomenon_boundary(_clone_service_boundary(_splice_boundary(_repair_boundary(minf(minf(delta,0.25),maintenance_wait)))),true)
  for b in buildings:
   if b.remaining>0:step=minf(step,b.remaining/_construction_speed())
  _earn_for(step,1.0)
  _advance_simulation_timers(step)
  _advance_phenomenon(step,true)
  maintenance_wait=maxf(0.0,maintenance_wait-step)
  if maintenance_wait<=0:_roll_incident()
  _roll_phenomenon()
  delta-=step

func expansion_base_price()->int:
 return roundi(25000*pow(1.25,mini(expansion_count,MAX_EXPANSIONS)))

func expansion_price()->int:
 return discounted_price(expansion_base_price())

func expand()->String:
 if not expansion_available():return "Prototype capacity limit reached."
 var price=expansion_price()
 if coins<price:return "Not enough coins."
 coins-=price
 capacity+=10
 expansion_count+=1
 return "Capacity +10"


## Trial premium economy: only existing earned shards, no real-money purchases.
static func shard_skip_cost(seconds:float)->int:
 return ceili(maxf(0.0,seconds)/SHARD_SKIP_SECONDS)

func premium_error(shards:int,coin_cost:int=0)->String:
 if shards<=0 or coin_cost<0:return "Invalid purchase."
 if gene_shards<shards:return "Not enough Gene Shards."
 if coins<coin_cost:return "Not enough coins."
 return ""

func finish_construction(i:int,max_cost:int)->String:
 if i<0 or i>=buildings.size() or buildings[i].remaining<=0:return "Construction already complete or unavailable."
 var b=buildings[i]
 var cost=shard_skip_cost(b.remaining)
 if cost>max_cost:return "Quote changed. Review the new price."
 var err=premium_error(cost)
 if err!="":return err
 gene_shards-=cost
 _complete_construction(b)
 return ""

func finish_splice(i:int,max_cost:int)->String:
 if i<0 or i>=pending_splices.size():return "Splice already complete or unavailable."
 var cost=shard_skip_cost(pending_splices[i].remaining)
 if cost<=0:return "Splice already complete."
 if cost>max_cost:return "Quote changed. Review the new price."
 var err=premium_error(cost)
 if err!="":return err
 gene_shards-=cost
 _complete_splice(i)
 if lab_occupied()<3 and remaining<=0:remaining=clone_seconds()
 return ""

func shard_expansion_price()->int:
 # Multiply AFTER the happiness discount, not add percentage points.
 return roundi(expansion_price()*0.6)

func expand_with_shards(max_coin_cost:int)->String:
 if not expansion_available():return "Prototype capacity limit reached."
 var price=shard_expansion_price()
 if price>max_coin_cost:return "Quote changed. Review the new price."
 var err=premium_error(SHARD_EXPANSION_COST,price)
 if err!="":return err
 gene_shards-=SHARD_EXPANSION_COST
 coins-=price
 capacity+=10
 expansion_count+=1
 return ""

func shard_conversion_rate()->int:
 return maxi(SHARD_CONVERSION_MINIMUM,roundi(max_cps()*SHARD_CONVERSION_SECONDS))

func convert_shards(amount:int,quoted_coins:int)->String:
 if amount not in [1,5,10]:return "Choose a conversion amount."
 var err=premium_error(amount)
 if err!="":return err
 var award=shard_conversion_rate()*amount
 if award<quoted_coins:return "Quote changed. Review the new rate."
 if coins+award>1.0e15:return "Coin balance limit reached."
 gene_shards-=amount
 coins+=award
 return ""

func _draw_premium_card(weights:Array)->String:
 var roll=pack_rng.randi_range(1,100)
 var rarity=""
 for n in range(weights.size()):
  roll-=weights[n]
  if roll<=0:rarity=PACK_RARITIES[n];break
 var pool:Array=[]
 for id in creature_catalog:
  if creature_catalog[id].rarity==rarity:pool.append(id)
 if pool.is_empty():return ""
 pool.sort()
 return pool[pack_rng.randi_range(0,pool.size()-1)]

func open_premium_pack()->Dictionary:
 var err=premium_error(SHARD_PACK_COST)
 if err!="":return {"error":err,"cards":[]}
 var serial=premium_pack_count+1
 var cards:Array=[]
 for n in range(SHARD_PACK_SIZE):
  var id=_draw_premium_card(PREMIUM_GUARANTEE_ODDS if n==SHARD_PACK_SIZE-1 else PREMIUM_ODDS)
  if id=="" or card_claims.has("premium-%d-%d"%[serial,n]):return {"error":"Pack unavailable.","cards":[]}
  cards.append(id)
 gene_shards-=SHARD_PACK_COST
 premium_pack_count=serial
 for n in range(cards.size()):grant_card(cards[n],"premium-%d-%d"%[serial,n])
 return {"error":"","cards":cards}
