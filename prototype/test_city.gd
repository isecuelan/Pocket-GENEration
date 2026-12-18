extends SceneTree
const Model=preload("res://city_model.gd")
var passed=0
var failed=0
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
func _initialize():
 var m=Model.new()
 check(m.roads.size()==16 and m.clones.size()==2 and m.housing()==2 and m.coins==50000,"starter assets")
 check(is_equal_approx(m.income(),8),"8/s starter income")
 for b in m.buildings:check(m.roads.has(m.entrance_road(b)),"starter entrance "+b.kind)
 check(m.add_road(Vector2i(0,0))!="","road locked")
 check(m.move_road(Vector2i(1,3),Vector2i(1,3))!="","reject occupied road destination")
 check(m.move_road(Vector2i(3,7),Vector2i(7,4))=="" and m.roads.size()==16,"free road move")
 check(m.build("Basic Residence",Vector2i(0,2),3)=="","first house")
 m.advance(30)
 check(m.housing()==4 and m.ready_count==1,"house and clone timer")
 check(finish_splice(m,"Mayor","Mayor").begins_with("Discovered"),"Builder")
 check(m.build("Construction Office",Vector2i(2,0),2)=="","rotated office")
 check(not m.roads_unlocked,"locked during construction")
 m.advance(30)
 check(m.roads_unlocked,"road unlocked")
 check(m.assign_one(4).begins_with("Assigned") and is_equal_approx(m.income(),11),"Builder assignment")
 check(finish_splice(m,"Secretary","Secretary").begins_with("Discovered"),"Janitor")
 check(m.assign_one(0).begins_with("Assigned") and is_equal_approx(m.income(),13),"Janitor assignment")
 check(m.build("Basic Residence",Vector2i(7,2),3)=="","second house")
 m.advance(60)
 check(m.housing()==6 and m.ready_count==2,"housing six and two blanks")
 check(finish_splice(m,"Janitor","Builder").begins_with("Discovered"),"unordered Farmer")
 check(finish_splice(m,"Mayor","Secretary").begins_with("Discovered"),"Merchant")
 check(m.build("Farm",Vector2i(4,4),2)=="","connected Farm")
 check(m.build("General Store",Vector2i(6,2),3)=="","connected Store")
 m.advance(60)
 check(m.assign_one(6).begins_with("Assigned"),"Farmer assignment")
 check(m.assign_one(7).begins_with("Assigned"),"Merchant assignment")
 check(is_equal_approx(m.income(),22),"tutorial final 22/s")
 check(m.clones.size()==6 and m.tile_used()==23,"six clones, 23 occupied tiles incl lab")
 check(m.coins>17500,"positive budget")
 m.advance(600)
 check(m.ready_count==3,"ready cap 3")
 var n=m.ready_count
 check(finish_splice(m,"Mayor","Mayor").contains("Academy") and m.ready_count==n,"full housing retains blank")
 check(finish_splice(m,"Janitor","Janitor").begins_with("No compatible") and m.ready_count==n,"invalid pair retains blank")
 check(m.add_road(Vector2i(0,0))=="","unlocked new road")
 var access=Model.new();access.roads_unlocked=true;access.coins=100000
 access.add_road(Vector2i(9,10));access.add_road(Vector2i(12,9))
 check(access.build("Basic Residence",Vector2i(10,10),3)=="" and access.build("Basic Residence",Vector2i(12,10),2)=="","NW and NE-only road access accepted with front doors facing elsewhere")
 check(access.placement_error("Basic Residence",Vector2i(13,8),3).contains("share a side"),"diagonal-only road access disallowed")
 check(access.move_road(Vector2i(9,10),Vector2i(30,30)).contains("connected"),"cannot move last adjacent road away")
 check(access.move_road(Vector2i(9,10),Vector2i(10,9))=="","last road may move to another valid shared edge")
 check(access.road_mask(Vector2i(10,9))==0,"rear-side access does not create phantom door branch")
 access.advance(30);finish_splice(access,"Mayor","Mayor")
 access.add_road(Vector2i(19,20))
 check(access.build("Construction Office",Vector2i(20,20),3)=="" ,"workplace has NW-only road access")
 access.advance(30)
 var workplace_i=access.building_at(Vector2i(20,20))
 check(access.assign_worker(workplace_i,2,"Builder")=="" and access.workplace_income(workplace_i)>0,"rear-access workplace generates coins")
 check(access.rotate_workplace(workplace_i)=="" and access.workplace_income(workplace_i)>0,"rotation keeps rear access and productive staff")
 access.add_road(Vector2i(20,19))
 check(access.move_road(Vector2i(19,20),Vector2i(30,30))=="","alternate adjacent road allows relocation of former access")
 var road=Model.new();road.buildings.clear();road.roads.clear()
 var p=Vector2i(4,4)
 for mask in range(16):
  road.roads.clear();road.roads[p]=true
  for i in range(4):
   if mask&(1<<i):road.roads[p+Model.DIRS[i]]=true
  check(road.road_mask(p)==mask,"mask %d"%mask)
 check(m.recipes.size()==61,"61 recipes including two starter duplication formulas")
 var reach={"Mayor":true,"Secretary":true}
 var keep=true
 while keep:
  keep=false
  for k in m.recipes:
   var genes=k.split("|")
   if reach.has(genes[0]) and reach.has(genes[1]) and not reach.has(m.recipes[k]):reach[m.recipes[k]]=true;keep=true
 check(reach.size()==61,"61 genes reachable")
 var full=Model.new();full.build("Basic Residence",Vector2i(0,2),3);full.advance(30);full.clones.append({"job":"Secretary","building":0,"home":3});full.clones.append({"job":"Janitor","building":0,"home":3})
 check(is_equal_approx(full.income(),19.5),"full occupancy +50%")
 var ground=Model.new()
 var terrain_coins=ground.coins
 var terrain_used=ground.tile_used()
 check(ground.paint_terrain("Plains",Vector2i(0,0))=="" and ground.terrain.get(Vector2i(0,0))=="dirt","plains paint stored")
 check(ground.paint_terrain("Grass",Vector2i(0,0))=="" and not ground.terrain.has(Vector2i(0,0)),"grass restores default ground")
 check(ground.coins==terrain_coins and ground.tile_used()==terrain_used,"terrain consumes no coins or capacity")
 check(ground.paint_terrain("Plains",Vector2i(1,2))!="" and ground.paint_terrain("Grass",Vector2i(1,3))!="","terrain cannot erase structures or existing roads")
 check(ground.paint_terrain("New road",Vector2i(0,0))!="","terrain road tool preserves unlock gate")
 ground.roads_unlocked=true;ground.coins=250
 ground.paint_terrain("Plains",Vector2i(0,0))
 check(ground.paint_terrain("New road",Vector2i(0,0))=="" and ground.coins==0 and not ground.terrain.has(Vector2i(0,0)),"road placed once and clears ground material")
 check(ground.paint_terrain("New road",Vector2i(0,1))!="" and not ground.roads.has(Vector2i(0,1)),"insufficient coins block additional road")
 var homes=Model.new()
 check(homes.residents(1)==[0,1] and homes.buildings[1].level==1,"starter clones housed in original residence")
 var start_coins=homes.coins
 check(homes.upgrade_price(1)==3000 and homes.upgrade_residence(1)=="" and homes.coins==start_coins-3000 and homes.buildings[1].level==2,"upgrade charges exact trial price")
 check(is_equal_approx(homes.income(),10),"level two adds one coin per employed resident")
 check(homes.residence_refund(1)==1500 and homes.remove_residence(1)!="" and homes.coins==start_coins-3000,"occupied sale blocked and no spend")
 check(homes.build("Basic Residence",Vector2i(0,2),3)=="" and homes.upgrade_residence(3)!="","unfinished house cannot upgrade")
 homes.advance(30)
 check(homes.remove_residence(1)!="","occupied sale blocked even with vacant beds")
 check(homes.transfer_tenant(0,3)=="" and homes.transfer_tenant(1,3)=="","explicit house transfer")
 var sale_coins=homes.coins
 check(homes.remove_residence(1)=="" and homes.coins==sale_coins+1500,"sale refunds half of actual upgrade spend only")
 check(homes.clones[0].home==2 and homes.clones[1].home==2 and homes.clones[0].building==0 and homes.residents(2)==[0,1] and is_equal_approx(homes.income(),8),"relocation preserves employment and removes sold home bonus")
 check(homes.build("Basic Residence",Vector2i(7,2),3)=="" and homes.residence_refund(3)==0,"unupgraded house has no refund")
 homes.advance(30)
 check(finish_splice(homes,"Mayor","Mayor").begins_with("Discovered") and homes.clones[2].home==3 and homes.clones[2].building==-1,"new clone assigned to vacant home")
 homes.coins=2999
 check(homes.upgrade_residence(3)!="" and homes.buildings[3].level==1 and homes.coins==2999,"unaffordable upgrade does not mutate")
 homes.coins=1000000
 for level in range(2,9):check(homes.upgrade_residence(3)=="" and homes.buildings[3].level==level,"residential upgrade level %d"%level)
 check(homes.residence_refund(3)==190500 and homes.upgrade_residence(3)!="" and homes.buildings[3].level==8,"level eight cap and cumulative refund")
 check(is_equal_approx(homes.income(),8),"unemployed resident bonus excluded")
 var maxed=Model.new();maxed.coins=1000000
 maxed.upgrade_residence(1)
 maxed.build("Basic Residence",Vector2i(0,2),3);maxed.advance(30)
 maxed.clones.append({"job":"Secretary","building":0,"home":3});maxed.clones.append({"job":"Janitor","building":0,"home":3})
 check(is_equal_approx(maxed.income(),22.5),"housing bonus included before full occupancy multiplier")
 var demolition=Model.new();demolition.build("Basic Residence",Vector2i(0,2),3);demolition.advance(30)
 var demolition_coins=demolition.coins
 check(demolition.remove_residence(3)=="" and demolition.coins==demolition_coins and demolition.tile_used()==9,"level one demolition returns capacity but no refund")
 var indices=Model.new()
 indices.build("Basic Residence",Vector2i(0,2),3)
 indices.build("Basic Residence",Vector2i(7,2),3)
 indices.advance(30);finish_splice(indices,"Mayor","Mayor")
 indices.build("Construction Office",Vector2i(2,0),2);indices.advance(30)
 indices.assign_one(5)
 check(indices.clones[2].building==5 and indices.clones[2].home==3 and indices.transfer_tenant(0,3)=="" and indices.transfer_tenant(1,4)=="" and indices.remove_residence(1)=="" and indices.clones[2].building==4 and indices.buildings[4].kind=="Construction Office" and indices.clones[2].home==2,"removal remaps later workplace and housing references")
 var shuttle=Model.new()
 var balance=shuttle.coins
 check(shuttle.transfer_tenant(0,-1)=="" and shuttle.shuttle_passengers()==[0] and shuttle.clones[0].building==-1 and is_equal_approx(shuttle.income(),3),"shuttle releases employment and stops income")
 check(shuttle.assign_one(0)=="No free compatible clone/slot.","shuttle passenger cannot work")
 check(shuttle.remove_residence(1)!="","one remaining tenant blocks removal")
 check(shuttle.transfer_tenant(1,-1)=="" and shuttle.remove_residence(1)=="" and shuttle.coins==balance and shuttle.housing()==0 and shuttle.shuttle_passengers().size()==2,"vacant house can be demolished with passengers waiting")
 check(shuttle.build("Basic Residence",Vector2i(0,2),3)=="" and shuttle.transfer_tenant(0,2)!="","cannot move into incomplete house")
 shuttle.advance(30)
 check(shuttle.transfer_tenant(0,2)=="" and shuttle.transfer_tenant(1,2)=="" and shuttle.shuttle_passengers().is_empty(),"shuttle passengers can return to a completed home")
 check(shuttle.clones[0].building==-1 and shuttle.assign_one(0).begins_with("Assigned"),"rehoused passenger can be reassigned")
 var cap=Model.new();cap.build("Basic Residence",Vector2i(0,2),3);cap.build("Basic Residence",Vector2i(7,2),3);cap.build("Basic Residence",Vector2i(6,2),3);cap.advance(30)
 cap.reproduction_unlocked=true # isolated post-Academy shuttle fixture
 for j in range(6):
  cap.ready_count=1;finish_splice(cap,"Mayor","Mayor")
 for j in range(6):check(cap.transfer_tenant(j,-1)=="","board shuttle seat %d"%j)
 check(cap.shuttle_passengers().size()==6 and cap.transfer_tenant(6,-1)=="Shuttle is full." and cap.clones[6].home>=0,"seventh passenger rejected with home preserved")
 check(cap.transfer_tenant(6,cap.clones[7].home)!="","full or same housing destination rejected")
 var seats=Model.new()
 check(seats.transfer_tenant(0,-1,4)=="" and seats.shuttle_occupant(4)==0 and seats.shuttle_occupant(0)==-1,"boarding preserves exact shuttle seat")
 check(seats.transfer_tenant(1,-1,4)!="" and seats.clones[1].home==1 and seats.clones[1].building==0,"occupied seat rejected without changing tenant")
 check(seats.transfer_tenant(0,1)=="" and seats.shuttle_occupant(4)==-1,"rehousing releases exact shuttle seat")
 var names=Model.new()
 check(not names.tenant_name(0).is_empty() and names.tenant_name(0)!="Mayor" and names.tenant_name(1)!="Secretary","starter names generated")
 var original_name=names.tenant_name(0)
 check(names.rename_tenant(0,"Custom")!="" and names.tenant_name(0)==original_name,"rename blocked before registry")
 names.buildings.append({"kind":Model.NAME_UNLOCK_BUILDING,"remaining":10.0})
 check(not names.rename_unlocked(),"registry must complete before unlocking")
 names.buildings.back().remaining=0.0
 check(names.rename_unlocked() and names.rename_tenant(0,"  Ariel Pocket  ")=="" and names.tenant_name(0)=="Ariel Pocket","completed registry unlocks validated rename")
 names.buildings.pop_back()
 check(names.rename_unlocked() and names.rename_tenant(0," ")!="" and names.rename_tenant(0,"A".repeat(33))!="" and names.rename_tenant(0,"line\nbreak")!="" and names.tenant_name(0)=="Ariel Pocket","rename remains unlocked but rejects empty long and multiline names")
 var all_categorized=true
 for job in names.recipes.values():
  if names.profession_category(job)=="Uncategorized":all_categorized=false
 check(all_categorized and names.profession_categories.size()==61 and names.profession_category("Mayor")=="Administration" and names.profession_category("Builder")=="Maintenance","approved 61 profession categories")
 check(names.tenant_earnings(0)=={"base":5.0,"housing":0.0,"full_staff":0.0,"total":5.0},"tenant base coin breakdown")
 names.upgrade_residence(1)
 check(names.tenant_earnings(0).housing==1.0 and names.tenant_earnings(0).total==6.0,"housing coin breakdown")
 names.build("Basic Residence",Vector2i(0,2),3);names.advance(30)
 names.clones.append({"job":"Secretary","building":0,"home":3,"name":"Test A"});names.clones.append({"job":"Janitor","building":0,"home":3,"name":"Test B"})
 check(names.tenant_earnings(0).full_staff==3.0 and names.tenant_earnings(0).total==9.0 and is_equal_approx(names.income(),22.5),"full staffing bonus combines with housing and matches total city income")
 names.transfer_tenant(0,-1)
 check(names.tenant_earnings(0).total==0.0 and names.tenant_earnings(0).housing==0.0 and names.tenant_earnings(1).full_staff==0.0,"shuttle removes tenant earnings and full staffing bonus")
 var naming=Model.new();naming.build("Basic Residence",Vector2i(0,2),3);naming.advance(30)
 check(finish_splice(naming,"Mayor","Mayor").begins_with("Discovered") and naming.tenant_name(2)!="Builder" and not naming.tenant_name(2).is_empty(),"successful splicing generates clone name")
 var work=Model.new()
 check(work.work_remaining(0)==300 and work.WORK_SECONDS["Spaceport"]==10800,"starter and rare advanced session lengths")
 var at_start=work.coins
 work.buildings[0].work_left=0.1
 work.advance(0.25)
 check(is_equal_approx(work.coins-at_start,0.8) and work.work_remaining(0)==0 and work.income()==0,"online session expires at exact fractional boundary")
 check(work.restart_work(0)=="" and work.work_remaining(0)==300 and work.restart_work(0)!="","expired workplace restarts on demand and cannot refill early")
 work.buildings[0].work_left=10
 var offline_coins=work.coins
 check(is_equal_approx(work.advance_offline(60),56.0) and is_equal_approx(work.coins-offline_coins,56.0) and work.work_remaining(0)==0 and work.advance_offline(60)==0,"offline earnings 70 percent only through remaining work session")
 work.buildings[0].work_left=40000
 check(is_equal_approx(work.advance_offline(41000),224000.0) and work.work_remaining(0)==0,"offline calculation has no independent ten-hour cap")
 var jobs=Model.new()
 jobs.build("Basic Residence",Vector2i(0,2),3);jobs.advance(30);finish_splice(jobs,"Mayor","Mayor")
 jobs.build("Construction Office",Vector2i(2,0),2);jobs.advance(30)
 var office=4
 check(jobs.employment_options(1).size()==2 and jobs.employment_error(1,0)=="Current workplace." and jobs.employment_error(1,office)=="","vacancy list includes all matching workplaces and current job")
 check(jobs.apply_or_transfer(1,office)=="" and jobs.clones[1].building==office and jobs.clones[1].home==1,"atomic transfer preserves residence and changes employer")
 check(jobs.apply_or_transfer(0,office)!="" and jobs.clones[0].building==0,"incompatible transfer preserves original workplace")
 check(jobs.apply_or_transfer(2,office)=="" and jobs.clones[2].building==office,"unemployed compatible worker applies")
 check(jobs.workplace_sale_error(office)!="" and jobs.sell_workplace(office)!="","staffed workplace cannot sell")
 check(jobs.resign_worker(office,1)=="" and jobs.clones[1].building==-1 and jobs.clones[1].home==1,"resigning preserves home")
 check(jobs.apply_or_transfer(1,0)=="" and jobs.clones[1].building==0,"resigned worker reapplies elsewhere")
 check(jobs.resign_worker(office,2)=="" and jobs.workplace_refund(office)==2500,"actual construction refund half")
 var sale_balance=jobs.coins
 check(jobs.sell_workplace(office)=="" and jobs.coins==sale_balance+2500 and jobs.building_at(Vector2i(2,0))==-1 and jobs.roads_unlocked,"sale releases footprint without revoking road unlock")
 check(jobs.sell_workplace(0)!="","starter Town Hall protected")
 jobs._add("General Store",Vector2i(2,1),3,true)
 var store=jobs.buildings.size()-1
 check(jobs.rotate_workplace(store)=="" and jobs.buildings[store].face==2 and jobs.roads.has(jobs.entrance_road(jobs.buildings[store])),"valid rotation preserves road entrance")
 var other=Model.new();other.build("Basic Residence",Vector2i(0,2),3);other.advance(30);finish_splice(other,"Mayor","Mayor");other.build("Construction Office",Vector2i(2,0),2);other.advance(30)
 check(other.rotate_workplace(4)!="" and other.buildings[4].face==2,"blocked rotation leaves footprint unchanged")
 other.assign_worker(4,2,"Builder")
 other.buildings[0].work_left=5;other.buildings[4].work_left=10
 var exact=other.advance_offline(100)
 check(is_equal_approx(exact,(8*5+3*10)*0.7) and other.income()==0,"offline stops each workplace independently")
 var lab=Model.new()
 var hidden=lab.splice_preview("Mayor","Mayor")
 check(hidden.status=="new" and hidden.job=="" and hidden.error.contains("Wait"),"preview hides undiscovered name without consuming a clone")
 check(lab.splice_preview("Builder","Mayor").status=="locked" and lab.splice_preview("Mayor","Secretary").job=="","locked genes and new result name stay hidden")
 var original=lab.clones.size()
 lab.advance(90)
 check(lab.ready_count==3 and lab.remaining==0 and lab.splice_preview("Secretary","Mayor").error.contains("residence"),"three-ready storage pauses and no housing gates recipe")
 check(finish_splice(lab,"Mayor","Mayor").contains("residence") and lab.clones.size()==original and lab.ready_count==3 and not lab.known.has("Builder"),"failed splice does not spend or discover")
 lab.build("Basic Residence",Vector2i(0,2),3);lab.advance(30)
 var lab_balance=lab.coins
 check(lab.splice("Mayor","Mayor")=="Splicing started." and lab.ready_count==2 and lab.lab_occupied()==3 and lab.remaining==0 and lab.coins==lab_balance,"splice consumes ready blank but keeps capsule occupied")
 check(not lab.known.has("Builder") and lab.clones.size()==2 and lab.reserved_beds(3)==1 and lab.build_unlock_error("Construction Office").contains("Discover"),"pending splice reserves housing but cannot unlock building or discovery")
 check(lab.splice_preview("Builder","Mayor").status=="locked" and not lab.splice_category_jobs("Maintenance").has("Builder"),"pending result is not selectable")
 check(lab.remove_residence(3).contains("reserved"),"reserved home cannot be removed")
 lab.advance(14)
 check(not lab.known.has("Builder") and lab.pending_splices[0].remaining==1,"not unlocked before exact timer")
 lab.advance(1)
 check(lab.known.has("Builder") and lab.clones.size()==3 and lab.ready_count==2 and lab.remaining==0 and lab.pending_splices.is_empty() and lab.clones[2].home==Model.LAB_HOME and lab.lab_slots()[0].status=="housing","completion discovers clone but retains original capsule and pauses full lab")
 check(lab.reserved_beds(3)==1 and lab.residents(3).is_empty() and lab.assignment_error(0,2,"Builder").contains("residence") and lab.transfer_tenant(2,-1)!="","waiting clone reserves bed, cannot work or board shuttle")
 check(lab.transfer_tenant(2,3)=="" and lab.clones[2].home==3 and lab.clones[2].building==-1 and lab.remaining==30 and lab.reserved_beds(3)==0,"manual housing frees capsule and resumes blank growth without employing clone")
 check(lab.splice_preview("Mayor","Mayor").status=="known" and lab.splice_preview("Mayor","Mayor").job=="Builder","known recipe shows result")
 check(lab.splice("Builder","Secretary").contains("No compatible") and lab.ready_count==2,"invalid recipe does not consume")
 check(lab.splice("Mayor","Mayor").contains("Academy") and lab.ready_count==2,"reproduction blocked prior to Academy")
 lab.reproduction_unlocked=true
 check(lab.splice("Mayor","Mayor")=="Splicing started." and lab.clones.size()==3 and lab.known.size()==3,"duplicate must use same formula and timer")
 check(lab.splice("Mayor","Secretary").contains("residence"),"reserved bed prevents other splice")
 lab.advance(15)
 check(lab.clones.size()==4 and lab.known.size()==3 and lab.clones[3].building==-1 and lab.clones[3].home==Model.LAB_HOME and not lab.tenant_name(3).is_empty(),"duplicate completion names clone in lab without discovery inflation")
 check(lab.transfer_tenant(3,3)=="" and lab.residents(3)==[2,3],"second clone manually assigned to reserved home")
 check(lab.splice("Farmer","Mayor").contains("Discover") and lab.ready_count==1,"unknown ingredient rejected")
 check(lab.splice_seconds("Builder")==15 and lab.splice_seconds("Merchant")==20 and lab.splice_seconds("Astronaut")==1800,"profession-specific duration table")
 lab.advance(15);check(lab.ready_count==2 and lab.remaining==30,"next blank continues growing after production")
 var threshold=Model.new()
 for k in range(4):threshold._add("Basic Residence",Vector2i(0,k),3,true)
 for k in range(7):threshold.clones.append({"job":"Mayor","building":-1,"home":3+k/2})
 threshold.reproduction_unlocked=true;threshold.ready_count=3;threshold.remaining=0;threshold.known["Builder"]=true
 check(threshold.clones.size()==9 and threshold.clone_seconds()==30,"nine-clone timer starts at 30s")
 check(threshold.splice("Mayor","Builder")=="Splicing started." and threshold.clones.size()==9,"starter profession uses regular recipe")
 threshold.advance(20)
 check(threshold.clones.size()==10 and threshold.remaining==0 and threshold.lab_waiting_count()==1,"completed lab clone contributes to population but occupies slot")
 check(threshold.transfer_tenant(9,threshold.clones[9].reserved_home)=="" and threshold.remaining==60,"manual housing restarts generation at updated population tier")
 var hints=Model.new()
 check(hints.splice_categories().size()==17 and hints.splice_category_jobs("Administration")==["Mayor","Secretary"],"categories derived from roster and only discovered jobs returned")
 check(hints.splice_category_available("Administration") and not hints.splice_category_available("Maintenance"),"initial category availability reflects known genes")
 check(hints.splice_available("Mayor","Mayor") and hints.splice_available("Secretary","Mayor") and not hints.splice_available("Builder"),"same-gene and ordered-independent recipe availability without housing or blanks")
 hints.known["Merchant"]=true
 check(hints.splice_category_available("Business") and hints.splice_available("Merchant","Secretary") and not hints.splice_available("Merchant","Mayor"),"newly discovered ingredient unlocks real partner hints")
 check(not hints.splice_category_available("Business","Merchant") and not hints.splice_available("Merchant","Merchant"),"no false positives for incompatible recipe")
 check(not hints.splice_available("Cashier","Merchant") and hints.splice_category_jobs("Business")==["Merchant"],"undiscovered input cannot become selectable")
 check(hints.splice_discovery_available("Mayor") and hints.splice_category_discovery_available("Business"),"new discovery hints use both known ingredients")
 for job in hints.profession_categories:hints.known[job]=true
 check(not hints.splice_discovery_available("Mayor") and not hints.splice_category_discovery_available("Administration") and hints.splice_available("Mayor","Secretary"),"all discovered recipes remain valid but do not highlight")
 hints.known.erase("Merchant")
 check(hints.splice_discovery_available("Mayor") and hints.splice_discovery_available("Secretary") and hints.splice_category_discovery_available("Administration") and not hints.splice_discovery_available("Merchant"),"only known ingredients for missing result highlight")
 var gallery=Model.new()
 check(gallery.profession_records.size()==61 and gallery.profession_records["PG001"].job=="Mayor" and gallery.profession_records["PG060"].job!="","stable 61 profession IDs including starters")
 check(gallery.profession_stats("Mayor").employed==1 and gallery.profession_workplaces("Mayor")[0].rate==5,"profession detail uses actual work slots and rate")
 check(gallery.creature_catalog.size()==12 and gallery.exchange_catalog.size()==5 and gallery.collection_total()==0,"trial collection catalog and five sets start empty")
 check(gallery.grant_card("C001","claim-1",2)=="" and gallery.creature_discovered.size()==1 and gallery.card_quantity("C001")==2,"first acquisition registers unique species and two copies")
 check(gallery.grant_card("C001","claim-1",2)!="" and gallery.card_quantity("C001")==2,"duplicate claim rejected")
 check(gallery.grant_card("C001","claim-2")=="" and gallery.creature_discovered.size()==1 and gallery.card_quantity("C001")==3,"different claim grants duplicate without rediscovery")
 check(gallery.grant_card("C999","bad")!="" and gallery.grant_card("C002","bad2",-1)!="" and gallery.grant_card("C002","")!="","invalid grants rejected")
 var gallery_coins=gallery.coins
 check(gallery.redeem_exchange("E001")!="" and gallery.coins==gallery_coins and gallery.card_quantity("C001")==3,"insufficient exchange atomic")
 gallery.grant_card("C002","claim-3",2)
 check(gallery.redeem_exchange("E001")=="" and gallery.coins==gallery_coins+5000 and gallery.card_quantity("C001")==1 and gallery.card_quantity("C002")==0,"exchange consumes exact copies and grants trial coins")
 check(gallery.creature_discovered.has("C002") and gallery.creature_discovered.size()==2 and gallery.collection_total()==1,"zero copies does not erase discovery")
 check(gallery.redeem_exchange("E001")!="" and gallery.exchange_history["E001"]==1 and gallery.exchange_error("E003")!="","repeat and overlapping sets cannot reuse spent copies")
 gallery.grant_card("C001","claim-4",1);gallery.grant_card("C002","claim-5",2)
 check(gallery.redeem_exchange("E001")=="" and gallery.exchange_history["E001"]==2 and gallery.coins==gallery_coins+10000,"repeatable exchange valid with replenished cards")
 gallery.grant_card("C001","claim-6",4);gallery.grant_card("C002","claim-7",4)
 check(gallery.redeem_exchange("E001","txn-1")=="" and gallery.redeem_exchange("E001","txn-1")!="" and gallery.card_quantity("C001")==2 and gallery.card_quantity("C002")==2,"duplicate confirmed transaction rejected even when extra stock exists")
 var decor=Model.new()
 var decorations:Array=[]
 for kind in Model.SPECS:
  if Model.is_decoration_kind(kind):decorations.append(kind)
 check(decorations.size()==20 and Model.SPECS["Grand Monument"].happiness==14 and Model.SPECS["Grand Monument"].size==Vector2i(3,3),"all twenty approved decoration specs present")
 check(decor.build_unlock_error("Small Tree").contains("Population") and decor.build_unlock_error("Flower Bed")=="","population-only unlocks")
 var base_coins=decor.coins
 check(decor.build("Flower Bed",Vector2i(0,0),3)=="" and decor.coins==base_coins-500 and decor.placed_happiness()==1 and decor.tile_used()==10 and decor.buildings[3].remaining==0,"instant road-free decoration with full price and actual capacity")
 check(decor.build("Flower Bed",Vector2i(0,1),3)=="" and decor.decoration_count("Flower Bed")==2 and decor.placed_happiness()==2,"duplicate decorations allowed")
 check(decor.happiness_cap()==12 and is_equal_approx(decor.happiness_discount(),0.2*2/12) and decor.build_price("Basic Residence")==4833 and decor.build_price("Park Bench")==800,"happiness discounts houses, not decorations")
 check(decor.upgrade_price(1)==3000 and decor.income()==8,"upgrades excluded and decor earns no income")
 var move_coins=decor.coins
 check(decor.move_decoration(3,Vector2i(7,7),2)=="" and decor.coins==move_coins and decor.placed_happiness()==2 and decor.building_at(Vector2i(0,0))<0,"free relocation preserves happiness and frees previous tile")
 check(decor.move_decoration(3,Vector2i(3,7),2)!="" and decor.building_at(Vector2i(7,7))==3,"blocked move leaves placement intact")
 check(decor.remove_decoration(3)=="" and decor.coins==move_coins and decor.placed_happiness()==1 and decor.tile_used()==10 and decor.decoration_count("Flower Bed")==1,"removal releases capacity and happiness without refund")
 var road_mask_before=decor.road_mask(Vector2i(3,7))
 check(decor.build("Park Bench",Vector2i(2,7),2)=="" and decor.road_mask(Vector2i(3,7))==road_mask_before,"decoration never creates road junction")
 check(decor.move_road(Vector2i(3,7),Vector2i(7,4))=="","decoration does not prevent adjacent road relocation")
 check(decor.build("Basic Residence",Vector2i(0,2),3)=="" and decor.buildings.back().paid==4833,"actual discounted construction cost recorded")
 var spread=Model.new();spread.capacity=50
 for decor_n in range(10):spread._add("Flower Bed",Vector2i(0,0),3,true)
 check(spread.happiness_cap()==20 and is_equal_approx(spread.happiness_discount(),0.1),"50 capacity and 10 happiness gives 10 percent")
 for decor_n in range(10):spread._add("Flower Bed",Vector2i(0,0),3,true)
 check(is_equal_approx(spread.happiness_discount(),0.2) and spread.expansion_price()==20000,"20 happiness at capacity 50 gives 20 percent")
 var expansion_before=spread.coins
 check(spread.expand().begins_with("Capacity") and spread.coins==expansion_before-20000 and spread.capacity==60 and spread.happiness_cap()==24 and is_equal_approx(spread.happiness_discount(),1.0/6),"expansion charges old-cap discount then dilutes percentage")
 for decor_n in range(5):spread._add("Flower Bed",Vector2i(0,0),3,true)
 check(spread.placed_happiness()==25 and is_equal_approx(spread.happiness_discount(),0.2),"excess placed happiness retained but discount capped")
 var large=Model.new()
 for decor_n in range(14):large.clones.append({"job":"Mayor","building":-1,"home":-1})
 large.capacity=10
 check(large.placement_error("Fountain",Vector2i(6,6),3).contains("capacity"),"large decoration cannot exceed capacity")
 large.capacity=50
 check(large.build("Fountain",Vector2i(6,6),3)=="" and large.tile_used()==13 and large.placed_happiness()==4,"large decoration consumes exact 2x2 footprint")
 decor.known["Builder"]=true
 var office_cost=decor.build_price("Construction Office")
 check(office_cost==4833 and decor.build("Construction Office",Vector2i(2,0),2)=="" and decor.buildings.back().paid==office_cost,"workplace discount records actual construction spend")
 decor.advance(30)
 var office_index=decor.buildings.size()-1
 check(decor.workplace_refund(office_index)==2416,"workplace sale refund uses discounted actual spend")
 var road_coins=decor.coins
 check(decor.add_road(Vector2i(7,7))=="" and decor.coins==road_coins-250,"road price unaffected by happiness")
 var wildlife=Model.new()
 wildlife.move_road(Vector2i(3,7),Vector2i(7,4))
 check(wildlife.survey_state()=="idle" and wildlife.start_survey("C001")!="" and wildlife.survey_requirements("C001").has("Complete Farm"),"survey gated by Farm")
 check(wildlife.start_survey("invalid")!="","unknown survey rejected")
 wildlife.build("Basic Residence",Vector2i(0,2),3);wildlife.advance(30)
 finish_splice(wildlife,"Mayor","Mayor");wildlife.build("Construction Office",Vector2i(2,0),2);wildlife.advance(30)
 finish_splice(wildlife,"Secretary","Secretary");wildlife.build("Basic Residence",Vector2i(7,2),3);wildlife.advance(60)
 finish_splice(wildlife,"Janitor","Builder");finish_splice(wildlife,"Mayor","Secretary")
 wildlife.build("Farm",Vector2i(4,4),2)
 check(wildlife.clones.size()==6 and wildlife.survey_requirements("C001").has("Complete Farm"),"construction does not unlock survey early")
 wildlife.advance(60)
 check(wildlife.survey_requirements("C001")==["Small Tree 0/1"],"completed Farm and population satisfy first survey except habitat")
 check(wildlife.build("Small Tree",Vector2i(0,0),3)=="","actual placed tree unlocks habitat")
 var survey_coins=wildlife.coins
 check(wildlife.start_survey("C001")=="" and wildlife.coins==survey_coins and wildlife.survey_state()=="running","first survey free")
 var serial=int(wildlife.active_survey.serial)
 check(wildlife.start_survey("C002")!="" and wildlife.claim_survey(serial)!="" and wildlife.card_quantity("C001")==0,"one active survey and no early claim")
 wildlife.advance(60)
 check(is_equal_approx(wildlife.active_survey.remaining,240),"online elapsed survey time")
 var tree=wildlife.building_at(Vector2i(0,0))
 check(wildlife.move_decoration(tree,Vector2i(0,1),3)=="" and wildlife.survey_state()=="running","moving habitat preserves survey")
 check(wildlife.remove_decoration(wildlife.building_at(Vector2i(0,1)))=="" and wildlife.survey_state()=="paused","removed habitat pauses survey")
 wildlife.advance(60);wildlife.advance_offline(3600)
 check(is_equal_approx(wildlife.active_survey.remaining,240),"paused survey ignores online and offline elapsed")
 wildlife.build("Small Tree",Vector2i(0,0),3)
 check(wildlife.survey_state()=="running","habitat restored resumes timer")
 wildlife.advance_offline(240)
 check(wildlife.survey_state()=="ready" and wildlife.card_quantity("C001")==0,"offline elapsed completes but does not auto claim")
 wildlife.remove_decoration(wildlife.building_at(Vector2i(0,0)))
 check(wildlife.survey_state()=="ready" and wildlife.cancel_survey(serial)!="","ready claim survives removed habitat; cannot cancel")
 check(wildlife.claim_survey(serial)=="" and wildlife.creature_discovered.has("C001") and wildlife.card_quantity("C001")==1,"claim discovers creature and adds one copy")
 check(wildlife.claim_survey(serial)!="" and wildlife.card_quantity("C001")==1,"stale claim cannot duplicate reward")
 wildlife.build("Small Tree",Vector2i(0,0),3);wildlife.start_survey("C001")
 var serial2=int(wildlife.active_survey.serial)
 check(serial2!=serial and wildlife.cancel_survey(serial)!="","unique survey token")
 wildlife.advance(300)
 check(wildlife.claim_survey(serial2)=="" and wildlife.card_quantity("C001")==2,"repeat survey grants duplicate card")
 wildlife.start_survey("C001")
 check(wildlife.cancel_survey(int(wildlife.active_survey.serial))=="" and wildlife.survey_state()=="idle" and wildlife.card_quantity("C001")==2,"cancel yields no reward")
 check(wildlife.survey_requirements("C002").has("Population 6/8") and wildlife.survey_requirements("C002").has("Flower Bed 0/2"),"second survey requires exact population and decoration count")
 check(wildlife.survey_requirements("C010").has("Complete Power Station") and wildlife.survey_requirements("C012").has("Complete Observatory"),"later survey requires specified completed building")
 var grow=Model.new()
 var old_roads=grow.roads.duplicate();var old_buildings=grow.buildings.duplicate(true)
 check(grow.starter_tile(Vector2i(7,7)) and not grow.starter_tile(Vector2i(8,0)) and grow.inside(Vector2i(-1,-1)) and grow.terrain_kind(Vector2i(8,0))=="" and grow.terrain_kind(Vector2i(7,7))=="grass","starter grass only within 8x8; surrounding signed grid already available")
 check(grow.paint_terrain("Plains",Vector2i(-2,0))=="" and grow.paint_terrain("Grass",Vector2i(8,0))=="" and grow.terrain_kind(Vector2i(-2,0))=="dirt" and grow.terrain_kind(Vector2i(8,0))=="grass" and grow.tile_used()==9 and grow.coins==50000,"free grass and plains outside starter grid before expansion")
 var terrain_before=grow.terrain.duplicate()
 check(grow.expand().begins_with("Capacity") and grow.terrain==terrain_before and grow.capacity==40 and grow.coins==25000,"first expansion buys 10 capacity only, not terrain")
 check(grow.roads==old_roads and grow.buildings==old_buildings and grow.tile_used()==9,"expansion preserves existing coordinates, roads and structures")
 check(grow.paint_terrain("Plains",Vector2i(8,8))=="" and grow.paint_terrain("Grass",Vector2i(8,8))=="" and grow.tile_used()==9 and grow.coins==25000,"new land free terrain, no capacity consumption")
 check(grow.move_road(Vector2i(3,7),Vector2i(8,8))=="" and grow.roads.size()==16 and grow.tile_used()==9 and grow.add_road(Vector2i(8,7))!="","starter road move into new land; unlock still enforced")
 var size_before=grow.terrain.duplicate()
 grow.coins=0
 check(grow.expand()!="" and grow.terrain==size_before and grow.capacity==40,"unaffordable expansion preserves terrain and capacity")
 grow.expansion_count=Model.MAX_EXPANSIONS;grow.coins=1e12
 check(grow.expand().contains("limit") and grow.inside(Vector2i(64,0)) and not grow.inside(Vector2i(Model.MAX_GRID_COORD+1,0)),"legacy capacity ceiling independent of technical coordinate guard")
 var free_grid=Model.new()
 var before_coins=free_grid.coins
 check(free_grid.move_road(Vector2i(3,7),Vector2i(-1,0))=="" and free_grid.build("Basic Residence",Vector2i(-2,0),2)=="" and free_grid.tile_used()==10 and free_grid.coins==before_coins-5000,"build on negative empty grid before buying capacity using relocated road")
 check(free_grid.build("Flower Bed",Vector2i(20,-4),3)=="" and free_grid.tile_used()==11 and free_grid.terrain_kind(Vector2i(19,-4))=="","disconnected decoration occupies only its own tile; no square filling")
 free_grid.capacity=free_grid.tile_used()
 check(free_grid.paint_terrain("Grass",Vector2i(-11,20))=="" and free_grid.build("Flower Bed",Vector2i(-10,20),3).contains("capacity"),"free terrain still possible at capacity; structure rejected")
 var house_specs={"Basic Residence":[2,1,2],"Family Residence":[4,2,10],"Luxury Residence":[6,3,30],"Modern Residence":[3,1,50],"Modern Family Residence":[5,2,80],"Modern Luxury Residence":[7,3,120],"Neo Residence":[4,1,150],"Neo Family Residence":[6,2,180],"Neo Luxury Residence":[8,3,220],"Neo Residential Complex":[10,4,250]}
 var probe=Model.new()
 for kind in house_specs:
  var expected=house_specs[kind]
  check(Model.SPECS[kind].beds==expected[0] and probe.footprint_area(kind)==expected[1] and Model.SPECS[kind].pop==expected[2],"approved housing capacity, area and trial gate "+kind)
  if expected[2]>2:check(probe.build_unlock_error(kind).contains("Population"),"population lock "+kind)
 var family=Model.new()
 family.coins=500000 # isolate placement/progression from price balancing
 family.build("Basic Residence",Vector2i(0,2),3);family.advance(30);finish_splice(family,"Mayor","Mayor")
 family.build("Construction Office",Vector2i(2,0),2);family.advance(30);family.expand()
 for x in [0,1,2]:
  family.add_road(Vector2i(x,8));family.build("Basic Residence",Vector2i(x,7),3)
 family.advance(90)
 for pair in [["Secretary","Secretary"],["Mayor","Secretary"],["Builder","Builder"],["Builder","Janitor"],["Merchant","Secretary"],["Secretary","Cashier"],["Mayor","Janitor"]]:
  family.advance(90);finish_splice(family,pair[0],pair[1])
 check(family.clones.size()==10 and family.housing()==10 and family.build_unlock_error("Family Residence")=="","normal time-only clone production reaches Family unlock")
 family.add_road(Vector2i(6,8))
 var area_before=family.tile_used()
 check(family.build("Family Residence",Vector2i(6,7),3)=="" and family.tile_used()==area_before+2 and family.housing()==10,"straight 2-tile home reserves two tiles and waits for construction")
 family.advance(60)
 var fi=family.building_at(Vector2i(7,7))
 check(fi>=0 and family.housing()==14 and family.door_tile(family.buildings[fi])==Vector2i(6,7) and family.entrance_road(family.buildings[fi])==Vector2i(6,8),"Family beds and single front tile door")
 check(family.upgrade_price(fi)==6000 and family.upgrade_residence(fi)=="" and family.residence_refund(fi)==3000,"Family upgrade and refund use proposed multiplier")
 check(family.build_unlock_error("Family Residence")=="","residential duplicate copies permitted")
 family.add_road(Vector2i(8,4));check(family.build("Family Residence",Vector2i(7,4),2)=="" and family.buildings.back().size==Vector2i(1,2),"rotated family footprint fits opposite orientation")
 var vee=Model.new();vee.expansion_count=3;vee.capacity=60;vee.coins=100000000;vee.roads_unlocked=true
 for more_clone in range(248):vee.clones.append({"job":"Mayor","home":-1,"building":-1})
 var vp=Vector2i(8,6);var hole=vp+Vector2i.ONE
 vee.add_road(Vector2i(10,6));vee.paint_terrain("Plains",hole)
 var varea=vee.tile_used()
 check(vee.footprint_cells("Luxury Residence",vp,2)==vee.footprint_cells("Luxury Residence",vp,3) and vee.footprint_cells("Luxury Residence",vp,2).size()==3,"V footprint symmetric in both door orientations")
 check(vee.build("Luxury Residence",vp,2)=="" and vee.tile_used()==varea+3 and vee.building_at(hole)==-1 and vee.terrain.get(hole)=="dirt","Luxury uses precisely three tiles; missing corner preserved")
 var vi=vee.building_at(vp)
 check(vee.entrance_road(vee.buildings[vi])==Vector2i(10,6) and (vee.road_mask(Vector2i(10,6))&1)!=0,"SE door road points back to real occupied tile")
 check(vee.build("Flower Bed",hole,3)=="" and vee.building_at(hole)!=vi,"missing fourth corner can contain independent structure")
 vee.add_road(Vector2i(5,10))
 check(vee.build("Modern Luxury Residence",Vector2i(5,8),3)=="" and (vee.road_mask(Vector2i(5,10))&2)!=0,"SW door produces correct auto-road connection")
 check(vee.placement_error("Luxury Residence",vp,2)!="" and vee.placement_error("Neo Luxury Residence",Vector2i(10,10),3)!="","overlap and outside actual footprint rejected")
 check(vee.upgrade_price(vi)==9000,"Luxury trial upgrade multiplier")
 vee.advance(240)
 var h_before=vee.housing()
 check(vee.remove_residence(vi)=="" and vee.housing()==h_before-6 and vee.building_at(hole)>=0,"demolishing V residence releases only its three cells")
 var roster=Model.new()
 var workplace_names:Array[String]=[]
 var types={}
 var stage_slots=[0,0,0,0,0];var stage_income=[0,0,0,0,0]
 var ids={}
 for kind in Model.SPECS:
  var spec=Model.SPECS[kind]
  if not spec.has("stage"):continue
  workplace_names.append(kind)
  ids[spec.id]=true
  var count_slots=0;var base_income=0
  for job in spec.slots:
   var req=spec.slots[job]
   types[job]=true
   count_slots+=req[0];base_income+=req[0]*req[1]
   check(roster.profession_categories.has(job) and req[0]>0 and req[1]>0 and req[1]<=50,"valid profession slot and rate "+kind+" / "+job)
  stage_slots[spec.stage-1]+=count_slots;stage_income[spec.stage-1]+=base_income
  check(count_slots<=10 and Model.WORK_SECONDS[kind]>=60 and Model.WORK_SECONDS[kind]<=10800 and spec.issues.size()==2,"worker cap, session range and issue metadata "+kind)
 check(workplace_names.size()==30 and ids.size()==30 and types.size()==61,"30 stable workplaces cover all 61 jobs")
 check(stage_slots==[24,30,40,49,51] and stage_income==[102,193,466,1034,1890],"stage totals match approved 194 slots and 3685 base income")
 check(roster.build_unlock_error("Restaurant").contains("Discover Chef") and roster.build_unlock_error("Spaceport").contains("Discover Astronaut"),"later workplaces locked by profession")
 roster.known["Chef"]=true
 check(roster.build_unlock_error("Restaurant").contains("Population"),"discovery alone insufficient for population gate")
 check(roster.profession_workplaces("Janitor").size()>=7 and roster.profession_workplaces("Astronaut").size()==1,"gallery has shared and specialist workplaces")
 # Deterministic full-city fixture: funds, land and gene/housing state are seeded,
 # but each of the 29 new workplaces is built through normal validated placement.
 var complete=Model.new();complete.coins=1e9;complete.expansion_count=24;complete.capacity=270;complete.roads_unlocked=true
 for job in complete.profession_categories:complete.known[job]=true
 for x in range(24):
  for y in [24,26]:
   complete.add_road(Vector2i(x,y+1));complete._add("Neo Residence",Vector2i(x,y),3,true)
 complete.clones.clear()
 for kind in workplace_names:
  for job in Model.SPECS[kind].slots:
   for num in range(Model.SPECS[kind].slots[job][0]):
    var home=complete.free_home()
    complete.clones.append({"job":job,"building":-1,"home":home,"name":"Test Resident"})
 check(complete.clones.size()==194 and complete.housing()==194 and complete.free_home()==-1,"194 named clone fixture with valid beds")
 var workplaces_by_kind={"Town Hall":0}
 for k in range(1,workplace_names.size()):
  var kind=workplace_names[k]
  var at=Vector2i(8+4*(k%6),4*(k/6))
  var spec=Model.SPECS[kind]
  complete.add_road(at+Vector2i(0,spec.size.y))
  var cost=complete.coins
  var outcome=complete.build(kind,at,3)
  check(outcome=="" and complete.coins==cost-spec.cost and complete.buildings.back().remaining==spec.time,"validated construction with exact cost and duration "+kind)
  if outcome=="":workplaces_by_kind[kind]=complete.buildings.size()-1
 check(workplaces_by_kind.size()==30 and not complete.duplicate_unlocked and complete.build_unlock_error("Construction Office").contains("Engineering Center"),"all built; duplicates remain locked during Engineering Center construction")
 check(complete.workplace_income(workplaces_by_kind["Spaceport"])==0,"unfinished future workplace yields no income")
 complete.advance_offline(9000)
 check(complete.duplicate_unlocked and complete.build_unlock_error("Construction Office")=="" and not complete.completed_building("Spaceport"),"Engineering Center completion unlocks duplicates at exact offline boundary")
 check(complete.build_unlock_error("Town Hall")!="" and complete.build_unlock_error("Genesis Lab")!="","starter structures remain unique")
 complete.advance_offline(77400)
 var clone_id=0
 for kind in workplace_names:
  var wi=int(workplaces_by_kind[kind]);var spec=Model.SPECS[kind]
  for job in spec.slots:
   for num in range(spec.slots[job][0]):
    check(complete.assign_worker(wi,clone_id,job)=="","assign exact worker "+kind+" / "+job)
    clone_id+=1
  var expected_rate=0
  for job in spec.slots:expected_rate+=spec.slots[job][0]*spec.slots[job][1]
  check(is_equal_approx(complete.workplace_income(wi),expected_rate*1.5) and complete.workplace_multiplier(wi)==1.5,"full staffing applies 50% once "+kind)
  check(complete.work_remaining(wi)==Model.WORK_SECONDS[kind],"full session starts at configured duration "+kind)
 check(is_equal_approx(complete.income(),5527.5) and is_equal_approx(complete.max_cps(),5527.5),"194 slots earn approved 5527.5 coins/s at full staffing, also Max CPS")
 var coins_before=complete.coins
 check(is_equal_approx(complete.advance_offline(60),5527.5*60*0.7) and is_equal_approx(complete.coins-coins_before,5527.5*60*0.7),"full roster settles offline income at 70% for active sessions")
 check(complete.start_survey("C010")!="" and not complete.survey_requirements("C010").has("Complete Power Station"),"late wildlife special-building gate now resolvable")
 complete.add_road(Vector2i(8,21))
 check(complete.build("Construction Office",Vector2i(8,20),3)=="" and complete.buildings.back().remaining==30,"duplicate ordinary workplace build permitted after unlock")
 complete.advance_offline(30)
 var duplicate_idx=complete.building_at(Vector2i(8,20))
 var sec=-1
 for j in complete.assigned_workers(workplaces_by_kind["Construction Office"],"Secretary"):sec=j
 check(sec>=0 and complete.apply_or_transfer(sec,duplicate_idx)=="" and complete.clones[sec].building==duplicate_idx,"transfer to duplicate workplace is atomic")
 check(complete.workplace_label(duplicate_idx)!=complete.workplace_label(workplaces_by_kind["Construction Office"]),"duplicate workplaces have distinguishable map locations")
 check(complete.workplace_sale_error(duplicate_idx)!="","staffed duplicate cannot sell")
 var eng=int(workplaces_by_kind["Engineering Center"])
 for j in range(complete.clones.size()):
  if complete.clones[j].building==eng:complete.resign_worker(eng,j)
 check(complete.sell_workplace(eng)=="" and complete.duplicate_unlocked and complete.build_unlock_error("Construction Office")=="","duplicate capability retained after Engineering Center sale")
 complete.add_road(Vector2i(12,21))
 check(complete.build("Civil Registry",Vector2i(12,20),3)=="" and not complete.rename_unlocked(),"Civil Registry construction starts; edit remains locked")
 complete.advance_offline(299)
 check(not complete.rename_unlocked(),"registry cannot unlock before completion")
 complete.advance_offline(1)
 check(complete.rename_unlocked() and complete.rename_tenant(0,"Ada Pocket")=="" and complete.build_unlock_error("Civil Registry")!="" and complete.workplace_income(complete.building_at(Vector2i(12,20)))==0,"completed separate civic utility unlocks naming, no duplicate or income")
 var full_state=preload("res://save_store.gd").capture(complete)
 var full_restore=preload("res://save_store.gd").restore(full_state)
 check(full_restore!=null and full_restore.duplicate_unlocked and full_restore.rename_unlocked() and full_restore.clones.size()==194 and preload("res://save_store.gd").capture(full_restore)==full_state,"fully staffed expanded roster, duplicate and Registry round-trip validated")
 var maint=Model.new()
 check(maint.maintenance_wait==600 and maint.maintenance_state(0).is_empty() and maint._raise_issue(0,"Plumbing")!="","new city has quiet first ten minutes and scheduler cooldown")
 maint.maintenance_wait=0
 check(maint._raise_issue(1,"Plumbing")!="" and maint._raise_issue(2,"fuse")!="" and maint._raise_issue(0,"nonexistent")!="","residence, lab and unsupported issue cannot break")
 check(maint._raise_issue(0,"Plumbing")=="" and maint.maintenance_state(0).fee==60 and maint.maintenance_state(0).workers==2 and is_equal_approx(maint.income(),2),"Town Hall fee uses list price despite free starter and income falls to 25%")
 check(not maint.maintenance_state(0).paid and maint.maintenance_state(0).remaining==0 and maint.maintenance_wait>=451 and maint.maintenance_wait<=900,"unpaid issue persists with bounded incident gap")
 check(maint._raise_issue(0,"fuse")!="" and maint.maintenance_state(0).issue=="Plumbing","active issue cannot stack or replace itself")
 check(maint.resign_worker(0,1)!="" and maint.maintenance_state(0).fee==60 and maint.maintenance_state(0).workers==2 and is_equal_approx(maint.income(),2),"damaged workplace blocks resignation; onset fee and staff remain")
 maint.coins=59
 check(maint.start_repair(0)!="" and maint.coins==59 and not maint.maintenance_state(0).paid,"unaffordable repair fails without mutation")
 maint.coins=1000
 check(maint.start_repair(0)=="" and maint.coins==940 and maint.maintenance_state(0).paid and maint.maintenance_state(0).remaining==60,"repair deducts exact frozen fee once and starts one minute")
 check(maint.start_repair(0)!="" and maint.coins==940 and is_equal_approx(maint.income(),3.2),"repeat repair blocked; 40% earnings continue while repairing")
 var damaged=Model.new()
 damaged.upgrade_residence(1);damaged.build("Basic Residence",Vector2i(0,2),3);damaged.advance(30)
 damaged.clones.append({"job":"Secretary","building":0,"home":3});damaged.clones.append({"job":"Janitor","building":0,"home":3})
 damaged.maintenance_wait=0;damaged._raise_issue(0,"fuse")
 check(damaged.workplace_multiplier(0)==1.5 and is_equal_approx(damaged.income(),5.625),"25% unrepaired income multiplies after full staffing and house bonus")
 check(damaged.tenant_earnings(0)=={"base":1.25,"housing":0.25,"full_staff":0.75,"total":2.25} and damaged.maintenance_state(0).fee==120,"tenant breakdown displays matching actual rate and four-staff fee")
 var left_at_payment=damaged.work_remaining(0)
 damaged.start_repair(0)
 check(is_equal_approx(damaged.income(),9.0) and damaged.work_remaining(0)==left_at_payment,"paying repair immediately raises 25% to 40% with no work timer reset")
 damaged.advance(59.75)
 check(is_equal_approx(damaged.maintenance_state(0).remaining,0.25) and is_equal_approx(damaged.income(),9.0),"repair stays at 40% until exact final fraction")
 var damage_coins=damaged.coins;var active_left=damaged.work_remaining(0)
 damaged.advance(0.5)
 check(damaged.maintenance_state(0).is_empty() and is_equal_approx(damaged.income(),22.5) and is_equal_approx(damaged.coins-damage_coins,(9.0+22.5)*0.25),"online boundary pays 40% before completion, full after")
 check(is_equal_approx(damaged.work_remaining(0),active_left-0.5),"repair completion does not reset work session")
 var offline_issue=Model.new();offline_issue.maintenance_wait=0;offline_issue._raise_issue(0,"Plumbing")
 var wait_before=offline_issue.maintenance_wait
 check(is_equal_approx(offline_issue.advance_offline(30),42) and offline_issue.maintenance_state(0).remaining==0 and offline_issue.maintenance_wait==wait_before,"unpaid offline issue pays 25% of normal rate, does not repair or advance incident scheduler")
 offline_issue.start_repair(0)
 check(is_equal_approx(offline_issue.advance_offline(120),470.4) and offline_issue.maintenance_state(0).is_empty() and offline_issue.work_remaining(0)==150,"offline crosses repair boundary at 70% of actual rates")
 check(offline_issue.advance_offline(999999)==840 and offline_issue.maintenance_wait==wait_before and offline_issue.maintenance_state(0).is_empty(),"long absence stops work and creates no new issues")
 var expiry=Model.new();expiry.maintenance_wait=0;expiry._raise_issue(0,"fuse");expiry.start_repair(0);expiry.buildings[0].work_left=5
 check(is_equal_approx(expiry.advance_offline(70),11.2) and expiry.maintenance_state(0).is_empty() and expiry.work_remaining(0)==0 and expiry.income()==0,"work session expires during repair but repair still finishes offline")
 var cooldown=Model.new();cooldown.resign_worker(0,0);cooldown.resign_worker(0,1);cooldown.maintenance_wait=0;cooldown.advance(0.25)
 check(cooldown.maintenance_state(0).is_empty() and cooldown.maintenance_wait>450,"unproductive workplaces never break; scheduler retries later")
 var clock=Model.new();clock.maintenance_rng.seed=42;clock.buildings[0].work_left=240
 var timestamps:Array[int]=[]
 for t in range(1,2501):
  if clock.work_remaining(0)<=0:clock.restart_work(0)
  var was_healthy=clock.maintenance_state(0).is_empty()
  clock.advance(1)
  if was_healthy and not clock.maintenance_state(0).is_empty():
   timestamps.append(t);clock.start_repair(0)
 var obeys=true
 for t in range(1,timestamps.size()):
  if timestamps[t]-timestamps[t-1]<450:obeys=false
 for t in range(2,timestamps.size()):
  if timestamps[t]-timestamps[t-2]<=900:obeys=false
 check(timestamps.size()>=2 and timestamps[0]>=600 and obeys,"actual randomized online schedule obeys rolling two incidents per 900 seconds")
 var rewards=Model.new()
 check(Model.reward_day(86399.9)==0 and Model.reward_day(86400)==1,"daily UTC boundary")
 check(rewards.claim_daily(-1,0)!="" and rewards.daily_available(20000),"invalid calendar day blocked")
 check(rewards.claim_daily(20000,0)=="" and rewards.coins==52400 and rewards.daily_claim_count==1,"day one reward is explicit coins")
 check(rewards.claim_daily(20000,1)!="" and rewards.claim_daily(19999,1)!="" and rewards.claim_daily(20001,0)!="","same-day, rollback, and stale daily claim blocked")
 check(rewards.claim_daily(20005,1)=="" and rewards.gene_shards==1,"missed days do not reset or skip reward")
 check(rewards.claim_daily(20006,2)=="" and rewards.card_quantity("C001")==1 and rewards.creature_discovered.has("C001"),"daily card joins shared inventory")
 for day in range(20007,20011):check(rewards.claim_daily(day,rewards.daily_claim_count)=="","daily cycle claim "+str(day))
 check(rewards.daily_reward_index()==0 and rewards.gene_shards==5 and rewards.card_quantity("C005")==1 and rewards.coins==64400,"seven claims complete cycle with correct rewards")
 for day in range(20011,20014):rewards.claim_daily(day,rewards.daily_claim_count)
 check(rewards.card_quantity("C001")==2,"repeat cycle awards duplicate card")
 check(rewards.achievement_status("A007")=="locked" and rewards.claim_achievement("A007")!="" and rewards.claim_achievement("unknown")!="","locked/unknown achievement blocked")
 rewards.roads_unlocked=true
 check(rewards.achievement_status("A007")=="ready" and rewards.claim_achievement("A007")=="" and rewards.card_quantity("C002")==1,"construction milestone grants shared card")
 var reward_coins=rewards.coins
 check(rewards.claim_achievement("A007")!="" and rewards.coins==reward_coins and rewards.achievement_status("A007")=="claimed","achievement one-time ledger")
 check(rewards.achievement_progress("population")==2 and rewards.achievement_progress("professions")==2 and rewards.achievement_progress("creatures")==3,"live achievement progress")
 rewards.advance_offline(100000)
 check(rewards.daily_claim_count==10 and rewards.achievement_claims.size()==1,"offline simulation never automatically claims rewards")
 check(Model.Rewards.ACHIEVEMENTS.size()==12 and Model.Rewards.DAILY.size()==7,"fixed trial reward roster")
 var maximum=Model.new()
 check(maximum.max_cps()==8 and maximum.daily_reward(0).coins==2400 and maximum.daily_reward(3).coins==4800 and maximum.daily_reward(5).coins==7200,"Max CPS multipliers use actual staffed potential")
 maximum.maintenance_wait=0;maximum._raise_issue(0,"fuse");maximum.buildings[0].work_left=0
 check(maximum.income()==0 and maximum.max_cps()==8 and maximum.claim_daily(20000,0)=="" and maximum.coins==52400,"expired work and maintenance never reduce daily coin payout")
 maximum.upgrade_residence(1)
 check(maximum.max_cps()==10,"housing bonuses included in Max CPS")
 maximum.start_repair(0);maximum.advance(60)
 maximum.resign_worker(0,0)
 check(maximum.max_cps()==4,"unemployed worker excluded from Max CPS")
 maximum.resign_worker(0,1)
 check(maximum.max_cps()==0 and maximum.daily_reward(0).coins==0,"no assigned workers means zero Max CPS")
 var empty_reward=Model.new();empty_reward.resign_worker(0,0);empty_reward.resign_worker(0,1)
 check(empty_reward.claim_daily(20000,0)!="" and empty_reward.daily_claim_count==0,"zero Max CPS claim remains available after staffing")
 check(complete.build_unlock_error(Model.ENERGY_BUILDING)=="" and Model.SPECS[Model.ENERGY_BUILDING].get("utility",false),"energy service unlocked by discovered Electrician and population")
 complete.add_road(Vector2i(16,21))
 check(complete.build(Model.ENERGY_BUILDING,Vector2i(16,20),3)=="" and complete.energize_error().contains("Complete"),"validated Energy Control Center construction gate")
 complete.advance_offline(1800)
 check(complete.completed_building(Model.ENERGY_BUILDING) and complete.build_unlock_error(Model.ENERGY_BUILDING)!="","completed utility stays unique even after duplicate unlock")
 var energy=Model.new();energy.buildings[0].work_left=0
 check(energy.build_unlock_error(Model.ENERGY_BUILDING).contains("Electrician") and energy.energize_all()!="","unbuilt service cannot energize")
 energy.known["Electrician"]=true
 check(energy.build_unlock_error(Model.ENERGY_BUILDING).contains("Population"),"energy service has midgame population gate")
 energy._add(Model.ENERGY_BUILDING,Vector2i(6,2),3,true)
 energy.roads[Vector2i(4,7)]=true;energy._add("Construction Office",Vector2i(4,6),3,true)
 energy.buildings[4].work_left=0
 energy.buildings[0].work_left=1;energy.maintenance_wait=0;energy._raise_issue(0,"fuse");energy.buildings[0].work_left=0
 check(energy.energize_targets()==[0] and energy.max_cps()==8,"citywide energize includes damaged staffed workplaces")
 var energy_wallet=energy.coins
 check(energy.energize_targets()==[0] and energy.energize_all()=="" and energy.energize_cooldown==3600 and energy.work_remaining(0)==300 and energy.work_remaining(4)==0 and energy.coins==energy_wallet,"one tap restarts staffed but not unstaffed workplaces for free")
 check(not energy.maintenance_state(0).is_empty() and energy.income()==2 and energy.max_cps()==8,"citywide energizing leaves unpaid issue at 25% income")
 energy.start_repair(0);energy.advance(60)
 check(energy.maintenance_state(0).is_empty() and energy.income()==8 and energy.work_remaining(0)==240,"repair restores full earnings without resetting energized session")
 energy.advance(10)
 check(energy.energize_cooldown==3600 and energy.energize_all()!="","simulation speed cannot consume cooldown or repeat action")
 energy.advance_energize(3599.5)
 check(energy.energize_cooldown==0.5 and energy.energize_all()!="","cooldown blocks until exact final fraction")
 energy.advance_energize(0.5)
 check(energy.energize_all()=="" and energy.work_remaining(0)==300 and energy.energize_cooldown==3600,"active partially depleted workplace refills at cooldown expiry")
 var ei=energy.building_at(Vector2i(6,2))
 energy.sell_workplace(ei);energy._add(Model.ENERGY_BUILDING,Vector2i(6,2),3,true)
 check(energy.energize_cooldown==3600 and energy.energize_all()!="","selling and rebuilding service cannot reset cooldown")
 energy.advance_offline(3600)
 check(energy.energize_cooldown==0 and energy.work_remaining(0)==0,"offline hour clears cooldown without automatically energizing")
 check(energy.energize_all()=="" and energy.work_remaining(0)==300,"service available for manual use after cooldown")
 var premium=Model.new();premium.gene_shards=25
 check(Model.shard_skip_cost(0)==0 and Model.shard_skip_cost(0.1)==1 and Model.shard_skip_cost(1800)==1 and Model.shard_skip_cost(1800.1)==2,"timer skip rounds up precisely per 30 minutes")
 premium.build("Basic Residence",Vector2i(0,2),3)
 premium.build("Basic Residence",Vector2i(7,2),3)
 var premium_wallet=premium.coins
 check(premium.finish_construction(3,0)!="" and premium.gene_shards==25 and premium.buildings[3].remaining>0,"outdated zero shard quote cannot complete")
 check(premium.finish_construction(3,1)=="" and premium.gene_shards==24 and premium.housing()==4 and premium.buildings[4].remaining==30 and premium.coins==premium_wallet,"construction skip completes only target")
 check(premium.finish_construction(3,1)!="" and premium.gene_shards==24,"completed construction cannot be charged")
 premium.advance(90);premium.splice("Mayor","Mayor");premium.splice("Mayor","Secretary")
 check(premium.finish_splice(0,1)=="" and premium.known.has("Builder") and not premium.known.has("Merchant") and premium.pending_splices.size()==1 and premium.gene_shards==23 and premium.ready_count==1,"skip completes only selected splice and unlocks result")
 check(premium.finish_splice(1,1)!="" and premium.gene_shards==23,"invalid splice index cannot charge")
 premium.build("Construction Office",Vector2i(2,0),2)
 check(premium.finish_construction(5,1)=="" and premium.roads_unlocked and premium.gene_shards==22,"instant construction applies permanent unlock rules")
 premium.build("Flower Bed",Vector2i(0,0),3)
 var quote=premium.shard_expansion_price()
 var wallet=premium.coins;var old_capacity=premium.capacity
 check(quote==roundi(premium.expansion_price()*0.6) and premium.expand_with_shards(quote)=="" and premium.gene_shards==12 and premium.coins==wallet-quote and premium.capacity==old_capacity+10,"Shard expansion applies forty percent after happiness and charges both currencies")
 var rate=premium.shard_conversion_rate();wallet=premium.coins
 premium.buildings[0].work_left=0
 check(rate==2400 and premium.shard_conversion_rate()==rate and premium.convert_shards(1,rate)=="" and premium.gene_shards==11 and premium.coins==wallet+rate,"one-way conversion uses max CPS even with expired work")
 check(premium.convert_shards(3,rate)!="" and premium.gene_shards==11,"invalid conversion quantity cannot spend")
 premium.pack_rng.seed=3
 var pack=premium.open_premium_pack()
 check(pack.error=="" and pack.cards.size()==5 and premium.collection_total()==5 and premium.gene_shards==1 and premium.premium_pack_count==1,"premium pack charges ten shards and grants five copies")
 check(premium.creature_catalog[pack.cards[4]].rarity in ["Rare","Legendary"],"fifth card guarantees rare or better")
 check(premium.open_premium_pack().error!="" and premium.collection_total()==5 and premium.gene_shards==1,"insufficient pack currency cannot grant")
 premium.gene_shards=1000;var guaranteed=true
 for pack_trial in range(100):
  var roll=premium.open_premium_pack()
  guaranteed=guaranteed and roll.error=="" and premium.creature_catalog[roll.cards[4]].rarity in ["Rare","Legendary"]
 check(guaranteed and premium.premium_pack_count==101 and premium.collection_total()==505 and premium.gene_shards==0,"100 seeded packs always guarantee rarity and exact duplicate totals")
 var relocation=Model.new()
 relocation.buildings[0].work_left=204.0
 var relocation_original=relocation.buildings[0].duplicate(true);var original_clones=relocation.clones.duplicate(true)
 check(relocation.move_workplace(0,Vector2i(3,3),3)!="" and relocation.buildings[0]==relocation_original,"relocation rejects road collision without mutating")
 check(relocation.move_workplace(0,Vector2i(8,8),3)!="" and relocation.buildings[0]==relocation_original,"relocation requires road access")
 check(relocation.move_workplace(0,Vector2i(4,4),3)=="" and relocation.buildings[0].pos==Vector2i(4,4) and relocation.clones==original_clones,"relocation preserves workplace identity and workers")
 check(relocation.buildings[0].work_left==204.0 and relocation.coins==50000 and relocation.tile_used()==9 and relocation.workplace_income(0)==8,"relocation preserves exact shift, balance, capacity and CPS")
 relocation.advance(1.0)
 check(is_equal_approx(relocation.buildings[0].work_left,203.0),"relocated workplace keeps counting down normally")
 check(relocation.move_workplace(1,Vector2i(0,2),3)!="","residence cannot use workplace relocation")
 var locked_work=Model.new()
 locked_work._add("Construction Office",Vector2i(4,4),3,true)
 locked_work._add("Basic Residence",Vector2i(0,2),3,true)
 locked_work.clones.append({"job":"Secretary","building":-1,"home":4})
 locked_work.maintenance_wait=0
 check(locked_work._raise_issue(0,"Plumbing")=="" and locked_work.workplace_issue_error(0)!="","actual unpaid issue locks workplace")
 var lock_pos=locked_work.buildings[0].pos;var lock_face=locked_work.buildings[0].face
 check(locked_work.move_workplace(0,Vector2i(0,0),3)!="" and locked_work.rotate_workplace(0)!="" and locked_work.workplace_sale_error(0).contains("Repair") and locked_work.buildings[0].pos==lock_pos and locked_work.buildings[0].face==lock_face,"damaged relocation, rotation and sale blocked")
 check(locked_work.assign_worker(0,2,"Secretary")!="" and locked_work.apply_or_transfer(1,3)!="" and locked_work.transfer_tenant(0,-1)!="" and locked_work.clones[0].building==0,"damaged workplace prevents assignment and indirect staff removal")
 locked_work.buildings[0].work_left=0
 var issue_before_energize=locked_work.maintenance_state(0).duplicate(true)
 check(locked_work.restart_work(0)=="" and locked_work.work_remaining(0)==300 and locked_work.income()==2 and locked_work.maintenance_state(0)==issue_before_energize,"unpaid issue permits energizing at 25% without repair")
 locked_work.buildings[0].work_left=0
 locked_work.start_repair(0)
 var paid_issue_before=locked_work.maintenance_state(0).duplicate(true)
 check(locked_work.restart_work(0)=="" and locked_work.work_remaining(0)==300 and is_equal_approx(locked_work.income(),3.2) and locked_work.maintenance_state(0)==paid_issue_before,"paid repair permits energizing at 40% without resetting repair")
 locked_work.advance(59.75)
 check(locked_work.workplace_issue_error(0).contains("finish") and locked_work.move_workplace(0,Vector2i(6,1),3)!="" and locked_work.resign_worker(0,0)!="","paid repair keeps management locked until exact boundary")
 locked_work.advance(0.25)
 check(locked_work.workplace_issue_error(0)=="" and locked_work.work_remaining(0)==240 and locked_work.move_workplace(0,Vector2i(6,1),3)=="" and locked_work.resign_worker(0,0)=="" and locked_work.apply_or_transfer(1,3)=="","completed repair restores restart, relocation and staffing actions")
 locked_work.maintenance_wait=0
 check(locked_work._raise_issue(3,"Equipment")=="" and locked_work.employment_error(2,3).contains("Repair"),"unemployed clone cannot apply to damaged destination")
 check(locked_work.workplace_sale_error(3).contains("Repair") and locked_work.apply_or_transfer(1,0)!="","damaged ordinary workplace cannot sell or transfer workers out")
 # Phenomena: all threshold weights, timer boundaries and offline settlement.
 var event_city=Model.new()
 event_city.advance(1)
 check(event_city.phenomenon_tier==0 and event_city.phenomenon_wait==0 and not event_city._phenomenon_start("productivity"),"phenomena locked below ten clones")
 for event_n in range(2,10):event_city.clones.append({"job":"Mayor","building":-1,"home":1})
 event_city.advance(0.1)
 check(event_city.phenomenon_tier==1 and event_city.phenomenon_weights().size()==4 and event_city.phenomenon_wait>=1199.9 and not event_city._phenomenon_start("recession"),"at ten clones only buff weights and initial wait")
 for event_n in range(10,25):event_city.clones.append({"job":"Mayor","building":-1,"home":1})
 event_city.advance(0.1)
 check(event_city.phenomenon_tier==2 and event_city.phenomenon_weights()==Model.PHENOMENON_WEIGHTS[2],"25 clones unlock exact 60/40 weights")
 for event_n in range(25,100):event_city.clones.append({"job":"Mayor","building":-1,"home":1})
 event_city.advance(0.1)
 event_city.clones.resize(25);event_city.advance(0.1)
 check(event_city.phenomenon_tier==3 and event_city.phenomenon_weights()==Model.PHENOMENON_WEIGHTS[3],"100-clone 50/50 tier is permanent")
 check(event_city._phenomenon_start("productivity") and event_city.income()==10 and event_city.max_cps()==8 and not event_city._phenomenon_start("recession"),"productivity adds one per working clone but not to Max CPS or overlapping events")
 event_city.active_phenomenon.remaining=5;event_city.buildings[0].work_left=300
 var wait_event=event_city.phenomenon_wait
 check(is_equal_approx(event_city.advance_offline(10),63.0) and event_city.active_phenomenon.is_empty() and event_city.phenomenon_wait==wait_event,"offline applies buff only until exact expiry; no new event clock")
 check(event_city._phenomenon_start("recession") and event_city.income()==6 and event_city.max_cps()==8,"recession subtracts one per active clone, not from potential")
 event_city.active_phenomenon.clear()
 event_city._phenomenon_start("energy_shortage");event_city.buildings[0].work_left=6
 check(is_equal_approx(event_city.advance_offline(5),22.4) and event_city.work_remaining(0)==0,"energy shortage consumes 1.5x work time and pays only actual active seconds")
 event_city.active_phenomenon.clear();event_city.ready_count=0;event_city.remaining=30
 event_city._phenomenon_start("genetic_acceleration");event_city.advance_offline(10)
 check(is_equal_approx(event_city.remaining,15),"genetic acceleration progresses blank timer 50 percent faster")
 event_city.active_phenomenon.clear();event_city._phenomenon_start("genetic_instability");event_city.active_phenomenon.remaining=5
 event_city.pending_splices.append({"job":"Builder","home":1,"remaining":15.0})
 event_city.advance_offline(5)
 check(event_city.remaining==15 and event_city.pending_splices[0].remaining==10 and event_city.active_phenomenon.is_empty(),"genetic instability freezes blanks but not existing splices")
 event_city.advance_offline(1)
 check(event_city.remaining==14,"blank generation resumes from previous timer")
 event_city._add("Construction Office",Vector2i(4,4),3,false)
 event_city._phenomenon_start("construction_boom");event_city.active_phenomenon.remaining=5
 event_city.advance_offline(10)
 check(event_city.buildings.back().remaining==15,"construction boost doubles progress only during its active duration")
 event_city._add("Farm",Vector2i(6,4),3,true);event_city._add("Small Tree",Vector2i(0,0),3,true)
 event_city._phenomenon_start("wildlife_migration")
 check(event_city.start_survey("C001")=="" and event_city.survey_state()=="running","survey remains gated by valid habitat during event")
 event_city.active_phenomenon.remaining=5;event_city.advance_offline(10)
 check(event_city.active_survey.remaining==285,"wildlife migration doubles survey speed only until expiry")
 event_city.phenomenon_wait=0;event_city.advance_offline(100)
 check(event_city.active_phenomenon.is_empty() and event_city.phenomenon_wait==0,"offline never rolls a fresh phenomenon")
 var before_roll=event_city.phenomenon_started;event_city.advance(0.25)
 check(event_city.phenomenon_started==before_roll+1 and not event_city.active_phenomenon.is_empty() and event_city.phenomenon_wait>=1199.75,"online deadline rolls one new event and reschedules")
 var hack=Model.new()
 hack.phenomenon_tier=2;hack.maintenance_wait=0;hack._raise_issue(0,"fuse")
 hack._add(Model.ENERGY_BUILDING,Vector2i(5,2),2,true)
 for event_n in range(30):
  var hack_pos=Vector2i(20+event_n*3,0)
  hack.roads[hack_pos+Vector2i(0,-1)]=true
  hack._add("Construction Office",hack_pos,3,true)
  hack.buildings.back().work_left=0.0
  hack.clones.append({"job":"Secretary","building":hack.buildings.size()-1,"home":1})
 check(hack._cyber_targets().size()==30 and hack._phenomenon_start("cyberattack") and hack.hacked_count()>=2 and hack.hacked_count()<=3 and hack.maintenance_state(0).issue=="fuse","cyberattack scales to 30 eligible offices, excludes existing damage and includes expired shifts")
 var hacked_idx=-1
 for i in range(hack.buildings.size()):
  if hack.is_hacked(i):hacked_idx=i;break
 check(hacked_idx>=0 and hack.restart_work(hacked_idx)!="" and hacked_idx not in hack.energize_targets(),"hacked workplace cannot energize manually or citywide")
 hack.start_repair(hacked_idx);hack.advance_offline(59)
 check(hack.is_hacked(hacked_idx) and hack.restart_work(hacked_idx)!="" and hacked_idx not in hack.energize_targets(),"hacked lock lasts through the paid repair")
 hack.advance_offline(1)
 check(not hack.is_hacked(hacked_idx) and hack.restart_work(hacked_idx)=="","completed cyber repair unlocks energizing")
 var housed=Model.new()
 housed._add("Basic Residence",Vector2i(0,2),3,true);housed._add("Basic Residence",Vector2i(7,2),3,true)
 housed.ready_count=3;housed.remaining=0
 check(housed.splice("Mayor","Mayor",2)=="Splicing started." and housed.lab_slots()[2].status=="splicing","chosen physical capsule retains active task")
 housed._advance_splices(15)
 check(housed.lab_slots()[2].status=="housing" and housed.lab_slots()[2].clone==2 and housed.free_home()==3,"finished clone retains same selected slot; reservation holds")
 check(housed.transfer_tenant(2,1)!="" and housed.remove_residence(3)!="","full home rejected and reserved home protected")
 check(housed.transfer_tenant(2,4)=="" and housed.reserved_beds(3)==0 and housed.clones[2].building==-1 and housed.lab_waiting_count()==0,"choosing alternate vacancy releases reservation and never auto-employs")
 housed._add("Construction Office",Vector2i(4,4),3,true)
 check(housed.assign_worker(5,2,"Builder")=="" and housed.clones[2].building==5,"only the subsequent manual assignment employs the housed clone")
 housed.reproduction_unlocked=true
 check(housed.splice("Mayor","Mayor",1)=="Splicing started." and housed.splice("Mayor","Secretary",0)=="Splicing started.","two independent physical slots can splice concurrently")
 housed._advance_splices(20)
 check(housed.lab_waiting_count()==2 and housed.lab_slots()[1].status=="housing" and housed.lab_slots()[0].status=="housing","concurrent results remain in their exact capsules irrespective of completion order")
 # Academy gates duplicate production including simultaneous first discovery.
 var progression=Model.new()
 progression._add("Basic Residence",Vector2i(0,2),3,true)
 progression._add("Basic Residence",Vector2i(7,2),3,true)
 progression.ready_count=3;progression.remaining=0
 check(progression.splice("Mayor","Mayor")=="Splicing started.","new discovery available before Academy")
 check(progression.splice("Mayor","Mayor").contains("already") and progression.ready_count==2,"pending discovery cannot duplicate before Academy")
 progression._advance_splices(15)
 check(progression.splice_preview("Mayor","Mayor").error.contains("Academy") and progression.splice("Mayor","Mayor").contains("Academy"),"known formula blocked in preview and model")
 progression.known["Teacher"]=true;progression.known["Farmer"]=true
 check(progression.splice_preview("Teacher","Farmer").job=="" and progression.splice_preview("Teacher","Farmer").error.contains("Academy") and progression.splice("Teacher","Farmer").contains("Academy"),"Caretaker discovery locked and name hidden before Academy")
 progression._add(Model.REPRODUCTION_BUILDING,Vector2i(10,10),3,false)
 progression._advance_construction(479)
 check(not progression.reproduction_unlocked,"Academy construction does not unlock early")
 progression._advance_construction(1)
 check(progression.reproduction_unlocked and progression.splice("Mayor","Mayor")=="Splicing started.","Academy completion unlocks normal duplicate recipe")
 check(progression.reproduction_error("Caretaker")=="" and progression.splice("Teacher","Farmer")=="Splicing started.","Caretaker discovery available after Academy")
 check(progression.build_unlock_error(Model.RECYCLE_BUILDING).contains("Caretaker"),"Memorial Park requires Caretaker discovery")
 progression.known["Caretaker"]=true
 check(progression.build_unlock_error(Model.RECYCLE_BUILDING).contains("Population"),"Memorial Park population gate")
 check(progression.recipes[progression.pair_key("Teacher","Farmer")]=="Caretaker","Caretaker combination follows Academy profession")
 # Clone services protect the last representative, including simultaneous departures.
 var services=Model.new()
 check(services.build_unlock_error(Model.RECYCLE_BUILDING).contains("Academy") and services.build_unlock_error(Model.THERAPY_BUILDING).contains("Geneticist"),"recycling early gate and therapy profession gate")
 check(services.start_clone_service(1,"recycle")!="","unbuilt recycling unavailable")
 services._add("Basic Residence",Vector2i(0,2),3,true)
 services._add("Basic Residence",Vector2i(7,2),3,true)
 services._add(Model.RECYCLE_BUILDING,Vector2i(6,2),3,true)
 services._add(Model.THERAPY_BUILDING,Vector2i(6,4),3,true)
 services.clones.append({"job":"Secretary","building":-1,"home":3,"name":"Nia Spare"})
 services.clones.append({"job":"Secretary","building":-1,"home":3,"name":"Mia Spare"})
 services.known["Merchant"]=true
 services.clones.append({"job":"Merchant","building":-1,"home":4,"name":"Mer Original"})
 check(services.clone_service_error(4,"recycle").contains("at least one") and services.clone_service_error(1,"recycle").contains("Resign"),"unique and employed clones protected")
 var treatment_wallet=services.coins
 check(services.start_clone_service(2,"recycle")=="" and services.coins==treatment_wallet and services.residents(3).size()==2,"recycling free and bed occupied until completion")
 check(services.start_clone_service(3,"recycle")!="" and services.workplace_sale_error(5)!="","one recycler slot and facility protected")
 check(services.transfer_tenant(2,-1)!="" and services.assignment_error(0,2,"Secretary")!="","processing clone cannot move or take job")
 check(services.start_clone_service(3,"therapy","Scientist")!="" and services.start_clone_service(3,"therapy","Secretary")!="","therapy cannot discover or choose same profession")
 check(services.start_clone_service(3,"therapy","Merchant")=="" and services.coins==treatment_wallet-Model.THERAPY_COST,"known formula therapy costs trial fee")
 services.resign_worker(0,1)
 check(services.available_profession_clones("Secretary")==1 and services.clone_service_error(1,"recycle")!="","both pending departures cannot protect third")
 services.advance_offline(59)
 check(services.clones.size()==5 and services.residents(3).size()==2,"no early recycling vacancy")
 services.advance_offline(1)
 check(services.clones.size()==4 and services.residents(3).size()==1 and services.known.has("Secretary") and services.clone_service_index("recycle")==-1,"recycling finishes at exactly 60 seconds and frees bed")
 check(services.clone_service_index("therapy")==2 and services.clone_service_error(1,"recycle").contains("at least one"),"remaining treatment follows clone after index compaction and last source protected")
 services.advance_offline(60)
 check(services.clones[2].job=="Merchant" and services.clones[2].name=="Mia Spare" and services.clones[2].home==3 and services.clones[2].building==-1 and not services.clone_in_service(2),"therapy preserves identity, housing and unemployed status")
 check(services.profession_stats("Secretary").count==1 and services.profession_stats("Merchant").count==2 and services.known.size()==3,"one representative preserved; no new discovery")
 check(services.transfer_tenant(2,-1)=="" and services.start_clone_service(2,"recycle")=="" and services.shuttle_passengers().size()==1,"shuttle passenger can recycle but seat stays occupied")
 services.advance_offline(60)
 check(services.shuttle_passengers().is_empty() and services.profession_stats("Merchant").count==1,"shuttle seat freed and final target protected")
 print("RESULT ",passed," passed, ",failed," failed")
 quit(1 if failed else 0)
