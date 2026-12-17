extends SceneTree
const Model=preload("res://city_model.gd")
var passed=0
var failed=0
func check(ok:bool,label:String):
 if ok:passed+=1;print("PASS ",label)
 else:failed+=1;push_error("FAIL "+label)
func _initialize():
 var m=Model.new()
 check(m.roads.size()==16 and m.clones.size()==2 and m.housing()==2 and m.coins==50000,"starter assets")
 check(is_equal_approx(m.income(),8),"8/s starter income")
 for b in m.buildings:check(m.roads.has(m.entrance_road(b)),"starter entrance "+b.kind)
 check(m.add_road(Vector2i(0,0))!="","road locked")
 check(m.move_road(Vector2i(1,3),Vector2i(0,0))!="","protect entrance")
 check(m.move_road(Vector2i(3,7),Vector2i(7,4))=="" and m.roads.size()==16,"free road move")
 check(m.build("Basic Residence",Vector2i(0,2),3)=="","first house")
 m.advance(30)
 check(m.housing()==4 and m.ready_count==1,"house and clone timer")
 check(m.splice("Mayor","Mayor").begins_with("Discovered"),"Builder")
 check(m.build("Construction Office",Vector2i(2,0),2)=="","rotated office")
 check(not m.roads_unlocked,"locked during construction")
 m.advance(30)
 check(m.roads_unlocked,"road unlocked")
 check(m.assign_one(4).begins_with("Assigned") and is_equal_approx(m.income(),11),"Builder assignment")
 check(m.splice("Secretary","Secretary").begins_with("Discovered"),"Janitor")
 check(m.assign_one(0).begins_with("Assigned") and is_equal_approx(m.income(),13),"Janitor assignment")
 check(m.build("Basic Residence",Vector2i(7,2),3)=="","second house")
 m.advance(60)
 check(m.housing()==6 and m.ready_count==2,"housing six and two blanks")
 check(m.splice("Janitor","Builder").begins_with("Discovered"),"unordered Farmer")
 check(m.splice("Mayor","Secretary").begins_with("Discovered"),"Merchant")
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
 check(m.splice("Mayor","Mayor").begins_with("Build another") and m.ready_count==n,"full housing retains blank")
 check(m.splice("Janitor","Janitor").begins_with("No compatible") and m.ready_count==n,"invalid pair retains blank")
 check(m.add_road(Vector2i(0,0))=="","unlocked new road")
 var road=Model.new();road.buildings.clear();road.roads.clear()
 var p=Vector2i(4,4)
 for mask in range(16):
  road.roads.clear();road.roads[p]=true
  for i in range(4):
   if mask&(1<<i):road.roads[p+Model.DIRS[i]]=true
  check(road.road_mask(p)==mask,"mask %d"%mask)
 check(m.recipes.size()==58,"58 recipes")
 var reach={"Mayor":true,"Secretary":true}
 var keep=true
 while keep:
  keep=false
  for k in m.recipes:
   var genes=k.split("|")
   if reach.has(genes[0]) and reach.has(genes[1]) and not reach.has(m.recipes[k]):reach[m.recipes[k]]=true;keep=true
 check(reach.size()==60,"60 genes reachable")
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
 check(homes.produce("Mayor").begins_with("Produced") and homes.clones[2].home==3 and homes.clones[2].building==-1,"new clone assigned to vacant home")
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
 indices.advance(30);indices.splice("Mayor","Mayor")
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
 for j in range(6):
  cap.ready_count=1;cap.produce("Mayor")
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
 check(all_categorized and names.profession_categories.size()==60 and names.profession_category("Mayor")=="Administration" and names.profession_category("Builder")=="Maintenance","approved 60 profession categories")
 check(names.tenant_earnings(0)=={"base":5.0,"housing":0.0,"full_staff":0.0,"total":5.0},"tenant base coin breakdown")
 names.upgrade_residence(1)
 check(names.tenant_earnings(0).housing==1.0 and names.tenant_earnings(0).total==6.0,"housing coin breakdown")
 names.build("Basic Residence",Vector2i(0,2),3);names.advance(30)
 names.clones.append({"job":"Secretary","building":0,"home":3,"name":"Test A"});names.clones.append({"job":"Janitor","building":0,"home":3,"name":"Test B"})
 check(names.tenant_earnings(0).full_staff==3.0 and names.tenant_earnings(0).total==9.0 and is_equal_approx(names.income(),22.5),"full staffing bonus combines with housing and matches total city income")
 names.transfer_tenant(0,-1)
 check(names.tenant_earnings(0).total==0.0 and names.tenant_earnings(0).housing==0.0 and names.tenant_earnings(1).full_staff==0.0,"shuttle removes tenant earnings and full staffing bonus")
 var naming=Model.new();naming.build("Basic Residence",Vector2i(0,2),3);naming.advance(30)
 check(naming.splice("Mayor","Mayor").begins_with("Discovered") and naming.tenant_name(2)!="Builder" and not naming.tenant_name(2).is_empty(),"successful splicing generates clone name")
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
 jobs.build("Basic Residence",Vector2i(0,2),3);jobs.advance(30);jobs.splice("Mayor","Mayor")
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
 var other=Model.new();other.build("Basic Residence",Vector2i(0,2),3);other.advance(30);other.splice("Mayor","Mayor");other.build("Construction Office",Vector2i(2,0),2);other.advance(30)
 check(other.rotate_workplace(4)!="" and other.buildings[4].face==2,"blocked rotation leaves footprint unchanged")
 other.assign_worker(4,2,"Builder")
 other.buildings[0].work_left=5;other.buildings[4].work_left=10
 var exact=other.advance_offline(100)
 check(is_equal_approx(exact,(8*5+3*10)*0.7) and other.income()==0,"offline stops each workplace independently")
 print("RESULT ",passed," passed, ",failed," failed")
 quit(1 if failed else 0)
