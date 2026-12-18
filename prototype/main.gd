extends Control
const Model=preload("res://city_model.gd")
const SaveStore=preload("res://save_store.gd")
const MaintenanceIcons=preload("res://maintenance_icons.gd")
const BUILD_OPTIONS=["Grass","Plains","New road"]
const TERRAIN_OPTIONS=["Grass","Plains","New road"]
const NO_TILE=Vector2i(2147483647,2147483647) # negative grid coordinates are legitimate
var city=Model.new()
var expansion_button:Button
var shard_expansion_button:Button
var premium_confirm_button:Button
var premium_back_button:Button
var premium_feedback:Label
var premium_serial=0
var premium_token=0
var shop_conversion_buttons:Dictionary={}
var shop_balance:Label
var pack_button:Button
var persistence_enabled=true
var save_directory="user://pocket_generation"
var saves:SaveStore
var save_elapsed=0.0
var suspended=false
var pause_saved=false
var pause_timestamp=0.0
var save_warning=""
var offline_continue:Button
var reset_confirm_button:Button
var textures:Dictionary={}
var mode="Inspect"
var build_mode=false
var build_button:Button
var build_hint:Label
var face=3
var selected=-1
var relocating_workplace=-1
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
var build_category="Residential"
var blueprint_selected=false
var rotate_button:Button
var cancel_button:Button
var locked_icon:ImageTexture
var locked_road_icon:ImageTexture
var info:Label
var residential_header:HBoxContainer
var workplace_header:HBoxContainer
var workplace_title:Label
var workplace_rate:Label
var workplace_full_icon:TextureRect
var workplace_close:Button
var residence_close:Button
var sheet_target_size=Vector2(524,300)
var sheet_settle_pending=false
var phenomenon_panel:PanelContainer
var workplace_slots:Array[Dictionary]=[]
var workplace_timer:Label
var workplace_action_button:Button
var service_candidate_buttons:Dictionary={}
var service_target_buttons:Dictionary={}
var service_confirm_button:Button
var service_serial=0
var service_token=0
var workplace_repair_button:Button
var maintenance_icons:Dictionary={}
var phenomenon_icons:Dictionary={}
var phenomenon_indicator:PanelContainer
var phenomenon_icon:TextureRect
var phenomenon_timer:Label
var phenomenon_dim:ColorRect
var phenomenon_art:TextureRect
var phenomenon_title:Label
var phenomenon_effect:Label
var phenomenon_duration:Label
var phenomenon_confirm:Button

var workplace_rotate:Button
var workplace_move:Button
var workplace_sell:Button
var workplace_sale_confirm:Button
var employee_choices:Dictionary={}
var profession_silhouette:ImageTexture
var normal_sheet_header:HBoxContainer
var residence_title:Label
var residence_level:Label
var tenant_grid:GridContainer
var tenant_area:VBoxContainer
var tenant_cards:Array[Button]=[]
var resident_note:Label
var shuttle_button:Button
var transfer_clone=-1
var chosen_tenant=-1
var tenant_detail:PanelContainer
var detail_dim:ColorRect
var detail_clone=-1
var detail_name:Label
var detail_profession:Label
var detail_workplace:Label
var detail_status:Label
var detail_find_button:Button
var vacancy_panel:PanelContainer
var vacancy_title:Label
var vacancy_scroll:ScrollContainer
var vacancy_list:VBoxContainer
var vacancy_back:Button
var vacancy_buttons:Dictionary={}
var vacancy_clone=-1
var vacancy_origin=""
var vacancy_source_workplace=-1
var detail_earnings:Label
var detail_bonus:Label
var detail_rename_hint:Label
var detail_edit_button:Button
var detail_edit_row:HBoxContainer
var detail_name_input:LineEdit
var detail_save_button:Button
var detail_back_button:Button
var house_move_button:Button
var house_shuttle_button:Button
var shuttle_tray:PanelContainer
var shuttle_tray_title:Label
var shuttle_slots:VBoxContainer
var shuttle_seats:Array[Button]=[]
var shuttle_close_button:Button
var shuttle_tween:Tween
const SHUTTLE_REST=Vector2(450,174)
const SHUTTLE_WIDTH=82.0
const SHUTTLE_SEAT_SIZE=52.0
const SHUTTLE_HEIGHT=382.0
const HOUSE_WITH_SHUTTLE_X=42.0
var zoom_controls:HBoxContainer
const HOUSE_POPUP_SIZE=Vector2(400,560)
const HOUSE_POPUP_POSITION=Vector2(70,200)
const DESIGN_VIEWPORT=Vector2(540,960)
var last_layout_size=DESIGN_VIEWPORT
var tenant_icon:ImageTexture
var house_upgrade_button:Button
var house_remove_button:Button
var house_confirm_remove:Button
var survey_buttons:Dictionary={}
var survey_rows:Dictionary={}
var survey_progress:Label
var survey_claim_button:Button
var survey_cancel_button:Button
var survey_back_button:Button
var survey_cancel_pending=false
var gallery_tabs:Dictionary={}
var gallery_cards:Dictionary={}
var gallery_exchange_buttons:Dictionary={}
var gallery_survey_button:Button
var gallery_body:VBoxContainer
var gallery_grid:GridContainer
var gallery_search:LineEdit
var gallery_progress:Label
var gallery_status:OptionButton
var gallery_category:OptionButton
var gallery_rarity:OptionButton
var gallery_sort:OptionButton
var gallery_confirm:Button
var gallery_back:Button
var gallery_view="Professions"
var gallery_seen:Dictionary={}
var gallery_debug_serial=0
var gallery_exchange_serial=0
var gallery_exchange_token=""
var creature_icon:ImageTexture
var gene_a:PanelContainer
var gene_b:PanelContainer
var lab_pickers:Array[Dictionary]=[]
var lab_selected_slot=-1
var lab_back:Button
var lab_housing:Label
var lab_capsules:Array[Button]=[]
var lab_splice_view:VBoxContainer
var lab_known_count=-1
var gallery_known_count=-1
var gallery_profession_detail_id=""
var lab_preview:Label
var lab_preview_status:Label
var lab_action:Button
var lab_notice:Label
var lab_result:Label
var confirmation:Button
var sheet_kind=""
var toast:Label
var ready_label:Label
var speed_label:Button
var shop_button:Button
var daily_button:Button
var gallery_button:Button
var reward_view:String="Daily"
var reward_daily_cells:Array[Label]=[]
var reward_achievement_buttons:Dictionary={}
var reward_achievement_labels:Dictionary={}
var reward_claim_button:Button
var reward_status:Label
var reward_feedback:Label
var reward_day_shown:int=-1
var reward_count_shown:int=-1
var decoration_move_button:Button
var decoration_rotate_button:Button
var decoration_remove_button:Button
var decoration_confirm:Button
func _ready():
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 maintenance_icons=MaintenanceIcons.build()
 phenomenon_icons=MaintenanceIcons.build_phenomena()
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
 creature_icon=_filled_icon("<ellipse cx='5' cy='8' rx='3' ry='4'/><ellipse cx='10' cy='5' rx='3' ry='4'/><ellipse cx='15' cy='5' rx='3' ry='4'/><ellipse cx='20' cy='8' rx='3' ry='4'/><path d='M4 19c0-6 5-9 8-9s8 3 8 9c0 5-5 2-8 2s-8 3-8-2z'/>")
 tenant_icon=_filled_icon("<circle cx='12' cy='6' r='4'/><path d='M4 23v-5a8 8 0 0 1 16 0v5z'/>")
 locked_icon=_filled_icon("<path d='M2 22V10l7-4v5l7-4v5h3V3h3v19z'/>")
 locked_road_icon=_filled_icon("<path d='M12 3l12 9-12 9L0 12z'/>")
 _ui()
 resized.connect(_layout_for_viewport)
 _layout_for_viewport()
 if persistence_enabled:_load_saved_city()
 _refresh()

func _style(bg_color:Color,border_color:Color=Color.TRANSPARENT,r:int=8)->StyleBoxFlat:
 var s=StyleBoxFlat.new();s.bg_color=bg_color;s.set_corner_radius_all(r);s.set_border_width_all(1);s.border_color=border_color
 s.content_margin_left=12;s.content_margin_right=12;s.content_margin_top=6;s.content_margin_bottom=6
 return s

func _label(parent:Node,t:String,sz:int=17,color:Color=Color("e9f4eb"))->Label:
 var l=Label.new()
 # Set wrapping before text is measured or attached, so long text never
 # advertises a single-line minimum width to the modal container.
 if parent==sheet_content:
  l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 l.add_theme_font_size_override("font_size",sz);l.add_theme_color_override("font_color",color);l.text=t;parent.add_child(l);return l

func _button(parent:Node,t:String,cb:Callable)->Button:
 var b=Button.new()
 if parent==sheet_content:b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 b.text=t;b.custom_minimum_size.y=42;b.add_theme_font_size_override("font_size",16)
 b.add_theme_stylebox_override("normal",_style(Color("28433b"),Color("496858")))
 b.add_theme_stylebox_override("hover",_style(Color("35554a"),Color("88aa86")))
 b.add_theme_stylebox_override("pressed",_style(Color("456d58"),Color("c4dcb0")))
 b.add_theme_stylebox_override("disabled",_style(Color("27332e"),Color("3a4942")))
 b.pressed.connect(cb);parent.add_child(b);return b

func _icon_texture(kind:String)->ImageTexture:
 var paths={"shop":"<path d='M3 10l2-6h14l2 6M4 10v10h16V10M9 20v-6h6v6M3 10h18' />", "daily":"<rect x='3' y='8' width='18' height='12' rx='2'/><path d='M12 8v12M3 12h18M12 8C3 8 5 1 9 4l3 4c0 0 3-8 6-4 2 3-2 4-6 4' />", "gallery":"<rect x='3' y='4' width='18' height='16' rx='2'/><path d='M6 16l4-5 3 4 3-3 3 4M8 8h1'/>", "build":"<path d='M14 6l4-4 4 4-4 4M14 6l-4-2-5 5 4 4 3-3m3 1L5 22l-3-3 10-11'/>", "shuttle":"<rect x='4' y='3' width='16' height='16' rx='3'/><path d='M4 12h16M7 19v2m10-2v2M7 15h1m8 0h1M8 7h8'/>"}
 var im=Image.new();im.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='#bfe6d4' stroke-width='1.75' stroke-linecap='round' stroke-linejoin='round'>"+paths[kind]+"</svg>")
 return ImageTexture.create_from_image(im)

# Direct map-overlay buttons: no parent panel, fill, border, or button background.
func _shortcut(t:String,kind:String,x:float,y:float)->Button:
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
 if kind=="build":
  b.toggle_mode=true;b.pressed.connect(_toggle_build_mode)
 elif kind=="shuttle":b.pressed.connect(_open_shuttle)
 else:b.pressed.connect(func():_open_quick(t))
 add_child(b)
 b.position=Vector2(x,y);b.size=b.get_combined_minimum_size()
 return b

func _filled_icon(path:String)->ImageTexture:
 var im=Image.new();im.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='44' height='44' viewBox='0 0 24 24' fill='#65776b'>"+path+"</svg>")
 return ImageTexture.create_from_image(im)

func _action(t:String,path:String,cb:Callable)->Button:
 var b=_button(self,"",cb);b.accessibility_name=t;b.custom_minimum_size=Vector2(44,44);b.size=Vector2(44,44)
 var im=Image.new();im.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='#e2f2e7' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'>"+path+"</svg>")
 b.icon=ImageTexture.create_from_image(im);b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER;b.hide()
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
 shop_button=_shortcut("Shop","shop",12,124)
 daily_button=_shortcut("Daily rewards","daily",12,174)
 build_button=_shortcut("Build","build",12,224)
 gallery_button=_shortcut("Gallery","gallery",12,274)
 shuttle_button=_shortcut("Shuttle","shuttle",484,124)
 build_hint=_label(self,"Tap an empty tile to build",16,Color("f2d18a"))
 build_hint.position=Vector2(114,169);build_hint.size=Vector2(312,28)
 build_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 build_hint.mouse_filter=Control.MOUSE_FILTER_IGNORE;build_hint.hide()
 zoom_controls=HBoxContainer.new();zoom_controls.position=Vector2(420,184);add_child(zoom_controls)
 _button(zoom_controls,"−",func():_zoom_at(0.85,size/2.0-Vector2(0,30)))
 _button(zoom_controls,"+",func():_zoom_at(1.18,size/2.0-Vector2(0,30)))
 var status=HBoxContainer.new();status.position=Vector2(70,124);status.size.x=390;add_child(status)
 ready_label=_label(status,"",15,Color("afd8c5"))
 sheet=PanelContainer.new();sheet.clip_contents=true;sheet.size=Vector2(524,300);sheet.add_theme_stylebox_override("panel",_style(Color("1e352f"),Color("55766a"),12));add_child(sheet)
 sheet.resized.connect(_recenter_sheet);_recenter_sheet()
 var layout=VBoxContainer.new();layout.add_theme_constant_override("separation",4);sheet.add_child(layout)
 normal_sheet_header=HBoxContainer.new();layout.add_child(normal_sheet_header)
 sheet_title=_label(normal_sheet_header,"",23);sheet_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;sheet_title.clip_text=true
 _button(normal_sheet_header,"Close",_close_sheet)
 residential_header=HBoxContainer.new();layout.add_child(residential_header)
 residence_level=_label(residential_header,"",17,Color("bde5a2"));residence_level.custom_minimum_size.x=62;residence_level.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT;residence_level.clip_text=true
 residence_title=_label(residential_header,"",20);residence_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;residence_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;residence_title.clip_text=true
 var residence_right=HBoxContainer.new();residence_right.custom_minimum_size.x=62;residence_right.alignment=BoxContainer.ALIGNMENT_END;residential_header.add_child(residence_right)
 residence_close=_house_icon(residence_right,"Close residence","<path d='M6 6l12 12M18 6L6 18'/>",_close_sheet)
 residential_header.hide()
 workplace_header=HBoxContainer.new();layout.add_child(workplace_header)
 # Equal-size side groups keep the building name centered even with two left-side indicators.
 var workplace_left=HBoxContainer.new();workplace_left.add_theme_constant_override("separation",4);workplace_left.custom_minimum_size.x=100;workplace_header.add_child(workplace_left)
 workplace_full_icon=TextureRect.new();workplace_full_icon.custom_minimum_size=Vector2(32,38);workplace_full_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;workplace_full_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 var star=Image.new();star.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 24 24'><path fill='white' d='M12 2l3 6 7 1-5 5 1 7-6-3-6 3 1-7-5-5 7-1z'/></svg>")
 workplace_full_icon.texture=ImageTexture.create_from_image(star);workplace_left.add_child(workplace_full_icon)
 workplace_rate=_label(workplace_left,"",15,Color("f8db94"));workplace_rate.custom_minimum_size.x=64;workplace_rate.clip_text=true
 var workplace_center=VBoxContainer.new();workplace_center.size_flags_horizontal=Control.SIZE_EXPAND_FILL;workplace_center.alignment=BoxContainer.ALIGNMENT_CENTER;workplace_center.add_theme_constant_override("separation",0);workplace_header.add_child(workplace_center)
 workplace_title=_label(workplace_center,"",19);workplace_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;workplace_title.clip_text=true
 workplace_timer=_label(workplace_center,"",12,Color("b0cec0"));workplace_timer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;workplace_timer.clip_text=true;workplace_timer.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var workplace_right=HBoxContainer.new();workplace_right.custom_minimum_size.x=100;workplace_right.alignment=BoxContainer.ALIGNMENT_END;workplace_header.add_child(workplace_right)
 workplace_close=_house_icon(workplace_right,"Close workplace","<path d='M6 6l12 12M18 6L6 18'/>",_close_sheet)
 workplace_header.hide()
 profession_silhouette=_filled_icon("<circle cx='12' cy='6' r='4'/><path d='M4 23v-5a8 8 0 0 1 16 0v5z'/>")
 build_tabs=HBoxContainer.new();build_tabs.add_theme_constant_override("separation",6);layout.add_child(build_tabs)
 var group=ButtonGroup.new()
 for category in ["Residential","Workplaces","Terrain","Decorations"]:
  var tab=_button(build_tabs,category,func():_set_build_category(category))
  tab.add_theme_font_size_override("font_size",14);tab.toggle_mode=true;tab.button_group=group;tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  category_buttons[category]=tab
 build_tabs.hide()
 sheet_scroll=ScrollContainer.new();sheet_scroll.custom_minimum_size=Vector2(490,232);sheet_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;sheet_scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER;sheet_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;sheet_scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;layout.add_child(sheet_scroll)
 sheet_content=VBoxContainer.new();sheet_content.custom_minimum_size.x=476;sheet_content.size_flags_horizontal=Control.SIZE_EXPAND_FILL;sheet_content.add_theme_constant_override("separation",7);sheet_scroll.add_child(sheet_content)
 sheet.hide()
 toast=_label(self,"",16,Color("f2d18a"));toast.position=Vector2(14,907);toast.size=Vector2(435,48);toast.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;toast.mouse_filter=Control.MOUSE_FILTER_IGNORE
 speed_label=_button(self,"Test",_open_test);speed_label.position=Vector2(464,907);speed_label.size=Vector2(64,42)
 rotate_button=_action("Rotate","<path d='M20 9a8 8 0 1 0 1 6M20 3v6h-6'/>",_rotate_blueprint)
 confirmation=_action("Confirm build","<path d='M4 12l5 5L20 6'/>",_confirm_build)
 cancel_button=_action("Cancel build","<path d='M6 6l12 12M18 6L6 18'/>",_cancel_active_action)
 _create_shuttle_tray()
 _create_tenant_detail()
 _create_vacancy_panel()
 _create_phenomenon_ui()

func _create_phenomenon_ui():
 phenomenon_indicator=PanelContainer.new()
 phenomenon_indicator.position=Vector2(126,146);phenomenon_indicator.size=Vector2(288,42)
 phenomenon_indicator.mouse_filter=Control.MOUSE_FILTER_IGNORE
 phenomenon_indicator.add_theme_stylebox_override("panel",_style(Color("203b35"),Color("80aa8c"),8))
 add_child(phenomenon_indicator)
 var line=HBoxContainer.new();line.mouse_filter=Control.MOUSE_FILTER_IGNORE;phenomenon_indicator.add_child(line)
 phenomenon_icon=TextureRect.new();phenomenon_icon.custom_minimum_size=Vector2(28,28)
 phenomenon_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;phenomenon_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 phenomenon_icon.mouse_filter=Control.MOUSE_FILTER_IGNORE;line.add_child(phenomenon_icon)
 phenomenon_timer=_label(line,"",14);phenomenon_timer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;phenomenon_timer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 phenomenon_timer.clip_text=true;phenomenon_timer.mouse_filter=Control.MOUSE_FILTER_IGNORE
 phenomenon_indicator.hide()
 phenomenon_dim=ColorRect.new();phenomenon_dim.color=Color(0,0,0,0.58);phenomenon_dim.size=Vector2(540,960);phenomenon_dim.z_index=30
 phenomenon_dim.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(phenomenon_dim);phenomenon_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 phenomenon_panel=PanelContainer.new();phenomenon_panel.size=Vector2(400,370);phenomenon_panel.add_theme_stylebox_override("panel",_style(Color("1e352f"),Color("a4c49a"),12));phenomenon_dim.add_child(phenomenon_panel)
 phenomenon_panel.resized.connect(func():_center_popup(phenomenon_panel));_center_popup(phenomenon_panel)
 var col=VBoxContainer.new();col.add_theme_constant_override("separation",12);phenomenon_panel.add_child(col)
 phenomenon_art=TextureRect.new();phenomenon_art.custom_minimum_size=Vector2(0,124);phenomenon_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;phenomenon_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;col.add_child(phenomenon_art)
 phenomenon_title=_label(col,"",23);phenomenon_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;phenomenon_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 phenomenon_effect=_label(col,"",17);phenomenon_effect.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;phenomenon_effect.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 phenomenon_duration=_label(col,"",16,Color("f2d18a"));phenomenon_duration.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;phenomenon_duration.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 phenomenon_confirm=_button(col,"Confirm",func():phenomenon_dim.hide();_refresh_phenomenon())
 phenomenon_dim.hide()

func _show_phenomenon(event:Dictionary):
 if event.is_empty():return
 var id:String=event.id;var data=Model.PHENOMENA[id]
 phenomenon_art.texture=phenomenon_icons[id]
 phenomenon_title.text=data.title
 phenomenon_title.modulate=Color("bde5a2") if data.buff else Color("ffbd8b")
 phenomenon_effect.text=data.effect
 if id=="cyberattack":phenomenon_effect.text="%d workplace(s) hacked. "%event.affected+data.effect
 phenomenon_duration.text="Duration: Until each workplace is repaired" if id=="cyberattack" else "Duration: "+_lab_time(data.seconds)
 phenomenon_dim.show();phenomenon_panel.size=Vector2(400,370);phenomenon_panel.set_deferred("size",Vector2(400,370));_center_popup(phenomenon_panel);_refresh_phenomenon()

func _refresh_phenomenon():
 var event=city.active_phenomenon
 var hacks=city.hacked_count()
 var id:String=event.get("id","")
 if id=="" and hacks>0:id="cyberattack"
 var show=not phenomenon_dim.visible and id!=""
 phenomenon_indicator.visible=show
 build_hint.position.y=194 if show else 169
 if not show:return
 phenomenon_icon.texture=phenomenon_icons[id]
 var data=Model.PHENOMENA[id]
 phenomenon_timer.modulate=Color("bde5a2") if data.buff else Color("ffbd8b")
 phenomenon_timer.text=("%d hacked · Repair required"%hacks) if id=="cyberattack" else ("%s · %s"%[data.title,_lab_time(event.remaining)])
 phenomenon_timer.tooltip_text=data.effect

func _set_build_mode(enabled:bool,prompt:String="Tap an empty tile to build"):
 build_mode=enabled
 build_button.set_pressed_no_signal(enabled)
 build_button.modulate=Color("ffe19c") if enabled else Color.WHITE
 build_hint.text=prompt
 build_hint.visible=enabled
 queue_redraw()

func _toggle_build_mode():
 if build_mode:
  _close_sheet()
  toast.text=""
 else:
  _close_sheet()
  _set_build_mode(true)
  toast.text=""

func _empty_build_tile(p:Vector2i)->bool:
 return city.inside(p) and not city.roads.has(p) and city.building_at(p)<0

# The game keeps a 540×960 minimum design area, but Godot expands the
# logical viewport on wider or taller screens. Never center on design constants.
func _center_popup(popup:Control):
 if not is_instance_valid(popup):return
 # Modal parents are the root or its full-rect dimmer (same origin).
 popup.position=(size-popup.size)/2.0

func _shuttle_rest()->Vector2:
 return Vector2(size.x-90,SHUTTLE_REST.y)

func _layout_for_viewport():
 if not is_instance_valid(sheet):return
 # Preserve map pan relative to screen center as the viewport changes.
 origin+=(size-last_layout_size)/2.0
 last_layout_size=size
 header.size.x=size.x-16
 shuttle_button.position.x=size.x-56
 build_hint.position.x=(size.x-build_hint.size.x)/2.0
 phenomenon_indicator.position.x=(size.x-phenomenon_indicator.size.x)/2.0
 toast.position.y=size.y-53
 toast.size.x=size.x-105
 speed_label.position=Vector2(size.x-76,size.y-53)
 zoom_controls.position.x=size.x-(210 if shuttle_tray.visible else 120)
 if is_instance_valid(shuttle_tween):shuttle_tween.kill()
 shuttle_tray.position=_shuttle_rest() if shuttle_tray.visible else Vector2(size.x,SHUTTLE_REST.y)
 # Full-rect anchors size both dimmers to the live viewport.
 _recenter_sheet()
 _center_popup(tenant_detail)
 _center_popup(vacancy_panel)
 _center_popup(phenomenon_panel)
 _sync_placement_actions()
 queue_redraw()

func _recenter_sheet():
 if not is_instance_valid(sheet):return
 _center_popup(sheet)
 if sheet_kind=="residential" and is_instance_valid(shuttle_tray) and shuttle_tray.visible:sheet.position.x=minf(sheet.position.x,_shuttle_rest().x-sheet.size.x-8)

func _apply_sheet_geometry():
 if not is_instance_valid(sheet):return
 sheet.size=sheet_target_size
 _recenter_sheet()

func _settle_sheet_geometry():
 sheet_settle_pending=false
 if sheet.visible:_apply_sheet_geometry()

func _set_sheet_geometry(requested:Vector2):
 sheet_target_size=requested
 _apply_sheet_geometry()
 # Old content may hold a large minimum until the container layout settles.
 # Use the latest requested geometry, even if several popups open in one frame.
 if not sheet_settle_pending:
  sheet_settle_pending=true
  _settle_sheet_geometry.call_deferred()
  get_tree().process_frame.connect(func():
   if sheet.visible:_apply_sheet_geometry()
  ,CONNECT_ONE_SHOT)

func _clear_sheet(kind:String,title:String):
 premium_token=0;service_token=0
 relocating_workplace=-1
 if kind!="build":_set_build_mode(false)
 gallery_exchange_token=""
 sheet_kind=kind;sheet_title.text=title;sheet_title.tooltip_text=title;info=null;gene_a=null;gene_b=null;lab_pickers.clear();lab_capsules.clear();lab_selected_slot=-1;lab_action=null
 resident_note=null;tenant_grid=null;tenant_area=null;tenant_cards.clear();house_upgrade_button=null;house_remove_button=null;house_confirm_remove=null
 house_move_button=null;house_shuttle_button=null;chosen_tenant=-1;_close_shuttle_tray();_close_vacancy();_close_tenant_detail()
 workplace_slots.clear();employee_choices.clear();workplace_action_button=null;workplace_repair_button=null;workplace_rotate=null;workplace_move=null;workplace_sell=null;workplace_sale_confirm=null
 blueprint_selected=false;_hide_placement_actions()
 mode="Inspect"
 build_cards.clear();build_grid=null
 build_tabs.visible=kind=="build"
 var residential=kind=="residential"
 var workplace=kind=="workplace"
 var house_popup=residential or kind in ["residence_removal","workplace","worker_picker","workplace_sale","lab","lab_splice","premium_confirm","service_picker","service_target","service_confirm"]
 normal_sheet_header.visible=not residential and not workplace;residential_header.visible=residential;workplace_header.visible=workplace
 sheet_scroll.custom_minimum_size=Vector2(366 if house_popup else 490,496 if residential else (186 if kind=="build" else 232))
 sheet_content.custom_minimum_size.x=354 if house_popup else 476
 # Detach the previous menu before shrinking; do not let its old children
 # dictate the new menu's minimum size for even one layout pass.
 for child in sheet_content.get_children():sheet_content.remove_child(child);child.queue_free()
 var popup_size=HOUSE_POPUP_SIZE if residential else Vector2(400 if house_popup else 524,300)
 _set_sheet_geometry(popup_size)
 sheet_scroll.size.x=popup_size.x-24.0
 sheet_content.size.x=popup_size.x-24.0
 sheet_scroll.scroll_vertical=0
 sheet.show()

func _close_sheet():
 relocating_workplace=-1
 premium_token=0;service_token=0
 gallery_exchange_token=""
 _close_shuttle_tray();_close_vacancy();_close_tenant_detail();chosen_tenant=-1;transfer_clone=-1
 if build_mode:toast.text=""
 _set_build_mode(false)
 lab_selected_slot=-1;sheet.hide();sheet_kind="";mode="Inspect";selected=-1;target_tile=NO_TILE;move_source=NO_TILE;blueprint_selected=false;_hide_placement_actions();queue_redraw()

func _open_build(p:Vector2i,category:String="Residential"):
 if not _empty_build_tile(p):return
 _set_build_mode(true)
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
 var options=BUILD_OPTIONS.duplicate()
 for kind in Model.SPECS:
  if kind not in ["Town Hall","Genesis Lab"]:options.append(kind)
 for kind in options:
  var group="Terrain" if kind in TERRAIN_OPTIONS else ("Decorations" if Model.is_decoration_kind(kind) else ("Residential" if Model.SPECS[kind].has("beds") else "Workplaces"))
  if category!=group:continue
  var b=_button(build_grid,"",func():_open_preview(kind))
  b.custom_minimum_size=Vector2(230,88);b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  b.add_theme_font_size_override("font_size",15)
  b.alignment=HORIZONTAL_ALIGNMENT_LEFT
  b.clip_text=true
  b.accessibility_name=kind
  build_cards[kind]=b
 _refresh_build_cards()
 sheet_scroll.scroll_vertical=0

func _unlock_error(kind:String)->String:
 if kind=="New road":return "" if city.roads_unlocked else "Complete Construction Office to unlock roads."
 if kind in TERRAIN_OPTIONS:return ""
 return city.build_unlock_error(kind)

func _price(kind:String)->int:
 if kind in TERRAIN_OPTIONS:return 250 if kind=="New road" else 0
 return city.build_price(kind)

func _can_choose(kind:String)->bool:
 return _unlock_error(kind)=="" and city.coins>=_price(kind)

func _refresh_build_cards():
 for kind in build_cards:
  var b:Button=build_cards[kind]
  var locked=_unlock_error(kind)!=""
  var affordable=city.coins>=_price(kind)
  b.disabled=locked or not affordable
  b.icon=(locked_road_icon if kind=="New road" else locked_icon) if locked else null
  b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
  b.accessibility_name=kind+(": "+_unlock_error(kind) if locked else "")
  if locked:
   b.text=""
   b.tooltip_text=_unlock_error(kind)
  else:
   var footprint=Vector2i.ONE if kind in TERRAIN_OPTIONS else city.footprint(kind,face)
   var detail="3-tile ∧" if kind not in TERRAIN_OPTIONS and Model.SPECS[kind].get("vee",false) else "%d×%d"%[footprint.x,footprint.y]
   if kind not in TERRAIN_OPTIONS and Model.SPECS[kind].has("beds"):detail+=" · %d residents"%Model.SPECS[kind].beds
   if Model.is_decoration_kind(kind):detail+="\n+%d happiness"%Model.SPECS[kind].happiness
   if kind not in TERRAIN_OPTIONS and Model.SPECS[kind].has("stage"):detail+=" · %d jobs"%city.workplace_slot_total(kind)
   b.text="%s\n%s coins · %s"%["Road" if kind=="New road" else kind,_format(_price(kind)),detail]
   b.tooltip_text="" if affordable else "Not enough coins"
   if affordable and kind not in TERRAIN_OPTIONS and Model.SPECS[kind].has("stage"):
    b.tooltip_text="Build: "+_lab_time(Model.SPECS[kind].time)+" · Work: "+_lab_time(Model.WORK_SECONDS[kind])
   elif affordable and kind==Model.NAME_UNLOCK_BUILDING:b.tooltip_text="Unlock tenant name editing when completed"
  b.add_theme_stylebox_override("disabled",_style(Color("202e28") if locked else Color("16201c"),Color("34433c")))
  b.add_theme_color_override("font_disabled_color",Color("78817a"))
  b.add_theme_color_override("icon_disabled_color",Color.WHITE)

func _open_preview(kind:String):
 if not _can_choose(kind):return
 mode=kind
 sheet.hide();sheet_kind="";selected=-1;blueprint_selected=false
 build_hint.text="Tap an empty tile to place "+("road" if kind=="New road" else kind.to_lower())
 build_cards.clear()
 if kind in TERRAIN_OPTIONS:
  target_tile=NO_TILE
  toast.text="Tap tiles to build "+("roads" if kind=="New road" else kind.to_lower())+"."
 else:
  toast.text="Choose a tile for "+kind+"."
 _sync_placement_actions();queue_redraw()

func _hide_placement_actions():
 if is_instance_valid(rotate_button):rotate_button.hide()
 if is_instance_valid(confirmation):confirmation.hide()
 if is_instance_valid(cancel_button):cancel_button.hide()

func _sync_placement_actions():
 _hide_placement_actions()
 if not Model.SPECS.has(mode) and mode not in TERRAIN_OPTIONS and mode not in ["Move tenant","Move decoration","Move road"]:return
 cancel_button.show()
 cancel_button.position=Vector2(size.x-64,238)
 if not Model.SPECS.has(mode) or not blueprint_selected:return
 var footprint=city.footprint(mode,face)
 var c=(center(target_tile)+center(target_tile+footprint-Vector2i.ONE))/2.0
 var top=center(target_tile).y-32*zoom
 var p=Vector2(clampf(c.x-72,64,size.x-152),clampf(top-54,236,size.y-110))
 rotate_button.position=p;confirmation.position=p+Vector2(50,0);cancel_button.position=p+Vector2(100,0)
 rotate_button.show();confirmation.show()
 confirmation.disabled=_preview_error()!=""
 rotate_button.disabled=relocating_workplace>=0 and city.workplace_issue_error(relocating_workplace)!=""

func _rotate_blueprint():
 if not Model.SPECS.has(mode) or not blueprint_selected:return
 if relocating_workplace>=0 and city.workplace_issue_error(relocating_workplace)!="":return
 face=2 if face==3 else 3
 _update_blueprint()

func _preview_error()->String:
 if not Model.SPECS.has(mode):return "Choose a structure."
 return city.workplace_move_error(relocating_workplace,target_tile,face) if relocating_workplace>=0 else city.placement_error(mode,target_tile,face)

func _update_blueprint():
 var err=_preview_error()
 toast.text=mode+" · "+("Free relocation" if relocating_workplace>=0 else _format(_price(mode))+" coins")+" · "+("SW" if face==3 else "SE")+"\n"+(("Ready to relocate" if relocating_workplace>=0 else "Ready to build") if err=="" else err)
 _sync_placement_actions();queue_redraw()

func _confirm_build():
 if not Model.SPECS.has(mode) or not blueprint_selected:return
 if relocating_workplace>=0:
  var i=relocating_workplace
  var error=city.move_workplace(i,target_tile,face)
  if error!="":_update_blueprint();return
  _close_sheet();_say("Workplace relocated. Staff and timers preserved.")
  return
 var error=city.build(mode,target_tile,face)
 if error!="":_update_blueprint();return
 var decor=Model.is_decoration_kind(mode)
 _close_sheet();_say("Decoration placed." if decor else "Construction started.")

func _tenant_grid(parent:Node)->GridContainer:
 var grid=GridContainer.new();grid.columns=3;grid.add_theme_constant_override("h_separation",6);grid.add_theme_constant_override("v_separation",6);parent.add_child(grid)
 return grid

func _tenant_card(parent:Node,j:int)->Button:
 var b=_button(parent,"",func():_select_tenant(j))
 b.custom_minimum_size=Vector2(110,58);b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 b.add_theme_font_size_override("font_size",12);b.clip_text=true
 b.add_theme_constant_override("icon_max_width",18)
 if j>=0:
  var c=city.clones[j];b.icon=tenant_icon
  var work="In shuttle" if c.home==-1 else (city.workplace_label(c.building) if c.building>=0 else "Unemployed")
  b.text=city.tenant_name(j)+"\n"+c.job+(" · Busy" if city.clone_in_service(j) else "")
  b.accessibility_name=city.tenant_name(j)+" — "+c.job+" — "+work+" — details"
  b.toggle_mode=true;b.set_pressed_no_signal(chosen_tenant==j);b.set_meta("tenant_index",j)
  b.set_drag_forwarding(_drag_tenant.bind(j,b),Callable(),Callable())
 else:
  b.text="Vacant";b.disabled=true
 return b

func _populate_resident_cards():
 if not is_instance_valid(tenant_grid) or not city.is_residence(selected):return
 for child in tenant_grid.get_children():tenant_grid.remove_child(child);child.queue_free()
 tenant_cards.clear()
 var occupants=city.residents(selected)
 for n in range(int(Model.SPECS[city.buildings[selected].kind].beds)):
  var card=_tenant_card(tenant_grid,occupants[n] if n<occupants.size() else -1)
  if n>=occupants.size() and n<occupants.size()+city.reserved_beds(selected):card.text="Reserved"
  elif n>=occupants.size():
   card.accessibility_name="Vacant bed — drop shuttle passenger"
   card.set_drag_forwarding(Callable(),_can_drop_passenger.bind(selected,card),_drop_passenger.bind(selected,card))
  tenant_cards.append(card)

func _open_residence(i:int):
 if not city.is_residence(i):return
 selected=i;target_tile=NO_TILE;mode="Inspect"
 _clear_sheet("residential",city.buildings[i].kind)
 residence_title.text=city.buildings[i].kind;residence_title.tooltip_text=residence_title.text
 residence_title.add_theme_font_size_override("font_size",15 if residence_title.text.length()>20 else 20)
 residence_title.clip_text=true
 info=_label(sheet_content,"",14,Color("d0e3d6"));info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 tenant_area=VBoxContainer.new();sheet_content.add_child(tenant_area)
 tenant_grid=_tenant_grid(tenant_area)
 _populate_resident_cards()
 sheet_content.add_child(HSeparator.new())
 resident_note=_label(sheet_content,"",14,Color("f2d18a"));resident_note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",6);sheet_content.add_child(actions)
 house_upgrade_button=_button(actions,"",_upgrade_selected_house);house_upgrade_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;house_upgrade_button.add_theme_font_size_override("font_size",13)
 house_move_button=_house_icon(actions,"Move selected tenant to another house","<path d='M2 11l8-7 8 7M5 10v10h9m1-5h7m-3-3 3 3-3 3'/>",_move_selected_tenant)
 house_shuttle_button=_house_icon(actions,"Move tenants to shuttle","<rect x='3' y='4' width='18' height='15' rx='3'/><path d='M3 12h18M7 19v2m10-2v2M7 16h1m8 0h1'/>",_show_shuttle_tray)
 house_remove_button=_button(sheet_content,"",_open_house_removal)
 _resize_house_popup(int(Model.SPECS[city.buildings[i].kind].beds))
 _refresh();queue_redraw()

func _resize_house_popup(beds:int):
 var rows=clampi(ceili(beds/3.0),1,5)
 var height=304.0+64.0*(rows-1)
 if is_instance_valid(tenant_area):tenant_area.custom_minimum_size.y=58.0*rows+6.0*(rows-1)
 sheet_scroll.custom_minimum_size.y=height-64
 _set_sheet_geometry(Vector2(HOUSE_POPUP_SIZE.x,height))

func _house_icon(parent:Node,title:String,path:String,cb:Callable)->Button:
 var b=_button(parent,"",cb);b.accessibility_name=title;b.tooltip_text=title;b.custom_minimum_size=Vector2(44,44)
 var im=Image.new();im.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='#d8efda' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'>"+path+"</svg>")
 b.icon=ImageTexture.create_from_image(im);b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
 return b

func _select_tenant(j:int):
 if sheet_kind!="residential" or j not in city.residents(selected):return
 chosen_tenant=j
 for b in tenant_cards:
  if b.toggle_mode:b.set_pressed_no_signal(b.get_meta("tenant_index",-1)==j)
 _open_tenant_detail(j)

func _create_tenant_detail():
 # A lightly dimmed modal layer covers the entire logical viewport; the map and
 # residence popup remain visible beneath it but cannot receive accidental taps.
 detail_dim=ColorRect.new();detail_dim.color=Color(0,0,0,0.30);detail_dim.mouse_filter=Control.MOUSE_FILTER_STOP
 add_child(detail_dim);detail_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);detail_dim.hide()
 tenant_detail=PanelContainer.new();tenant_detail.add_theme_stylebox_override("panel",_style(Color("233b32"),Color("a4c49a"),12))
 add_child(tenant_detail);tenant_detail.size=Vector2(HOUSE_POPUP_SIZE.x,270);tenant_detail.resized.connect(func():_center_popup(tenant_detail));_center_popup(tenant_detail)
 var col=VBoxContainer.new();col.add_theme_constant_override("separation",8);tenant_detail.add_child(col)
 var body=HBoxContainer.new();body.add_theme_constant_override("separation",12);col.add_child(body)
 var art=TextureRect.new();art.texture=tenant_icon;art.custom_minimum_size=Vector2(104,104);art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;art.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;body.add_child(art)
 var details=VBoxContainer.new();details.size_flags_horizontal=Control.SIZE_EXPAND_FILL;details.add_theme_constant_override("separation",5);body.add_child(details)
 var row=HBoxContainer.new();details.add_child(row)
 detail_name=_label(row,"",19);detail_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL;detail_name.clip_text=true;detail_name.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 detail_edit_button=_house_icon(row,"Edit tenant name","<path d='M4 16l-1 5 5-1L21 7l-4-4zM14 6l4 4'/>",_begin_name_edit)
 detail_rename_hint=_label(details,"",12,Color("a8b8aa"));detail_rename_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 detail_edit_row=HBoxContainer.new();details.add_child(detail_edit_row)
 detail_name_input=LineEdit.new();detail_name_input.max_length=32;detail_name_input.size_flags_horizontal=Control.SIZE_EXPAND_FILL;detail_edit_row.add_child(detail_name_input)
 detail_save_button=_button(detail_edit_row,"Save",_save_tenant_name)
 detail_name_input.text_submitted.connect(func(_text):_save_tenant_name())
 detail_edit_row.hide()
 details.add_child(HSeparator.new())
 detail_profession=_label(details,"",15);detail_profession.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 detail_status=_label(details,"",14,Color("bde5a2"))
 detail_workplace=_label(details,"",15);detail_workplace.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 detail_earnings=_label(details,"",19,Color("f8db94"))
 detail_bonus=_label(details,"",12,Color("bde5a2"));detail_bonus.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var detail_actions=HBoxContainer.new();detail_actions.add_theme_constant_override("separation",6);col.add_child(detail_actions)
 detail_find_button=_button(detail_actions,"Find vacancy",func():_open_vacancies(detail_clone,"tenant"));detail_find_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 detail_back_button=_button(detail_actions,"Back",_close_tenant_detail);detail_back_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 tenant_detail.hide()

func _resize_tenant_detail():
 if not is_instance_valid(tenant_detail) or not tenant_detail.visible:return
 var height=320.0 if detail_edit_row.visible else 270.0
 tenant_detail.size=Vector2(HOUSE_POPUP_SIZE.x,height)
 tenant_detail.set_deferred("size",Vector2(HOUSE_POPUP_SIZE.x,height))
 _center_popup(tenant_detail)

func _open_tenant_detail(j:int):
 if j<0 or j>=city.clones.size():return
 detail_clone=j;detail_edit_row.hide()
 detail_dim.show();tenant_detail.show();_refresh_tenant_detail();_resize_tenant_detail()

func _close_tenant_detail():
 if not is_instance_valid(tenant_detail):return
 tenant_detail.hide();detail_dim.hide();detail_edit_row.hide();detail_clone=-1

func _begin_name_edit():
 if not city.rename_unlocked() or detail_clone<0:return
 detail_name_input.text=city.tenant_name(detail_clone)
 detail_edit_row.show();detail_name_input.grab_focus();detail_name_input.select_all();_resize_tenant_detail()

func _save_tenant_name():
 if detail_clone<0:return
 var err=city.rename_tenant(detail_clone,detail_name_input.text)
 if err!="":detail_rename_hint.text=err;detail_rename_hint.show();return
 detail_edit_row.hide()
 if sheet_kind=="residential":_populate_resident_cards()
 _refresh_tenant_detail();_resize_tenant_detail();_save_now()

func _rate_text(value:float)->String:
 return str(roundi(value)) if is_equal_approx(value,roundf(value)) else ("%.2f"%value).rstrip("0").rstrip(".")

func _refresh_tenant_detail():
 if detail_clone<0 or detail_clone>=city.clones.size():return
 var c=city.clones[detail_clone];var wage=city.tenant_earnings(detail_clone)
 detail_name.text=city.tenant_name(detail_clone)
 detail_edit_button.disabled=not city.rename_unlocked()
 detail_rename_hint.visible=detail_edit_button.disabled or detail_edit_row.visible
 if detail_edit_button.disabled:detail_rename_hint.text="Complete Civil Registry to edit names."
 elif not detail_edit_row.visible:detail_rename_hint.text=""
 detail_profession.text=c.job+" · "+city.profession_category(c.job)
 detail_status.text="In treatment" if city.clone_in_service(detail_clone) else ("Employed" if c.building>=0 else "Unemployed")
 detail_workplace.text="Workplace: "+(city.workplace_label(c.building) if c.building>=0 and c.building<city.buildings.size() else "Unemployed")
 detail_earnings.text="%s (+%s) coins/sec"%[_rate_text(wage.base),_rate_text(wage.housing+wage.full_staff)]
 detail_bonus.text="Home +%s · Fully staffed +%s"%[_rate_text(wage.housing),_rate_text(wage.full_staff)]
 if not city.maintenance_state(c.building).is_empty():detail_bonus.text+=" · Maintenance −%d%%"%roundi(100*(1-city.maintenance_factor(c.building)))
 detail_find_button.disabled=city.clone_in_service(detail_clone) or city.workplace_issue_error(c.building)!=""
 detail_find_button.tooltip_text=city.workplace_issue_error(c.building)

func _create_vacancy_panel():
 vacancy_panel=PanelContainer.new();vacancy_panel.add_theme_stylebox_override("panel",_style(Color("233b32"),Color("a4c49a"),12));add_child(vacancy_panel);vacancy_panel.resized.connect(func():_center_popup(vacancy_panel))
 var col=VBoxContainer.new();col.add_theme_constant_override("separation",8);vacancy_panel.add_child(col)
 vacancy_title=_label(col,"",20);vacancy_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 vacancy_scroll=ScrollContainer.new();vacancy_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;vacancy_scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER;vacancy_scroll.custom_minimum_size=Vector2(366,160);col.add_child(vacancy_scroll)
 vacancy_list=VBoxContainer.new();vacancy_list.custom_minimum_size.x=354;vacancy_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL;vacancy_list.add_theme_constant_override("separation",6);vacancy_scroll.add_child(vacancy_list)
 vacancy_back=_button(col,"Back",_return_from_vacancies)
 vacancy_panel.hide()

func _open_vacancies(j:int,origin_kind:String):
 if j<0 or j>=city.clones.size():return
 if city.workplace_issue_error(city.clones[j].building)!="":_say(city.workplace_issue_error(city.clones[j].building));return
 vacancy_clone=j;vacancy_origin=origin_kind;vacancy_source_workplace=selected if origin_kind=="workplace" else -1
 tenant_detail.hide();detail_dim.show()
 vacancy_title.text=city.clones[j].job+" vacancies"
 for child in vacancy_list.get_children():vacancy_list.remove_child(child);child.queue_free()
 vacancy_buttons.clear()
 var choices=city.employment_options(j)
 if choices.is_empty():_label(vacancy_list,"No built workplace requires this profession.",15).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 for choice in choices:
  var i:int=choice.building
  var b=_button(vacancy_list,"",func():_apply_vacancy(i))
  b.custom_minimum_size.y=68;b.alignment=HORIZONTAL_ALIGNMENT_LEFT;b.add_theme_font_size_override("font_size",15);b.clip_text=true
  vacancy_buttons[i]=b
 var list_height=clampf(choices.size()*74.0,78,460)
 vacancy_scroll.custom_minimum_size.y=list_height
 vacancy_panel.size=Vector2(400,list_height+92);vacancy_panel.set_deferred("size",Vector2(400,list_height+92))
 _center_popup(vacancy_panel)
 vacancy_panel.show();_refresh_vacancies()

func _refresh_vacancies():
 if vacancy_clone<0 or vacancy_clone>=city.clones.size():return
 var action="Apply" if city.clones[vacancy_clone].building<0 else "Transfer"
 for item in city.employment_options(vacancy_clone):
  if not vacancy_buttons.has(item.building):continue
  var b:Button=vacancy_buttons[item.building]
  b.text="%s%s · %d vacant · %s coins/sec\n%s"%[item.name,item.location,item.vacant,_rate_text(item.rate),action if item.error=="" else item.error]
  b.disabled=item.error!=""
  if item.maintenance:b.text+=" · %d%% income"%roundi(100*city.maintenance_factor(item.building))

func _close_vacancy():
 if not is_instance_valid(vacancy_panel):return
 vacancy_panel.hide();vacancy_buttons.clear();vacancy_clone=-1
 if not tenant_detail.visible:detail_dim.hide()

func _return_from_vacancies():
 var old=vacancy_origin;var j=vacancy_clone
 _close_vacancy()
 if old=="tenant":_open_tenant_detail(j)

func _apply_vacancy(i:int):
 if not vacancy_panel.visible:return
 var j=vacancy_clone;var old=vacancy_origin;var source=vacancy_source_workplace
 var err=city.apply_or_transfer(j,i)
 if err!="":_say(err);_refresh_vacancies();return
 _close_vacancy()
 if old=="tenant":_open_tenant_detail(j)
 else:_open_workplace(source)
 _say("Worker placed at "+city.buildings[i].kind+".")

func _move_selected_tenant():
 if sheet_kind!="residential":return
 _close_tenant_detail()
 if chosen_tenant<0 or chosen_tenant not in city.residents(selected):
  _say("Select a tenant first.");return
 _begin_map_transfer(chosen_tenant)

func _begin_map_transfer(j:int):
 if j<0 or j>=city.clones.size():return
 if city.clone_in_service(j):_say("Clone is undergoing treatment.");return
 _set_build_mode(false)
 transfer_clone=j;chosen_tenant=-1
 sheet.hide();sheet_kind="";_close_shuttle_tray();_close_tenant_detail();selected=-1;target_tile=NO_TILE
 mode="Move tenant";_sync_placement_actions()
 _say("Choose a house labeled with a vacancy." if not _vacant_houses().is_empty() else "No completed residence currently has a vacancy.")

func _vacant_houses()->Array[int]:
 var result:Array[int]=[]
 if mode!="Move tenant" or transfer_clone<0 or transfer_clone>=city.clones.size():return result
 for i in range(city.buildings.size()):
  if city.is_residence(i) and city.transfer_error(transfer_clone,i)=="":result.append(i)
 return result

func _vacancy_text(i:int)->String:
 var own=1 if transfer_clone>=0 and transfer_clone<city.clones.size() and city.clones[transfer_clone].home==Model.LAB_HOME and city.clones[transfer_clone].get("reserved_home",-1)==i else 0
 return "%d vacant"%[Model.SPECS[city.buildings[i].kind].beds-city.residents(i).size()-city.reserved_beds(i)+own]

func _vacancy_label_rect(i:int)->Rect2:
 var c=center(city.buildings[i].pos)+Vector2(0,-28)
 var w=ThemeDB.fallback_font.get_string_size(_vacancy_text(i),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
 return Rect2(c+Vector2(-w/2-6,-17),Vector2(w+12,23))

func _cancel_active_action():
 if relocating_workplace>=0:
  var i=relocating_workplace
  _close_sheet();_open_workplace(i)
  return
 if mode=="Move tenant" and transfer_clone>=0:
  var home:int=city.clones[transfer_clone].home
  _close_sheet()
  if home>=0:_open_residence(home)
  elif home==Model.LAB_HOME:_open_lab(city.genesis_lab_index())
  else:_show_shuttle_tray()
  return
 _close_sheet()

func _complete_map_transfer(i:int):
 if i not in _vacant_houses():_say("Choose a marked house with a vacant bed.");return
 var from_lab=city.clones[transfer_clone].home==Model.LAB_HOME
 var err=city.transfer_tenant(transfer_clone,i)
 if err!="":_say(err);return
 _close_sheet();_say("Clone housed. Assign a workplace manually." if from_lab else "Tenant moved to residence.")

func _create_shuttle_tray():
 shuttle_tray=PanelContainer.new()
 var style=_style(Color("1e352f"),Color("80aa8c"),10)
 style.content_margin_left=4;style.content_margin_right=4;style.content_margin_top=4;style.content_margin_bottom=4
 shuttle_tray.add_theme_stylebox_override("panel",style);add_child(shuttle_tray)
 var col=VBoxContainer.new();col.add_theme_constant_override("separation",3);shuttle_tray.add_child(col)
 var row=HBoxContainer.new();col.add_child(row)
 shuttle_tray_title=_label(row,"0/6",12);shuttle_tray_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;shuttle_tray_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 shuttle_close_button=_house_icon(row,"Close shuttle","<path d='M6 6l12 12M18 6L6 18'/>",_close_shuttle_tray)
 shuttle_slots=VBoxContainer.new();shuttle_slots.add_theme_constant_override("separation",3);col.add_child(shuttle_slots)
 shuttle_tray.position=Vector2(size.x,SHUTTLE_REST.y);shuttle_tray.size=Vector2(SHUTTLE_WIDTH,SHUTTLE_HEIGHT);shuttle_tray.hide()

func _open_shuttle():
 if shuttle_tray.visible:_close_shuttle_tray();return
 if mode=="Move tenant" or build_mode or (sheet.visible and sheet_kind!="residential"):_close_sheet()
 _show_shuttle_tray()

func _show_shuttle_tray():
 if not is_instance_valid(shuttle_tray):return
 _refresh_shuttle_seats()
 shuttle_tray.size=Vector2(SHUTTLE_WIDTH,SHUTTLE_HEIGHT)
 shuttle_tray.set_deferred("size",Vector2(SHUTTLE_WIDTH,SHUTTLE_HEIGHT))
 if shuttle_tray.visible:return
 if sheet_kind=="residential" and sheet.visible:sheet.position.x=minf(sheet.position.x,_shuttle_rest().x-sheet.size.x-8)
 zoom_controls.position.x=size.x-210
 if is_instance_valid(shuttle_tween):shuttle_tween.kill()
 shuttle_tray.position=Vector2(size.x,SHUTTLE_REST.y);shuttle_tray.show()
 shuttle_tween=create_tween();shuttle_tween.tween_property(shuttle_tray,"position",_shuttle_rest(),0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _close_shuttle_tray():
 if not is_instance_valid(shuttle_tray):return
 if is_instance_valid(shuttle_tween):shuttle_tween.kill()
 if shuttle_tray.visible and sheet_kind=="residential" and sheet.visible:_center_popup(sheet)
 zoom_controls.position.x=size.x-120
 shuttle_tray.hide();shuttle_tray.position=Vector2(size.x,SHUTTLE_REST.y)

func _refresh_shuttle_seats():
 if not is_instance_valid(shuttle_slots):return
 for child in shuttle_slots.get_children():shuttle_slots.remove_child(child);child.queue_free()
 shuttle_seats.clear()
 var aboard=city.shuttle_passengers()
 shuttle_tray_title.text="%d/6"%aboard.size()
 shuttle_tray_title.accessibility_name="Shuttle %d of 6 seats occupied"%aboard.size()
 for n in range(Model.SHUTTLE_CAPACITY):
  var j:int=city.shuttle_occupant(n)
  var b=_button(shuttle_slots,"",func():
   if j>=0:_begin_map_transfer(j))
  b.custom_minimum_size=Vector2(SHUTTLE_SEAT_SIZE,SHUTTLE_SEAT_SIZE)
  b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
  b.size_flags_vertical=Control.SIZE_SHRINK_CENTER
  b.clip_text=true;b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  b.add_theme_font_size_override("font_size",10)
  for state in ["normal","hover","pressed","disabled"]:
   var st=_style(Color("263d33") if j>=0 else Color("172d28"),Color("668472"))
   st.content_margin_left=2;st.content_margin_right=2;st.content_margin_top=2;st.content_margin_bottom=2
   b.add_theme_stylebox_override(state,st)
  b.text=city.clones[j].job if j>=0 else "+"
  b.tooltip_text=city.tenant_name(j)+" · "+city.clones[j].job if j>=0 else "Vacant shuttle seat — drag a tenant here"
  b.accessibility_name=city.clones[j].job+" — choose house" if j>=0 else "Vacant shuttle seat"
  b.set_drag_forwarding(_drag_shuttle_passenger.bind(n,b),_can_drop_tenant.bind(n),_drop_tenant.bind(n))
  shuttle_seats.append(b)

func _drag_shuttle_passenger(_at:Vector2,seat:int,button:Button)->Variant:
 var j=city.shuttle_occupant(seat)
 if not shuttle_tray.visible or sheet_kind!="residential" or tenant_detail.visible or j<0:return null
 var preview=PanelContainer.new()
 preview.add_theme_stylebox_override("panel",_style(Color("365b46"),Color("bde5a2")))
 _label(preview,city.clones[j].job,16)
 button.set_drag_preview(preview)
 return {"shuttle_passenger":j,"seat":seat}

func _can_drop_passenger(_at:Vector2,data:Variant,home:int,card:Button)->bool:
 if sheet_kind!="residential" or not shuttle_tray.visible or tenant_detail.visible or home!=selected:return false
 if not is_instance_valid(card) or card not in tenant_cards or card.text!="Vacant":return false
 if not data is Dictionary or not data.get("shuttle_passenger") is int or not data.get("seat") is int:return false
 var j:int=data.shuttle_passenger
 if j<0 or j>=city.clones.size() or data.seat<0 or data.seat>=Model.SHUTTLE_CAPACITY or city.shuttle_occupant(data.seat)!=j:return false
 return city.transfer_error(j,home)==""

func _drop_passenger(at:Vector2,data:Variant,home:int,card:Button):
 if not _can_drop_passenger(at,data,home,card):return
 if city.transfer_tenant(data.shuttle_passenger,home)!="":return
 _refresh_after_disembarking.call_deferred()

func _refresh_after_disembarking():
 if sheet_kind=="residential":_populate_resident_cards()
 if shuttle_tray.visible:_refresh_shuttle_seats()
 _say("Passenger moved into residence. Assign a workplace when ready.")

func _drag_tenant(_at:Vector2,j:int,button:Button)->Variant:
 if not shuttle_tray.visible or tenant_detail.visible or sheet_kind!="residential" or j not in city.residents(selected):return null
 var preview=PanelContainer.new();preview.add_theme_stylebox_override("panel",_style(Color("365b46"),Color("bde5a2")));_label(preview,city.clones[j].job,16)
 button.set_drag_preview(preview)
 return {"tenant":j,"source":selected}

func _can_drop_tenant(_at:Vector2,data:Variant,seat:int)->bool:
 if not shuttle_tray.visible or sheet_kind!="residential" or not data is Dictionary:return false
 if not data.has("tenant") or not data.has("source"):return false
 if data.source!=selected or data.tenant not in city.residents(selected):return false
 return seat>=0 and seat<Model.SHUTTLE_CAPACITY and city.shuttle_occupant(seat)<0 and city.transfer_error(data.tenant,-1)==""

func _drop_tenant(at:Vector2,data:Variant,seat:int):
 if not _can_drop_tenant(at,data,seat):return
 if city.transfer_tenant(data.tenant,-1,seat)!="":return
 if chosen_tenant==data.tenant:chosen_tenant=-1
 _refresh_after_boarding.call_deferred()

func _refresh_after_boarding():
 if sheet_kind=="residential":_populate_resident_cards()
 if shuttle_tray.visible:_refresh_shuttle_seats()
 _say("Tenant boarded shuttle. Passenger cannot work.")

func _upgrade_selected_house():
 if sheet_kind!="residential":return
 if city.buildings[selected].remaining>0:_open_construction_finish(selected);return
 var err=city.upgrade_residence(selected)
 _say("Residence upgraded." if err=="" else err)

func _open_house_removal():
 if sheet_kind!="residential" or not city.is_residence(selected):return
 var err=city.removal_error(selected)
 if err!="":_say(err);return
 _clear_sheet("residence_removal","Confirm "+("demolition" if city.buildings[selected].level==1 else "sale"))
 info=_label(sheet_content,"",17,Color("f2d18a"));info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 house_confirm_remove=_button(sheet_content,"Confirm",_confirm_house_removal)
 _button(sheet_content,"Cancel",func():_open_residence(selected))
 _refresh()

func _confirm_house_removal():
 if sheet_kind!="residence_removal":return
 var err=city.remove_residence(selected)
 if err!="":_say(err);return
 _close_sheet();_say("Vacant residence removed.")

func _refresh_residence():
 if not city.is_residence(selected):return
 var b=city.buildings[selected];var occupants=city.residents(selected);var beds=Model.SPECS[b.kind].beds
 if sheet_kind=="residence_removal":
  var err=city.removal_error(selected)
  info.text="%s · Level %d\nRefund: %s coins\nHouse must be vacant.%s"%[b.kind,b.level,_format(city.residence_refund(selected)),"\n"+err if err!="" else ""]
  house_confirm_remove.disabled=err!=""
  return
 residence_level.text="Lv. %d/8"%b.level
 info.text="Tenants %d/%d · +%d coins/sec per employed tenant"%[occupants.size(),beds,b.level-1]
 if city.reserved_beds(selected)>0:info.text+=" · %d reserved"%city.reserved_beds(selected)
 if b.remaining>0:info.text+="\nUnder construction: %ds"%ceili(b.remaining)
 house_upgrade_button.text="Upgrade to Lv.%d · %s coins"%[b.level+1,_format(city.upgrade_price(selected))] if b.level<8 else "Maximum level reached"
 house_upgrade_button.disabled=city.upgrade_error(selected)!=""
 if b.remaining>0:
  house_upgrade_button.text="Finish · %d shard(s)"%city.shard_skip_cost(b.remaining)
  house_upgrade_button.disabled=false
 var refund=city.residence_refund(selected)
 house_remove_button.text="Demolish · no refund" if b.level==1 else "Sell · "+_format(refund)+" coins"
 var err=city.removal_error(selected)
 house_remove_button.disabled=err!=""
 house_move_button.disabled=occupants.is_empty()
 house_shuttle_button.disabled=occupants.is_empty()
 resident_note.text=err
 resident_note.visible=err!=""

func _open_workplace(i:int):
 if i<0 or i>=city.buildings.size():return
 if city.is_residence(i):_open_residence(i);return
 if city.is_decoration(i):_open_decoration(i);return
 selected=i;target_tile=NO_TILE;mode="Inspect"
 var b=city.buildings[i]
 if b.kind=="Genesis Lab":
  _open_lab(i);return
 _clear_sheet("workplace",b.kind)
 workplace_title.text=b.kind;workplace_title.tooltip_text=city.workplace_label(i);workplace_title.add_theme_font_size_override("font_size",13 if _service_kind_for_building(i)!="" else (15 if b.kind.length()>18 else 19))
 workplace_action_button=_button(sheet_content,"",_restart_selected_work)
 workplace_action_button.add_theme_font_size_override("font_size",14)
 workplace_action_button.hide()
 workplace_repair_button=_button(sheet_content,"",_start_selected_repair)
 workplace_repair_button.custom_minimum_size.y=62
 workplace_repair_button.add_theme_font_size_override("font_size",14)
 workplace_repair_button.add_theme_constant_override("icon_max_width",30)
 workplace_repair_button.hide()
 var slots=Model.SPECS[b.kind].slots
 for job in slots:
  var assigned=city.assigned_workers(i,job)
  for number in range(int(slots[job][0])):
   var j:int=assigned[number] if number<assigned.size() else -1
   var row=HBoxContainer.new();row.add_theme_constant_override("separation",5);sheet_content.add_child(row)
   var card=_button(row,"",func():_activate_worker_slot(job,j))
   card.custom_minimum_size.y=48;card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;card.alignment=HORIZONTAL_ALIGNMENT_LEFT;card.clip_text=true
   card.add_theme_font_size_override("font_size",14);card.add_theme_constant_override("icon_max_width",32)
   card.icon=tenant_icon if j>=0 else profession_silhouette
   card.add_theme_color_override("icon_normal_color",Color.WHITE if j>=0 else Color("#54675a"))
   card.text=job+(" · "+city.tenant_name(j) if j>=0 else " · Vacant")
   card.accessibility_name=job+(" — "+city.tenant_name(j) if j>=0 else " — assign worker")
   var transfer=_house_icon(row,"Transfer "+job,"<path d='M3 8h17m-4-4 4 4-4 4M21 16H4m4-4-4 4 4 4'/>",func():_open_vacancies(j,"workplace"))
   transfer.custom_minimum_size=Vector2(44,48);transfer.disabled=j<0
   var resign=_house_icon(row,"Resign "+job,"<path d='M9 4H4v16h5m5-4 4-4-4-4m-6 4h10'/>",func():_resign_selected(j))
   resign.custom_minimum_size=Vector2(44,48);resign.disabled=j<0
   workplace_slots.append({"job":job,"clone":j,"card":card,"transfer":transfer,"resign":resign})
 sheet_content.add_child(HSeparator.new())
 var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",6);sheet_content.add_child(actions)
 workplace_rotate=_button(actions,"Rotate",_rotate_workplace);workplace_rotate.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 workplace_move=_button(actions,"Relocate",_begin_workplace_move);workplace_move.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 workplace_sell=_button(actions,"Sell",_open_workplace_sale);workplace_sell.size_flags_horizontal=Control.SIZE_EXPAND_FILL;workplace_sell.clip_text=true;workplace_sell.add_theme_font_size_override("font_size",14)
 _resize_workplace(false)
 _refresh();queue_redraw()

func _activate_worker_slot(job:String,j:int):
 if sheet_kind!="workplace":return
 if city.workplace_issue_error(selected)!="":_say(city.workplace_issue_error(selected));return
 if j>=0:_open_tenant_detail(j);return
 _open_worker_picker(job)

func _open_worker_picker(job:String):
 var i=selected
 _clear_sheet("worker_picker","Assign "+job)
 var found=false
 for j in range(city.clones.size()):
  if city.assignment_error(i,j,job)!="":continue
  found=true
  employee_choices[j]=_button(sheet_content,city.tenant_name(j)+" · "+job,func():_assign_selected(i,j,job))
 if not found:_label(sheet_content,"No unemployed "+job+" with housing.",15).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 _button(sheet_content,"Back",func():_open_workplace(i))
 _refresh()

func _assign_selected(i:int,j:int,job:String):
 if sheet_kind!="worker_picker":return
 var err=city.assign_worker(i,j,job)
 if err!="":_say(err);return
 _open_workplace(i);_say("Worker assigned.")

func _resign_selected(j:int):
 if sheet_kind!="workplace":return
 var i=selected;var err=city.resign_worker(i,j)
 if err!="":_say(err);return
 _open_workplace(i);_say("Worker resigned.")

func _begin_workplace_move():
 if sheet_kind!="workplace" or not city.is_relocatable_workplace(selected):return
 if city.workplace_issue_error(selected)!="":_say(city.workplace_issue_error(selected));return
 relocating_workplace=selected
 var b=city.buildings[selected]
 mode=b.kind;face=b.face;target_tile=NO_TILE;blueprint_selected=false
 sheet.hide();sheet_kind=""
 _set_build_mode(true,"Choose a road-connected destination")
 toast.text="Relocate "+b.kind+" for free. Staff and work time stay intact."
 _sync_placement_actions();queue_redraw()

func _rotate_workplace():
 if sheet_kind!="workplace":return
 var err=city.rotate_workplace(selected)
 _say("Building rotated." if err=="" else err)

func _open_workplace_sale():
 if sheet_kind!="workplace":return
 var err=city.workplace_sale_error(selected)
 if err!="":_say(err);return
 var i=selected
 _clear_sheet("workplace_sale","Confirm sale")
 info=_label(sheet_content,"%s\nRefund: %s coins\nAll workers must be resigned."%[city.buildings[i].kind,_format(city.workplace_refund(i))],17);info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 workplace_sale_confirm=_button(sheet_content,"Confirm sale",_confirm_workplace_sale)
 _button(sheet_content,"Back",func():_open_workplace(i))

func _confirm_workplace_sale():
 if sheet_kind!="workplace_sale":return
 var err=city.sell_workplace(selected)
 if err!="":_say(err);return
 _close_sheet();_say("Workplace sold.")

func _work_time(seconds:float)->String:
 var n=ceili(seconds)
 return "%02d:%02d:%02d"%[n/3600,(n%3600)/60,n%60]

func _service_kind_for_building(i:int)->String:
 if i<0 or i>=city.buildings.size():return ""
 for kind in Model.CLONE_SERVICE_BUILDINGS:
  if city.buildings[i].kind==Model.CLONE_SERVICE_BUILDINGS[kind]:return kind
 return ""

func _service_clone_index(ref:Dictionary)->int:
 for j in range(city.clones.size()):
  if is_same(city.clones[j],ref):return j
 return -1

func _open_service_picker(i:int):
 var kind=_service_kind_for_building(i)
 if kind=="" or city.buildings[i].remaining>0 or city.clone_service_index(kind)>=0:return
 selected=i;_clear_sheet("service_picker","Retire clone" if kind=="recycle" else "Gene therapy")
 _set_sheet_geometry(Vector2(400,540));sheet_scroll.custom_minimum_size=Vector2(366,470)
 service_candidate_buttons.clear()
 _label(sheet_content,"Select an unemployed duplicate. The final clone of each profession is protected.",15,Color("b0cec0"))
 for j in range(city.clones.size()):
  var c=city.clones[j]
  if c.building>=0 or c.home==Model.LAB_HOME:continue
  var error=city.clone_service_error(j,kind)
  var b=_button(sheet_content,"%s · %s%s"%[city.tenant_name(j),c.job," · Shuttle" if c.home==-1 else ""],func():
   if sheet_kind!="service_picker":return
   var index=_service_clone_index(c)
   if city.clone_service_error(index,kind)!="":return
   if kind=="recycle":_open_service_confirm(i,c,kind,"")
   else:_open_service_targets(i,c))
  b.disabled=error!="";b.tooltip_text=error
  if b.disabled:b.text+="
"+error
  service_candidate_buttons[j]=b
 if service_candidate_buttons.is_empty():_label(sheet_content,"No unemployed clones available.",15)
 _button(sheet_content,"Back",func():_open_workplace(i))

func _open_service_targets(i:int,ref:Dictionary):
 var j=_service_clone_index(ref)
 if city.clone_service_error(j,"therapy")!="":return
 selected=i;_clear_sheet("service_target","Select profession")
 _set_sheet_geometry(Vector2(400,620));sheet_scroll.custom_minimum_size=Vector2(366,552)
 service_target_buttons.clear()
 _label(sheet_content,"Choose a discovered formula for "+city.tenant_name(j)+". Name and housing stay the same.",15,Color("b0cec0"))
 var jobs=city.known.keys();jobs.sort()
 for job in jobs:
  if job==ref.job:continue
  var f=city.profession_formulas.get(job,{})
  if f.is_empty() or not city.known.has(f.a) or not city.known.has(f.b):continue
  var b=_button(sheet_content,job+"
"+f.a+" + "+f.b,func():
   if sheet_kind=="service_target":_open_service_confirm(i,ref,"therapy",job))
  b.disabled=city.clone_service_error(j,"therapy",job)!=""
  b.tooltip_text=city.clone_service_error(j,"therapy",job)
  service_target_buttons[job]=b
 if service_target_buttons.is_empty():_label(sheet_content,"No other discovered formula is available.",15)
 _button(sheet_content,"Back",func():_open_service_picker(i))

func _open_service_confirm(i:int,ref:Dictionary,kind:String,target:String):
 var j=_service_clone_index(ref)
 if j<0:return
 selected=i;_clear_sheet("service_confirm","Confirm retirement" if kind=="recycle" else "Confirm therapy")
 _set_sheet_geometry(Vector2(400,350));sheet_scroll.custom_minimum_size=Vector2(366,282)
 var description="%s · %s
%s"%[city.tenant_name(j),ref.job,"Permanent retirement after 60 seconds. Frees the occupied bed or shuttle seat. No reward. Profession stays discovered." if kind=="recycle" else "Reassign to "+target+" in 120 seconds for "+_format(Model.THERAPY_COST)+" coins. Retains name and housing; assign employment manually."]
 _label(sheet_content,description,16)
 var err=_label(sheet_content,city.clone_service_error(j,kind,target),14,Color("f2d18a"))
 service_serial+=1;var token=service_serial;service_token=token
 service_confirm_button=_button(sheet_content,"Confirm",func():
  if sheet_kind!="service_confirm" or service_token!=token:return
  var index=_service_clone_index(ref)
  var old_coins=city.coins
  var error=city.start_clone_service(index,kind,target)
  if error!="":err.text=error;return
  if not _save_now():
   ref.erase("service");city.coins=old_coins
   err.text="Save failed. Treatment not started.";return
  service_token=0;_open_workplace(i);_say("Clone treatment started."))
 service_confirm_button.disabled=err.text!=""
 _button(sheet_content,"Cancel",func():
  if sheet_kind!="service_confirm" or service_token!=token:return
  service_token=0
  if kind=="therapy":_open_service_targets(i,ref)
  else:_open_service_picker(i))

func _restart_selected_work():
 if sheet_kind!="workplace":return
 if selected>=0 and selected<city.buildings.size() and city.buildings[selected].remaining>0:_open_construction_finish(selected);return
 if selected>=0 and selected<city.buildings.size() and city.buildings[selected].kind==Model.ENERGY_BUILDING:
  var targets=city.energize_targets()
  var before=SaveStore.capture(city)
  var energy_error=city.energize_all()
  if energy_error!="":toast.text=energy_error;_refresh_workplace();return
  if not _save_now():
   city.buildings.assign(before.buildings);city.energize_cooldown=before.energize_cooldown
   toast.text="Energize failed to save; please retry."
  else:toast.text="Energized %d workplaces. Cooldown: 1 hour."%targets.size()
  _refresh();queue_redraw();return
 if _service_kind_for_building(selected)!="":_open_service_picker(selected);return
 # Normal work sessions are restarted directly on the map.

func _resize_workplace(with_issue:bool):
 var special=city.buildings[selected].remaining>0 or city.buildings[selected].kind==Model.ENERGY_BUILDING or _service_kind_for_building(selected)!=""
 var height=clampf(132+55*workplace_slots.size()+(48 if special else 0),216,750)+(66 if with_issue else 0)
 sheet_scroll.custom_minimum_size.y=height-64
 _set_sheet_geometry(Vector2(400,height))

func _start_selected_repair():
 if sheet_kind!="workplace":return
 var err=city.start_repair(selected)
 if err=="":
  _save_now();_refresh_workplace();queue_redraw()
 else:_refresh_workplace()

func _refresh_repair():
 if not is_instance_valid(workplace_repair_button):return
 var issue=city.maintenance_state(selected)
 var active=not issue.is_empty()
 var changed=workplace_repair_button.visible!=active
 workplace_repair_button.visible=active
 if changed:_resize_workplace(active)
 if not active:return
 workplace_repair_button.icon=maintenance_icons.get(str(issue.issue).to_lower())
 workplace_repair_button.text="%s · %d%% income\n%s"%[str(issue.issue).capitalize(),roundi(100*city.maintenance_factor(selected)),"Repairing · "+_lab_time(issue.remaining) if issue.paid else "Repair · "+_format(issue.fee)+" coins"]
 workplace_repair_button.disabled=city.repair_error(selected)!=""
 workplace_repair_button.tooltip_text="Repair continues for 60 seconds; income reduced until complete." if issue.paid else ("Not enough coins" if workplace_repair_button.disabled else "Fee based on %d assigned workers at incident onset."%issue.workers)

func _refresh_workplace():
 if selected<0 or selected>=city.buildings.size():return
 var b=city.buildings[selected]
 workplace_rate.text=_rate_text(city.workplace_income(selected))+"/s"
 var full=city.workplace_multiplier(selected)>1.0
 workplace_full_icon.modulate=Color("fbe28c") if full else Color("626f67")
 var utility=Model.SPECS[b.kind].get("utility",false)
 workplace_full_icon.tooltip_text="Civic service · no staffing" if utility else ("Fully staffed: +50%" if full else "Fill every required slot for +50%")
 workplace_full_icon.mouse_filter=Control.MOUSE_FILTER_STOP
 var left=city.work_remaining(selected)
 var can_restart=_can_recharge(selected)
 workplace_timer.text=_work_time(left) if not utility else ""
 workplace_timer.modulate=Color("fbe28c") if can_restart else Color.WHITE
 workplace_timer.tooltip_text="Profession reproduction unlocked" if b.kind==Model.REPRODUCTION_BUILDING and b.remaining<=0 else ""
 var service_kind=_service_kind_for_building(selected)
 var show_action=b.remaining>0 or (utility and (b.kind==Model.ENERGY_BUILDING or service_kind!=""))
 var action_changed=workplace_action_button.visible!=show_action
 workplace_action_button.visible=show_action
 if b.remaining>0:
  workplace_timer.text="Construction"
  workplace_action_button.text="Finish: %d shard(s) · %ds"%[city.shard_skip_cost(b.remaining),ceili(b.remaining)]
  workplace_action_button.disabled=false
  workplace_action_button.tooltip_text="Finish construction with Gene Shards."
 elif utility and b.kind==Model.ENERGY_BUILDING:
  var targets=city.energize_targets()
  workplace_timer.text=_work_time(city.energize_cooldown) if city.energize_cooldown>0 else "Ready"
  workplace_action_button.text="Energize all · %d workplaces"%targets.size() if city.energize_cooldown<=0 else "Cooldown · "+_work_time(city.energize_cooldown)
  if targets.is_empty() and city.energize_cooldown<=0:workplace_action_button.text="All staffed workplaces energized"
  workplace_action_button.disabled=city.energize_error()!=""
  workplace_action_button.tooltip_text="Refills staffed workplaces including ordinary damage; hacked systems must be repaired first."
 elif service_kind!="":
  var client=city.clone_service_index(service_kind)
  workplace_timer.text=_work_time(city.clones[client].service.remaining) if client>=0 else "Ready"
  workplace_action_button.text=("Processing "+city.tenant_name(client)) if client>=0 else ("Retire clone" if service_kind=="recycle" else "Reassign profession")
  workplace_action_button.disabled=client>=0
  workplace_action_button.tooltip_text="One unemployed duplicate at a time. The last clone of each profession is protected."
 elif utility:
  workplace_timer.text="Name editing unlocked"
  workplace_timer.tooltip_text="Name customization unlocked"
 _refresh_repair()
 if action_changed and not workplace_repair_button.visible:_resize_workplace(false)
 elif action_changed:_resize_workplace(true)
 var lock=city.workplace_issue_error(selected)
 var locked=lock!=""
 if city.is_hacked(selected):
  workplace_timer.tooltip_text="Repair hacked system before energizing."
  if left<=0:workplace_timer.text="Hacked"
 elif not utility:
  workplace_timer.tooltip_text=("Energize at %d%% income; repair separately."%roundi(100*city.maintenance_factor(selected))) if locked else ("Tap the building or lightning badge to recharge." if can_restart else "")
 workplace_rotate.disabled=b.remaining>0 or locked
 workplace_rotate.tooltip_text=lock
 workplace_move.disabled=locked
 workplace_move.tooltip_text=lock
 for slot in workplace_slots:
  slot.card.disabled=locked
  slot.transfer.disabled=locked or slot.clone<0
  slot.resign.disabled=locked or slot.clone<0
  for button in [slot.card,slot.transfer,slot.resign]:button.tooltip_text=lock
 workplace_sell.disabled=city.workplace_sale_error(selected)!=""
 workplace_sell.text="Sell · "+_format(city.workplace_refund(selected))
 workplace_sell.accessibility_name="Sell for "+_format(city.workplace_refund(selected))+" coins"
 workplace_sell.tooltip_text=city.workplace_sale_error(selected) if workplace_sell.disabled else "Refund: "+_format(city.workplace_refund(selected))+" coins"

func _open_decoration(i:int):
 if not city.is_decoration(i):return
 selected=i;target_tile=NO_TILE
 var b=city.buildings[i];var spec=Model.SPECS[b.kind]
 _clear_sheet("decoration",b.kind)
 info=_label(sheet_content,"",17,Color("bde5a2"));info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 decoration_move_button=_button(sheet_content,"Move for free",func():
  if not city.is_decoration(selected):return
  sheet.hide();sheet_kind="";mode="Move decoration";target_tile=NO_TILE
  _set_build_mode(true,"Tap an empty destination tile")
  _sync_placement_actions();_say("Tap a clear destination for the decoration.")
 )
 decoration_rotate_button=_button(sheet_content,"Rotate",func():
  if not city.is_decoration(selected):return
  var current=city.buildings[selected]
  var err=city.move_decoration(selected,current.pos,2 if current.face==3 else 3)
  _say("Decoration rotated." if err=="" else err)
 )
 decoration_remove_button=_button(sheet_content,"Remove · no refund",func():
  if not city.is_decoration(selected):return
  _clear_sheet("decoration_remove","Remove decoration?")
  var current=city.buildings[selected]
  _label(sheet_content,"Lose %d happiness. No coin refund."%Model.SPECS[current.kind].happiness,16).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  decoration_confirm=_button(sheet_content,"Confirm removal",func():
   if sheet_kind!="decoration_remove":return
   var err=city.remove_decoration(selected)
   if err=="":_close_sheet();_say("Decoration removed.")
   else:_say(err)
  )
  _button(sheet_content,"Back",func():_open_decoration(selected))
 )
 _refresh();queue_redraw()

func _open_road(p:Vector2i):
 selected=-1;target_tile=p;mode="Inspect"
 _clear_sheet("road","Road")
 _label(sheet_content,"Existing road • move for free")
 _button(sheet_content,"Move road",func():move_source=p;sheet.hide();sheet_kind="";target_tile=NO_TILE;mode="Move road";_set_build_mode(true,"Tap an empty destination tile");_sync_placement_actions();_say("Tap an empty destination tile."))

func _open_expansion():
 selected=-1;target_tile=NO_TILE;mode="Inspect";move_source=NO_TILE
 _clear_sheet("expansion","Expand capacity")
 info=_label(sheet_content,"",18);expansion_button=_button(sheet_content,"Purchase +10 deployable tiles",func():_say(city.expand()))
 shard_expansion_button=_button(sheet_content,"",_confirm_shard_expansion)
 _label(sheet_content,"Roads and terrain do not consume capacity.",14,Color("9bc4b1"))
 _refresh()

func _open_quick(kind:String):
 selected=-1;target_tile=NO_TILE;move_source=NO_TILE;mode="Inspect"
 if kind=="Gallery":_open_gallery();return
 if kind=="Daily rewards":reward_view="Daily";_open_rewards();return
 if kind=="Shop":_open_shop();return
 _clear_sheet("quick",kind)


func _premium_result(error:String,message:String)->Dictionary:
 return {"error":error,"message":message}

func _open_premium_confirm(title:String,description:String,cost:int,coin_cost:int,action:Callable,back:Callable):
 _clear_sheet("premium_confirm",title)
 _set_sheet_geometry(Vector2(400,350))
 sheet_scroll.custom_minimum_size=Vector2(366,282);sheet_content.custom_minimum_size.x=354
 var detail=_label(sheet_content,description,16);detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 _label(sheet_content,"%d Gene Shard(s) · Balance %d"%[cost,city.gene_shards],16,Color("83e1eb"))
 premium_serial+=1;var token=premium_serial;premium_token=token
 premium_feedback=_label(sheet_content,"",14,Color("f2d18a"));premium_feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var err=city.premium_error(cost,coin_cost)
 premium_feedback.text=err
 premium_confirm_button=_button(sheet_content,"Confirm",func():
  if sheet_kind!="premium_confirm" or premium_token!=token:return
  premium_token=0;premium_confirm_button.disabled=true
  var before=SaveStore.capture(city)
  var result:Dictionary=action.call()
  if result.error!="":premium_feedback.text=result.error;return
  if not _save_now():
   # Restore the exact trusted pre-action snapshot; no partial grant or fee.
   for field in SaveStore.FIELDS:
    if field=="buildings":city.buildings.assign(before[field])
    elif field=="clones":city.clones.assign(before[field])
    elif field=="pending_splices":city.pending_splices.assign(before[field])
    else:city.set(field,before[field])
   premium_feedback.text="Purchase not completed. Save failed; go back and retry."
   _refresh();queue_redraw();return
  if result.has("cards"):_show_pack_results(result.cards,back)
  else:back.call();toast.text=result.message;_refresh();queue_redraw()
 )
 premium_confirm_button.disabled=err!=""
 premium_back_button=_button(sheet_content,"Cancel",func():
  if sheet_kind!="premium_confirm":return
  premium_token=0;back.call())
 # Container minimums from the previous menu settle on the next frame.
 get_tree().process_frame.connect(func():
  if sheet_kind=="premium_confirm" and premium_token==token:_apply_sheet_geometry()
 ,CONNECT_ONE_SHOT)


func _open_construction_finish(i:int):
 if i<0 or i>=city.buildings.size() or city.buildings[i].remaining<=0:return
 var b=city.buildings[i];var p:Vector2i=b.pos
 var cost=city.shard_skip_cost(b.remaining)
 _open_premium_confirm("Finish construction","%s · %s remaining. Spend up to %d shard(s) to complete only this building."%[b.kind,_lab_time(b.remaining),cost],cost,0,
  func():return _premium_result(city.finish_construction(city.building_at(p),cost),"Construction complete."),
  func():_open_workplace(city.building_at(p)))

func _select_lab_capsule(slot:int):
 if sheet_kind!="lab":return
 if slot<0 or slot>=3:return
 var state=city.lab_slots()[slot]
 if state.status=="ready":_open_lab_splice(slot);return
 if state.status=="housing":_begin_map_transfer(state.clone);return
 if state.status!="splicing":return
 var index:int=state.index
 var task=city.pending_splices[index];var lab=selected
 var cost=city.shard_skip_cost(task.remaining)
 _open_premium_confirm("Finish splicing","%s remaining. Spend up to %d shard(s) to finish this splice. Undiscovered results remain secret until completion."%[_lab_time(task.remaining),cost],cost,0,
  func():
   for i in range(city.pending_splices.size()):
    if is_same(city.pending_splices[i],task):return _premium_result(city.finish_splice(i,cost),"Splicing complete.")
   return _premium_result("Splice already completed.",""),
  func():_open_lab(lab))

func _confirm_shard_expansion():
 if sheet_kind!="expansion" or not city.expansion_available():return
 var quote=city.shard_expansion_price()
 _open_premium_confirm("Discounted expansion","Buy 10 deployable tiles for %s coins instead of %s. 40%% discount after happiness."%[_format(quote),_format(city.expansion_price())],Model.SHARD_EXPANSION_COST,quote,
  func():return _premium_result(city.expand_with_shards(quote),"Capacity +10"),
  _open_expansion)

func _open_shop():
 _clear_sheet("shop","Shop")
 shop_balance=_label(sheet_content,"",17,Color("83e1eb"))
 shop_conversion_buttons.clear()
 _label(sheet_content,"Convert Gene Shards to coins",16)
 for amount in [1,5,10]:
  shop_conversion_buttons[amount]=_button(sheet_content,"",func():_confirm_conversion(amount))
 _button(sheet_content,"Premium creature pack",func():_open_packs("Shop"))
 _label(sheet_content,"Real-money purchases are disabled in this prototype.",13,Color("9bc4b1")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 _refresh_shop()

func _refresh_shop():
 shop_balance.text="Gene Shards: %d"%city.gene_shards
 var rate=city.shard_conversion_rate()
 for amount in shop_conversion_buttons:
  shop_conversion_buttons[amount].text="%d shard(s) → %s coins"%[amount,_format(rate*amount)]
  shop_conversion_buttons[amount].disabled=city.gene_shards<amount

func _confirm_conversion(amount:int):
 if sheet_kind!="shop":return
 var quote=city.shard_conversion_rate()*amount
 _open_premium_confirm("Convert Gene Shards","Receive at least %s coins. Conversion is one way and uses current Max CPS."%_format(quote),amount,0,
  func():return _premium_result(city.convert_shards(amount,quote),"Gene Shards converted into coins."),
  _open_shop)

func _open_packs(source:String="Shop"):
 _clear_sheet("packs","Premium creature pack")
 _set_sheet_geometry(Vector2(524,520))
 sheet_scroll.custom_minimum_size=Vector2(490,450)
 var odds=_label(sheet_content,"5 random cards · 10 Gene Shards\nFour draws: Common 45%, Uncommon 35%, Rare 17%, Legendary 3%.\nGuaranteed fifth: Rare 90%, Legendary 10%.\nCards are equally likely within each rarity. Duplicates allowed.",16)
 odds.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 pack_button=_button(sheet_content,"Open pack · 10 Gene Shards",func():_confirm_pack(source))
 pack_button.disabled=city.gene_shards<Model.SHARD_PACK_COST
 _button(sheet_content,"Back",func():
  if source=="Gallery":gallery_view="Creatures";_gallery_layout()
  else:_open_shop())

func _confirm_pack(source:String):
 if sheet_kind!="packs":return
 _open_premium_confirm("Open premium pack","Five random creature cards; duplicates possible. Four draws: C 45%, U 35%, R 17%, L 3%. Fifth: R 90%, L 10%.",Model.SHARD_PACK_COST,0,
  func():return city.open_premium_pack(),
  func():_open_packs(source))

func _show_pack_results(cards:Array,back:Callable):
 _clear_sheet("pack_results","Pack opened")
 for id in cards:
  var card=city.creature_catalog[id]
  _label(sheet_content,"%s · %s"%[card.name,card.rarity],16,_gallery_rarity_color(card.rarity))
 _button(sheet_content,"Back to packs",back)
 _refresh();queue_redraw()

func _reward_today()->int:
 var day=Model.reward_day(Time.get_unix_time_from_system())
 # Do not unlock a reward on a calendar day older than the saved clock watermark.
 if persistence_enabled and saves!=null and day<Model.reward_day(saves.watermark):return -1
 return day

func _reward_text(item:Dictionary,reveal:bool=false)->String:
 var parts:Array[String]=[]
 if item.coins>0 or item.get("cps_seconds",0)>0:parts.append(_format(item.coins)+" coins")
 if item.shards>0:parts.append(str(item.shards)+" Gene Shards")
 if item.card!="":
  var data=city.creature_catalog[item.card]
  parts.append(data.name if reveal or city.creature_discovered.has(item.card) else data.rarity+" creature card")
 return " + ".join(parts)

func _open_rewards(message:String=""):
 _clear_sheet("rewards","Daily rewards")
 _set_sheet_geometry(Vector2(524,704))
 sheet_scroll.custom_minimum_size=Vector2(490,630)
 reward_daily_cells.clear();reward_achievement_buttons.clear();reward_achievement_labels.clear();reward_claim_button=null
 var tabs=HBoxContainer.new();sheet_content.add_child(tabs)
 for tab in ["Daily","Achievements"]:
  var b=_button(tabs,tab,func():reward_view=tab;_open_rewards())
  b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.toggle_mode=true;b.set_pressed_no_signal(tab==reward_view)
 reward_status=_label(sheet_content,"",16,Color("bde5a2"));reward_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 reward_feedback=_label(sheet_content,message,16,Color("f2d18a"));reward_feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 reward_feedback.visible=message!=""
 if message!="":
  reward_feedback.modulate.a=0.2
  reward_feedback.create_tween().tween_property(reward_feedback,"modulate:a",1.0,0.32)
 if reward_view=="Daily":
  _label(sheet_content,"Missed days do not reset your progress.",14,Color("9bc4b1"))
  var grid=GridContainer.new();grid.columns=3;grid.add_theme_constant_override("h_separation",6);grid.add_theme_constant_override("v_separation",6);sheet_content.add_child(grid)
  for i in range(Model.Rewards.DAILY.size()):
   var panel=PanelContainer.new();panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;panel.custom_minimum_size=Vector2(146,112)
   panel.add_theme_stylebox_override("panel",_style(Color("20382f"),Color("496858")));grid.add_child(panel)
   var l=_label(panel,"",15);l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
   l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;reward_daily_cells.append(l)
  reward_claim_button=_button(sheet_content,"Claim today's reward",_claim_daily_reward)
  _label(sheet_content,"One reward per UTC calendar day. Cycle repeats after day 7.",13,Color("9bc4b1")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 else:
  var ordered=Model.Rewards.ACHIEVEMENTS.duplicate()
  ordered.sort_custom(func(a,b):return _achievement_order(a.id)<_achievement_order(b.id))
  for item in ordered:
   var row=HBoxContainer.new();sheet_content.add_child(row)
   var l=_label(row,"",15);l.size_flags_horizontal=Control.SIZE_EXPAND_FILL;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
   reward_achievement_labels[item.id]=l
   var id:String=item.id
   var b=_button(row,"Claim",func():_claim_achievement_reward(id));b.custom_minimum_size=Vector2(104,52)
   reward_achievement_buttons[id]=b
 _refresh_rewards()

func _achievement_order(id:String)->int:
 match city.achievement_status(id):
  "ready":return 0
  "locked":return 1
  _:return 2

func _refresh_rewards():
 if sheet_kind!="rewards":return
 if reward_view=="Daily":
  reward_day_shown=_reward_today();reward_count_shown=city.daily_claim_count
  var index=city.daily_reward_index()
  var available=city.daily_available(reward_day_shown)
  var rate=city.max_cps()
  reward_status.text="Cycle %d  ·  %d/7 claimed  ·  Max CPS %s"%[floori(city.daily_claim_count/7.0)+1,index,_rate_text(rate)]
  var reward=city.daily_reward(index,rate)
  var no_income=reward.get("cps_seconds",0)>0 and reward.coins<=0
  for i in range(reward_daily_cells.size()):
   var label=reward_daily_cells[i]
   var state="Claimed" if i<index else ("Ready" if available else "Tomorrow") if i==index else "Upcoming"
   label.text="Day %d\n%s\n%s"%[i+1,_reward_text(city.daily_reward(i,rate)) if i>=index else "Reward received",state]
   label.modulate=Color("bde5a2") if i==index and available else Color("9bc4b1") if i<index else Color("bac5bf")
  reward_claim_button.disabled=not available or no_income
  reward_claim_button.text=("Assign workers first" if no_income else "Claim today's reward") if available else "Clock unavailable" if reward_day_shown<0 else "Already claimed today"
 else:
  reward_status.text="%d/%d achievements claimed"%[city.achievement_claims.size(),Model.Rewards.ACHIEVEMENTS.size()]
  for id in reward_achievement_buttons:
   var item=city.achievement_data(id);var state=city.achievement_status(id)
   var progress=mini(city.achievement_progress(item.metric),int(item.target))
   reward_achievement_labels[id].text="%s  ·  %d/%d\n%s"%[item.title,progress,item.target,_reward_text(item)]
   var button=reward_achievement_buttons[id]
   button.disabled=state!="ready";button.text="Claimed" if state=="claimed" else "Claim" if state=="ready" else "Locked"

func _commit_reward(before:Dictionary,err:String,reward:Dictionary):
 if err!="":
  reward_feedback.text=err;reward_feedback.show();_refresh_rewards();return
 # Reward claim and its wallet/inventory changes checkpoint together; don't
 # show a successful claim if the write failed. No unrelated state rolls back.
 if not _save_now():
  for field in ["coins","gene_shards","daily_claim_count","daily_last_day","achievement_claims","card_claims","creature_inventory","creature_discovered"]:
   city.set(field,before[field])
  reward_feedback.text="Reward not claimed. Save failed; please retry.";reward_feedback.show()
  _refresh();queue_redraw();return
 _open_rewards("Received: "+_reward_text(reward,true));_refresh();queue_redraw()

func _claim_daily_reward():
 if sheet_kind!="rewards" or reward_view!="Daily":return
 var today=_reward_today()
 if today!=reward_day_shown:_refresh_rewards();return
 var reward=city.daily_reward(city.daily_reward_index())
 var before=SaveStore.capture(city)
 _commit_reward(before,city.claim_daily(today,reward_count_shown),reward)

func _claim_achievement_reward(id:String):
 if sheet_kind!="rewards" or reward_view!="Achievements":return
 var before=SaveStore.capture(city)
 _commit_reward(before,city.claim_achievement(id),city.achievement_data(id))

func _gallery_filter(parent:Node,items:Array)->OptionButton:
 var option=OptionButton.new();option.fit_to_longest_item=false;option.clip_text=true
 option.size_flags_horizontal=Control.SIZE_EXPAND_FILL;option.custom_minimum_size.y=40
 option.add_theme_font_size_override("font_size",14)
 for item in items:option.add_item(item)
 option.item_selected.connect(func(_i:int):_gallery_render())
 parent.add_child(option);return option

func _gallery_value(option:OptionButton)->String:
 return option.get_item_text(option.selected) if is_instance_valid(option) and option.selected>=0 else ""

func _open_gallery():
 gallery_view="Professions";_gallery_layout()

func _gallery_layout():
 _clear_sheet("gallery","Gallery")
 _set_sheet_geometry(Vector2(524,744))
 sheet_scroll.custom_minimum_size=Vector2(490,670)
 gallery_tabs.clear();gallery_cards.clear();gallery_exchange_buttons.clear()
 gallery_exchange_token="";gallery_confirm=null;gallery_back=null;gallery_status=null;gallery_category=null;gallery_rarity=null;gallery_sort=null;gallery_search=null
 var tabs=HBoxContainer.new();sheet_content.add_child(tabs)
 for name in ["Professions","Creatures","Exchanges"]:
  var tab=_button(tabs,name,func():_gallery_switch(name))
  tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tab.toggle_mode=true;tab.set_pressed_no_signal(name==gallery_view)
  gallery_tabs[name]=tab
 gallery_progress=_label(sheet_content,"",18,Color("bde5a2"))
 if gallery_view!="Exchanges":
  gallery_search=LineEdit.new();gallery_search.placeholder_text="Search discovered names";gallery_search.custom_minimum_size.y=40
  gallery_search.text_changed.connect(func(_query:String):_gallery_render());sheet_content.add_child(gallery_search)
  var filters=HBoxContainer.new();sheet_content.add_child(filters)
  var states=["All","Discovered","Undiscovered"]
  if gallery_view=="Creatures":states.append("Owned")
  gallery_status=_gallery_filter(filters,states)
  if gallery_view=="Professions":gallery_category=_gallery_filter(filters,["All categories"]+city.splice_categories())
  else:
   gallery_category=_gallery_filter(filters,["All habitats","Garden","Neighborhood","Wetland","Technological"])
   var row=HBoxContainer.new();sheet_content.add_child(row)
   gallery_rarity=_gallery_filter(row,["All rarities","Common","Uncommon","Rare","Legendary"])
   gallery_sort=_gallery_filter(row,["ID","Rarity","Quantity"])
   var entries=HBoxContainer.new();sheet_content.add_child(entries)
   gallery_survey_button=_button(entries,"Wildlife surveys",_open_surveys)
   var packs=_button(entries,"Mystery packs",func():_open_packs("Gallery"))
   gallery_survey_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;packs.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 gallery_body=VBoxContainer.new();gallery_body.add_theme_constant_override("separation",6);sheet_content.add_child(gallery_body)
 _gallery_render()

func _gallery_switch(name:String):
 gallery_view=name;_gallery_layout()

func _gallery_clear_body():
 for node in gallery_body.get_children():gallery_body.remove_child(node);node.queue_free()
 gallery_cards.clear();gallery_exchange_buttons.clear();gallery_confirm=null;gallery_back=null;gallery_exchange_token=""

func _gallery_status_matches(discovered:bool,owned:int=0)->bool:
 var value=_gallery_value(gallery_status)
 return (value!="Discovered" or discovered) and (value!="Undiscovered" or not discovered) and (value!="Owned" or owned>0)

func _gallery_rarity_color(rarity:String)->Color:
 return Color({"Common":"b9c5b8","Uncommon":"bde5a2","Rare":"8bd1ff","Legendary":"ffd779"}.get(rarity,"b9c5b8"))

func _gallery_tile(id:String,caption:String,discovered:bool,color:Color,callback:Callable):
 var tile=_button(gallery_grid,caption,callback)
 tile.custom_minimum_size=Vector2(146,105);tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 tile.icon=tenant_icon if gallery_view=="Professions" else creature_icon
 tile.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER;tile.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
 tile.add_theme_constant_override("icon_max_width",36);tile.add_theme_font_size_override("font_size",13)
 tile.clip_text=true;tile.modulate=color if discovered else Color("788681");tile.tooltip_text=caption
 gallery_cards[id]=tile

func _gallery_render():
 gallery_known_count=city.known.size();gallery_profession_detail_id=""
 if sheet_kind!="gallery" or not is_instance_valid(gallery_body):return
 _gallery_clear_body()
 if gallery_view=="Exchanges":_gallery_exchanges();return
 gallery_grid=GridContainer.new();gallery_grid.columns=3;gallery_grid.add_theme_constant_override("h_separation",6);gallery_grid.add_theme_constant_override("v_separation",6);gallery_body.add_child(gallery_grid)
 var query=gallery_search.text.strip_edges().to_lower()
 var category=_gallery_value(gallery_category)
 if gallery_view=="Professions":
  gallery_progress.text="Professions  %d/%d"%[city.known.size(),city.profession_records.size()]
  var ids=city.profession_records.keys();ids.sort()
  for id in ids:
   var data=city.profession_records[id];var known=city.known.has(data.job);var kind=city.profession_category(data.job)
   if not _gallery_status_matches(known) or (category!="All categories" and kind!=category):continue
   if query!="" and (not known or not data.job.to_lower().contains(query)):continue
   var text="%s\n%s ×%d"%[data.job,kind,city.profession_stats(data.job).count] if known else "???\n"+kind
   _gallery_tile(id,text,known,Color.WHITE,func():_gallery_profession_detail(id))
 else:
  gallery_progress.text="Creatures  %d/%d  •  Copies %d"%[city.creature_discovered.size(),city.creature_catalog.size(),city.collection_total()]
  var ids=city.creature_catalog.keys();ids.sort()
  var sort=_gallery_value(gallery_sort)
  if sort=="Quantity":ids.sort_custom(func(a,b):return city.card_quantity(a)>city.card_quantity(b) if city.card_quantity(a)!=city.card_quantity(b) else a<b)
  if sort=="Rarity":
   var rarities=["Common","Uncommon","Rare","Legendary"]
   ids.sort_custom(func(a,b):return rarities.find(city.creature_catalog[a].rarity)>rarities.find(city.creature_catalog[b].rarity) if city.creature_catalog[a].rarity!=city.creature_catalog[b].rarity else a<b)
  for id in ids:
   var data=city.creature_catalog[id];var known=city.creature_discovered.has(id);var qty=city.card_quantity(id)
   if not _gallery_status_matches(known,qty) or (category!="All habitats" and data.habitat!=category):continue
   if _gallery_value(gallery_rarity)!="All rarities" and _gallery_value(gallery_rarity)!=data.rarity:continue
   if query!="" and (not known or not data.name.to_lower().contains(query)):continue
   var text="%s%s\n%s · ×%d"%[data.name," • NEW" if not gallery_seen.has(id) else "",data.rarity,qty] if known else "???\n"+data.habitat
   _gallery_tile(id,text,known,_gallery_rarity_color(data.rarity),func():_gallery_creature_detail(id))
 if gallery_cards.is_empty():_label(gallery_body,"No matching entries.",15)

func _gallery_detail_heading(title:String):
 _gallery_clear_body();_label(gallery_body,title,22,Color("bde5a2"))

func _gallery_detail_text(value:String):
 var label=_label(gallery_body,value,16);label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func _gallery_detail_back():
 gallery_back=_button(gallery_body,"Back to collection",_gallery_render)

func _gallery_profession_detail(id:String):
 if not city.profession_records.has(id):return
 gallery_profession_detail_id=id;gallery_known_count=city.known.size()
 var data=city.profession_records[id];var known=city.known.has(data.job)
 _gallery_detail_heading(data.job if known else "Undiscovered profession")
 _gallery_detail_text(id+" · "+city.profession_category(data.job))
 if known:
  var stats=city.profession_stats(data.job)
  _gallery_detail_text("Formula: "+data.a+" + "+data.b)
  _gallery_detail_text("Splicing time: "+_lab_time(city.splice_seconds(data.job)))
  _gallery_detail_text("Clones: %d · Employed: %d · Unemployed: %d"%[stats.count,stats.employed,stats.unemployed])
  _gallery_detail_text("Compatible workplaces:")
  var jobs=city.profession_workplaces(data.job)
  if jobs.is_empty():_gallery_detail_text("No playable workplace yet.")
  for job in jobs:_gallery_detail_text("%s · %d slot(s) · %s coins/s"%[job.name,job.count,job.rate])
  _button(gallery_body,"Go to Genesis Lab",func():
   for i in range(city.buildings.size()):
    if city.buildings[i].kind=="Genesis Lab":_open_lab(i);return
  )
 else:_gallery_detail_text("Discover this profession through splicing.")
 _gallery_detail_back()

func _gallery_creature_detail(id:String):
 gallery_profession_detail_id=""
 if not city.creature_catalog.has(id):return
 var data=city.creature_catalog[id];var known=city.creature_discovered.has(id)
 _gallery_detail_heading(data.name if known else "Undiscovered creature")
 _gallery_detail_text(id+" · "+data.habitat+" · "+data.rarity)
 _gallery_detail_text("Habitat clue: "+data.clue+" · Population "+str(int(data.population)))
 _gallery_detail_text("Survey duration: "+_lab_time(data.seconds))
 if known:
  gallery_seen[id]=true;_save_now()
  _gallery_detail_text(data.lore)
  _gallery_detail_text("Discovered: "+str(city.creature_discovered[id])+" · Copies: "+str(city.card_quantity(id)))
  var sets:Array=[]
  for eid in city.exchange_catalog:
   if city.exchange_catalog[eid].requires.has(id):sets.append(city.exchange_catalog[eid].name)
  _gallery_detail_text("Exchange sets: "+", ".join(sets))
 _gallery_detail_back()

func _open_surveys():
 _clear_sheet("surveys","Wildlife Surveys")
 _set_sheet_geometry(Vector2(524,744))
 sheet_scroll.custom_minimum_size=Vector2(490,670)
 survey_buttons.clear();survey_rows.clear();survey_cancel_pending=false
 survey_progress=_label(sheet_content,"",19,Color("bde5a2"));survey_progress.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var actions=HBoxContainer.new();sheet_content.add_child(actions)
 survey_claim_button=_button(actions,"Claim card",_claim_active_survey);survey_claim_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 survey_cancel_button=_button(actions,"Cancel survey",_cancel_active_survey);survey_cancel_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 survey_back_button=_button(sheet_content,"Back to Creatures",func():gallery_view="Creatures";_gallery_layout())
 var ids=city.creature_catalog.keys();ids.sort()
 ids.sort_custom(func(a,b):
  var ready_a=city.survey_requirements(a).is_empty();var ready_b=city.survey_requirements(b).is_empty()
  return ready_a if ready_a!=ready_b else a<b
 )
 for id in ids:
  var data=city.creature_catalog[id]
  var row=VBoxContainer.new();row.add_theme_constant_override("separation",3);sheet_content.add_child(row)
  var name=_label(row,"",17,Color("e9f4eb"));name.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  var requirements=_label(row,"",14,Color("b0cec0"));requirements.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  var button=_button(row,"",func():_start_survey(id))
  survey_rows[id]={"name":name,"requirements":requirements};survey_buttons[id]=button
  sheet_content.add_child(HSeparator.new())
 _refresh_surveys();queue_redraw()

func _refresh_surveys():
 if sheet_kind!="surveys" or not is_instance_valid(survey_progress):return
 var state=city.survey_state()
 survey_claim_button.visible=state=="ready"
 survey_cancel_button.visible=state in ["running","paused"]
 survey_cancel_button.text="Confirm cancel (no reward)" if survey_cancel_pending else "Cancel survey"
 if state=="idle":
  survey_progress.text="Choose one free survey" if city.completed_building("Farm") else "Locked · Complete Farm"
 else:
  var id:String=city.active_survey.id;var data=city.creature_catalog[id]
  var name=data.name if city.creature_discovered.has(id) else data.habitat+" survey "+id
  if state=="ready":survey_progress.text=name+" · Ready to claim"
  elif state=="paused":survey_progress.text=name+" · Paused "+_lab_time(city.active_survey.remaining)+"\n"+", ".join(city.survey_requirements(id))
  else:survey_progress.text=name+" · "+_lab_time(city.active_survey.remaining)
 for id in survey_rows:
  var data=city.creature_catalog[id]
  var name=data.name if city.creature_discovered.has(id) else id+" · ???"
  survey_rows[id].name.text=name+" · "+data.habitat+" · "+data.rarity
  var unmet=city.survey_requirements(id)
  survey_rows[id].requirements.text="%s · Population %d · %s%s"%[data.clue,data.population,_lab_time(data.seconds),"\n"+", ".join(unmet) if not unmet.is_empty() else ""]
  var btn:Button=survey_buttons[id]
  btn.disabled=city.survey_start_error(id)!=""
  btn.text="In progress" if not city.active_survey.is_empty() and city.active_survey.id==id and state!="ready" else ("Ready to claim" if not city.active_survey.is_empty() and city.active_survey.id==id else "Start free survey" if not btn.disabled else "Unavailable")
  survey_rows[id].name.modulate=Color("bde5a2") if unmet.is_empty() else Color("a0aba4")

func _start_survey(id:String):
 if sheet_kind!="surveys":return
 var err=city.start_survey(id)
 survey_cancel_pending=false;_say("Survey started." if err=="" else err)

func _claim_active_survey():
 if sheet_kind!="surveys" or city.active_survey.is_empty():return
 var id:String=city.active_survey.id
 var err=city.claim_survey(int(city.active_survey.serial))
 survey_cancel_pending=false
 _say("Card acquired: "+city.creature_catalog[id].name if err=="" else err)

func _cancel_active_survey():
 if sheet_kind!="surveys" or city.active_survey.is_empty():return
 if not survey_cancel_pending:
  survey_cancel_pending=true;_refresh_surveys();return
 var err=city.cancel_survey(int(city.active_survey.serial))
 survey_cancel_pending=false
 _say("Survey cancelled." if err=="" else err)

func _gallery_unavailable(message:String):
 _gallery_detail_heading("Collection activities");_gallery_detail_text(message);_gallery_detail_back()

func _gallery_exchanges():
 gallery_progress.text="Exchanges  •  Trial rewards"
 var ids=city.exchange_catalog.keys();ids.sort()
 ids.sort_custom(func(a,b):return city.exchange_error(a)=="" if (city.exchange_error(a)=="")!=(city.exchange_error(b)=="") else a<b)
 for id in ids:
  var data=city.exchange_catalog[id];var ready=city.exchange_error(id)==""
  var tile=VBoxContainer.new();gallery_body.add_child(tile)
  _label(tile,data.name+"  ·  "+("Ready" if ready else "Incomplete"),17,Color("bde5a2") if ready else Color("a0aba4"))
  for card in data.requires:
   var card_name=city.creature_catalog[card].name if city.creature_discovered.has(card) else card+" ???"
   _label(tile,"%s  %d/%d"%[card_name,city.card_quantity(card),data.requires[card]],14)
  var btn=_button(tile,"Exchange for "+_format(int(data.reward))+" coins",func():_gallery_exchange_confirm(id))
  btn.disabled=not ready;gallery_exchange_buttons[id]=btn
  if city.exchange_history.has(id):_label(tile,"Redeemed ×"+str(city.exchange_history[id]),13,Color("b0cec0"))
  gallery_body.add_child(HSeparator.new())

func _gallery_exchange_confirm(id:String):
 if city.exchange_error(id)!="":return
 var data=city.exchange_catalog[id]
 _gallery_detail_heading("Confirm "+data.name)
 for card in data.requires:
  _gallery_detail_text("%s: spend %d · remaining %d"%[city.creature_catalog[card].name,data.requires[card],city.card_quantity(card)-int(data.requires[card])])
 _gallery_detail_text("Reward: "+_format(int(data.reward))+" coins")
 gallery_exchange_serial+=1
 var token="gallery-%d"%gallery_exchange_serial
 gallery_exchange_token=token
 gallery_confirm=_button(gallery_body,"Confirm exchange",func():
  if sheet_kind!="gallery" or gallery_exchange_token!=token:return
  gallery_exchange_token=""
  var err=city.redeem_exchange(id,token)
  _gallery_render();_say("Exchange complete." if err=="" else err)
 )
 _gallery_detail_back()

func _open_test():
 _clear_sheet("test","Prototype controls")
 if save_warning!="":
  var warning=_label(sheet_content,save_warning,15,Color("f2d18a"));warning.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 _button(sheet_content,"Toggle 1× / 10× speed",func():speed=10.0 if speed==1.0 else 1.0;_say("Simulation speed: %d×"%int(speed)))
 _button(sheet_content,"Save now",func():_say("City saved." if _save_now() else "Could not save city."))
 _button(sheet_content,"Reset test city",_open_reset_confirm)
 _button(sheet_content,"Reset map view",func():zoom=0.49;origin=size/2.0-Vector2(0,175);_close_sheet())
 _button(sheet_content,"Test only: grant sample creature cards",func():
  gallery_debug_serial+=1
  city.grant_card("C001","debug-%d-a"%gallery_debug_serial,2)
  city.grant_card("C002","debug-%d-b"%gallery_debug_serial,2)
  _say("Test cards granted. Not a gameplay acquisition source.")
 )

func _open_lab(i:int):
 selected=i
 _clear_sheet("lab","Genesis Lab")
 _set_sheet_geometry(Vector2(400,180))
 sheet_scroll.custom_minimum_size=Vector2(366,110)
 var slots=HBoxContainer.new();slots.add_theme_constant_override("separation",7);sheet_content.add_child(slots)
 for n in range(3):
  var capsule=_button(slots,"",func():_select_lab_capsule(n))
  capsule.custom_minimum_size=Vector2(0,104);capsule.size_flags_horizontal=Control.SIZE_EXPAND_FILL;capsule.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  capsule.icon=tenant_icon;capsule.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
  capsule.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP;capsule.add_theme_constant_override("icon_max_width",36)
  capsule.add_theme_font_size_override("font_size",14)
  lab_capsules.append(capsule)
 _refresh();queue_redraw()

func _open_lab_splice(slot:int):
 if sheet_kind!="lab" or not city.lab_slot_ready(slot):return
 var i=selected
 if i<0 or i>=city.buildings.size() or city.buildings[i].kind!="Genesis Lab":return
 _clear_sheet("lab_splice","Splicing Table")
 selected=i;lab_selected_slot=slot
 _set_sheet_geometry(Vector2(400,636))
 sheet_scroll.custom_minimum_size=Vector2(366,564)
 lab_housing=_label(sheet_content,"",15,Color("d0e3d6"))
 lab_splice_view=VBoxContainer.new();sheet_content.add_child(lab_splice_view)
 var genes=HBoxContainer.new();genes.add_theme_constant_override("separation",6);lab_splice_view.add_child(genes)
 var left=VBoxContainer.new();left.size_flags_horizontal=Control.SIZE_EXPAND_FILL;genes.add_child(left)
 _label(left,"Gene A",13,Color("b0cec0"));gene_a=_create_lab_picker(left,0)
 _label(genes,"+",20,Color("83e1eb"))
 var right=VBoxContainer.new();right.size_flags_horizontal=Control.SIZE_EXPAND_FILL;genes.add_child(right)
 _label(right,"Gene B",13,Color("b0cec0"));gene_b=_create_lab_picker(right,1)
 _label(lab_splice_view,"Bright: new discovery  •  Dim: no new discovery",13,Color("b0cec0"))
 var preview_group=VBoxContainer.new();preview_group.custom_minimum_size.y=54;preview_group.alignment=BoxContainer.ALIGNMENT_CENTER;preview_group.add_theme_constant_override("separation",0);lab_splice_view.add_child(preview_group)
 lab_preview=_label(preview_group,"",24);lab_preview.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;lab_preview.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 lab_preview_status=_label(preview_group,"",13,Color("b0cec0"));lab_preview_status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;lab_preview_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 lab_action=_button(lab_splice_view,"Splice • 1 ready clone",_splice)
 lab_notice=_label(sheet_content,"",14,Color("f2d18a"));lab_notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;lab_notice.custom_minimum_size.y=38
 lab_result=_label(sheet_content,"",15,Color("bde5a2"));lab_result.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 lab_back=_button(sheet_content,"Back to clone slots",func():_open_lab(selected))
 lab_known_count=city.known.size();_refresh();queue_redraw()

func _create_lab_picker(parent:Node,index:int)->PanelContainer:
 var panel=PanelContainer.new()
 panel.custom_minimum_size=Vector2(150,240);panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var style=_style(Color("182f29"),Color("55766a"));style.content_margin_left=4;style.content_margin_right=4
 panel.add_theme_stylebox_override("panel",style);parent.add_child(panel)
 var content=VBoxContainer.new();content.add_theme_constant_override("separation",4);panel.add_child(content)
 var back=_button(content,"‹ Categories",func():_lab_picker_back(index))
 back.add_theme_font_size_override("font_size",12);back.custom_minimum_size.y=32
 var scroll=ScrollContainer.new();scroll.custom_minimum_size.y=190;scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;content.add_child(scroll)
 var rows=VBoxContainer.new();rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL;rows.add_theme_constant_override("separation",4);scroll.add_child(rows)
 lab_pickers.append({"panel":panel,"back":back,"scroll":scroll,"rows":rows,"category":"","selected":"","buttons":{}})
 _render_lab_picker(index)
 return panel

func _lab_selected_gene(index:int)->String:
 return lab_pickers[index].selected if index>=0 and index<lab_pickers.size() else ""

func _lab_picker_back(index:int):
 if sheet_kind!="lab_splice" or index>=lab_pickers.size():return
 lab_pickers[index].category="";lab_pickers[index].selected=""
 _render_lab_picker(index);_refresh_lab()

func _lab_picker_category(index:int,category:String):
 if sheet_kind!="lab_splice" or not city.splice_categories().has(category):return
 lab_pickers[index].category=category;lab_pickers[index].selected=""
 _render_lab_picker(index);_refresh_lab()

func _lab_picker_choose(index:int,job:String):
 if sheet_kind!="lab_splice" or not city.known.has(job) or city.profession_category(job)!=lab_pickers[index].category:return
 lab_pickers[index].selected=job
 _refresh_lab()

func _render_lab_picker(index:int):
 var picker=lab_pickers[index]
 for child in picker.rows.get_children():picker.rows.remove_child(child);child.queue_free()
 picker.buttons.clear();picker.scroll.scroll_vertical=0
 picker.back.visible=picker.category!=""
 var entries:Array=city.splice_categories() if picker.category=="" else city.splice_category_jobs(picker.category)
 if entries.is_empty():
  var message=_label(picker.rows,"No discovered professions",13,Color("919e96"));message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 for item in entries:
  var button=_button(picker.rows,item,func():_lab_picker_category(index,item) if picker.category=="" else _lab_picker_choose(index,item))
  button.custom_minimum_size.y=36;button.clip_text=true;button.tooltip_text=item;button.add_theme_font_size_override("font_size",13)
  picker.buttons[item]=button
 _update_lab_hints()

func _update_lab_hints():
 # Both selectors always use the same discovered-gene availability. The
 # selected pair is validated separately by splice_preview and splice.
 for index in range(lab_pickers.size()):
  var picker=lab_pickers[index]
  var bright:Array=[]
  var dark:Array=[]
  for item in picker.buttons:
   var available=city.splice_category_discovery_available(item) if picker.category=="" else city.splice_discovery_available(item)
   var button:Button=picker.buttons[item]
   button.modulate=Color("bde5a2") if available else Color("788681")
   var chosen=picker.category!="" and picker.selected==item
   button.accessibility_name=item+(" — selected" if chosen else "")+(" — new discovery possible" if available else " — no new discovery")
   if button.get_meta("gene_selected",false)!=chosen:
    button.set_meta("gene_selected",chosen)
    for state in ["normal","hover","pressed"]:
     var fill=Color("28433b") if state=="normal" else Color("35554a") if state=="hover" else Color("456d58")
     var border=Color("ffe19c") if chosen else Color("496858") if state=="normal" else Color("88aa86") if state=="hover" else Color("c4dcb0")
     var style=_style(fill,border)
     style.set_border_width_all(2 if chosen else 1)
     button.add_theme_stylebox_override(state,style)
   if available:bright.append(item)
   else:dark.append(item)
  # Keep the same button nodes and reorder only when necessary, so routine
  # countdown refreshes never reset scrolling or interrupt selection.
  bright.sort();dark.sort()
  var ordered=bright+dark
  var changed=false
  for n in range(ordered.size()):
   var button:Button=picker.buttons[ordered[n]]
   if button.get_index()!=n:
    picker.rows.move_child(button,n)
    changed=true
  if changed:picker.scroll.scroll_vertical=0

func _lab_time(seconds:float)->String:
 var total=ceili(maxf(0.0,seconds))
 return "%d:%02d:%02d"%[total/3600,(total%3600)/60,total%60] if total>=3600 else "%02d:%02d"%[total/60,total%60]

func _lab_map_label()->String:
 return "Genesis Lab · %d/3 ready"%city.ready_count+(" · %d awaiting home"%city.lab_waiting_count() if city.lab_waiting_count()>0 else "")+(" · %d splicing"%city.pending_splices.size() if not city.pending_splices.is_empty() else "")+(" · Paused" if city.phenomenon_is("genetic_instability") else "")

func _refresh_lab():
 if sheet_kind=="lab":
  var states=city.lab_slots()
  for i in range(lab_capsules.size()):
   var state=states[i]
   var capsule=lab_capsules[i]
   var ready=state.status=="ready";var splicing=state.status=="splicing";var growing=state.status=="growing";var housing=state.status=="housing"
   capsule.text="Ready" if ready else ("Splicing\n"+_lab_time(city.pending_splices[state.index].remaining) if splicing else (("Paused\n" if city.phenomenon_is("genetic_instability") else "Growing\n")+_lab_time(city.remaining) if growing else "Empty"))
   if housing:capsule.text=city.clones[state.clone].job+"\nAssign home"
   capsule.disabled=not ready and not splicing and not housing
   capsule.tooltip_text="Finish for %d Gene Shard(s)"%city.shard_skip_cost(city.pending_splices[state.index].remaining) if splicing else ("Choose a vacant home" if housing else "")
   capsule.modulate=Color("bde5a2") if ready or housing else Color("f2d18a") if splicing else Color("83e1eb") if growing else Color("919e96")
   capsule.accessibility_name="Clone slot %d: %s"%[i+1,capsule.text]
   capsule.clip_text=true
  return
 if sheet_kind!="lab_splice":return
 lab_housing.text="Housing %d/%d  •  Professions %d/%d"%[city.clones.size()+city.pending_splices.size(),city.housing(),city.known.size(),city.profession_records.size()]
 if lab_known_count!=city.known.size():
  lab_known_count=city.known.size()
  for i in range(lab_pickers.size()):_render_lab_picker(i)
 _update_lab_hints()
 var a=_lab_selected_gene(0);var b=_lab_selected_gene(1)
 var preview=city.splice_preview(a,b)
 if a=="" or b=="":preview={"status":"unselected","job":"","error":"Select two professions."}
 var has_result=preview.status in ["new","known"]
 lab_preview.add_theme_font_size_override("font_size",24 if has_result else 17)
 lab_preview_status.visible=has_result
 lab_preview_status.text="Undiscovered Profession" if preview.status=="new" else ("Discovered" if city.reproduction_unlocked else "Discovered • reproduction locked") if preview.status=="known" else ""
 if preview.status=="unselected":lab_preview.text="Select two professions"
 elif preview.status=="new":lab_preview.text="???"
 elif preview.status=="known":lab_preview.text=preview.job
 else:lab_preview.text="No compatible combination"
 lab_action.disabled=preview.error!="" or not _valid_lab_selection()
 lab_action.text="Splice • "+_lab_time(preview.seconds) if preview.has("seconds") else "Splice • 1 ready clone"
 lab_notice.text=preview.error
 if lab_notice.text=="":lab_notice.text="A bed stays reserved until you assign the finished clone to a home."

func _valid_lab_selection()->bool:
 return sheet_kind=="lab_splice" and city.lab_slot_ready(lab_selected_slot)

func _finish_lab_action(result:String,before:int):
 if city.ready_count<before:
  _open_lab(selected)
 else:
  lab_result.text=result
 _say(result)

func _splice():
 if not _valid_lab_selection():return
 var before=city.ready_count
 var r=city.splice(_lab_selected_gene(0),_lab_selected_gene(1),lab_selected_slot)
 _finish_lab_action(r,before)
func _save_meta()->Dictionary:
 return {"seen":gallery_seen,"exchange_serial":gallery_exchange_serial,"debug_serial":gallery_debug_serial}

func _save_now()->bool:
 if not persistence_enabled:return true
 if saves==null or saves.blocked:return false
 save_elapsed=0.0
 var ok=saves.write(city,_save_meta(),Time.get_unix_time_from_system())
 if not ok:save_warning="Save failed. Progress may not be retained."
 else:save_warning=""
 return ok

func _load_saved_city():
 saves=SaveStore.new(save_directory)
 var result=saves.load_city(Time.get_unix_time_from_system())
 match result.status:
  "new":
   if not _save_now():toast.text=save_warning
  "loaded","recovered","write_failed":
   city=result.city;gallery_seen=result.meta.seen
   gallery_exchange_serial=result.meta.exchange_serial;gallery_debug_serial=result.meta.debug_serial
   if result.status=="write_failed":
    save_warning="Save failed; offline rewards not applied. Progress is not being saved."
    toast.text=save_warning
   else:
    save_warning=""
    if result.status=="recovered" or result.elapsed>=5:_open_offline_summary(result)
  _:
   save_warning="Save unavailable or unsupported. Original files preserved; test city will not autosave."
   toast.text=save_warning

func _open_offline_summary(result:Dictionary):
 _clear_sheet("offline","Welcome back")
 info=_label(sheet_content,"Away: "+_lab_time(result.elapsed)+"\nOffline coins: +"+_format(floori(result.earned))+"\nNew ready blanks: "+str(result.blanks)+"\nWildlife survey: "+city.survey_state().capitalize(),18)
 if result.status=="recovered":_label(sheet_content,"Recovered previous valid save.",15,Color("f2d18a"))
 offline_continue=_button(sheet_content,"Continue",_close_sheet)

func _open_reset_confirm():
 _clear_sheet("reset_confirm","Reset test city?")
 info=_label(sheet_content,"This permanently replaces your saved city. All current progress will be lost.",18)
 info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 reset_confirm_button=_button(sheet_content,"Confirm reset",_reset_city)
 _button(sheet_content,"Cancel",_open_test)

func _reset_city():
 var fresh=Model.new()
 if persistence_enabled and not saves.reset_files(fresh,{"seen":{},"exchange_serial":0,"debug_serial":0},Time.get_unix_time_from_system()):
  save_warning="Reset could not be fully saved. Restart to check recovered progress."
  toast.text=save_warning;return
 city=fresh;gallery_seen.clear();gallery_exchange_serial=0;gallery_debug_serial=0
 speed=1.0;save_warning="";_close_sheet();_say("City reset.")

func _notification(what):
 if not persistence_enabled or not is_node_ready() or saves==null:return
 if what==NOTIFICATION_WM_CLOSE_REQUEST:
  if not suspended:_save_now()
 elif what==NOTIFICATION_APPLICATION_PAUSED:
  if not suspended:
   pause_timestamp=Time.get_unix_time_from_system()
   pause_saved=_save_now()
   suspended=true
 elif what==NOTIFICATION_APPLICATION_RESUMED and suspended:
  suspended=false
  if saves.blocked:return
  if pause_saved:
   _close_sheet();_load_saved_city();_refresh();queue_redraw()
  else:
   # Never reload an older snapshot over unsaved in-memory play.
   var now=Time.get_unix_time_from_system()
   var candidate=SaveStore.restore(SaveStore.capture(city))
   if candidate!=null:
    var elapsed=maxf(0.0,now-maxf(pause_timestamp,saves.watermark))
    var earned=candidate.advance_offline(elapsed)
    if saves.write(candidate,_save_meta(),now):
     var blanks=candidate.ready_count-city.ready_count
     city=candidate;save_warning="";_close_sheet()
     if elapsed>=5:_open_offline_summary({"status":"loaded","elapsed":elapsed,"earned":earned,"blanks":blanks})
    else:save_warning="Save failed. Unsaved city retained; offline rewards not applied.";toast.text=save_warning
   _refresh();queue_redraw()

func _say(t:String):
 _save_now()
 toast.text=save_warning if save_warning!="" else (t if t!="" else "Done.")
 _refresh();queue_redraw()
func _format(n:int)->String:
 var s=str(n);var result=""
 for i in range(s.length()):
  if i>0 and (s.length()-i)%3==0:result+=","
  result+=s[i]
 return result
func _process(delta):
 if suspended:return
 var maintenance_before=city.maintenance_revision
 var phenomenon_before=city.phenomenon_revision;var started_before=city.phenomenon_started
 var clones_before=city.clones.size();var known_before=city.known.size();var services_before=city.clone_service_revision
 city.advance(delta*speed);city.advance_energize(delta);tick+=delta
 if city.clone_service_revision!=services_before:
  # Clone indices changed; invalidate open tenant/worker picker callbacks.
  _close_sheet();_say("Clone treatment completed.")
 if city.clones.size()>clones_before:
  _save_now()
  toast.text=("Discovered " if city.known.size()>known_before else "Produced ")+city.clones.back().job+"! Assign a home." if city.clones.size()==clones_before+1 else "%d splices completed."%(city.clones.size()-clones_before)
  if save_warning!="":toast.text=save_warning
  if sheet_kind=="residential":_populate_resident_cards()
  if sheet_kind=="gallery" and gallery_view=="Professions":
   if gallery_profession_detail_id!="":_gallery_profession_detail(gallery_profession_detail_id)
   else:_gallery_render()
 if city.phenomenon_started!=started_before:_show_phenomenon(city.latest_phenomenon_event)
 if city.maintenance_revision!=maintenance_before or city.phenomenon_revision!=phenomenon_before:_save_now()
 save_elapsed+=delta
 if persistence_enabled and save_elapsed>=5.0 and not saves.blocked:
  if not _save_now():toast.text=save_warning
 if tick>=0.2:tick=0;_refresh();queue_redraw()
func _refresh():
 _refresh_phenomenon()
 shards_label.text="Shards  "+_format(city.gene_shards)
 professions_label.text="Professions  %d/%d"%[city.known.size(),city.profession_records.size()]
 coins_label.text="Coins  "+_format(floori(city.coins))
 happiness_label.text="Happiness  %d/%d"%[mini(city.placed_happiness(),city.happiness_cap()),city.happiness_cap()]
 happiness_label.tooltip_text="Placed happiness: %d · Discount: %.2f%%"%[city.placed_happiness(),city.happiness_discount()*100]
 tiles_button.text="Tiles  %d/%d"%[city.tile_used(),city.capacity]
 ready_label.text="Clones %d/%d  •  Ready %d/3  •  %s"%[city.clones.size(),city.housing(),city.ready_count,("%d await home"%city.lab_waiting_count()) if city.lab_waiting_count()>0 else ("Full" if city.ready_count==3 else ("%d splicing"%city.pending_splices.size() if not city.pending_splices.is_empty() else "%ds"%ceili(city.remaining)))]
 shuttle_button.accessibility_name="Shuttle %d/%d passengers"%[city.shuttle_passengers().size(),Model.SHUTTLE_CAPACITY]
 shuttle_button.modulate=Color("ffe19c") if not city.shuttle_passengers().is_empty() else Color.WHITE
 if is_instance_valid(tenant_detail) and tenant_detail.visible:_refresh_tenant_detail()
 if is_instance_valid(vacancy_panel) and vacancy_panel.visible:_refresh_vacancies()
 if sheet_kind=="build":_refresh_build_cards()
 if sheet_kind=="gallery" and gallery_view=="Professions" and gallery_known_count!=city.known.size():
  if gallery_profession_detail_id!="":_gallery_profession_detail(gallery_profession_detail_id)
  else:_gallery_render()
 if Model.SPECS.has(mode) and blueprint_selected:
  confirmation.disabled=_preview_error()!=""
  rotate_button.disabled=relocating_workplace>=0 and city.workplace_issue_error(relocating_workplace)!=""
 if sheet_kind=="worker_picker":
  var issue=city.workplace_issue_error(selected)
  for j in employee_choices:
   employee_choices[j].disabled=issue!=""
   employee_choices[j].tooltip_text=issue
 if sheet_kind=="workplace_sale" and is_instance_valid(workplace_sale_confirm):
  workplace_sale_confirm.disabled=city.workplace_sale_error(selected)!=""
  workplace_sale_confirm.tooltip_text=city.workplace_sale_error(selected)
 if sheet_kind in ["residential","residence_removal"]:_refresh_residence();return
 if sheet_kind=="workplace":_refresh_workplace();return
 if sheet_kind=="surveys":_refresh_surveys();return
 if sheet_kind=="rewards":_refresh_rewards();return
 if sheet_kind=="shop":_refresh_shop();return
 if sheet_kind=="packs":pack_button.disabled=city.gene_shards<Model.SHARD_PACK_COST;return
 if sheet_kind in ["lab","lab_splice"]:_refresh_lab();return
 if not is_instance_valid(info):return
 if sheet_kind=="expansion":
  info.text="%d → %d deployable tiles | %s coins\nHappiness discount: %.2f%%\nGrid already open in every direction."%[city.capacity,city.capacity+10,_format(city.expansion_price()),city.happiness_discount()*100] if city.expansion_available() else "Prototype capacity limit reached."
  info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  expansion_button.disabled=not city.expansion_available() or city.coins<city.expansion_price()
  expansion_button.text="Purchase +10 deployable tiles" if city.expansion_available() else "Capacity limit reached"
  shard_expansion_button.text="%s coins + 10 shards (40%% off)"%_format(city.shard_expansion_price())
  shard_expansion_button.disabled=not city.expansion_available() or city.gene_shards<Model.SHARD_EXPANSION_COST or city.coins<city.shard_expansion_price()
 elif sheet_kind=="decoration" and city.is_decoration(selected):
  var spec=Model.SPECS[city.buildings[selected].kind]
  info.text="+%d happiness · %d tile(s)\nCity discount: %.2f%%"%[spec.happiness,spec.size.x*spec.size.y,city.happiness_discount()*100]

func center(p:Vector2i)->Vector2:
 return origin+Vector2(64*(p.x-p.y),32*(p.x+p.y))*zoom

func tile_at(pos:Vector2)->Vector2i:
 var q=(pos-origin)/zoom
 return Vector2i(roundi(q.x/128.0+q.y/64.0),roundi(-q.x/128.0+q.y/64.0))

func diamond(c:Vector2)->PackedVector2Array:
 return PackedVector2Array([c+Vector2(0,-32)*zoom,c+Vector2(64,0)*zoom,c+Vector2(0,32)*zoom,c+Vector2(-64,0)*zoom])

func _maintenance_badge_rect(i:int)->Rect2:
 var issue=city.maintenance_state(i)
 if issue.is_empty():return Rect2()
 var width=78.0 if issue.paid else 36.0
 return Rect2(center(city.buildings[i].pos)+Vector2(-width/2,-62),Vector2(width,34))

# Compact map-only recharge target. No badge for idle unstaffed or hacked buildings.
func _can_recharge(i:int)->bool:
 return i>=0 and i<city.buildings.size() and city.work_remaining(i)<=0 and not city.is_hacked(i) and city.workplace_income(i,true)>0

func _recharge_badge_rect(i:int)->Rect2:
 if not _can_recharge(i):return Rect2()
 var c=center(city.buildings[i].pos)+Vector2(0,-45)
 var issue=_maintenance_badge_rect(i)
 if issue.has_area():c.x=issue.end.x+15
 return Rect2(c-Vector2(11,11),Vector2(22,22))

func _draw_recharge_badge(i:int):
 var r=_recharge_badge_rect(i)
 if not r.has_area():return
 var c=r.get_center()
 draw_circle(c,11,Color("172f29"))
 draw_arc(c,10,0,TAU,24,Color("f8db76"),1.5,true)
 draw_colored_polygon(PackedVector2Array([c+Vector2(2,-8),c+Vector2(-5,1),c+Vector2(-1,1),c+Vector2(-2,8),c+Vector2(6,-2),c+Vector2(1,-2)]),Color("ffe38a"))

func _recharge_badge_at(pos:Vector2)->int:
 # First hit the drawn icon (topmost first), then allow a small touch tolerance.
 for i in range(city.buildings.size()-1,-1,-1):
  var r=_recharge_badge_rect(i)
  if r.has_area() and r.has_point(pos):return i
 var best=-1
 var distance=INF
 for i in range(city.buildings.size()-1,-1,-1):
  var r=_recharge_badge_rect(i)
  if not r.has_area() or not r.grow(4).has_point(pos):continue
  var d=r.get_center().distance_squared_to(pos)
  if d<distance:best=i;distance=d
 return best

func _energize_map_workplace(i:int):
 if not _can_recharge(i):return
 var err=city.restart_work(i)
 if err!="":return
 if sheet.visible:_close_sheet()
 _say("Work session restarted.")

func _draw_maintenance_badge(i:int):
 var issue=city.maintenance_state(i)
 if issue.is_empty():return
 var rect=_maintenance_badge_rect(i)
 var bg=Color("294b5f") if issue.paid else Color("873b30")
 var border=Color("81d9ec") if issue.paid else Color("ffbd74")
 draw_rect(rect,bg);draw_rect(rect,border,false,2.0)
 var icon=maintenance_icons.get(str(issue.issue).to_lower())
 if icon!=null:draw_texture_rect(icon,Rect2(rect.position+Vector2(3,3),Vector2(28,28)),false)
 if issue.paid:draw_string(ThemeDB.fallback_font,rect.position+Vector2(32,22),_lab_time(issue.remaining),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("fff2cf"))

# Invert the view rectangle to determine just the visible grid coordinates.
# Sort by x+y for depth; panning never iterates the entire coordinate space.
func _visible_grid_cells(rect:Rect2)->Array[Vector2i]:
 var corners=[tile_at(rect.position),tile_at(Vector2(rect.end.x,rect.position.y)),tile_at(rect.end),tile_at(Vector2(rect.position.x,rect.end.y))]
 var low:Vector2i=corners[0];var high:Vector2i=corners[0]
 for p in corners:
  low=Vector2i(mini(low.x,p.x),mini(low.y,p.y))
  high=Vector2i(maxi(high.x,p.x),maxi(high.y,p.y))
 low-=Vector2i.ONE;high+=Vector2i.ONE
 var bound=Model.MAX_GRID_COORD
 low=Vector2i(maxi(low.x,-bound),maxi(low.y,-bound));high=Vector2i(mini(high.x,bound),mini(high.y,bound))
 var cells:Array[Vector2i]=[]
 if low.x>high.x or low.y>high.y:return cells
 for layer in range(low.x+low.y,high.x+high.y+1):
  for x in range(maxi(low.x,layer-high.y),mini(high.x,layer-low.y)+1):
   var p=Vector2i(x,layer-x)
   if rect.has_point(center(p)):cells.append(p)
 return cells

func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),Color("172d28"))
 if textures.is_empty():return
 # Draw back to front: closer SW/SE cells cover the rear shared soil.
 var occupied={};var kind_counts={}
 for i in range(city.buildings.size()):
  var building=city.buildings[i]
  kind_counts[building.kind]=int(kind_counts.get(building.kind,0))+1
  for p in city.building_cells(building):occupied[p]=i
 var visible_rect=Rect2(Vector2(-128,-96),size+Vector2(256,192))
 var visible_cells=_visible_grid_cells(visible_rect)
 # Undeveloped cells show a high-contrast diamond grid behind the actual terrain,
 # so the existing soil layers remain intact rather than being overdrawn.
 if build_mode:
  for p in visible_cells:
   if occupied.has(p) or city.roads.has(p) or city.terrain_kind(p)!="":continue
   var outline=diamond(center(p));outline.append(outline[0])
   draw_polyline(outline,Color("507867"),1.0,true)
 for p in visible_cells:
  var c=center(p)
  var i:int=occupied.get(p,-1)
  var material=city.terrain_kind(p)
  var t:Texture2D=null
  if city.roads.has(p):t=textures[city.road_mask(p)]
  elif i>=0:t=textures[Model.SPECS[city.buildings[i].kind].base]
  elif material!="":t=textures[material]
  if t==null:continue
  draw_texture_rect(t,Rect2(c-Vector2(64,32)*zoom,Vector2(128,76)*zoom),false)
  if build_mode and i<0 and not city.roads.has(p):
   var outline=diamond(c);outline.append(outline[0]);draw_polyline(outline,Color(0.11,0.27,0.18,0.68),1.2,true)
  if i>=0:
   var b=city.buildings[i]
   var tint=Color(0.30,0.68,0.71,0.43) if b.remaining<=0 else Color(0.90,0.68,0.31,0.55)
   if city.is_decoration(i):tint=Color(0.45,0.78,0.30,0.48)
   draw_colored_polygon(diamond(c),tint)
   if selected==i:
    var d=diamond(c);d.append(d[0]);draw_polyline(d,Color("ffe28a"),2)
   if not city.is_decoration(i) and p==city.door_tile(b):
    var d=Model.DIRS[b.face];var end=c+(center(p+d)-c)*0.5
    draw_line(c,end,Color("d8f5f1"),4)
    draw_circle(end,4,Color("f8df85"))
 for i in range(city.buildings.size()):
  var b=city.buildings[i];var c=center(b.pos)+Vector2(0,-8)
  if not visible_rect.has_point(c):continue
  var display=city.workplace_label(i,int(kind_counts[b.kind])) if Model.SPECS[b.kind].has("stage") else b.kind
  var label=display if b.remaining<=0 else display+" "+str(ceili(b.remaining))+"s"
  if city.is_decoration(i):label+=" · +%d"%Model.SPECS[b.kind].happiness
  elif b.kind=="Genesis Lab":label=_lab_map_label()
  elif city.is_residence(i) and b.remaining<=0:label+=" · Lv."+str(b.level)
  elif city.is_hacked(i):label+=" · Hacked"
  var font=ThemeDB.fallback_font;var w=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
  draw_rect(Rect2(c+Vector2(-w/2-4,-14),Vector2(w+8,18)),Color(0.06,0.12,0.16,0.92))
  draw_string(font,c+Vector2(-w/2,0),label,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
 for i in range(city.buildings.size()):
  if not city.maintenance_state(i).is_empty() and visible_rect.has_point(center(city.buildings[i].pos)):_draw_maintenance_badge(i)
 if mode=="Inspect" and not build_mode:
  for i in range(city.buildings.size()):
   if visible_rect.has_point(center(city.buildings[i].pos)):_draw_recharge_badge(i)
 if mode=="Move tenant":
  for i in _vacant_houses():
   var b=city.buildings[i]
   for p in city.building_cells(b):
    var d=diamond(center(p));d.append(d[0]);draw_polyline(d,Color("b6efa3"),2.5)
   var r=_vacancy_label_rect(i)
   draw_rect(r,Color("365f3d"))
   draw_string(ThemeDB.fallback_font,r.position+Vector2(6,17),_vacancy_text(i),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("d5ffcd"))
 if city.inside(target_tile):
  var valid=true
  if Model.SPECS.has(mode):valid=_preview_error()==""
  var s=city.footprint(mode,face) if Model.SPECS.has(mode) else Vector2i.ONE
  var cells=city.footprint_cells(mode,target_tile,face) if Model.SPECS.has(mode) else [target_tile]
  for p in cells:
   var d=diamond(center(p))
   if Model.SPECS.has(mode):draw_colored_polygon(d,Color(0.15,0.78,0.92,0.32) if valid else Color(0.9,0.22,0.25,0.32))
   d.append(d[0]);draw_polyline(d,Color("b9f0c7") if valid else Color("ef7777"),2)
  if Model.SPECS.has(mode) and not Model.is_decoration_kind(mode):
   var door=city.door_tile({"pos":target_tile,"size":s,"face":face})
   var dc=center(door);var edge=(dc+center(door+Model.DIRS[face]))/2.0
   draw_line(dc,edge,Color("f8df85"),3);draw_circle(edge,4,Color("f8df85"))
 if city.inside(move_source):
  var d=diamond(center(move_source));d.append(d[0]);draw_polyline(d,Color("ffd46a"),3)

func _zoom_at(factor:float,point:Vector2):
 var next=clampf(zoom*factor,0.32,1.2)
 origin=point+(origin-point)*(next/zoom);zoom=next;_sync_placement_actions();queue_redraw()

func _map_click(pos:Vector2):
 if mode=="Inspect" and not build_mode:
  var recharge=_recharge_badge_at(pos)
  if recharge>=0:_energize_map_workplace(recharge);return
  for i in range(city.buildings.size()-1,-1,-1):
   if not city.maintenance_state(i).is_empty() and _maintenance_badge_rect(i).has_point(pos):
    _open_workplace(i);return
 var p=tile_at(pos)
 if mode=="Move tenant":
  for i in _vacant_houses():
   if _vacancy_label_rect(i).has_point(pos):_complete_map_transfer(i);return
  if city.inside(p):_complete_map_transfer(city.building_at(p))
  return
 if not city.inside(p):
  if not Model.SPECS.has(mode) and mode not in TERRAIN_OPTIONS:_close_sheet()
  return
 if mode in TERRAIN_OPTIONS:
  var error=city.paint_terrain(mode,p)
  _say("Terrain placed. Tap another tile." if error=="" else error)
  return
 if Model.SPECS.has(mode):
  target_tile=p;blueprint_selected=true;_update_blueprint();return
 if mode=="Move decoration":
  if not city.is_decoration(selected):_close_sheet();return
  var err=city.move_decoration(selected,p,city.buildings[selected].face)
  if err=="":_close_sheet();_say("Decoration moved.")
  else:_say(err)
  return
 if mode=="Move road" and city.inside(move_source):
  var err=city.move_road(move_source,p)
  if err=="":_close_sheet();_say("Road moved.")
  else:_say(err)
  return
 if build_mode:
  if _empty_build_tile(p):_open_build(p)
  else:toast.text="Choose an empty tile. Existing structures and roads cannot be built over."
  return
 var i=city.building_at(p)
 if i>=0:
  # First tap on any recharge-eligible workplace consumes only the recharge.
  if _can_recharge(i):_energize_map_workplace(i);return
  _open_workplace(i)
 elif city.roads.has(p):_open_road(p)

func _unhandled_input(event):
 if phenomenon_dim.visible:return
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
  if dragging:origin+=event.position-last_position;_sync_placement_actions();queue_redraw()
  last_position=event.position

 if event is InputEventMouseMotion and not pointer_down and Model.SPECS.has(mode) and not blueprint_selected:
  var p=tile_at(event.position)
  if city.inside(p):target_tile=p;queue_redraw()
