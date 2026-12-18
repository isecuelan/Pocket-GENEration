extends SceneTree
const Model=preload("res://city_model.gd")
const Store=preload("res://save_store.gd")
var passed=0
var failed=0
var dirs:Array[String]=[]
# Fixture helper: settle only the splice timer, not unrelated income/blank clocks.
func finish_splice(m,a:String,b:String)->String:
 var result=m.splice(a,b)
 if result!="Splicing started.":return result
 var job:String=m.recipes[m.pair_key(a,b)]
 var was_known=m.known.has(job)
 m._advance_splices(m.splice_seconds(job))
 for j in range(m.clones.size()):
  if m.clones[j].home==m.LAB_HOME:m.transfer_tenant(j,m.clones[j].reserved_home)
 return ("Produced " if was_known else "Discovered ")+job+"!"

func check(ok:bool,label:String):
 if ok:passed+=1;print("PASS ",label)
 else:failed+=1;push_error("FAIL "+label)
func temp_store()->Store:
 var dir="user://pg_test_"+str(Time.get_ticks_usec())+"_"+str(dirs.size())
 dirs.append(dir)
 return Store.new(dir)
func meta()->Dictionary:return {"seen":{"C001":true},"exchange_serial":12,"debug_serial":3}
func _initialize():call_deferred("run")

func run():
 var academy=Model.new()
 academy._add("Academy",Vector2i(4,4),3,true)
 var legacy_academy=Store.capture(academy)
 legacy_academy.erase("reproduction_unlocked")
 legacy_academy.buildings.back().kind="School"
 var migrated_academy=Store.restore(legacy_academy)
 check(migrated_academy!=null and migrated_academy.reproduction_unlocked and migrated_academy.completed_building("Academy"),"legacy completed School migrates to Academy and unlocks reproduction")
 var s=temp_store()
 var m=Model.new()
 check(s.load_city(1000).status=="new","missing saves start fresh")
 check(s.write(m,meta(),1000),"initial save written and validated")
 var a=s.load_city(1060)
 check(a.status=="loaded" and a.elapsed==60 and is_equal_approx(a.earned,336) and is_equal_approx(a.city.coins,50336),"offline income settled at 70 percent")
 check(a.city.ready_count==2 and a.city.remaining==30 and a.city.work_remaining(0)==240,"offline blanks and session time")
 var reopen=Store.new(s.directory).load_city(1060)
 check(reopen.status=="loaded" and reopen.earned==0 and reopen.city.coins==a.city.coins and reopen.city.ready_count==2,"same timestamp reopen cannot pay twice")
 var later=Store.new(s.directory).load_city(9999999)
 check(later.earned==1344 and later.city.work_remaining(0)==0 and later.city.ready_count==3,"long absence settles only remaining session and max three blanks")
 var rollback=Store.new(s.directory).load_city(1000)
 check(rollback.elapsed==0 and rollback.earned==0 and rollback.city.coins==later.city.coins,"clock rollback cannot generate negative or repeated elapsed")
 var back=Store.new(s.directory).load_city(9999999)
 check(back.elapsed==0 and back.earned==0,"clock watermark retained across backward clock")
 var pending=Model.new()
 pending.build("Basic Residence",Vector2i(0,2),3);pending.advance(90)
 check(pending.splice("Mayor","Mayor")=="Splicing started." and pending.splice("Mayor","Secretary")=="Splicing started.","two capsules splice concurrently and reserve both beds")
 var pending_state=Store.capture(pending)
 var old_pending=Store.capture(Model.new());old_pending.erase("pending_splices")
 check(Store.restore(old_pending)!=null and Store.restore(old_pending).pending_splices.is_empty(),"legacy save migrates without pending splices")
 var old_slots=pending_state.duplicate(true)
 for task in old_slots.pending_splices:task.erase("slot")
 var migrated_slots=Store.restore(old_slots)
 check(migrated_slots!=null and migrated_slots.pending_splices[0].has("slot") and migrated_slots.pending_splices[0].slot!=migrated_slots.pending_splices[1].slot,"legacy pending splices acquire distinct capsule identities")
 var corrupt_pending=pending_state.duplicate(true);corrupt_pending.pending_splices[0].home=1
 check(Store.restore(corrupt_pending)==null,"reject overbooked splice reservation")
 corrupt_pending=pending_state.duplicate(true);corrupt_pending.pending_splices[0].remaining=99999
 check(Store.restore(corrupt_pending)==null,"reject impossible splice timer")
 corrupt_pending=pending_state.duplicate(true);corrupt_pending.pending_splices[0].job="Astronaut"
 check(Store.restore(corrupt_pending)==null,"reject pending job with undiscovered formula ingredients")
 var splice_store=temp_store()
 check(splice_store.write(pending,meta(),5000),"pending jobs saved")
 var partial=splice_store.load_city(5014)
 check(partial.city.pending_splices.size()==2 and partial.city.pending_splices[0].remaining==1 and not partial.city.known.has("Builder") and not partial.city.known.has("Merchant"),"partial offline splice keeps both undiscovered")
 var first=splice_store.load_city(5015)
 check(first.city.known.has("Builder") and not first.city.known.has("Merchant") and first.city.clones.size()==3 and first.city.pending_splices.size()==1 and first.city.clones[2].home==Model.LAB_HOME,"first exact offline completion discovers only one profession and retains it in lab")
 var both_splices=splice_store.load_city(5020)
 check(both_splices.city.known.has("Merchant") and both_splices.city.clones.size()==4 and both_splices.city.pending_splices.is_empty() and both_splices.city.lab_waiting_count()==2,"second offline completion discovers next profession and both wait in lab")
 var replay=splice_store.load_city(5020)
 check(replay.city.clones.size()==4 and replay.city.pending_splices.is_empty(),"reopening same timestamp cannot duplicate completed clones")
 var access_save=Model.new();access_save.roads_unlocked=true
 access_save.add_road(Vector2i(9,10));access_save.build("Basic Residence",Vector2i(10,10),3)
 var access_state=Store.capture(access_save)
 check(Store.restore(access_state)!=null,"save accepts NW-only connection and front door not touching road")
 access_state.roads.erase(Vector2i(9,10))
 check(Store.restore(access_state)==null,"save rejects building with no shared road edge")
 var world=Model.new()
 world.move_road(Vector2i(3,7),Vector2i(7,4))
 world.build("Basic Residence",Vector2i(0,2),3);world.advance(30)
 finish_splice(world,"Mayor","Mayor");world.build("Construction Office",Vector2i(2,0),2)
 var gates=temp_store()
 check(gates.write(world,meta(),2000),"save during construction")
 var resumed=gates.load_city(2030)
 check(resumed.city.roads_unlocked and resumed.city.completed_building("Construction Office"),"offline completion unlocks roads")
 world=resumed.city
 world.assign_one(4);finish_splice(world,"Secretary","Secretary")
 world.build("Basic Residence",Vector2i(7,2),3);world.advance(60)
 finish_splice(world,"Janitor","Builder");finish_splice(world,"Mayor","Secretary")
 world.build("Farm",Vector2i(4,4),2);world.advance(60)
 world.build("Small Tree",Vector2i(0,0),3)
 world.paint_terrain("Plains",Vector2i(0,1))
 world.upgrade_residence(1);world.transfer_tenant(3,-1,4)
 world.grant_card("C001","first",4);world.grant_card("C002","second",2);world.redeem_exchange("E001","gallery-12")
 world.start_survey("C001");world.advance(40)
 world.expand()
 var before=Store.capture(world)
 var w=temp_store()
 check(w.write(world,meta(),3000),"complex city snapshot saved")
 var loaded=w.load_city(3000)
 check(loaded.status=="loaded" and Store.capture(loaded.city)==before,"exact city round trip all persisted fields")
 check(loaded.meta==meta() and loaded.city.shuttle_occupant(4)==3 and loaded.city.clones[3].building==-1,"metadata and shuttle seats restored")
 check(loaded.city.active_survey.remaining==260 and loaded.city.card_quantity("C001")==2 and loaded.city.exchange_history["E001"]==1,"active survey and collection counts restored")
 check(loaded.city.grant_card("C001","first")!="" and loaded.city.redeem_exchange("E001","gallery-12")!="","reward and exchange idempotency survive restart")
 var ready=w.load_city(3260)
 check(ready.city.survey_state()=="ready" and ready.city.card_quantity("C001")==2,"offline survey completes without automatic grant")
 var serial=int(ready.city.active_survey.serial)
 check(ready.city.claim_survey(serial)=="" and w.write(ready.city,meta(),3260),"claim and persist completed survey")
 var claimed=Store.new(w.directory).load_city(3260)
 check(claimed.city.card_quantity("C001")==3 and claimed.city.claim_survey(serial)!="" and claimed.city.card_claims.has("survey-%d"%serial),"reopening cannot reclaim or duplicate card")
 var boundary=Store.restore(before)
 boundary.coins=100000
 var farm=boundary.building_at(Vector2i(4,4))
 check(boundary.sell_workplace(farm)=="" and boundary.survey_state()=="paused","selling Farm pauses unfinished survey")
 check(boundary.build("Farm",Vector2i(4,4),2)=="","rebuild missing Farm")
 var survey_left=boundary.active_survey.remaining
 var boundary_save=temp_store()
 check(boundary_save.write(boundary,meta(),3300),"save paused survey with rebuilding Farm")
 var boundary_loaded=boundary_save.load_city(3400)
 check(boundary_loaded.city.completed_building("Farm") and is_equal_approx(boundary_loaded.city.active_survey.remaining,survey_left-40),"offline survey resumes only after Farm completion boundary")
 var bad=before.duplicate(true);bad.coins=-10
 check(Store.restore(bad)==null,"negative coins rejected")
 bad=before.duplicate(true);bad.buildings[0].pos=Vector2i(-Model.MAX_GRID_COORD-1,0)
 check(Store.restore(bad)==null,"out-of-map structure rejected")
 bad=before.duplicate(true);bad.clones[0].building=999
 check(Store.restore(bad)==null,"dangling workplace reference rejected")
 bad=before.duplicate(true);bad.clones[0].home=-1
 check(Store.restore(bad)==null,"employed shuttle passenger rejected")
 bad=before.duplicate(true);bad.known["invalid"]=true
 check(Store.restore(bad)==null,"unknown job rejected")
 bad=before.duplicate(true);bad.active_survey.remaining=-1
 check(Store.restore(bad)==null,"negative survey timer rejected")
 var backup=temp_store();backup.write(Model.new(),meta(),4000)
 var changed=Model.new();changed.coins=51000
 check(backup.write(changed,meta(),4001),"second alternating save generation")
 var f=FileAccess.open(backup.path(backup.current_slot),FileAccess.WRITE);f.store_string("corrupt");f.close()
 var recovered=Store.new(backup.directory).load_city(4001)
 check(recovered.status=="recovered" and is_equal_approx(recovered.city.coins,50005.6),"corrupt newest slot recovered from previous generation")
 var both=temp_store();both.write(Model.new(),meta(),5000);both.write(Model.new(),meta(),5001)
 for i in range(2):
  f=FileAccess.open(both.path(i),FileAccess.WRITE);f.store_string("broken");f.close()
 var failed_store=Store.new(both.directory)
 check(failed_store.load_city(5002).status=="invalid" and failed_store.blocked and not failed_store.write(Model.new(),meta(),5002),"both corrupt files protected from automatic overwrite")
 check(FileAccess.get_file_as_string(both.path(0))=="broken","damaged original preserved")
 check(failed_store.reset_files(Model.new(),meta(),5002) and Store.new(both.directory).load_city(5002).status=="loaded","explicit reset replaces both invalid slots")
 var future=temp_store()
 DirAccess.make_dir_recursive_absolute(future.directory)
 var bytes=var_to_bytes({"version":99})
 f=FileAccess.open(future.path(0),FileAccess.WRITE);f.store_buffer(Store.MAGIC.to_ascii_buffer());f.store_buffer(Store._digest(bytes));f.store_buffer(bytes);f.close()
 check(future.load_city(6000).status=="unsupported" and not future.write(Model.new(),meta(),6000),"future schema protected from downgrade")
 var expanded=Model.new()
 expanded.coins=10000000;expanded.expand();expanded.expand();expanded.roads_unlocked=true
 expanded.add_road(Vector2i(9,7));expanded.add_road(Vector2i(8,0))
 # Explicit fixture for large footprints without simulating 30 population.
 expanded._add("Luxury Residence",Vector2i(7,7),2,true)
 expanded._add("Flower Bed",Vector2i(8,8),3,true)
 expanded._add("Family Residence",Vector2i(7,0),2,true)
 expanded._add("Family Residence",Vector2i(7,4),2,true)
 # second Family needs its own road (8,4); no persisted cell overlap.
 expanded.add_road(Vector2i(8,4))
 var es=temp_store()
 check(es.write(expanded,meta(),7000),"expanded map and repeated residential types pass save validation")
 var el=Store.new(es.directory).load_city(7000)
 check(el.status=="loaded" and el.city.inside(Vector2i(-10,10)) and el.city.capacity==50 and Store.capture(el.city)==Store.capture(expanded),"expanded capacity and exact snapshot reload independently of grid")
 check(el.city.building_at(Vector2i(8,8))!=el.city.building_at(Vector2i(7,7)) and el.city.tile_used()==17,"V footprint with independent missing corner reloads correctly")
 var old=Model.new();old.expansion_count=2;old.capacity=50
 var migration=Store.restore(Store.capture(old))
 check(migration!=null and migration.inside(Vector2i(-10,10)) and migration.terrain_kind(Vector2i(9,9))=="" and migration.roads==old.roads and migration.buildings==old.buildings,"legacy v1 save opens signed grid without shifting existing coordinates")
 var signed=Model.new();signed.coins=100000
 signed.paint_terrain("Grass",Vector2i(-9,-2));signed.paint_terrain("Plains",Vector2i(13,-5))
 signed.move_road(Vector2i(3,7),Vector2i(-1,0));signed.build("Basic Residence",Vector2i(-2,0),2)
 var signed_store=temp_store()
 check(signed_store.write(signed,meta(),7000),"save accepts negative buildings, roads and explicit exterior grass")
 var signed_load=signed_store.load_city(7000).city
 check(Store.capture(signed_load)==Store.capture(signed) and signed_load.terrain_kind(Vector2i(-9,-2))=="grass" and signed_load.terrain_kind(Vector2i(13,-5))=="dirt","signed grid and sparse terrain round-trip exactly")
 var bad_grid=Store.capture(signed);bad_grid.terrain[Vector2i(Model.MAX_GRID_COORD+1,0)]="grass"
 check(Store.restore(bad_grid)==null,"out-of-range terrain rejected")
 var crowded=Model.new();crowded.expansion_count=10;crowded.capacity=130;crowded.coins=1e7
 for x in range(18):
  for y in range(18):
   if crowded.buildings.size()<70 and crowded.building_at(Vector2i(x,y))==-1 and not crowded.roads.has(Vector2i(x,y)):crowded.build("Flower Bed",Vector2i(x,y),3)
 var crowd_save=temp_store()
 check(crowded.buildings.size()==70 and crowd_save.write(crowded,meta(),7100),"expanded saves accept more than 64 structures")
 check(crowd_save.load_city(7100).city.buildings.size()==70,"large city restores without losing decorations")
 var legacy=Store.capture(Model.new());legacy.erase("duplicate_unlocked")
 check(Store.restore(legacy)!=null and not Store.restore(legacy).duplicate_unlocked,"old v1 saves migrate missing duplicate unlock to false")
 var duplicate_city=Model.new();duplicate_city.expansion_count=2;duplicate_city.capacity=50;duplicate_city.roads_unlocked=true
 duplicate_city.duplicate_unlocked=true;duplicate_city.name_edit_unlocked=true;duplicate_city.coins=1000000
 duplicate_city.known["Builder"]=true
 duplicate_city.add_road(Vector2i(0,1));duplicate_city.add_road(Vector2i(6,1))
 duplicate_city.build("Construction Office",Vector2i(0,0),3);duplicate_city.build("Construction Office",Vector2i(6,0),3)
 duplicate_city.advance_offline(30)
 var dsave=temp_store()
 check(dsave.write(duplicate_city,meta(),7200),"duplicate workplace instances and permanent unlock saved")
 var dload=Store.new(dsave.directory).load_city(7200)
 check(dload.status=="loaded" and dload.city.duplicate_unlocked and dload.city.rename_unlocked() and Store.capture(dload.city)==Store.capture(duplicate_city),"duplicate and registry unlocks persist after removal/reload")
 var invalid_dup=Store.capture(duplicate_city);invalid_dup.duplicate_unlocked=false
 check(Store.restore(invalid_dup)==null,"duplicate workplace without unlock rejected by save validator")
 var old_health=Store.capture(Model.new());old_health.erase("maintenance_wait")
 check(Store.restore(old_health)!=null and Store.restore(old_health).maintenance_wait==600,"legacy save starts maintenance grace interval")
 var problem=Model.new();problem.maintenance_wait=0;problem._raise_issue(0,"fuse")
 var issue_save=temp_store()
 check(issue_save.write(problem,meta(),7300),"unpaid issue, fee snapshot and incident deadline saved")
 var issue_load=issue_save.load_city(7330)
 check(issue_load.status=="loaded" and is_equal_approx(issue_load.earned,42) and issue_load.city.maintenance_state(0)==problem.maintenance_state(0) and issue_load.city.maintenance_wait==problem.maintenance_wait,"offline unpaid damage and incident cooldown persist")
 check(issue_load.city.start_repair(0)=="" and issue_save.write(issue_load.city,meta(),7330),"paid repair saved before returning")
 var repairing=Store.new(issue_save.directory).load_city(7360)
 check(repairing.status=="loaded" and repairing.city.maintenance_state(0).remaining==30 and is_equal_approx(repairing.earned,67.2) and repairing.city.start_repair(0)!="","mid-repair reload continues timer; duplicate payment blocked")
 var repaired=Store.new(issue_save.directory).load_city(7390)
 check(repaired.city.maintenance_state(0).is_empty() and is_equal_approx(repaired.earned,67.2),"persistent repair completes automatically at offline boundary")
 var later_health=Store.new(issue_save.directory).load_city(7420)
 check(is_equal_approx(later_health.earned,168) and later_health.city.maintenance_state(0).is_empty(),"post-repair offline income restored")
 var tampered=Store.capture(problem);tampered.buildings[0].maintenance.fee=0
 check(Store.restore(tampered)==null,"invalid frozen repair price rejected")
 tampered=Store.capture(problem);tampered.buildings[0].maintenance.issue="Telescope"
 check(Store.restore(tampered)==null,"issue incompatible with building rejected")
 tampered=Store.capture(problem);tampered.buildings[0].maintenance.remaining=10
 check(Store.restore(tampered)==null,"unpaid repair with countdown rejected")
 var summary_save=temp_store()
 check(summary_save.write(Model.new(),meta(),Time.get_unix_time_from_system()-60),"seed previous-session save on disk")
 var summary_ui=load("res://main.tscn").instantiate()
 summary_ui.save_directory=summary_save.directory;root.add_child(summary_ui)
 await process_frame
 check(summary_ui.sheet_kind=="offline" and summary_ui.info.text.contains("Offline coins: +") and summary_ui.city.coins>=50336 and summary_ui.city.coins<50360 and summary_ui.city.ready_count==2,"offline summary shows credited coins and blank progress")
 summary_ui.offline_continue.pressed.emit()
 check(not summary_ui.sheet.visible,"continue closes welcome back summary")
 summary_ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 check(summary_ui.suspended and summary_ui.pause_saved,"application pause checkpoints progress")
 var stopped=summary_ui.city.coins
 summary_ui._process(60)
 check(summary_ui.city.coins==stopped,"suspended simulation cannot double count online progress")
 summary_ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
 check(not summary_ui.suspended and summary_ui.city.coins>=stopped and summary_ui.city.coins<stopped+3,"resume settles only elapsed wall time")
 root.remove_child(summary_ui);summary_ui.queue_free()
 var ui_save=temp_store()
 var ui=load("res://main.tscn").instantiate()
 ui.save_directory=ui_save.directory;root.add_child(ui)
 await process_frame
 check(ui.saves.generation>=1 and ui.city.coins>=50000,"UI creates new city save automatically")
 ui.city.coins=77777;ui._say("Test save")
 root.remove_child(ui);ui.queue_free()
 var ui2=load("res://main.tscn").instantiate()
 ui2.save_directory=ui_save.directory;root.add_child(ui2)
 await process_frame
 check(ui2.city.coins>=77777 and ui2.city.coins<77790,"recreated scene restores autosaved city")
 ui2._open_reset_confirm()
 check(ui2.city.coins>=77777 and ui2.sheet_kind=="reset_confirm","reset requires separate confirmation")
 ui2.reset_confirm_button.pressed.emit()
 check(ui2.city.coins==50000 and ui2.city.clones.size()==2 and ui2.saves.generation>=2,"confirmed reset also saves fresh city")
 root.remove_child(ui2);ui2.queue_free()
 var reward_model=Model.new();var rs=temp_store()
 var legacy_reward=Store.capture(reward_model)
 for field in ["gene_shards","daily_claim_count","daily_last_day","achievement_claims"]:legacy_reward.erase(field)
 var migrated=Store.restore(legacy_reward)
 check(migrated!=null and migrated.gene_shards==0 and migrated.daily_claim_count==0 and migrated.daily_last_day==-1,"old v1 save migrates reward fields")
 for day in range(20000,20007):reward_model.claim_daily(day,reward_model.daily_claim_count)
 reward_model.roads_unlocked=true;reward_model.claim_achievement("A007")
 check(rs.write(reward_model,meta(),20006*86400.0),"daily and achievement rewards saved together")
 var restored=rs.load_city(20006*86400.0).city
 check(restored.daily_claim_count==7 and restored.gene_shards==5 and restored.card_quantity("C001")==1 and restored.card_quantity("C005")==1 and restored.card_quantity("C002")==1,"reward wallet and card inventory restore")
 check(restored.claim_daily(20006,7)!="" and restored.claim_achievement("A007")!="","reload blocks daily and achievement replays")
 var bad_reward=Store.capture(restored);bad_reward.gene_shards=-1
 check(Store.restore(bad_reward)==null,"negative shard balance rejected")
 bad_reward=Store.capture(restored);bad_reward.card_claims.erase("daily-2")
 check(Store.restore(bad_reward)==null,"missing daily card ledger rejected")
 bad_reward=Store.capture(restored);bad_reward.achievement_claims["bad"]=true
 check(Store.restore(bad_reward)==null,"unknown achievement rejected")
 bad_reward=Store.capture(restored);bad_reward.daily_last_day=-1
 check(Store.restore(bad_reward)==null,"inconsistent daily date rejected")
 var reward_ui=load("res://main.tscn").instantiate();reward_ui.save_directory=temp_store().directory;root.add_child(reward_ui)
 await process_frame
 reward_ui._open_quick("Daily rewards");reward_ui.saves.blocked=true
 var old_coins=reward_ui.city.coins
 reward_ui.reward_claim_button.pressed.emit()
 check(reward_ui.city.daily_claim_count==0 and reward_ui.city.coins==old_coins and reward_ui.reward_feedback.text.contains("Save failed"),"failed reward checkpoint rolls back claim and balance")
 reward_ui.saves.blocked=false;reward_ui.reward_claim_button.pressed.emit()
 check(reward_ui.city.daily_claim_count==1 and reward_ui.city.coins==old_coins+2400,"retry succeeds once")
 root.remove_child(reward_ui);reward_ui.queue_free()
 var energy_model=Model.new()
 var old_energy=Store.capture(energy_model);old_energy.erase("energize_cooldown")
 check(Store.restore(old_energy).energize_cooldown==0,"legacy save starts with available cooldown")
 energy_model._add(energy_model.ENERGY_BUILDING,Vector2i(6,2),3,true)
 energy_model.buildings[0].work_left=0;energy_model.energize_all()
 var energy_store=temp_store()
 check(energy_store.write(energy_model,meta(),5000),"persist citywide energize and cooldown")
 var paused_energy=energy_store.load_city(5060).city
 check(paused_energy.energize_cooldown==3540 and paused_energy.work_remaining(0)==240 and paused_energy.energize_all()!="","offline partial hour settles cooldown and normal work")
 var elapsed_energy=energy_store.load_city(8600).city
 check(elapsed_energy.energize_cooldown==0 and elapsed_energy.work_remaining(0)==0 and elapsed_energy.energize_all()=="","offline cooldown expiry permits next manual restart")
 var bad_energy=Store.capture(elapsed_energy);bad_energy.energize_cooldown=3601
 check(Store.restore(bad_energy)==null,"invalid cooldown rejected")
 var energy_ui=load("res://main.tscn").instantiate();energy_ui.save_directory=temp_store().directory;root.add_child(energy_ui)
 await process_frame
 energy_ui.city._add(energy_ui.city.ENERGY_BUILDING,Vector2i(6,2),3,true);energy_ui.city.buildings[0].work_left=0
 energy_ui._open_workplace(3);energy_ui.saves.blocked=true
 energy_ui.workplace_action_button.pressed.emit()
 check(energy_ui.city.energize_cooldown==0 and energy_ui.city.work_remaining(0)==0,"energize save failure rolls back all timer changes")
 energy_ui.saves.blocked=false;energy_ui.workplace_action_button.pressed.emit()
 check(energy_ui.city.energize_cooldown==3600 and energy_ui.city.work_remaining(0)==300,"energize retry checkpoints cooldown")
 energy_ui._close_sheet();energy_ui.city.buildings[0].work_left=0
 energy_ui._map_click(energy_ui._recharge_badge_rect(0).get_center())
 var recharged_save=energy_ui.saves.load_city(Time.get_unix_time_from_system())
 check(recharged_save.city.work_remaining(0)>295 and recharged_save.city.energize_cooldown>3595,"map badge immediately saves shift without changing citywide cooldown")

 root.remove_child(energy_ui);energy_ui.queue_free()
 var premium_model=Model.new();premium_model.gene_shards=20
 premium_model.open_premium_pack()
 var premium_store=temp_store()
 check(premium_store.write(premium_model,meta(),7000),"premium pack fee and grant persist together")
 var premium_loaded=premium_store.load_city(7000).city
 check(premium_loaded.premium_pack_count==1 and premium_loaded.gene_shards==10 and premium_loaded.collection_total()==5,"pack count balance and all five copies restored")
 var premium_bad=Store.capture(premium_loaded);premium_bad.card_claims.erase("premium-1-0")
 check(Store.restore(premium_bad)==null,"incomplete pack grant ledger rejected")
 var premium_legacy=Store.capture(Model.new());premium_legacy.erase("premium_pack_count")
 check(Store.restore(premium_legacy).premium_pack_count==0,"legacy wallet saves migrate without packs")
 var premium_ui=load("res://main.tscn").instantiate();premium_ui.save_directory=temp_store().directory;root.add_child(premium_ui)
 await process_frame
 premium_ui.city.gene_shards=10;premium_ui._open_packs();premium_ui.pack_button.pressed.emit()
 premium_ui.saves.blocked=true;premium_ui.premium_confirm_button.pressed.emit()
 check(premium_ui.city.gene_shards==10 and premium_ui.city.collection_total()==0 and premium_ui.city.premium_pack_count==0 and premium_ui.premium_feedback.text.contains("Save failed"),"failed premium checkpoint rolls back fee and card grants")
 premium_ui.saves.blocked=false;premium_ui.premium_back_button.pressed.emit();premium_ui.pack_button.pressed.emit();premium_ui.premium_confirm_button.pressed.emit()
 check(premium_ui.city.gene_shards==0 and premium_ui.city.collection_total()==5 and premium_ui.sheet_kind=="pack_results","retry saves one pack successfully")
 premium_ui.city.gene_shards=1;premium_ui.city.build("Basic Residence",Vector2i(0,2),3)
 premium_ui._open_residence(3);premium_ui.house_upgrade_button.pressed.emit()
 premium_ui.saves.blocked=true;premium_ui.premium_confirm_button.pressed.emit()
 check(premium_ui.city.gene_shards==1 and premium_ui.city.buildings[3].remaining>0 and premium_ui.city.housing()==2,"failed construction skip checkpoint restores timer, housing and wallet")
 premium_ui.saves.blocked=false;premium_ui.premium_back_button.pressed.emit();premium_ui.house_upgrade_button.pressed.emit();premium_ui.premium_confirm_button.pressed.emit()
 check(premium_ui.city.gene_shards==0 and premium_ui.city.housing()==4,"construction skip retry commits once")
 premium_ui.city.gene_shards=1;premium_ui.city.advance(30);premium_ui.city.splice("Mayor","Mayor");premium_ui._open_lab(2)
 premium_ui.lab_capsules[0].pressed.emit();premium_ui.saves.blocked=true;premium_ui.premium_confirm_button.pressed.emit()
 check(premium_ui.city.gene_shards==1 and premium_ui.city.pending_splices.size()==1 and not premium_ui.city.known.has("Builder") and premium_ui.city.clones.size()==2,"failed splice skip rolls back discovery, reservation, clone and shards")
 premium_ui.saves.blocked=false;premium_ui.premium_back_button.pressed.emit();premium_ui.lab_capsules[0].pressed.emit();premium_ui.premium_confirm_button.pressed.emit()
 check(premium_ui.city.gene_shards==0 and premium_ui.city.pending_splices.is_empty() and premium_ui.city.known.has("Builder") and premium_ui.city.clones.size()==3,"splice skip retry commits once")
 var moved=Model.new()
 moved.buildings[0].work_left=204.0
 moved.maintenance_wait=0;moved._raise_issue(0,"Plumbing");moved.start_repair(0)
 var repair_snapshot=moved.maintenance_state(0).duplicate(true)
 check(moved.move_workplace(0,Vector2i(4,4),3)!="" and moved.maintenance_state(0)==repair_snapshot and repair_snapshot.paid,"relocation blocked while real active repair and fee persist")
 var move_store=temp_store()
 check(move_store.write(moved,meta(),8000),"relocated workplace checkpoint writes")
 var restored_move=move_store.load_city(8000).city
 check(restored_move.buildings[0].pos==Vector2i(4,1) and restored_move.buildings[0].work_left==204.0 and restored_move.clones[0].building==0 and restored_move.clones[1].building==0 and restored_move.maintenance_state(0)==repair_snapshot and restored_move.move_workplace(0,Vector2i(4,4),3)!="","repair lock and original position persist through reload")
 var repaired_move=move_store.load_city(8060).city
 check(repaired_move.maintenance_state(0).is_empty() and repaired_move.move_workplace(0,Vector2i(4,4),3)=="" and repaired_move.work_remaining(0)==144.0 and repaired_move.clones[0].building==0,"offline repair completion unlocks relocation without resetting timer or employment")
 var event_save=Model.new()
 event_save.phenomenon_tier=3;event_save._phenomenon_start("productivity");event_save.active_phenomenon.remaining=5
 var event_store=temp_store();var original_wait=event_save.phenomenon_wait
 check(event_store.write(event_save,meta(),9000),"active event and permanent population tier save")
 var event_reload=event_store.load_city(9010)
 check(event_reload.status=="loaded" and is_equal_approx(event_reload.earned,63.0) and event_reload.city.active_phenomenon.is_empty() and event_reload.city.phenomenon_tier==3 and event_reload.city.phenomenon_wait==original_wait,"offline save reload honors exact expiry and frozen next-event clock")
 var invalid_event=Store.capture(event_save);invalid_event.active_phenomenon.remaining=301.0
 check(Store.restore(invalid_event)==null,"invalid event duration rejected")
 var old_event=Store.capture(Model.new())
 for key in ["phenomenon_tier","phenomenon_wait","active_phenomenon"]:old_event.erase(key)
 check(Store.restore(old_event)!=null and Store.restore(old_event).phenomenon_tier==0,"legacy saves migrate with no phenomenon")
 var hacked_save=Model.new();hacked_save.phenomenon_tier=2;hacked_save._phenomenon_start("cyberattack")
 hacked_save.buildings[0].work_left=0
 var hack_store=temp_store()
 check(hack_store.write(hacked_save,meta(),10000),"special hacked system record persists")
 var hacked_reload=hack_store.load_city(10020).city
 check(hacked_reload.is_hacked(0) and hacked_reload.restart_work(0)!="" and hacked_reload.active_phenomenon.is_empty(),"hacked state outlives announcement and reload")
 var waiting_store=temp_store()
 check(waiting_store.write(both_splices.city,meta(),5020),"completed waiting clone slots and reservations save")
 var waiting_reload=waiting_store.load_city(5020).city
 check(waiting_reload.lab_waiting_count()==2 and waiting_reload.reserved_beds(3)==2 and waiting_reload.lab_occupied()==3 and waiting_reload.remaining==0,"reload retains full capsules, reservations and paused blank timer")
 var waiting_bad=Store.capture(waiting_reload);waiting_bad.clones[3].lab_slot=waiting_bad.clones[2].lab_slot
 check(Store.restore(waiting_bad)==null,"duplicate waiting capsule identity rejected")
 check(waiting_reload.transfer_tenant(2,3)=="" and waiting_reload.clones[2].building==-1 and waiting_reload.remaining==waiting_reload.clone_seconds(),"manual housing after reload frees capsule without assigning work")
 check(waiting_store.write(waiting_reload,meta(),5020),"manual house assignment saves")
 var housed_reload=waiting_store.load_city(5020).city
 check(housed_reload.clones[2].home==3 and housed_reload.clones[2].building==-1 and housed_reload.lab_waiting_count()==1,"housed clone remains unemployed after reload")
 var treatment_model=Model.new()
 treatment_model._add("Basic Residence",Vector2i(0,2),3,true)
 treatment_model._add("Basic Residence",Vector2i(7,2),3,true)
 treatment_model._add(Model.RECYCLE_BUILDING,Vector2i(6,2),3,true)
 treatment_model._add(Model.THERAPY_BUILDING,Vector2i(6,4),3,true)
 treatment_model.clones.append({"job":"Secretary","building":-1,"home":3,"name":"Nia Spare"})
 treatment_model.clones.append({"job":"Secretary","building":-1,"home":3,"name":"Mia Spare"})
 treatment_model.known["Merchant"]=true
 treatment_model.clones.append({"job":"Merchant","building":-1,"home":4,"name":"Mer Original"})
 check(treatment_model.start_clone_service(2,"recycle")=="" and treatment_model.start_clone_service(3,"therapy","Merchant")=="","start simultaneous clone services for save")
 var treatment_state=Store.capture(treatment_model)
 check(Store.restore(treatment_state)!=null,"save accepts valid pending clone services")
 var invalid_treatment=treatment_state.duplicate(true);invalid_treatment.clones[1].job="Merchant";invalid_treatment.clones[1].building=-1
 check(Store.restore(invalid_treatment)==null,"save rejects pending departure of last protected profession")
 invalid_treatment=treatment_state.duplicate(true);invalid_treatment.clones[2].service.remaining=61
 check(Store.restore(invalid_treatment)==null,"save rejects out-of-range treatment timer")
 invalid_treatment=treatment_state.duplicate(true);invalid_treatment.clones[3].service.target="Scientist"
 check(Store.restore(invalid_treatment)==null,"save rejects undiscovered therapy target")
 var treatment_store=temp_store()
 check(treatment_store.write(treatment_model,meta(),6000),"persist recycling and therapy timers")
 var treatment_reload=treatment_store.load_city(6060).city
 check(treatment_reload!=null and treatment_reload.clones.size()==4 and treatment_reload.clones[2].service.remaining==60,"offline recycle completes while therapy persists")
 check(treatment_store.write(treatment_reload,meta(),6060),"checkpoint partial therapy")
 treatment_reload=treatment_store.load_city(6120).city
 check(treatment_reload!=null and treatment_reload.clones[2].job=="Merchant" and not treatment_reload.clone_in_service(2) and treatment_reload.profession_stats("Secretary").count==1,"offline therapy completes and source remains protected")
 root.remove_child(premium_ui);premium_ui.queue_free()
 for dir in dirs:
  for name in DirAccess.get_files_at(dir):DirAccess.remove_absolute(dir.path_join(name))
  DirAccess.remove_absolute(dir)
 print("SAVE RESULT ",passed," passed, ",failed," failed")
 quit(1 if failed else 0)
