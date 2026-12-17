extends Control
const Model=preload("res://city_model.gd")
const BUILD_OPTIONS=["Basic Residence","Construction Office","Farm","General Store","Workshop","Bakery","New road"]
const NO_TILE=Vector2i(-1,-1)
var city=Model.new()
var textures:Dictionary={}
var mode="Inspect"
var face=3
var selected=-1
var move_source=NO_TILE
var target_tile=NO_TILE
var speed=1.0
var zoom=0.49
var origin=Vector2(270,305)
var pointer_down=false
var dragging=false
var press_position=Vector2.ZERO
var last_position=Vector2.ZERO
var tick=0.0
var header:PanelContainer
var shards_label:Label
var professions_label:Label
var coins_label:Label
var happiness_label:Label
var tiles_button:Button
var sheet:PanelContainer
var sheet_title:Label
var sheet_content:VBoxContainer
var sheet_scroll:ScrollContainer
var build_tabs:HBoxContainer
var build_grid:GridContainer
var build_cards:Dictionary={}
var category_buttons:Dictionary={}
var build_category="All"
var info:Label
var gene_a:OptionButton
var gene_b:OptionButton
var confirmation:Button
var sheet_kind=""
var toast:Label
var ready_label:Label
var speed_label:Button
var shop_button:Button
var daily_button:Button
var gallery_button:Button
var gene_shards:int=0 # placeholder while premium systems are unimplemented
var happiness:int=0 # placeholder while decorations/happiness are unimplemented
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
 _refresh()

func _style(bg_color:Color,border_color:Color=Color.TRANSPARENT,r:int=8)->StyleBoxFlat:
 var s=StyleBoxFlat.new();s.bg_color=bg_color;s.set_corner_radius_all(r);s.set_border_width_all(1);s.border_color=border_color
 s.content_margin_left=12;s.content_margin_right=12;s.content_margin_top=6;s.content_margin_bottom=6
 return s

func _label(parent:Node,t:String,sz:int=17,color:Color=Color("e9f4eb"))->Label:
 var l=Label.new();l.text=t;l.add_theme_font_size_override("font_size",sz);l.add_theme_color_override("font_color",color);parent.add_child(l);return l

func _button(parent:Node,t:String,cb:Callable)->Button:
 var b=Button.new();b.text=t;b.custom_minimum_size.y=42;b.add_theme_font_size_override("font_size",16)
 b.add_theme_stylebox_override("normal",_style(Color("28433b"),Color("496858")))
 b.add_theme_stylebox_override("hover",_style(Color("35554a"),Color("88aa86")))
 b.add_theme_stylebox_override("pressed",_style(Color("456d58"),Color("c4dcb0")))
 b.add_theme_stylebox_override("disabled",_style(Color("27332e"),Color("3a4942")))
 b.pressed.connect(cb);parent.add_child(b);return b

func _icon_texture(kind:String)->ImageTexture:
 var paths={"shop":"<path d='M3 10l2-6h14l2 6M4 10v10h16V10M9 20v-6h6v6M3 10h18' />", "daily":"<rect x='3' y='8' width='18' height='12' rx='2'/><path d='M12 8v12M3 12h18M12 8C3 8 5 1 9 4l3 4c0 0 3-8 6-4 2 3-2 4-6 4' />", "gallery":"<rect x='3' y='4' width='18' height='16' rx='2'/><path d='M6 16l4-5 3 4 3-3 3 4M8 8h1'/>"}
 var im=Image.new();im.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='#bfe6d4' stroke-width='1.75' stroke-linecap='round' stroke-linejoin='round'>"+paths[kind]+"</svg>")
 return ImageTexture.create_from_image(im)

# Direct map-overlay buttons: no parent panel, fill, border, or button background.
func _shortcut(t:String,kind:String,y:float)->Button:
 var b=Button.new();b.icon=_icon_texture(kind);b.accessibility_name=t
 b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
 b.flat=true;b.custom_minimum_size=Vector2(44,44)
 b.add_theme_font_size_override("font_size",16)
 b.add_theme_color_override("font_color",Color("e9f4eb"))
 b.add_theme_color_override("font_hover_color",Color("ffffff"))
 b.add_theme_color_override("font_pressed_color",Color("83e1eb"))
 for state in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
  var empty=StyleBoxEmpty.new();empty.content_margin_left=4;empty.content_margin_right=4
  b.add_theme_stylebox_override(state,empty)
 b.pressed.connect(func():_open_quick(t));add_child(b)
 b.position=Vector2(12,y);b.size=b.get_combined_minimum_size()
 return b

func _ui():
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 header=PanelContainer.new();header.position=Vector2(8,8);header.size=Vector2(524,106)
 header.add_theme_stylebox_override("panel",_style(Color("1e352f"),Color("55766a"),10));add_child(header)
 var hv=VBoxContainer.new();hv.add_theme_constant_override("separation",8);header.add_child(hv)
 var row=HBoxContainer.new();row.custom_minimum_size.y=36;hv.add_child(row)
 shards_label=_label(row,"",17,Color("83e1eb"));shards_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 professions_label=_label(row,"",17);professions_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;professions_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 coins_label=_label(row,"",17,Color("ffe19c"));coins_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;coins_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 var row2=HBoxContainer.new();row2.custom_minimum_size.y=36;hv.add_child(row2)
 happiness_label=_label(row2,"",17,Color("bde5a2"));happiness_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 tiles_button=_button(row2,"",_open_expansion);tiles_button.custom_minimum_size=Vector2(175,36)
 shop_button=_shortcut("Shop","shop",124)
 daily_button=_shortcut("Daily rewards","daily",shop_button.position.y+shop_button.size.y+6)
 gallery_button=_shortcut("Gallery","gallery",daily_button.position.y+daily_button.size.y+6)
 var controls=HBoxContainer.new();controls.position=Vector2(420,184);add_child(controls)
 _button(controls,"−",func():_zoom_at(0.85,Vector2(270,450)))
 _button(controls,"+",func():_zoom_at(1.18,Vector2(270,450)))
 var status=HBoxContainer.new();status.position=Vector2(170,124);status.size.x=350;add_child(status)
 ready_label=_label(status,"",15,Color("afd8c5"))
 sheet=PanelContainer.new();sheet.position=Vector2(8,597);sheet.size=Vector2(524,300);sheet.add_theme_stylebox_override("panel",_style(Color("1e352f"),Color("55766a"),12));add_child(sheet)
 var layout=VBoxContainer.new();layout.add_theme_constant_override("separation",4);sheet.add_child(layout)
 var title_row=HBoxContainer.new();layout.add_child(title_row)
 sheet_title=_label(title_row,"",23);sheet_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 _button(title_row,"Close",_close_sheet)
 build_tabs=HBoxContainer.new();build_tabs.add_theme_constant_override("separation",6);layout.add_child(build_tabs)
 var group=ButtonGroup.new()
 for category in ["All","Housing","Workplaces","Roads"]:
  var tab=_button(build_tabs,category,func():_set_build_category(category))
  tab.toggle_mode=true;tab.button_group=group;tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  category_buttons[category]=tab
 build_tabs.hide()
 sheet_scroll=ScrollContainer.new();sheet_scroll.custom_minimum_size=Vector2(490,232);sheet_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layout.add_child(sheet_scroll)
 sheet_content=VBoxContainer.new();sheet_content.custom_minimum_size.x=476;sheet_content.add_theme_constant_override("separation",7);sheet_scroll.add_child(sheet_content)
 sheet.hide()
 toast=_label(self,"Tap an empty tile to build.",16,Color("f2d18a"));toast.position=Vector2(14,907);toast.size=Vector2(435,48);toast.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;toast.mouse_filter=Control.MOUSE_FILTER_IGNORE
 speed_label=_button(self,"Test",_open_test);speed_label.position=Vector2(464,907);speed_label.size=Vector2(64,42)

func _clear_sheet(kind:String,title:String):
 sheet_kind=kind;sheet_title.text=title;info=null;confirmation=null;gene_a=null;gene_b=null
 build_cards.clear();build_grid=null
 build_tabs.visible=kind=="build"
 sheet_scroll.custom_minimum_size.y=186 if kind=="build" else 232
 sheet_scroll.scroll_vertical=0
 for child in sheet_content.get_children():sheet_content.remove_child(child);child.queue_free()
 sheet.show()

func _close_sheet():
 sheet.hide();sheet_kind="";mode="Inspect";selected=-1;target_tile=NO_TILE;move_source=NO_TILE;queue_redraw()

func _open_build(p:Vector2i,category:String="All"):
 selected=-1;target_tile=p;mode="Inspect"
 _clear_sheet("build","Construction")
 build_grid=GridContainer.new();build_grid.columns=2;build_grid.add_theme_constant_override("h_separation",8);build_grid.add_theme_constant_override("v_separation",8);sheet_content.add_child(build_grid)
 _set_build_category(category)
 queue_redraw()

func _set_build_category(category:String):
 if not is_instance_valid(build_grid):return
 build_category=category
 category_buttons[category].set_pressed_no_signal(true)
 for child in build_grid.get_children():build_grid.remove_child(child);child.queue_free()
 build_cards.clear()
 for kind in BUILD_OPTIONS:
  var group="Roads" if kind=="New road" else ("Housing" if Model.SPECS[kind].has("beds") else "Workplaces")
  if category!="All" and category!=group:continue
  var b=_button(build_grid,"",func():_open_preview(kind))
  b.custom_minimum_size=Vector2(230,88);b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  b.add_theme_font_size_override("font_size",15)
  b.alignment=HORIZONTAL_ALIGNMENT_LEFT
  b.accessibility_name=kind
  build_cards[kind]=b
 _refresh_build_cards()
 sheet_scroll.scroll_vertical=0

func _build_error(kind:String,orientation:int)->String:
 if kind!="New road":return city.placement_error(kind,target_tile,orientation)
 if not city.roads_unlocked:return "Complete Construction Office to unlock roads."
 if not city.inside(target_tile) or city.roads.has(target_tile) or city.building_at(target_tile)>=0:return "Road placement blocked."
 if city.coins<250:return "Not enough coins."
 return ""

func _card_status(kind:String)->String:
 var err=_build_error(kind,face)
 if err=="":return "Ready to place"
 if kind=="New road" and not city.roads_unlocked:return "Locked: Construction Office"
 if err.begins_with("Discover "):return err.trim_suffix(" first.").replace("Discover ","Unlock: ")
 if err.begins_with("Population required:"):return err
 if err.begins_with("Only one copy"):return "Already built"
 if err=="Not enough coins.":return "Not enough coins"
 if err=="Not enough deployable capacity.":return "Not enough tile capacity"
 if kind!="New road" and _build_error(kind,2 if face==3 else 3)=="":return "Rotate to fit"
 return "Choose another tile"

func _refresh_build_cards():
 for kind in build_cards:
  var b:Button=build_cards[kind]
  var status=_card_status(kind)
  var price=250 if kind=="New road" else Model.SPECS[kind].cost
  var footprint=Vector2i.ONE if kind=="New road" else city.footprint(kind,face)
  var detail="%d×%d"%[footprint.x,footprint.y]
  if kind!="New road" and Model.SPECS[kind].has("beds"):detail+=" · %d residents"%Model.SPECS[kind].beds
  b.text="%s\n%s coins · %s\n%s"%[kind,_format(price),detail,status]
  b.add_theme_color_override("font_color",Color("d6edce") if status=="Ready to place" else Color("d2c59a"))

func _open_preview(kind:String):
 mode=kind
 _clear_sheet("preview",kind)
 info=_label(sheet_content,"",17,Color("d0e3d6"));info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 if kind!="New road":_button(sheet_content,"Rotate SW / SE",func():face=2 if face==3 else 3;_refresh();queue_redraw())
 confirmation=_button(sheet_content,"Confirm construction",_confirm_build)
 _button(sheet_content,"Back to building options",func():_open_build(target_tile,build_category))
 _refresh();queue_redraw()

func _preview_error()->String:
 return _build_error(mode,face)

func _confirm_build():
 var error=city.add_road(target_tile) if mode=="New road" else city.build(mode,target_tile,face)
 if error!="":_say(error);return
 var p=target_tile
 if mode=="New road":_close_sheet();_say("Road built.")
 else:_open_workplace(city.building_at(p));_say("Construction started.")

func _open_workplace(i:int):
 if i<0:return
 selected=i;target_tile=NO_TILE;mode="Inspect"
 var b=city.buildings[i]
 _clear_sheet("workplace",b.kind)
 info=_label(sheet_content,"",17,Color("d0e3d6"));info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 if b.kind=="Genesis Lab":
  gene_a=OptionButton.new();gene_b=OptionButton.new();gene_a.custom_minimum_size.y=40;gene_b.custom_minimum_size.y=40
  sheet_content.add_child(gene_a);sheet_content.add_child(gene_b);_refresh_genes()
  _button(sheet_content,"Splice selected genes",_splice)
  _button(sheet_content,"Reproduce known gene A",_reproduce)
 elif not Model.SPECS[b.kind].slots.is_empty():
  _button(sheet_content,"Assign compatible clone",func():_say(city.assign_one(selected)))
  _button(sheet_content,"Unassign one employee",func():_say(city.unassign_one(selected)))
 _refresh();queue_redraw()

func _open_road(p:Vector2i):
 selected=-1;target_tile=p;mode="Inspect"
 _clear_sheet("road","Road")
 _label(sheet_content,"Existing road • move for free")
 _button(sheet_content,"Move road",func():move_source=p;sheet.hide();sheet_kind="";target_tile=NO_TILE;mode="Move road";_say("Tap an empty destination tile."))

func _open_expansion():
 selected=-1;target_tile=NO_TILE;mode="Inspect";move_source=NO_TILE
 _clear_sheet("expansion","Expand capacity")
 info=_label(sheet_content,"",18);_button(sheet_content,"Purchase +10 deployable tiles",func():_say(city.expand()))
 _label(sheet_content,"Physical map remains 8×8 in this prototype.",14,Color("9bc4b1"))
 _refresh()

func _open_quick(kind:String):
 selected=-1;target_tile=NO_TILE;move_source=NO_TILE;mode="Inspect"
 _clear_sheet("quick",kind)
 if kind=="Gallery":
  _label(sheet_content,"Professions  •  %d/60"%city.known.size(),19)
  for job in city.known:_label(sheet_content,job,17)
  _label(sheet_content,"Creature collection and exchanges pending.",15,Color("a9c9b8"))
 elif kind=="Shop":
  _label(sheet_content,"Gene Shard purchasing and card packs are not implemented yet.",17).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 else:_label(sheet_content,"Daily reward system is not implemented yet.",17).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func _open_test():
 _clear_sheet("test","Prototype controls")
 _button(sheet_content,"Toggle 1× / 10× speed",func():speed=10.0 if speed==1.0 else 1.0;_say("Simulation speed: %d×"%int(speed)))
 _button(sheet_content,"Reset test city",func():city=Model.new();speed=1.0;_close_sheet();_say("City reset."))
 _button(sheet_content,"Reset map view",func():zoom=0.49;origin=Vector2(270,305);_close_sheet())

func _refresh_genes():
 if not is_instance_valid(gene_a) or not is_instance_valid(gene_b):return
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
func _say(t:String):
 toast.text=t if t!="" else "Done.";_refresh();queue_redraw()
func _format(n:int)->String:
 var s=str(n);var result=""
 for i in range(s.length()):
  if i>0 and (s.length()-i)%3==0:result+=","
  result+=s[i]
 return result
func _process(delta):
 city.advance(delta*speed);tick+=delta
 if tick>=0.2:tick=0;_refresh();queue_redraw()
func _refresh():
 shards_label.text="Shards  "+_format(gene_shards)
 professions_label.text="Professions  %d/60"%city.known.size()
 coins_label.text="Coins  "+_format(floori(city.coins))
 happiness_label.text="Happiness  %d/%d"%[happiness,roundi(city.capacity*0.4)]
 tiles_button.text="Tiles  %d/%d"%[city.tile_used(),city.capacity]
 ready_label.text="Clones %d/%d  •  Ready %d/3  •  %s"%[city.clones.size(),city.housing(),city.ready_count,"Full" if city.ready_count==3 else "%ds"%ceili(city.remaining)]
 if sheet_kind=="build":_refresh_build_cards()
 if not is_instance_valid(info):return
 if sheet_kind=="preview":
  var err=_preview_error();var cost=250 if mode=="New road" else Model.SPECS[mode].cost
  var dims=Vector2i.ONE if mode=="New road" else city.footprint(mode,face)
  var detail="1×1 · no capacity used" if mode=="New road" else "%d×%d · %d tiles · %ds · Door %s"%[dims.x,dims.y,dims.x*dims.y,Model.SPECS[mode].time,"SW" if face==3 else "SE"]
  info.text="%s coins\n%s\n%s"%[_format(cost),detail,"Placement valid." if err=="" else err]
  if is_instance_valid(confirmation):confirmation.disabled=err!=""
 elif sheet_kind=="expansion":info.text="%d → %d tiles | %s coins"%[city.capacity,city.capacity+10,_format(city.expansion_price())]
 elif sheet_kind=="workplace" and selected>=0:
  var b=city.buildings[selected]
  info.text="Building: %ds"%ceili(b.remaining) if b.remaining>0 else "Operational"
  if b.kind=="Genesis Lab":info.text+="\nReady clones: %d/3"%city.ready_count
  for job in Model.SPECS[b.kind].slots:
   var s=Model.SPECS[b.kind].slots[job];info.text+="\n%s %d/%d  (%d/s)"%[job,city.slot_count(selected,job),s[0],s[1]]

func center(p:Vector2i)->Vector2:
 return origin+Vector2(64*(p.x-p.y),32*(p.x+p.y))*zoom

func tile_at(pos:Vector2)->Vector2i:
 var q=(pos-origin)/zoom
 return Vector2i(roundi(q.x/128.0+q.y/64.0),roundi(-q.x/128.0+q.y/64.0))

func diamond(c:Vector2)->PackedVector2Array:
 return PackedVector2Array([c+Vector2(0,-32)*zoom,c+Vector2(64,0)*zoom,c+Vector2(0,32)*zoom,c+Vector2(-64,0)*zoom])

func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),Color("172d28"))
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
   if i<0 and not city.roads.has(p):
    var outline=diamond(c);outline.append(outline[0]);draw_polyline(outline,Color(0.11,0.27,0.18,0.68),1.2,true)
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
 if city.inside(target_tile):
  var valid=true
  if Model.SPECS.has(mode) or mode=="New road":valid=_preview_error()==""
  var s=city.footprint(mode,face) if Model.SPECS.has(mode) else Vector2i.ONE
  for x in range(s.x):
   for y in range(s.y):
    var d=diamond(center(target_tile+Vector2i(x,y)));d.append(d[0]);draw_polyline(d,Color("b9f0c7") if valid else Color("ef7777"),2)
 if city.inside(move_source):
  var d=diamond(center(move_source));d.append(d[0]);draw_polyline(d,Color("ffd46a"),3)

func _zoom_at(factor:float,point:Vector2):
 var next=clampf(zoom*factor,0.32,1.2)
 origin=point+(origin-point)*(next/zoom);zoom=next;queue_redraw()

func _map_click(pos:Vector2):
 var p=tile_at(pos)
 if not city.inside(p):_close_sheet();return
 if mode=="Move road" and city.inside(move_source):
  var err=city.move_road(move_source,p)
  if err=="":_close_sheet();_say("Road moved.")
  else:_say(err)
  return
 if sheet_kind=="preview" and not city.roads.has(p) and city.building_at(p)<0:
  target_tile=p;_refresh();queue_redraw();return
 var i=city.building_at(p)
 if i>=0:_open_workplace(i)
 elif city.roads.has(p):_open_road(p)
 else:_open_build(p)

func _unhandled_input(event):
 # Mouse and single-finger touch (Godot mouse emulation) share the gesture path.
 if event is InputEventMouseButton:
  if event.button_index==MOUSE_BUTTON_WHEEL_UP and event.pressed:_zoom_at(1.12,event.position);return
  if event.button_index==MOUSE_BUTTON_WHEEL_DOWN and event.pressed:_zoom_at(0.89,event.position);return
  if event.button_index!=MOUSE_BUTTON_LEFT and event.button_index!=MOUSE_BUTTON_MIDDLE:return
  if event.pressed:
   pointer_down=true;dragging=event.button_index==MOUSE_BUTTON_MIDDLE;press_position=event.position;last_position=event.position
  elif pointer_down:
   pointer_down=false
   if not dragging and event.button_index==MOUSE_BUTTON_LEFT:_map_click(event.position)
   dragging=false
 if event is InputEventMouseMotion and pointer_down:
  if event.position.distance_to(press_position)>8:dragging=true
  if dragging:origin+=event.position-last_position;queue_redraw()
  last_position=event.position
