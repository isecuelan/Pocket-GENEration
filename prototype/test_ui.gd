extends SceneTree
var count=0
var failures=0
func check(ok:bool,label:String):
 count+=1
 if ok:print("PASS ",label)
 else:failures+=1;push_error("FAIL "+label)
func _initialize():
 call_deferred("run")
func run():
 var ui=load("res://main.tscn").instantiate()
 root.add_child(ui)
 await process_frame
 check(ProjectSettings.get_setting("display/window/size/viewport_width")==540 and ProjectSettings.get_setting("display/window/size/viewport_height")==960,"9:16 viewport")
 check(not ui.sheet.visible,"construction menu initially hidden")
 check(ui.shards_label.text=="Shards  0" and ui.professions_label.text=="Professions  2/60" and ui.coins_label.text.begins_with("Coins  50,"),"first header row order and values")
 check(ui.happiness_label.text=="Happiness  0/12" and ui.tiles_button.text=="Tiles  9/30","second header row values")
 check(ui.shop_button.icon!=null and ui.daily_button.icon!=null and ui.gallery_button.icon!=null,"three upper-left icons")
 var shortcuts=[ui.shop_button,ui.daily_button,ui.gallery_button]
 check(shortcuts.all(func(b):return b.text.is_empty() and b.tooltip_text.is_empty() and b.size.x>=44 and b.size.y>=44),"icon-only shortcuts with full touch targets")
 var flat=true
 for b in shortcuts:
  flat=flat and b.flat and b.get_parent()==ui
  for state in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
   flat=flat and b.get_theme_stylebox(state) is StyleBoxEmpty
 check(flat,"shortcuts have no container, background or border in any state")
 check(ui.shop_button.position.x==12 and ui.daily_button.position.x==12 and ui.gallery_button.position.x==12 and ui.shop_button.position.y+ui.shop_button.size.y<ui.daily_button.position.y and ui.daily_button.position.y+ui.daily_button.size.y<ui.gallery_button.position.y,"shortcuts form a single left-aligned vertical column")
 check(not ui.ready_label.get_global_rect().intersects(ui.shop_button.get_global_rect()) and not ui.ready_label.get_global_rect().intersects(ui.daily_button.get_global_rect()) and not ui.ready_label.get_global_rect().intersects(ui.gallery_button.get_global_rect()),"clone status does not overlap vertical shortcuts")
 ui._map_click(ui.center(Vector2i(0,2)))
 check(ui.sheet.visible and ui.sheet_kind=="build" and ui.target_tile==Vector2i(0,2),"empty tile opens construction menu")
 await process_frame
 check(ui.build_grid.get_child_count()==7,"seven prototype building and road options")
 check(ui.build_tabs.visible and ui.build_category=="All" and ui.category_buttons["All"].button_pressed,"all construction categories visible")
 check(ui.build_cards["Basic Residence"].text.contains("5,000 coins") and ui.build_cards["Basic Residence"].text.contains("1×1") and ui.build_cards["Basic Residence"].text.contains("2 residents"),"residence card shows cost footprint and beds")
 check(ui.build_cards["Construction Office"].text.contains("Unlock: Builder") and ui.build_cards["New road"].text.contains("Locked: Construction Office"),"locked items show real unlock requirements")
 check(ui.sheet.get_global_rect().end.y<=907 and ui.build_grid.get_global_rect().end.x<=540,"construction sheet fits portrait viewport")
 ui.category_buttons["Housing"].pressed.emit()
 check(ui.build_grid.get_child_count()==1 and ui.build_cards.has("Basic Residence"),"housing category filters options")
 ui.category_buttons["Workplaces"].pressed.emit()
 check(ui.build_grid.get_child_count()==5 and ui.build_cards.has("Workshop"),"workplace category filters options")
 ui.category_buttons["Roads"].pressed.emit()
 check(ui.build_grid.get_child_count()==1 and ui.build_cards.has("New road"),"road category filters options")
 ui.build_cards["New road"].pressed.emit()
 check(ui.confirmation.disabled and ui.info.text.contains("unlock roads"),"locked road preview explains gate and prevents purchase")
 ui._open_build(Vector2i(0,2),"Housing")
 ui.build_cards["Basic Residence"].pressed.emit()
 check(ui.mode=="Basic Residence" and ui.target_tile==Vector2i(0,2) and not ui.confirmation.disabled,"valid preview and confirmation")
 check(ui.info.text.contains("30s") and ui.info.text.contains("Door SW"),"preview displays construction time and entrance")
 ui.sheet_content.get_child(ui.sheet_content.get_child_count()-1).pressed.emit()
 check(ui.build_category=="Housing" and ui.build_cards.size()==1,"back preserves selected category")
 ui.build_cards["Basic Residence"].pressed.emit()
 ui.confirmation.pressed.emit()
 check(ui.city.building_at(Vector2i(0,2))>=0 and ui.sheet_kind=="workplace","confirmed building opens workplace")
 ui._close_sheet();check(not ui.sheet.visible,"close returns map")
 ui._map_click(ui.center(Vector2i(0,0)))
 ui._open_preview("Basic Residence")
 check(ui.confirmation.disabled,"invalid location blocks purchase")
 ui._close_sheet()
 ui._map_click(ui.center(Vector2i(1,4)))
 check(ui.sheet_kind=="workplace" and is_instance_valid(ui.gene_a),"lab contextual gene controls")
 ui.shop_button.pressed.emit();check(ui.sheet_title.text=="Shop","shop icon opens panel")
 ui.daily_button.pressed.emit();check(ui.sheet_title.text=="Daily rewards","daily icon opens panel")
 ui.gallery_button.pressed.emit();check(ui.sheet_title.text=="Gallery","gallery icon opens panel")
 ui._close_sheet()
 ui._map_click(ui.center(Vector2i(3,7)))
 check(ui.sheet_kind=="road","road opens contextual menu")
 ui.sheet_content.get_child(1).pressed.emit()
 check(ui.mode=="Move road" and not ui.sheet.visible,"move road starts map interaction")
 ui._map_click(ui.center(Vector2i(7,4)))
 check(ui.city.roads.has(Vector2i(7,4)) and not ui.city.roads.has(Vector2i(3,7)),"road move succeeds")
 await process_frame
 check(ui.header.position.y+ui.header.size.y<ui.shop_button.get_global_rect().position.y,"header does not overlap shortcuts")
 check(ui.sheet.position.y+ui.sheet.size.y<=907,"sheet fits above footer")
 print("UI RESULT ",count-failures," passed, ",failures," failed")
 quit(1 if failures else 0)
