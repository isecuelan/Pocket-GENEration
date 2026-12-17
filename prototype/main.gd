extends Control
const Model=preload("res://city_model.gd")
var city=Model.new()
var textures:Dictionary={}
var mode="Inspect"
var face=3
var selected=-1
var move_source=Vector2i(-1,-1)
var hover=Vector2i(-1,-1)
var speed=1.0
var zoom=0.76
var origin=Vector2(410,155)
var panning=false
var hud:Label
var info:Label
var feedback:Label
var gene_a:OptionButton
var gene_b:OptionButton
var mode_label:Label
var mode_select:OptionButton
var speed_button:Button
var tick=0.0

func _ready():
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 for m in ["grass","brick","dirt","concrete"]:
  textures[m]=load("res://assets/bases/PG_base_"+m+"_1x1.png")
 for mask in Model.ROAD_FILES:
  textures[mask]=load("res://assets/roads/"+Model.ROAD_FILES[mask]+".png")
 # Temporary single-ended tiles derived in memory from approved straight/grass art.
 # They are not final approved art and do not overwrite any source asset.
 textures[0]=textures[5]
 for bit in [1,2,4,8]:
  var axis=5 if bit in [1,4] else 10
  var im:Image=textures[axis].get_image()
  var ground:Image=textures.grass.get_image()
  for y in range(64):
   for x in range(128):
    var u=(x-63.5)/128.0+(y-31.5)/64.0
    var v=-(x-63.5)/128.0+(y-31.5)/64.0
    var hide=(bit==1 and u>0.0) or (bit==4 and u<0.0) or (bit==2 and v>0.0) or (bit==8 and v<0.0)
    if hide:im.set_pixel(x,y,ground.get_pixel(x,y))
  textures[bit]=ImageTexture.create_from_image(im)
 _ui()
 _refresh_genes()
 _refresh()

func _ui():
 var left=Label.new()
 left.text="POCKET GENEration  /  FOUNDATION TEST"
 left.position=Vector2(20,12)
 left.add_theme_font_size_override("font_size",25)
 add_child(left)
 hud=Label.new()
 hud.position=Vector2(20,50)
 hud.add_theme_font_size_override("font_size",18)
 add_child(hud)
 var tip=Label.new()
 tip.text="Click a tile • mouse wheel zoom • middle mouse drag • road art is original; building markers are temporary"
 tip.position=Vector2(20,93)
 tip.add_theme_font_size_override("font_size",12)
 add_child(tip)
 var panel=PanelContainer.new()
 panel.position=Vector2(835,12)
 panel.size=Vector2(350,788)
 var bg=StyleBoxFlat.new()
 bg.bg_color=Color("24313a")
 bg.set_corner_radius_all(9)
 bg.content_margin_left=12;bg.content_margin_right=12;bg.content_margin_top=10;bg.content_margin_bottom=10
 panel.add_theme_stylebox_override("panel",bg)
 add_child(panel)
 var scroll=ScrollContainer.new()
 scroll.custom_minimum_size=Vector2(326,760)
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 panel.add_child(scroll)
 var v=VBoxContainer.new()
 v.custom_minimum_size.x=306
 scroll.add_child(v)
 _heading(v,"BUILD & INSPECT")
 mode_select=OptionButton.new()
 for n in ["Inspect","Move road","New road","Basic Residence","Construction Office","Farm","General Store","Workshop","Bakery"]:mode_select.add_item(n)
 mode_select.item_selected.connect(func(i):mode=mode_select.get_item_text(i);move_source=Vector2i(-1,-1);queue_redraw())
 v.add_child(mode_select)
 mode_label=Label.new()
 v.add_child(mode_label)
 _button(v,"Rotate entrance SW / SE",func():face=2 if face==3 else 3;queue_redraw())
 _button(v,"Expand capacity +10 (trial price)",func():_say(city.expand()))
 _heading(v,"WORKPLACE")
 info=Label.new()
 info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 v.add_child(info)
 _button(v,"Assign compatible available clone",func():_say(city.assign_one(selected)))
 _button(v,"Unassign one employee",func():_say(city.unassign_one(selected)))
 _heading(v,"GENESIS LAB")
 gene_a=OptionButton.new();gene_b=OptionButton.new()
 v.add_child(gene_a);v.add_child(gene_b)
 _button(v,"Splice selected genes",_splice)
 _button(v,"Reproduce selected known gene A",_reproduce)
 _heading(v,"TEST CONTROLS")
 speed_button=_button(v,"Speed: 1x (real time)",func():speed=10.0 if speed==1.0 else 1.0;speed_button.text="Speed: 10x (test only)" if speed==10 else "Speed: 1x (real time)")
 _button(v,"Reset prototype city",func():city=Model.new();selected=-1;mode="Inspect";mode_select.select(0);move_source=Vector2i(-1,-1);_refresh_genes();_say("Reset city.");queue_redraw())
 feedback=Label.new();feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 feedback.add_theme_color_override("font_color",Color("f2cc85"))
 v.add_child(feedback)

func _heading(v:VBoxContainer,t:String):
 var l=Label.new();l.text=t;l.add_theme_color_override("font_color",Color("9fd0cb"));l.add_theme_font_size_override("font_size",16);v.add_child(l)

func _button(v:VBoxContainer,t:String,cb:Callable)->Button:
 var b=Button.new();b.text=t;b.pressed.connect(cb);v.add_child(b);return b

func _say(t:String):
 feedback.text=t if t!="" else "Done."
 _refresh();queue_redraw()

func _refresh_genes():
 var old_a=gene_a.get_item_text(gene_a.selected) if gene_a.item_count>0 else "Mayor"
 var old_b=gene_b.get_item_text(gene_b.selected) if gene_b.item_count>0 else "Secretary"
 gene_a.clear();gene_b.clear()
 for job in city.known:
  gene_a.add_item(job);gene_b.add_item(job)
  if job==old_a:gene_a.select(gene_a.item_count-1)
  if job==old_b:gene_b.select(gene_b.item_count-1)

func _splice():
 var r=city.splice(gene_a.get_item_text(gene_a.selected),gene_b.get_item_text(gene_b.selected));_refresh_genes();_say(r)

func _reproduce():
 _say(city.reproduce(gene_a.get_item_text(gene_a.selected)))

func _process(delta):
 city.advance(delta*speed)
 tick+=delta
 if tick>=0.2:
  tick=0;_refresh();queue_redraw()

func _refresh():
 hud.text="Coins %s  |  %.1f/s  |  Pop %d/%d  |  Capacity %d/%d\nReady clones %d/3  •  %s  |  Genes %d/60  |  Roads %d" % [str(floori(city.coins)),city.income(),city.clones.size(),city.housing(),city.tile_used(),city.capacity,city.ready_count,"Full" if city.ready_count==3 else "%ds"%ceili(city.remaining),city.known.size(),city.roads.size()]
 mode_label.text="Entrance: %s  |  New roads: %s" % ["SW" if face==3 else "SE","250 coins" if city.roads_unlocked else "Locked"]
 if selected<0 or selected>=city.buildings.size():
  info.text="Select a building on the map."
  return
 var b=city.buildings[selected]
 info.text=b.kind+"  •  "+("Building %ds"%ceili(b.remaining) if b.remaining>0 else "Operational")+"\n"
 for job in Model.SPECS[b.kind].slots:
  var s=Model.SPECS[b.kind].slots[job]
  info.text+="%s %d/%d  (%d/s)\n"%[job,city.slot_count(selected,job),s[0],s[1]]

func center(p:Vector2i)->Vector2:
 return origin+Vector2(64*(p.x-p.y),32*(p.x+p.y))*zoom

func tile_at(pos:Vector2)->Vector2i:
 var q=(pos-origin)/zoom
 return Vector2i(roundi(q.x/128.0+q.y/64.0),roundi(-q.x/128.0+q.y/64.0))

func diamond(c:Vector2)->PackedVector2Array:
 return PackedVector2Array([c+Vector2(0,-32)*zoom,c+Vector2(64,0)*zoom,c+Vector2(0,32)*zoom,c+Vector2(-64,0)*zoom])

func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),Color("14232c"))
 if textures.is_empty():return
 # Draw back to front: closer SW/SE cells cover the rear shared soil.
 for layer in range(15):
  for x in range(8):
   var y=layer-x
   if y<0 or y>=8:continue
   var p=Vector2i(x,y);var c=center(p)
   var i=city.building_at(p)
   var t:Texture2D=textures.grass
   if city.roads.has(p):t=textures[city.road_mask(p)]
   elif i>=0:t=textures[Model.SPECS[city.buildings[i].kind].base]
   draw_texture_rect(t,Rect2(c-Vector2(64,32)*zoom,Vector2(128,76)*zoom),false)
   if i>=0:
    var b=city.buildings[i]
    var tint=Color(0.30,0.68,0.71,0.43) if b.remaining<=0 else Color(0.90,0.68,0.31,0.55)
    draw_colored_polygon(diamond(c),tint)
    if selected==i:
     var d=diamond(c);d.append(d[0]);draw_polyline(d,Color("ffe28a"),2)
    if p==city.door_tile(b):
     var d=Model.DIRS[b.face];var end=c+(center(p+d)-c)*0.5
     draw_line(c,end,Color("d8f5f1"),4)
     draw_circle(end,4,Color("f8df85"))
 for i in range(city.buildings.size()):
  var b=city.buildings[i];var c=center(b.pos)+Vector2(0,-8)
  var label=b.kind if b.remaining<=0 else b.kind+" "+str(ceili(b.remaining))+"s"
  var font=ThemeDB.fallback_font;var w=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
  draw_rect(Rect2(c+Vector2(-w/2-4,-14),Vector2(w+8,18)),Color(0.06,0.12,0.16,0.92))
  draw_string(font,c+Vector2(-w/2,0),label,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
 if city.inside(hover):
  var valid=true
  if Model.SPECS.has(mode):valid=city.placement_error(mode,hover,face)==""
  var s=city.footprint(mode,face) if Model.SPECS.has(mode) else Vector2i.ONE
  for x in range(s.x):
   for y in range(s.y):
    var d=diamond(center(hover+Vector2i(x,y)));d.append(d[0]);draw_polyline(d,Color("b9f0c7") if valid else Color("ef7777"),2)
 if city.inside(move_source):
  var d=diamond(center(move_source));d.append(d[0]);draw_polyline(d,Color("ffd46a"),3)

func _input(event):
 if event is InputEventMouseMotion:
  if panning:origin+=event.relative
  hover=tile_at(event.position) if event.position.x<830 and event.position.y>110 else Vector2i(-1,-1)
  queue_redraw()
 if not event is InputEventMouseButton:return
 if event.button_index==MOUSE_BUTTON_MIDDLE:
  panning=event.pressed and event.position.x<830
  return
 if not event.pressed or event.position.x>=830 or event.position.y<110:return
 if event.button_index==MOUSE_BUTTON_WHEEL_UP or event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
  zoom=clampf(zoom+(0.08 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -0.08),0.45,1.25);queue_redraw();return
 if event.button_index!=MOUSE_BUTTON_LEFT:return
 var p=tile_at(event.position)
 if not city.inside(p):return
 if mode=="Inspect":selected=city.building_at(p);_say("Road mask: %s"%city.road_mask(p) if city.roads.has(p) else "Selected tile %s"%p)
 elif mode=="Move road":
  if not city.inside(move_source):
   if city.roads.has(p):move_source=p;_say("Choose empty target tile.")
   else:_say("Choose an existing road.")
  else:
   var err=city.move_road(move_source,p)
   if err=="":move_source=Vector2i(-1,-1)
   _say(err)
 elif mode=="New road":_say(city.add_road(p))
 else:
  var err=city.build(mode,p,face)
  if err=="":selected=city.buildings.size()-1
  _say(err)
