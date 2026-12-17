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
 var full=Model.new();full.clones.append({"job":"Secretary","building":0});full.clones.append({"job":"Janitor","building":0})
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
 print("RESULT ",passed," passed, ",failed," failed")
 quit(1 if failed else 0)
