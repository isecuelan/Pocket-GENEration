extends SceneTree
var count=0
var failures=0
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
 count+=1
 if ok:print("PASS ",label)
 else:failures+=1;push_error("FAIL "+label)
func centered(popup:Control,viewport_size:Vector2=Vector2(540,960))->bool:
 var r=popup.get_global_rect()
 var ok=r.get_center().distance_to(viewport_size/2.0)<1.1 and r.position.x>=0 and r.position.y>=0 and r.end.x<=viewport_size.x+0.1 and r.end.y<=viewport_size.y+0.1
 if not ok:print("Popup geometry: ",r)
 return ok
func _initialize():
 call_deferred("run")
func run():
 root.size=Vector2i(540,960)
 var ui=load("res://main.tscn").instantiate()
 ui.persistence_enabled=false
 root.add_child(ui)
 await process_frame
 check(ProjectSettings.get_setting("display/window/size/viewport_width")==540 and ProjectSettings.get_setting("display/window/size/viewport_height")==960,"9:16 viewport")
 check(not ui.sheet.visible,"construction menu initially hidden")
 check(ui.shards_label.text=="Shards  0" and ui.professions_label.text=="Professions  2/61" and ui.coins_label.text.begins_with("Coins  50,"),"first header row order and values")
 check(ui.happiness_label.text=="Happiness  0/12" and ui.tiles_button.text=="Tiles  9/30","second header row values")
 check(ui.shop_button.icon!=null and ui.daily_button.icon!=null and ui.gallery_button.icon!=null and ui.build_button.icon!=null,"four upper-left icons")
 var shortcuts=[ui.shop_button,ui.daily_button,ui.gallery_button,ui.build_button]
 check(shortcuts.all(func(b):return b.text.is_empty() and b.tooltip_text.is_empty() and b.size.x>=44 and b.size.y>=44),"icon-only shortcuts with full touch targets")
 var flat=true
 for b in shortcuts:
  flat=flat and b.flat and b.get_parent()==ui
  for state in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
   flat=flat and b.get_theme_stylebox(state) is StyleBoxEmpty
 check(flat,"shortcuts have no container, background or border in any state")
 check(shortcuts.all(func(b):return b.position.x==12) and ui.shop_button.position.y+ui.shop_button.size.y<ui.daily_button.position.y and ui.daily_button.position.y+ui.daily_button.size.y<ui.build_button.position.y and ui.build_button.position.y+ui.build_button.size.y<ui.gallery_button.position.y,"four shortcuts form a vertical left-side column")
 check(shortcuts.all(func(b):return not ui.ready_label.get_global_rect().intersects(b.get_global_rect()) and not ui.shuttle_button.get_global_rect().intersects(b.get_global_rect())),"status and shuttle do not overlap shortcuts")
 check(ui.shuttle_button.icon!=null and ui.shuttle_button.text.is_empty() and ui.shuttle_button.position.x>=480 and ui.shuttle_button.position.y==124 and ui.shuttle_button.size.x>=44,"icon-only shuttle in top-right below header")
 check(not ui.shuttle_tray.visible,"shuttle starts closed")
 ui.shuttle_button.pressed.emit()
 check(ui.shuttle_tray.visible and ui.shuttle_tray.position.x>=540,"shuttle icon opens from offscreen right")
 ui.shuttle_button.pressed.emit()
 check(not ui.shuttle_tray.visible,"top-right icon closes shuttle again")
 check(not ui.build_mode and not ui.build_hint.visible and not ui.build_button.button_pressed,"normal mode starts without grid or hint")
 ui._map_click(ui.center(Vector2i(0,2)))
 check(not ui.sheet.visible,"normal mode empty tile tap does not open build")
 ui.build_button.pressed.emit()
 check(ui.build_mode and ui.build_button.button_pressed and ui.build_hint.visible and ui.build_hint.text=="Tap an empty tile to build","Build toggles grid and exact prompt on")
 var initial_coins=ui.city.coins
 ui._map_click(ui.center(Vector2i(1,2)))
 check(not ui.sheet.visible and ui.city.coins==initial_coins and ui.build_mode,"occupied building cannot open construction")
 ui._map_click(ui.center(Vector2i(3,7)))
 check(not ui.sheet.visible and ui.city.roads.has(Vector2i(3,7)),"occupied road cannot open construction")
 ui.build_button.pressed.emit()
 check(not ui.build_mode and not ui.build_hint.visible and not ui.build_button.button_pressed,"Build toggles grid and hint off")
 ui.build_button.pressed.emit()
 ui._map_click(ui.center(Vector2i(0,2)))
 check(ui.sheet.visible and ui.sheet_kind=="build" and ui.target_tile==Vector2i(0,2),"empty tile opens construction menu")
 await process_frame
 check(ui.build_grid.get_child_count()==10 and ui.build_category=="Residential","residential default category")
 check(ui.build_tabs.visible and ui.category_buttons.size()==4 and not ui.category_buttons.has("All") and ui.category_buttons.has("Decorations"),"exact four requested tabs")
 check(ui.build_cards["Basic Residence"].text.contains("5,000 coins") and ui.build_cards["Basic Residence"].text.contains("1×1") and ui.build_cards["Basic Residence"].text.contains("2 residents"),"residence card shows cost footprint and beds")
 check(ui.sheet.get_global_rect().end.y<=907 and ui.build_grid.get_global_rect().end.x<=540,"construction sheet fits portrait viewport")
 var saved_coins=ui.city.coins
 ui.city.coins=4999
 ui._refresh_build_cards()
 check(ui.build_cards["Basic Residence"].disabled and ui.build_cards["Basic Residence"].text.contains("5,000"),"unaffordable unlocked item is darkened and disabled")
 ui.build_cards["Basic Residence"].pressed.emit()
 check(ui.sheet.visible and ui.mode=="Inspect","unaffordable selection rejected even via direct signal")
 ui.city.coins=saved_coins;ui._refresh_build_cards()
 ui.category_buttons["Workplaces"].pressed.emit()
 check(ui.build_grid.get_child_count()==33 and ui.build_cards["Workshop"].disabled and ui.build_cards["Workshop"].text.is_empty() and ui.build_cards["Workshop"].icon!=null,"locked workplaces are disabled silhouettes")
 ui.build_cards["Workshop"].pressed.emit()
 check(ui.sheet.visible and ui.mode=="Inspect","locked selection rejected")
 ui.category_buttons["Decorations"].pressed.emit()
 check(ui.build_cards.size()==20 and not ui.build_cards["Flower Bed"].disabled and ui.build_cards["Small Tree"].disabled,"20 decorations listed with population unlocks")
 ui.category_buttons["Terrain"].pressed.emit()
 check(ui.build_cards.size()==3 and ui.build_cards["New road"].disabled and ui.build_cards["New road"].text.is_empty(),"terrain options and locked road silhouette")
 ui.build_cards["Grass"].pressed.emit()
 check(not ui.sheet.visible and ui.mode=="Grass" and ui.cancel_button.visible and not ui.rotate_button.visible and not ui.confirmation.visible,"terrain uses only cancel action")
 ui._map_click(ui.center(Vector2i(0,0)))
 ui._map_click(ui.center(Vector2i(0,1)))
 check(ui.mode=="Grass" and ui.city.coins==saved_coins,"terrain remains active and free across multiple taps")
 ui.cancel_button.pressed.emit()
 check(ui.mode=="Inspect" and not ui.cancel_button.visible and not ui.build_mode and not ui.build_hint.visible,"terrain cancel exits painting and build mode")
 ui._open_build(Vector2i(0,0),"Terrain")
 var used=ui.city.tile_used()
 ui.build_cards["Plains"].pressed.emit()
 ui._map_click(ui.center(Vector2i(0,0)));ui._map_click(ui.center(Vector2i(0,1)))
 check(ui.city.terrain.get(Vector2i(0,0))=="dirt" and ui.city.terrain.get(Vector2i(0,1))=="dirt" and ui.city.tile_used()==used,"plains paint persists on multiple cells without consuming capacity")
 ui._map_click(ui.center(Vector2i(1,2)))
 check(not ui.city.terrain.has(Vector2i(1,2)),"terrain cannot overwrite existing building")
 ui.cancel_button.pressed.emit()
 ui.city.roads_unlocked=true
 ui.city.coins=300
 ui._open_build(Vector2i(0,0),"Terrain")
 ui.build_cards["New road"].pressed.emit()
 ui._map_click(ui.center(Vector2i(0,0)))
 ui._map_click(ui.center(Vector2i(0,1)))
 check(ui.city.roads.has(Vector2i(0,0)) and not ui.city.roads.has(Vector2i(0,1)) and ui.city.coins==50 and ui.mode=="New road","continuous road charges per tile and blocks when coins insufficient")
 ui.cancel_button.pressed.emit();ui.city.coins=saved_coins
 ui._open_build(Vector2i(0,2),"Residential")
 ui.build_cards["Basic Residence"].pressed.emit()
 check(not ui.sheet.visible and ui.mode=="Basic Residence" and not ui.blueprint_selected and not ui.rotate_button.visible and not ui.confirmation.visible and ui.cancel_button.visible,"building catalog closes into blueprint mode")
 ui._map_click(ui.center(Vector2i(7,2)))
 check(ui.blueprint_selected and ui.target_tile==Vector2i(7,2) and ui.rotate_button.visible and ui.confirmation.visible and ui.cancel_button.visible,"tap chooses exact blueprint and reveals three actions")
 check(not ui.confirmation.disabled and ui.city.building_at(Vector2i(7,2))<0 and ui.city.coins==saved_coins,"blueprint does not spend or construct before check")
 ui.rotate_button.pressed.emit()
 check(ui.face==2 and not ui.confirmation.disabled,"rotation remains valid when road touches non-door side")
 ui.rotate_button.pressed.emit()
 ui._map_click(ui.center(Vector2i(0,2)))
 check(ui.target_tile==Vector2i(0,2) and not ui.confirmation.disabled,"blueprint can relocate before confirmation")
 ui.build_button.pressed.emit()
 check(not ui.build_mode and not ui.build_hint.visible and not ui.confirmation.visible,"Build off cancels pending blueprint")
 check(ui.mode=="Inspect" and ui.city.coins==saved_coins and ui.city.building_at(Vector2i(0,2))<0,"cancel does not spend or build")
 ui._open_build(Vector2i(0,2))
 ui.build_cards["Basic Residence"].pressed.emit()
 ui._map_click(ui.center(Vector2i(7,0)))
 check(ui.confirmation.disabled,"no adjacent road disables check")
 ui._map_click(ui.center(Vector2i(0,2)))
 ui.confirmation.pressed.emit()
 check(ui.city.building_at(Vector2i(0,2))>=0 and ui.mode=="Inspect" and not ui.sheet.visible and ui.city.coins==saved_coins-5000,"check builds once and returns to map")
 ui._map_click(ui.center(Vector2i(1,4)))
 check(ui.sheet_kind=="lab" and ui.lab_capsules.size()==3 and ui.gene_a==null,"lab opens only three slots")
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
 ui.city.advance(30)
 ui._map_click(ui.center(Vector2i(1,2)))
 check(ui.sheet_kind=="residential" and ui.residence_title.text=="Basic Residence" and ui.residence_level.text=="Lv. 1/8" and ui.info.text.contains("Tenants 2/2"),"residence uses centered title left level and occupancy")
 await process_frame
 check(ui.tenant_grid.columns==3 and ui.tenant_cards.size()==2 and ui.tenant_cards[0].text.contains("Mayor") and ui.tenant_cards[1].text.contains("Secretary"),"three-column tenant boxes show actual occupants")
 check(absf(ui.residence_title.get_global_rect().get_center().x-ui.sheet.get_global_rect().get_center().x)<1 and ui.residence_level.get_global_rect().position.x<=ui.sheet.get_global_rect().position.x+13 and ui.residence_close.get_global_rect().end.x>=ui.sheet.get_global_rect().end.x-13,"title centered, level left and close right")
 check(ui.sheet.size.x<=410 and ui.sheet.position.x>=65 and absf(ui.sheet.get_global_rect().get_center().x-270)<1 and ui.sheet.size.y<=330,"small housing popup leaves visible map margins on all sides")
 ui._resize_house_popup(15)
 for n in range(13):ui._tenant_card(ui.tenant_grid,-1)
 await process_frame
 var last=ui.tenant_grid.get_child(14)
 check(ui.tenant_grid.get_child_count()==15 and last.get_global_rect().end.y<ui.house_upgrade_button.get_global_rect().position.y and ui.house_remove_button.get_global_rect().end.y<=ui.sheet.get_global_rect().end.y,"15 boxes fit in five rows above actions")
 ui._open_residence(1)
 var upgrade_coins=ui.city.coins
 ui.house_upgrade_button.pressed.emit()
 check(ui.city.coins==upgrade_coins-3000 and ui.residence_level.text=="Lv. 2/8" and ui.info.text.contains("+1 coins/sec") and ui.house_remove_button.text=="Sell · 1,500 coins","upgrade refreshes level bonus and resale")
 check(ui.house_remove_button.disabled,"occupied house cannot be sold regardless of vacant alternative")
 check(ui.house_move_button.get_parent()==ui.house_upgrade_button.get_parent() and ui.house_shuttle_button.get_parent()==ui.house_upgrade_button.get_parent() and ui.house_move_button.text.is_empty() and ui.house_shuttle_button.text.is_empty(),"two icon actions share the upgrade section")
 ui.tenant_cards[0].pressed.emit()
 check(ui.chosen_tenant==0 and ui.sheet_kind=="residential" and ui.tenant_detail.visible,"tenant opens details over residential popup")
 await process_frame
 check(ui.tenant_detail.size.x==ui.sheet.size.x and ui.tenant_detail.size.x>ui.tenant_detail.size.y and ui.tenant_detail.get_global_rect().end.y<907 and ui.detail_back_button.get_global_rect().end.y<=ui.tenant_detail.get_global_rect().end.y,"landscape detail matches residence width with back inside bounds")
 check(ui.detail_dim.visible and ui.detail_dim.color.a>0.0 and ui.detail_dim.color.a<0.5 and ui.detail_dim.size.is_equal_approx(Vector2(540,960)) and ui.detail_dim.mouse_filter==Control.MOUSE_FILTER_STOP and ui.detail_dim.get_index()<ui.tenant_detail.get_index(),"full-screen light dimmer sits behind detail and blocks background taps")
 var dim_move=InputEventMouseMotion.new();dim_move.position=Vector2(20,420);root.push_input(dim_move)
 var dim_down=InputEventMouseButton.new();dim_down.position=dim_move.position;dim_down.button_index=MOUSE_BUTTON_LEFT;dim_down.pressed=true;root.push_input(dim_down)
 var dim_up=InputEventMouseButton.new();dim_up.position=dim_move.position;dim_up.button_index=MOUSE_BUTTON_LEFT;root.push_input(dim_up)
 check(root.gui_get_hovered_control()==ui.detail_dim and ui.tenant_detail.visible and ui.sheet_kind=="residential","actual background click is intercepted by dimmer")
 check(ui.detail_name.text==ui.city.tenant_name(0) and ui.detail_profession.text=="Mayor · Administration" and ui.detail_workplace.text=="Workplace: Town Hall","detail displays name category profession and workplace")
 check(ui.detail_earnings.text=="5 (+1) coins/sec" and ui.detail_bonus.text.contains("Home +1"),"detail shows exact base and upgrade bonus")
 check(ui.detail_edit_button.disabled and ui.detail_rename_hint.text.contains("Civil Registry"),"rename locked until completed Civil Registry")
 ui.detail_edit_button.pressed.emit()
 check(not ui.detail_edit_row.visible,"locked edit cannot open")
 # Simulate future registry completion without adding unapproved building specs.
 ui.city.name_edit_unlocked=true;ui._refresh_tenant_detail()
 ui.detail_edit_button.pressed.emit()
 await process_frame
 check(ui.detail_edit_row.visible and ui.tenant_detail.size.x==400 and ui.tenant_detail.size.y<400,"name editing remains landscape after configured unlock")
 ui.detail_name_input.text="Ari Pocket";ui.detail_save_button.pressed.emit()
 check(ui.city.tenant_name(0)=="Ari Pocket" and ui.detail_name.text=="Ari Pocket" and ui.tenant_cards[0].text.contains("Ari Pocket"),"name edit persists in clone and card")
 ui.detail_back_button.pressed.emit()
 check(not ui.tenant_detail.visible and not ui.detail_dim.visible and ui.chosen_tenant==0 and ui.sheet.visible,"back closes detail and clears dim while preserving selection")
 ui.house_move_button.pressed.emit()
 check(ui.mode=="Move tenant" and not ui.sheet.visible and ui._vacant_houses()==[3] and ui.cancel_button.visible,"move action closes house and identifies only eligible vacancy")
 ui._map_click(ui.center(Vector2i(1,2)))
 check(ui.mode=="Move tenant" and ui.city.clones[0].home==1,"invalid house rejected without ending selection")
 ui._map_click(ui._vacancy_label_rect(3).get_center())
 check(ui.mode=="Inspect" and ui.city.clones[0].home==3 and ui.city.clones[0].building==0 and ui.city.tenant_name(0)=="Ari Pocket","tap vacancy label transfers tenant and preserves job and name")
 ui._map_click(ui.center(Vector2i(1,2)))
 ui.house_shuttle_button.pressed.emit()
 check(ui.sheet_kind=="residential" and ui.sheet.visible and ui.shuttle_tray.visible and ui.shuttle_seats.size()==6,"shuttle slides in without closing tenant grid")
 await create_timer(0.3).timeout
 check(ui.shuttle_slots is VBoxContainer and ui.shuttle_seats[0].position.x==ui.shuttle_seats[5].position.x and ui.shuttle_seats[0].get_global_rect().end.y<ui.shuttle_seats[5].get_global_rect().position.y,"six shuttle seats form one vertical column")
 check(ui.shuttle_seats.all(func(b):return b.size.is_equal_approx(Vector2(ui.SHUTTLE_SEAT_SIZE,ui.SHUTTLE_SEAT_SIZE))),"each shuttle seat is an exact 52x52 square")
 var labels_fit=true
 for job in ui.city.profession_categories:
  var paragraph=TextParagraph.new()
  paragraph.width=ui.SHUTTLE_SEAT_SIZE-4
  paragraph.break_flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
  paragraph.add_string(job,ThemeDB.fallback_font,10)
  labels_fit=labels_fit and paragraph.get_size().y<=ui.SHUTTLE_SEAT_SIZE-4
 check(labels_fit,"all 61 profession labels fit the square text area with wrapping")
 check(ui.shuttle_tray.size.x<=82.01 and ui.shuttle_tray.size.y<=382.01 and ui.shuttle_tray.get_global_rect().end.y<=556.01,"compact shuttle ends in upper-middle map")
 check(not ui.zoom_controls.get_global_rect().intersects(ui.shuttle_tray.get_global_rect()),"zoom controls do not overlap open shuttle")
 check(ui.shuttle_tray.position.is_equal_approx(ui.SHUTTLE_REST) and ui.shuttle_tray.get_global_rect().end.x<=540 and ui.shuttle_tray.get_global_rect().end.y<=907 and ui.sheet.get_global_rect().end.x<=ui.shuttle_tray.position.x,"vertical shuttle tray fits beside house without overlay")
 var payload={"tenant":1,"source":1}
 check(ui._can_drop_tenant(Vector2.ZERO,payload,4),"vacant shuttle seat accepts tenant drag")
 ui._drop_tenant(Vector2.ZERO,payload,4)
 await process_frame
 check(ui.city.shuttle_occupant(4)==1 and ui.city.clones[1].building==-1 and ui.info.text.contains("Tenants 0/2") and ui.shuttle_tray.visible and ui.shuttle_tray_title.text=="1/6","drag drop boards exact seat and updates tenant grid")
 check(ui.shuttle_seats[4].text=="Secretary" and ui.shuttle_seats[4].size.is_equal_approx(Vector2(52,52)),"occupied square immediately displays occupation")
 var previous_job=ui.city.clones[1].job
 ui.city.clones[1].job="Automation Engineer";ui._refresh_shuttle_seats()
 await process_frame
 check(ui.shuttle_seats[4].text=="Automation Engineer" and ui.shuttle_seats[4].autowrap_mode==TextServer.AUTOWRAP_WORD_SMART and ui.shuttle_seats[4].size.is_equal_approx(Vector2(52,52)),"long profession wraps in fixed square without shortening its name")
 ui.city.clones[1].job=previous_job;ui._refresh_shuttle_seats()
 check(not ui._can_drop_tenant(Vector2.ZERO,payload,4),"occupied seat rejects repeated drop")
 ui.shuttle_close_button.pressed.emit()
 check(not ui.shuttle_tray.visible and ui.sheet.visible and not ui.house_remove_button.disabled and ui.sheet.position.x==ui.HOUSE_POPUP_POSITION.x and ui.zoom_controls.position.x==420,"X closes only shuttle and recenters house/restores zoom")
 ui.house_remove_button.pressed.emit()
 await process_frame
 check(ui.sheet_kind=="residence_removal" and ui.info.text.contains("Refund: 1,500 coins") and ui.info.text.contains("vacant") and ui.sheet.size.x<=410,"vacant sale confirmation stays in compact popup")
 ui.sheet_content.get_child(ui.sheet_content.get_child_count()-1).pressed.emit()
 check(ui.sheet_kind=="residential" and ui.city.building_at(Vector2i(1,2))>=0,"sale cancellation retains house")
 ui.house_remove_button.pressed.emit()
 var sale_coins=ui.city.coins
 ui.house_confirm_remove.pressed.emit()
 check(ui.city.building_at(Vector2i(1,2))<0 and ui.city.coins==sale_coins+1500 and not ui.sheet.visible,"confirmed sale returns refund and closes panel")
 ui.shuttle_button.pressed.emit()
 check(ui.shuttle_tray.visible and ui.shuttle_seats.size()==6 and ui.shuttle_seats[4].text.contains("Secretary"),"map shuttle button opens six seats")
 ui.shuttle_seats[4].pressed.emit()
 check(ui.mode=="Move tenant" and not ui.shuttle_tray.visible and ui._vacant_houses()==[2],"select passenger exposes vacant homes")
 ui._map_click(ui.center(Vector2i(0,2)))
 ui._map_click(ui.center(Vector2i(0,2)))
 check(ui.sheet_kind=="residential" and ui.info.text.contains("Tenants 2/2") and ui.house_remove_button.disabled and ui.city.clones[1].building==-1,"rehoused passenger stays unemployed until assigned and occupied house protected")
 await process_frame
 check(ui.sheet.get_global_rect().end.y<=907,"residential panel fits portrait bounds")
 ui.house_shuttle_button.pressed.emit()
 await create_timer(0.3).timeout
 var start=ui.tenant_cards[0].get_global_rect().get_center()
 var finish=ui.shuttle_seats[2].get_global_rect().get_center()
 var move=InputEventMouseMotion.new();move.position=start;root.push_input(move)
 var down=InputEventMouseButton.new();down.position=start;down.button_index=MOUSE_BUTTON_LEFT;down.pressed=true;root.push_input(down)
 var drag=InputEventMouseMotion.new();drag.position=start+Vector2(20,0);drag.relative=Vector2(20,0);drag.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(drag)
 await process_frame
 check(root.gui_is_dragging(),"actual GUI drag begins on tenant card")
 var hover=InputEventMouseMotion.new();hover.position=finish;hover.relative=finish-drag.position;hover.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(hover)
 var up=InputEventMouseButton.new();up.position=finish;up.button_index=MOUSE_BUTTON_LEFT;up.pressed=false;root.push_input(up)
 await process_frame
 check(ui.city.shuttle_occupant(2)==0,"actual GUI pointer drop boards targeted shuttle seat")
 # Reverse the drag using actual GUI pointer events from the occupied seat.
 var passenger=ui.shuttle_seats[2].get_global_rect().get_center()
 var empty_bed=ui.tenant_cards[1].get_global_rect().get_center()
 var reverse_move=InputEventMouseMotion.new();reverse_move.position=passenger;root.push_input(reverse_move)
 var reverse_down=InputEventMouseButton.new();reverse_down.position=passenger;reverse_down.button_index=MOUSE_BUTTON_LEFT;reverse_down.pressed=true;root.push_input(reverse_down)
 var reverse_drag=InputEventMouseMotion.new();reverse_drag.position=passenger+Vector2(-20,0);reverse_drag.relative=Vector2(-20,0);reverse_drag.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(reverse_drag)
 await process_frame
 check(root.gui_is_dragging(),"actual GUI drag begins on occupied shuttle seat")
 var reverse_hover=InputEventMouseMotion.new();reverse_hover.position=empty_bed;reverse_hover.relative=empty_bed-reverse_drag.position;reverse_hover.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(reverse_hover)
 var reverse_up=InputEventMouseButton.new();reverse_up.position=empty_bed;reverse_up.button_index=MOUSE_BUTTON_LEFT;root.push_input(reverse_up)
 await process_frame
 check(ui.city.shuttle_occupant(2)==-1 and ui.city.clones[0].home==ui.selected and ui.city.clones[0].building==-1 and ui.info.text.contains("Tenants 2/2") and ui.shuttle_tray.visible,"actual reverse drag frees seat and houses passenger without restoring employment")
 ui._open_quick("Gallery")
 await process_frame
 check(ui.sheet.size.x==524 and ui.sheet.position.x==8,"other panels retain original full-width layout")
 ui.city=preload("res://city_model.gd").new()
 ui._map_click(ui.center(Vector2i(4,1)))
 await process_frame
 check(ui.sheet_kind=="workplace" and ui.sheet.size.x==400 and ui.workplace_title.text=="Town Hall" and ui.workplace_rate.text=="8/s","workplace compact header shows income and centered title")
 check(ui.workplace_slots.size()==4 and ui.workplace_slots[2].clone==-1 and ui.workplace_slots[2].card.text.contains("Vacant") and ui.workplace_slots[2].resign.disabled and ui.workplace_slots[2].transfer.disabled,"vacant exact profession slots are silhouettes with inactive controls")
 check(ui.workplace_full_icon.modulate==Color("626f67") and ui.workplace_sell.disabled,"understaffed icon gray and protected starter sale disabled")
 ui.city.build("Basic Residence",Vector2i(0,2),3);ui.city.advance(30);finish_splice(ui.city,"Mayor","Mayor");ui.city.build("Construction Office",Vector2i(2,0),2);ui.city.advance(30)
 ui._open_workplace(0)
 ui.workplace_slots[1].transfer.pressed.emit()
 check(ui.vacancy_panel.visible and ui.vacancy_buttons.has(4) and ui.vacancy_buttons[0].disabled and ui.vacancy_buttons[4].text.contains("Transfer"),"workplace transfer icon opens matching vacancy list")
 ui.vacancy_buttons[4].pressed.emit()
 check(not ui.vacancy_panel.visible and ui.sheet_kind=="workplace" and ui.city.clones[1].building==4 and ui.workplace_slots[1].clone==-1,"worker transfers atomically and original slot becomes vacant")
 ui._open_workplace(4)
 check(ui.workplace_rate.text=="4/s" and ui.workplace_slots.size()==4 and ui.workplace_sell.disabled,"destination workplace shows worker earnings and blocks staffed sale")
 var secretary:Dictionary={}
 for slot in ui.workplace_slots:
  if slot.clone==1:secretary=slot
 secretary.resign.pressed.emit()
 check(ui.city.clones[1].building==-1 and ui.city.clones[1].home==1,"resign keeps tenant in home")
 ui._open_residence(1)
 ui.tenant_cards[1].pressed.emit()
 check(ui.detail_status.text=="Unemployed","tenant details show unemployed status")
 ui.detail_find_button.pressed.emit()
 check(ui.vacancy_panel.visible and ui.vacancy_buttons[0].text.contains("Apply") and ui.vacancy_buttons[4].text.contains("Apply"),"Find Vacancy lists apply options for unemployed tenant")
 ui.vacancy_buttons[0].pressed.emit()
 check(ui.tenant_detail.visible and ui.detail_status.text=="Employed" and ui.detail_workplace.text=="Workplace: Town Hall","application refreshes tenant employment details")
 ui.detail_find_button.pressed.emit()
 check(ui.vacancy_buttons[4].text.contains("Transfer") and ui.vacancy_buttons[0].disabled,"employed tenant sees transfer instead of apply")
 ui.vacancy_back.pressed.emit();ui.detail_back_button.pressed.emit()
 ui._open_workplace(0)
 ui.city.buildings[0].work_left=0;ui._refresh_workplace()
 check(ui.workplace_rate.text=="0/s" and ui.workplace_timer.text=="00:00:00" and ui.workplace_timer is Label and not ui.workplace_action_button.visible,"expired work timer is plain text, not a button")
 await process_frame
 check(ui.workplace_timer.get_global_rect().position.y>=ui.workplace_title.get_global_rect().end.y and absf(ui.workplace_timer.get_global_rect().get_center().x-ui.workplace_title.get_global_rect().get_center().x)<1,"work timer centered directly below title")
 ui._close_sheet();ui._map_click(ui.center(Vector2i(4,1)))
 check(ui.city.work_remaining(0)==300 and not ui.sheet.visible,"first tap on expired workplace recharges without opening popup")
 ui.city.buildings[0].work_left=287
 ui._map_click(ui.center(Vector2i(4,1)))
 check(ui.sheet_kind=="workplace" and ui.city.work_remaining(0)==287,"second tap opens details without resetting active timer")
 ui._close_sheet();ui.city.buildings[0].work_left=0
 var recharge=ui._recharge_badge_rect(0)
 check(recharge.size==Vector2(22,22) and not ui._recharge_badge_rect(1).has_area() and not ui._recharge_badge_rect(4).has_area(),"small recharge badge only on eligible expired staffed workplace")
 ui._map_click(recharge.get_center())
 check(ui.city.work_remaining(0)==300 and ui.city.workplace_income(0)==8 and not ui.sheet.visible and not ui._recharge_badge_rect(0).has_area(),"map badge restarts income without opening popup and disappears")
 ui._open_workplace(0)
 check(ui.workplace_timer.text=="00:05:00","active countdown remains under title")
 ui._open_workplace(4)
 check(not ui.workplace_sell.disabled and ui.workplace_sell.text.contains("2,500"),"vacant workplace sale cost shown")
 ui.workplace_sell.pressed.emit()
 check(ui.sheet_kind=="workplace_sale" and ui.info.text.contains("2,500"),"workplace sale has confirmation")
 ui.workplace_sale_confirm.pressed.emit()
 check(ui.city.building_at(Vector2i(2,0))==-1 and not ui.sheet.visible,"workplace sale frees footprint")
 ui.city=preload("res://city_model.gd").new()
 ui.city.build("Basic Residence",Vector2i(0,2),3);ui.city.advance(30)
 ui.city.clones.append({"job":"Secretary","name":"Test A","building":0,"home":3});ui.city.clones.append({"job":"Janitor","name":"Test B","building":0,"home":3})
 ui._open_workplace(0)
 await process_frame
 check(ui.workplace_full_icon.modulate==Color("fbe28c") and ui.workplace_rate.text=="19.5/s","full staffing icon lights and actual boosted earnings show")
 check(absf(ui.workplace_title.get_global_rect().get_center().x-ui.sheet.get_global_rect().get_center().x)<1 and ui.workplace_slots.back().resign.get_global_rect().end.y<ui.workplace_rotate.get_global_rect().position.y,"centered workplace title and slots fit above actions")
 ui._close_sheet()
 ui.city=preload("res://city_model.gd").new()
 ui._open_workplace(2)
 await process_frame
 check(ui.sheet_kind=="lab" and ui.sheet.size.x==400 and ui.sheet.get_global_rect().end.y<907,"lab centered 400px popup fits portrait")
 check(ui.sheet_content.get_child_count()==1 and ui.lab_capsules.size()==3 and ui.lab_capsules[0].text.begins_with("Growing") and ui.lab_capsules[1].text=="Empty" and ui.gene_a==null and ui.lab_action==null,"lab contains only three slots and countdown within growing slot")
 check(ui.lab_capsules[0].disabled and ui.lab_capsules[1].disabled and ui.lab_capsules[2].disabled,"growing and empty slots cannot be selected")
 ui.lab_capsules[0].pressed.emit();ui.lab_capsules[1].pressed.emit()
 check(ui.sheet_kind=="lab" and ui.lab_selected_slot==-1,"forced unready slot taps do not open table")
 var old_count=ui.city.clones.size()
 ui.city.advance(90);ui._refresh()
 check(ui.lab_capsules.all(func(c):return c.text=="Ready" and not c.disabled) and ui._lab_map_label().contains("3/3 ready"),"all three full slots ready and map count updated")
 ui.lab_capsules[2].pressed.emit()
 await process_frame
 check(ui.sheet_kind=="lab_splice" and ui.lab_selected_slot==2 and ui.gene_a!=null and ui.sheet_title.text=="Splicing Table","tapping a ready slot opens separate table")
 check(ui.lab_pickers.size()==2 and ui.lab_pickers[0].buttons.has("Administration") and ui.lab_pickers[0].buttons.has("Maintenance") and not ui.lab_pickers[0].buttons.has("Mayor") and ui.lab_action.disabled,"both pickers initially show categories only")
 check(ui.lab_pickers[0].buttons["Administration"].modulate==Color("bde5a2") and ui.lab_pickers[0].buttons["Maintenance"].modulate==Color("788681"),"available categories highlighted and unavailable darkened")
 check(ui.lab_pickers[0].buttons.size()==17 and ui.lab_pickers[1].buttons.size()==17 and ui.gene_a.get_global_rect().end.x<ui.gene_b.get_global_rect().position.x and ui.gene_b.get_global_rect().end.x<=ui.sheet.get_global_rect().end.x,"all categories fit separate scrollable columns")
 ui.lab_pickers[0].buttons["Maintenance"].pressed.emit()
 check(ui.lab_pickers[0].buttons.is_empty() and ui.lab_pickers[0].rows.get_child(0).text=="No discovered professions","dark category can be explored without exposing unknown genes")
 ui.lab_pickers[0].back.pressed.emit()
 check(ui.lab_pickers[0].rows.get_child(0).text=="Administration" and ui.lab_pickers[0].rows.get_child(1).text=="Academic" and ui.lab_pickers[1].rows.get_child(0).text=="Administration","both category lists prioritize compatible before alphabetical dark entries")
 await process_frame
 ui.lab_pickers[0].scroll.scroll_vertical=100
 var scroll_before:int=ui.lab_pickers[0].scroll.scroll_vertical
 ui._refresh_lab()
 check(scroll_before>0 and ui.lab_pickers[0].scroll.scroll_vertical==scroll_before,"unchanged hints preserve scroll position during timer refresh")
 var same_panel=ui.gene_a
 ui.lab_pickers[0].buttons["Administration"].pressed.emit()
 check(ui.gene_a==same_panel and ui.lab_pickers[0].buttons.has("Mayor") and ui.lab_pickers[0].buttons.has("Secretary") and not ui.lab_pickers[0].buttons.has("Receptionist"),"category opens discovered jobs in same box without spoilers")
 var original_mayor=ui.lab_pickers[0].buttons["Mayor"]
 var original_secretary=ui.lab_pickers[0].buttons["Secretary"]
 original_mayor.pressed.emit()
 check(ui.lab_pickers[0].buttons.size()==2 and ui.lab_pickers[0].buttons["Secretary"]==original_secretary and original_mayor.get_theme_stylebox("normal").border_color==Color("ffe19c"),"selecting Mayor keeps all rows and highlights only its border")
 original_secretary.pressed.emit()
 check(ui.lab_pickers[0].selected=="Secretary" and ui.lab_pickers[0].buttons["Mayor"]==original_mayor and original_secretary.get_theme_stylebox("normal").border_color==Color("ffe19c") and original_mayor.get_theme_stylebox("normal").border_color!=Color("ffe19c"),"tap another profession directly to replace selected border")
 ui.lab_pickers[0].buttons["Mayor"].pressed.emit()
 ui.lab_pickers[1].buttons["Administration"].pressed.emit();ui.lab_pickers[1].buttons["Secretary"].pressed.emit()
 check(ui.lab_pickers[1].buttons.size()==2 and ui.lab_pickers[1].buttons["Mayor"].get_theme_stylebox("normal").border_color!=Color("ffe19c") and ui.lab_pickers[1].buttons["Secretary"].get_theme_stylebox("normal").border_color==Color("ffe19c"),"second picker also preserves both boxes and selected border")
 check(ui.lab_preview.text=="???" and ui.lab_preview_status.text=="Undiscovered Profession" and ui.lab_preview_status.visible and ui.lab_action.disabled and ui.lab_notice.text.contains("residence"),"unknown result hidden; full housing blocks confirm")
 ui.lab_action.pressed.emit()
 check(ui.city.ready_count==3 and ui.city.clones.size()==old_count and not ui.city.known.has("Merchant") and ui.sheet_kind=="lab_splice","forced disabled action still preserves blank and stays on table")
 ui.lab_back.pressed.emit()
 check(ui.sheet_kind=="lab" and ui.lab_selected_slot==-1 and ui.city.ready_count==3 and ui.gene_a==null,"back returns to slots without consuming")
 ui.city.build("Basic Residence",Vector2i(0,2),3);ui.city.advance(30);ui._refresh()
 ui.lab_capsules[1].pressed.emit();await process_frame
 ui.lab_pickers[0].buttons["Administration"].pressed.emit();ui.lab_pickers[0].buttons["Mayor"].pressed.emit()
 ui.lab_pickers[1].buttons["Administration"].pressed.emit();ui.lab_pickers[1].buttons["Secretary"].pressed.emit()
 check(not ui.lab_action.disabled and ui.lab_housing.text.contains("2/4"),"housing completion enables splice")
 ui.lab_action.pressed.emit()
 check(not ui.city.known.has("Merchant") and ui.toast.text=="Splicing started." and ui.sheet_kind=="lab" and ui.city.ready_count==2 and ui.lab_selected_slot==-1,"splice returns to slots without discovery")
 check(ui.lab_capsules[0].text=="Ready" and ui.lab_capsules[2].text=="Ready" and ui.lab_capsules[1].text.begins_with("Splicing") and not ui.lab_capsules[1].disabled,"working capsule shows countdown and optional finish action")
 ui.lab_capsules[1].pressed.emit()
 check(ui.sheet_kind=="premium_confirm" and ui.premium_confirm_button.disabled,"splicing capsule opens only finish quote; insufficient shards cannot skip")
 ui.premium_back_button.pressed.emit()
 ui.lab_capsules[2].pressed.emit()
 ui.lab_pickers[0].buttons["Business"].pressed.emit()
 check(not ui.lab_pickers[0].buttons.has("Merchant"),"pending profession absent from ingredient picker")
 ui.city.advance(20);ui._refresh()
 check(ui.city.known.has("Merchant") and ui.lab_pickers[0].buttons.has("Merchant"),"completion refreshes the currently open picker")
 ui.lab_back.pressed.emit()
 check(ui.lab_capsules[1].text=="Merchant\nAssign home" and ui.city.clones[2].home==-2,"completed profession stays in selected capsule")
 ui.lab_capsules[1].pressed.emit()
 check(ui.mode=="Move tenant" and ui._vacant_houses()==[3] and ui._vacancy_text(3)=="2 vacant","finished capsule enters map housing selection with own reserved bed")
 ui.cancel_button.pressed.emit()
 check(ui.sheet_kind=="lab" and ui.lab_capsules[1].text.contains("Assign home"),"cancel returns to lab without moving finished clone")
 ui.lab_capsules[1].pressed.emit();ui._map_click(ui._vacancy_label_rect(3).get_center())
 check(ui.city.clones[2].home==3 and ui.city.clones[2].building==-1 and not ui.city.lab_waiting_count(),"manual house selection releases slot and preserves unemployed status")
 ui._open_lab(2);ui.lab_capsules[1].pressed.emit()
 check(ui.lab_pickers[0].buttons["Business"].modulate==Color("bde5a2"),"new discovery immediately highlights newly available category")
 check(ui.lab_pickers[0].rows.get_child(0).text=="Administration" and ui.lab_pickers[0].rows.get_child(1).text=="Business" and ui.lab_pickers[0].rows.get_child(2).text=="Academic","newly compatible category joins the alphabetically sorted bright group above dark categories")
 ui.lab_pickers[0].buttons["Business"].pressed.emit()
 check(ui.lab_pickers[0].buttons.has("Merchant") and ui.lab_pickers[0].buttons["Merchant"].modulate==Color("bde5a2") and not ui.lab_pickers[0].buttons.has("Cashier"),"only discovered compatible business profession highlighted")
 ui.lab_pickers[0].buttons["Merchant"].pressed.emit()
 check(ui.lab_pickers[1].buttons["Administration"].modulate==Color("bde5a2") and ui.lab_pickers[1].buttons["Business"].modulate==Color("bde5a2"),"opposite category hints remain globally available after choosing Merchant")
 ui.lab_pickers[1].buttons["Administration"].pressed.emit()
 check(ui.lab_pickers[1].buttons["Secretary"].modulate==Color("bde5a2") and ui.lab_pickers[1].buttons["Mayor"].modulate==Color("bde5a2"),"Mayor and Secretary remain globally highlighted even with Merchant selected")
 check(ui.lab_pickers[1].rows.get_child(0).text=="Mayor" and ui.lab_pickers[1].rows.get_child(1).text=="Secretary","stable globally available alphabetical order regardless of opposite selection")
 ui.lab_pickers[1].buttons["Mayor"].pressed.emit()
 check(ui.lab_preview.text=="No compatible combination" and not ui.lab_preview_status.visible and ui.lab_action.disabled,"globally highlighted Merchant and Mayor still fail invalid pair")
 var before_invalid=ui.city.ready_count
 ui.lab_action.pressed.emit()
 check(ui.city.ready_count==before_invalid and ui.city.pending_splices.is_empty(),"invalid highlighted pair cannot consume a ready clone")
 ui.lab_pickers[0].back.pressed.emit()
 check(ui.lab_pickers[0].buttons["Administration"].modulate==Color("bde5a2") and ui.lab_pickers[0].buttons["Business"].modulate==Color("bde5a2"),"first picker availability is also independent of selected second gene")
 ui.lab_pickers[0].buttons["Business"].pressed.emit()
 check(ui.lab_pickers[0].buttons["Merchant"].modulate==Color("bde5a2"),"Merchant stays highlighted when Mayor selected in B")
 ui.lab_pickers[1].back.pressed.emit()
 ui.lab_pickers[1].buttons["Administration"].pressed.emit()
 ui.lab_pickers[0].back.pressed.emit()
 check(ui.lab_pickers[1].rows.get_child(0).text=="Mayor" and ui.lab_pickers[1].rows.get_child(1).text=="Secretary","clearing partner leaves global ordering unchanged")
 check(ui.lab_pickers[0].category=="" and ui.lab_pickers[0].selected=="" and ui.lab_pickers[1].buttons["Mayor"].modulate==Color("bde5a2"),"back clears selection without changing other picker availability")
 ui.lab_pickers[0].buttons["Administration"].pressed.emit();ui.lab_pickers[0].buttons["Mayor"].pressed.emit();ui.lab_pickers[1].buttons["Secretary"].pressed.emit()
 check(ui.lab_action.disabled and ui.lab_notice.text.contains("Academy"),"known recipe locked before Academy")
 ui.city.reproduction_unlocked=true;ui._refresh_lab()
 check(ui.lab_preview.text=="Merchant" and ui.lab_preview_status.text=="Discovered" and ui.lab_preview_status.visible,"known recipe shown on two lines after both genes selected")
 await process_frame;await process_frame
 check(ui.lab_preview.get_theme_font_size("font_size")>ui.lab_preview_status.get_theme_font_size("font_size") and ui.lab_preview_status.get_global_rect().position.y>=ui.lab_preview.get_global_rect().end.y and absf(ui.lab_preview.get_global_rect().get_center().x-ui.lab_preview_status.get_global_rect().get_center().x)<1.1,"large centered profession name above smaller centered status")
 check(ui.lab_action.text.contains("00:20"),"duplicate recipe shows profession duration")
 ui.lab_action.pressed.emit()
 check(ui.city.clones.size()==3 and ui.city.known.size()==3 and ui.city.pending_splices.size()==1 and ui.sheet_kind=="lab","same recipe starts duplicate splice")
 ui.city.advance(20);ui._refresh()
 check(ui.city.clones.size()==4 and ui.city.known.size()==3 and ui.city.pending_splices.is_empty() and ui.city.clones[3].home==-2,"duplicate finishes only after its timer and waits for housing")
 ui.lab_capsules[0].pressed.emit()
 ui.lab_pickers[0].buttons["Business"].pressed.emit();ui.lab_pickers[0].buttons["Merchant"].pressed.emit()
 ui.lab_pickers[1].buttons["Administration"].pressed.emit();ui.lab_pickers[1].buttons["Secretary"].pressed.emit()
 check(ui.lab_action.disabled and ui.lab_notice.text.contains("residence"),"housing gates further production")
 ui.lab_pickers[1].back.pressed.emit()
 ui.lab_pickers[1].buttons["Business"].pressed.emit();ui.lab_pickers[1].buttons["Merchant"].pressed.emit()
 check(ui.lab_preview.text=="No compatible combination" and not ui.lab_preview_status.visible and ui.lab_action.disabled,"incompatible pair visibly blocked")
 await process_frame
 check(ui.lab_action.get_global_rect().end.x<=ui.sheet.get_global_rect().end.x and ui.lab_back.get_global_rect().end.y<=ui.sheet.get_global_rect().end.y,"lab action and back stay inside popup")
 var before_close=ui.city.ready_count
 ui._close_sheet()
 check(not ui.sheet.visible and ui.city.ready_count==before_close and ui.city.clones.size()==4 and ui.lab_selected_slot==-1,"closing table does not consume or alter clones")
 ui._splice()
 check(ui.city.ready_count==before_close,"stale splice action after close cannot consume")
 check(ui._lab_time(30)=="00:30" and ui._lab_time(5400)=="1:30:00","countdown formats starter and extended durations")
 ui.city=preload("res://city_model.gd").new()
 ui.gallery_button.pressed.emit()
 await process_frame
 check(ui.sheet_kind=="gallery" and ui.gallery_tabs.size()==3 and ui.gallery_cards.size()==61 and ui.gallery_progress.text=="Professions  2/61","gallery opens profession grid with all 61 records")
 check(ui.gallery_cards["PG003"].text.begins_with("???") and not ui.gallery_cards["PG003"].text.contains("Builder"),"unknown profession name concealed")
 check(ui.sheet.get_global_rect().end.y<=907 and ui.gallery_grid.get_global_rect().end.x<=540,"gallery fits portrait viewport")
 ui.gallery_cards["PG003"].pressed.emit()
 check(ui.gallery_body.get_child(0).text=="Undiscovered profession" and not ui.gallery_body.get_child(2).text.contains("Mayor + Mayor"),"undiscovered formula hidden")
 ui.gallery_back.pressed.emit()
 ui.gallery_cards["PG001"].pressed.emit()
 check(ui.gallery_body.get_child(0).text=="Mayor" and ui.gallery_body.get_child(2).text.contains("Mayor + Builder"),"known profession details available")
 ui.gallery_back.pressed.emit()
 ui.gallery_search.text="Builder";ui.gallery_search.text_changed.emit("Builder")
 check(ui.gallery_cards.is_empty(),"search cannot reveal unknown profession")
 ui.gallery_search.text="Mayor";ui.gallery_search.text_changed.emit("Mayor")
 check(ui.gallery_cards.size()==1 and ui.gallery_cards.has("PG001"),"search filters discovered profession")
 ui.gallery_tabs["Creatures"].pressed.emit()
 check(ui.gallery_cards.size()==12 and ui.gallery_progress.text=="Creatures  0/12  •  Copies 0" and ui.gallery_cards["C001"].text.begins_with("???"),"creature tab has silhouettes and separate unique and copy totals")
 ui.gallery_cards["C001"].pressed.emit()
 check(ui.gallery_body.get_child(0).text=="Undiscovered creature" and ui.gallery_body.get_child(2).text.contains("Small Tree"),"undiscovered creature exposes clue not name")
 ui.city.grant_card("C001","ui-a",2);ui.city.grant_card("C002","ui-b",2)
 ui.gallery_back.pressed.emit()
 check(ui.gallery_progress.text=="Creatures  2/12  •  Copies 4" and ui.gallery_cards["C001"].text.contains("Sprigtail") and ui.gallery_cards["C001"].text.contains("×2"),"collection updates with duplicate quantities")
 ui.gallery_status.select(3);ui.gallery_status.item_selected.emit(3)
 check(ui.gallery_cards.size()==2,"owned filter hides unowned species")
 ui.gallery_tabs["Exchanges"].pressed.emit()
 check(ui.gallery_exchange_buttons.size()==5 and not ui.gallery_exchange_buttons["E001"].disabled and ui.gallery_exchange_buttons["E003"].disabled,"exchange readiness reflects exact required counts")
 var exchange_coins=ui.city.coins
 ui.gallery_exchange_buttons["E001"].pressed.emit()
 check(ui.gallery_confirm!=null and ui.gallery_body.get_child(1).text.contains("remaining 0"),"confirmation previews cards spent and remaining")
 ui.gallery_back.pressed.emit()
 check(ui.city.coins==exchange_coins and ui.city.card_quantity("C001")==2,"cancel exchange preserves inventory and coins")
 ui.gallery_exchange_buttons["E001"].pressed.emit();ui.gallery_confirm.pressed.emit()
 check(ui.city.coins==exchange_coins+5000 and ui.city.card_quantity("C001")==0 and ui.gallery_exchange_buttons["E001"].disabled,"exchange confirm grants reward and refreshes readiness")
 ui.gallery_tabs["Creatures"].pressed.emit()
 check(ui.gallery_progress.text=="Creatures  2/12  •  Copies 0" and ui.gallery_cards["C001"].text.contains("×0"),"spent last copy stays discovered in grid")
 ui.gallery_status.select(3);ui.gallery_status.item_selected.emit(3)
 check(ui.gallery_cards.is_empty(),"owned filter excludes zero-copy discovery")
 ui.city.grant_card("C001","ui-c",4);ui.city.grant_card("C002","ui-d",4)
 ui.gallery_tabs["Exchanges"].pressed.emit();ui.gallery_exchange_buttons["E001"].pressed.emit()
 var stale_confirm=ui.gallery_confirm
 stale_confirm.pressed.emit();stale_confirm.pressed.emit()
 check(ui.city.card_quantity("C001")==2 and ui.city.card_quantity("C002")==2 and ui.city.exchange_history["E001"]==2,"repeated confirmation callback cannot spend additional complete set")
 ui.gallery_tabs["Professions"].pressed.emit()
 for n in range(ui.gallery_category.item_count):
  if ui.gallery_category.get_item_text(n)=="Administration":ui.gallery_category.select(n);ui.gallery_category.item_selected.emit(n)
 check(ui.gallery_cards.size()==3 and ui.gallery_cards.has("PG001") and not ui.gallery_cards.has("PG003"),"profession category filter shows only matching records")
 ui.gallery_cards["PG001"].pressed.emit()
 for node in ui.gallery_body.get_children():
  if node is Button and node.text=="Go to Genesis Lab":node.pressed.emit();break
 check(ui.sheet_kind=="lab" and ui.city.clones.size()==2,"gallery links to lab without acquiring a clone")
 ui.gallery_button.pressed.emit();ui.gallery_tabs["Creatures"].pressed.emit()
 ui.gallery_rarity.select(4);ui.gallery_rarity.item_selected.emit(4)
 check(ui.gallery_cards.size()==1 and ui.gallery_cards.has("C012"),"rarity filter includes matching hidden creatures")
 ui.gallery_rarity.select(0);ui.gallery_rarity.item_selected.emit(0)
 ui.gallery_sort.select(2);ui.gallery_sort.item_selected.emit(2)
 check(ui.gallery_grid.get_child(0)==ui.gallery_cards["C001"] and ui.gallery_grid.get_child(1)==ui.gallery_cards["C002"],"quantity sorting prioritizes owned copies")
 ui._close_sheet();ui.city=preload("res://city_model.gd").new()
 ui._open_build(Vector2i(0,0),"Decorations")
 await process_frame
 check(ui.build_cards["Flower Bed"].text.contains("500 coins") and ui.build_cards["Flower Bed"].text.contains("+1 happiness") and ui.build_cards["Small Tree"].disabled,"decoration card displays cost and happiness, population locked")
 ui.build_cards["Flower Bed"].pressed.emit();ui._map_click(ui.center(Vector2i(0,0)))
 check(ui.mode=="Flower Bed" and not ui.confirmation.disabled and ui.rotate_button.visible,"road-free decoration blueprint uses placement confirmation")
 var decor_coins=ui.city.coins
 ui.confirmation.pressed.emit()
 check(ui.city.coins==decor_coins-500 and ui.happiness_label.text=="Happiness  1/12" and ui.tiles_button.text=="Tiles  10/30","placement updates happiness and capacity HUD")
 ui._open_build(Vector2i(0,2),"Residential")
 check(ui.build_cards["Basic Residence"].text.contains("4,917 coins"),"house card shows actual discounted price")
 ui._open_build(Vector2i(0,1),"Decorations")
 check(ui.build_cards["Park Bench"].text.contains("800 coins"),"decoration remains full price")
 ui.build_button.pressed.emit();ui._map_click(ui.center(Vector2i(0,0)))
 check(ui.sheet_kind=="decoration" and ui.info.text.contains("+1 happiness") and ui.info.text.contains("1.67%"),"decoration detail shows city discount")
 ui.decoration_move_button.pressed.emit()
 check(ui.mode=="Move decoration" and ui.cancel_button.visible,"move decoration supports cancel")
 ui._map_click(ui.center(Vector2i(7,7)))
 check(ui.city.building_at(Vector2i(0,0))==-1 and ui.city.building_at(Vector2i(7,7))>=0 and ui.happiness_label.text=="Happiness  1/12","move keeps happiness and relocates tile")
 ui._map_click(ui.center(Vector2i(7,7)));ui.decoration_remove_button.pressed.emit()
 check(ui.sheet_kind=="decoration_remove" and ui.city.placed_happiness()==1,"removal requires confirmation")
 ui.decoration_confirm.pressed.emit()
 check(ui.city.placed_happiness()==0 and ui.happiness_label.text=="Happiness  0/12" and ui.tiles_button.text=="Tiles  9/30","removal updates capacity and discount")
 ui._open_expansion()
 check(ui.info.text.contains("25,000 coins") and ui.info.text.contains("0.00%"),"expansion shows current discounted price and percent")
 ui.city=preload("res://city_model.gd").new()
 ui.gallery_button.pressed.emit();ui.gallery_tabs["Creatures"].pressed.emit();ui.gallery_survey_button.pressed.emit()
 check(ui.sheet_kind=="surveys" and ui.survey_buttons.size()==12 and ui.survey_progress.text.contains("Complete Farm"),"Gallery survey entry and locked clue list")
 check(ui.survey_buttons["C001"].disabled and ui.survey_rows["C001"].name.text.contains("???"),"unknown wildlife hidden and blocked")
 ui.city._add("Farm",Vector2i(4,4),2,true)
 for k in range(4):ui.city.clones.append({"job":"Mayor","building":-1,"home":-1})
 ui.city.build("Small Tree",Vector2i(0,0),3);ui._refresh()
 check(not ui.survey_buttons["C001"].disabled and ui.survey_buttons["C002"].disabled,"real eligibility enables survey action")
 ui.survey_buttons["C001"].pressed.emit();ui._refresh()
 check(ui.city.survey_state()=="running" and ui.survey_cancel_button.visible and not ui.survey_claim_button.visible and ui.survey_buttons["C001"].disabled,"running survey controls")
 ui.city.advance(30);ui._refresh()
 check(ui.survey_progress.text.contains(ui._lab_time(270)),"survey live countdown")
 ui.city.remove_decoration(ui.city.building_at(Vector2i(0,0)));ui._refresh()
 check(ui.survey_progress.text.contains("Paused") and ui.survey_progress.text.contains("Small Tree"),"removed habitat explains pause")
 ui.city.build("Small Tree",Vector2i(0,0),3);ui.city.advance_offline(270);ui._refresh()
 check(ui.survey_claim_button.visible and not ui.survey_cancel_button.visible,"completed survey claim action")
 ui.survey_claim_button.pressed.emit();ui._refresh()
 check(ui.city.card_quantity("C001")==1 and ui.survey_rows["C001"].name.text.contains("Sprigtail"),"claim reveals name and card")
 ui.survey_buttons["C001"].pressed.emit();ui.survey_cancel_button.pressed.emit()
 check(ui.city.survey_state()=="running" and ui.survey_cancel_button.text.contains("Confirm"),"survey cancellation needs confirmation")
 ui.survey_cancel_button.pressed.emit();ui._refresh()
 check(ui.city.survey_state()=="idle" and ui.city.card_quantity("C001")==1,"cancel leaves inventory intact")
 ui.survey_back_button.pressed.emit()
 check(ui.sheet_kind=="gallery" and ui.gallery_progress.text=="Creatures  1/12  •  Copies 1","return to refreshed collection")
 ui._close_sheet();ui.city=preload("res://city_model.gd").new()
 var rect=Rect2(Vector2.ZERO,Vector2(540,960))
 var visible=ui._visible_grid_cells(rect.grow(128))
 check(visible.has(Vector2i(-1,-1)) and visible.has(Vector2i(8,8)) and visible.size()<2500,"visible grid covers exterior in both directions without enumerating full map")
 var empty=Vector2i(-1,-1)
 ui.build_button.pressed.emit()
 var grid_pos=ui.center(empty)
 var grid_motion=InputEventMouseMotion.new();grid_motion.position=grid_pos;root.push_input(grid_motion)
 var grid_down=InputEventMouseButton.new();grid_down.position=grid_pos;grid_down.button_index=MOUSE_BUTTON_LEFT;grid_down.pressed=true;root.push_input(grid_down)
 var grid_up=InputEventMouseButton.new();grid_up.position=grid_pos;grid_up.button_index=MOUSE_BUTTON_LEFT;root.push_input(grid_up)
 await process_frame
 check(ui.sheet_kind=="build" and ui.target_tile==empty and ui.target_tile!=ui.NO_TILE,"actual exterior mouse click opens construction window and is not sentinel")
 ui.category_buttons["Terrain"].pressed.emit();ui.build_cards["Grass"].pressed.emit()
 ui._map_click(ui.center(empty))
 check(ui.city.terrain_kind(empty)=="grass" and ui.city.tile_used()==9 and ui.mode=="Grass","continuous terrain paint works outside starter before expansion")
 ui.cancel_button.pressed.emit()
 ui.city.terrain.erase(empty)
 ui.build_button.pressed.emit()
 ui._map_click(ui.center(Vector2i(9,9)))
 check(ui.sheet_kind=="build" and ui.target_tile==Vector2i(9,9),"empty tile southeast of starter opens build window without expansion")
 ui._close_sheet()
 var old_origin=ui.origin;var old_zoom=ui.zoom
 ui.origin=Vector2(270,450)-Vector2(64*(-50-20),32*(-50+20))*ui.zoom
 check(ui._visible_grid_cells(rect).has(Vector2i(-50,20)) and ui.tile_at(Vector2(270,450))==Vector2i(-50,20),"panning far away generates clickable grid at camera")
 ui._zoom_at(0.6,Vector2(270,450))
 check(ui.tile_at(Vector2(270,450))==Vector2i(-50,20) and ui._visible_grid_cells(rect).size()<2500,"zoom maintains grid hit testing and bounded rendering")
 ui.origin=old_origin;ui.zoom=old_zoom
 ui._open_expansion()
 check(ui.info.text.contains("Grid already open") and not ui.expansion_button.disabled,"expansion popup shows capacity-only growth and price")
 ui.expansion_button.pressed.emit()
 check(ui.city.capacity==40 and ui.tiles_button.text=="Tiles  9/40" and ui.city.terrain.is_empty() and ui.info.text.contains("Grid already open"),"purchase changes only capacity and HUD")
 ui.city.coins=0;ui._refresh()
 check(ui.expansion_button.disabled,"unaffordable expansion button disabled")
 ui._close_sheet();ui.city.coins=1e8;ui.city.roads_unlocked=true
 ui._open_build(Vector2i(8,6),"Terrain")
 ui.build_cards["New road"].pressed.emit();ui._map_click(ui.center(Vector2i(8,6)))
 check(ui.city.roads.has(Vector2i(8,6)) and ui.city.tile_used()==9,"continuous road tool uses newly expanded terrain without capacity")
 ui.cancel_button.pressed.emit()
 ui._open_build(Vector2i(6,6),"Residential")
 check(ui.build_cards.size()==10 and ui.build_cards["Luxury Residence"].disabled and ui.build_cards["Luxury Residence"].icon!=null,"all ten houses visible, population-locked silhouettes")
 for extra_population in range(28):ui.city.clones.append({"job":"Mayor","building":-1,"home":-1})
 ui._refresh_build_cards()
 check(not ui.build_cards["Luxury Residence"].disabled and ui.build_cards["Luxury Residence"].text.contains("3-tile ∧"),"unlocked catalog displays exact V footprint")
 ui.face=3;ui.build_cards["Luxury Residence"].pressed.emit();ui._map_click(ui.center(Vector2i(6,6)))
 check(not ui.confirmation.disabled and ui.rotate_button.visible,"V blueprint can confirm with road touching non-door side")
 ui.rotate_button.pressed.emit()
 check(ui.face==2 and not ui.confirmation.disabled and ui.city.footprint_cells(ui.mode,ui.target_tile,ui.face).size()==3,"rotation changes real door alignment without adding fourth tile")
 ui.confirmation.pressed.emit()
 check(ui.city.tile_used()==12 and ui.city.building_at(Vector2i(7,7))==-1,"confirm V house consumes only three cells")
 ui.city.advance(90)
 ui._map_click(ui.center(Vector2i(7,6)))
 check(ui.sheet_kind=="residential" and ui.tenant_cards.size()==6 and ui.residence_title.text=="Luxury Residence","tap occupied V wing opens six-bed house popup")
 ui._close_sheet();ui.build_button.pressed.emit();ui._map_click(ui.center(Vector2i(7,7)))
 check(ui.sheet_kind=="build","tap missing V corner opens empty tile construction")
 ui._close_sheet()
 for extra_population in range(220):ui.city.clones.append({"job":"Mayor","building":-1,"home":-1})
 ui.city.add_road(Vector2i(0,8))
 check(ui.city.build("Neo Residential Complex",Vector2i(0,6),3)=="" ,"build real 2x2 advanced residence")
 ui.city.advance(600)
 ui._map_click(ui.center(Vector2i(0,6)));await process_frame
 check(ui.tenant_cards.size()==10 and ui.sheet.size.x==400 and ui.sheet.position.y+ui.sheet.size.y<960,"10-bed residence adapts popup without exceeding portrait")
 ui._close_sheet();ui.city=preload("res://city_model.gd").new()
 ui._open_build(Vector2i(0,0),"Workplaces")
 check(ui.build_cards.size()==33 and ui.build_cards.has("Energy Control Center") and ui.build_cards.has("Memorial Park") and ui.build_cards.has("Gene Therapy Center") and not ui.build_cards.has("Town Hall") and ui.build_cards.has("Civil Registry") and ui.build_cards["Spaceport"].disabled,"all 29 buildable roster workplaces and separate Registry shown")
 ui.city.known["Astronaut"]=true;ui._refresh_build_cards()
 check(ui.build_cards["Spaceport"].disabled and ui.build_cards["Spaceport"].text=="" and ui.build_cards["Spaceport"].tooltip_text.contains("Population"),"future workplace still silhouette until population met")
 for person in range(148):ui.city.clones.append({"job":"Mayor","home":-1,"building":-1})
 ui.city.coins=1;ui._refresh_build_cards()
 check(ui.build_cards["Spaceport"].disabled and ui.build_cards["Spaceport"].text.contains("20,000,000") and ui.build_cards["Spaceport"].icon==null,"discovered and population-gated future building shows actual unaffordable price")
 ui.city.coins=1e8;ui.city.expansion_count=3;ui.city.capacity=60;ui.city.roads_unlocked=true
 ui.city.add_road(Vector2i(8,9));ui._refresh_build_cards()
 check(not ui.build_cards["Spaceport"].disabled and ui.build_cards["Spaceport"].text.contains("10 jobs"),"affordable Spaceport shows exact job count")
 ui.face=3;ui.build_cards["Spaceport"].pressed.emit();ui._map_click(ui.center(Vector2i(8,6)))
 check(not ui.confirmation.disabled and ui.city.footprint_cells(ui.mode,ui.target_tile,ui.face).size()==9,"future blueprint validates exact 3x3 footprint and door")
 ui.confirmation.pressed.emit();ui.city.advance_offline(86400)
 ui._map_click(ui.center(Vector2i(8,6)));await process_frame
 check(ui.sheet_kind=="workplace" and ui.workplace_slots.size()==10 and ui.workplace_title.text=="Spaceport" and ui.workplace_timer.text.contains("03:00:00"),"10-slot Spaceport and three-hour session fit adaptive popup")
 check(ui.sheet.size.x==400 and ui.sheet.position.y+ui.sheet.size.y<960 and ui.workplace_slots.back().resign.get_global_rect().end.y<ui.workplace_rotate.get_global_rect().position.y,"maximum slots inside portrait above action controls")
 ui._close_sheet();ui._open_build(Vector2i(8,2),"Workplaces")
 check(ui.build_cards["Spaceport"].disabled and ui.build_cards["Spaceport"].tooltip_text.contains("Engineering Center"),"duplicate locked before Engineering Center")
 ui.city.add_road(Vector2i(8,3));ui.face=3
 ui.build_cards["Civil Registry"].pressed.emit();ui._map_click(ui.center(Vector2i(8,2)));ui.confirmation.pressed.emit()
 ui._map_click(ui.center(Vector2i(8,2)))
 check(ui.workplace_slots.size()==0 and ui.workplace_timer.text.contains("Construction") and ui.workplace_action_button.visible and not ui.city.rename_unlocked(),"Registry civic service has no employee requirements")
 ui.city.advance_offline(300);ui._refresh()
 check(ui.workplace_timer.tooltip_text=="Name customization unlocked" and not ui.workplace_action_button.visible and ui.workplace_rate.text=="0/s","Registry completion status and zero income")
 ui._open_residence(1);ui.tenant_cards[0].pressed.emit()
 check(not ui.detail_edit_button.disabled,"completed Registry genuinely enables resident name editing")
 ui._close_sheet();ui.city.known["Architect"]=true;ui.city.add_road(Vector2i(5,10))
 ui.city.build("Engineering Center",Vector2i(5,8),3);ui.city.advance_offline(9000)
 ui._open_build(Vector2i(0,0),"Workplaces")
 check(not ui.build_cards["Spaceport"].disabled and ui.city.duplicate_unlocked,"Engineering Center unlocks duplicate catalog choice")
 ui._close_sheet();ui.city.known["Builder"]=true
 ui.city.add_road(Vector2i(0,1));ui.city.add_road(Vector2i(6,1))
 check(ui.city.build("Construction Office",Vector2i(0,0),3)=="" and ui.city.build("Construction Office",Vector2i(6,0),3)=="","create two copies for vacancy UI")
 ui.city.advance_offline(30)
 var office_a=ui.city.building_at(Vector2i(0,0));var office_b=ui.city.building_at(Vector2i(6,0))
 ui._open_residence(1);ui.tenant_cards[1].pressed.emit();ui.detail_find_button.pressed.emit()
 check(ui.vacancy_buttons.has(office_a) and ui.vacancy_buttons.has(office_b) and ui.vacancy_buttons[office_a].text!=ui.vacancy_buttons[office_b].text,"duplicate employer vacancies distinguish map coordinates")
 ui.vacancy_buttons[office_b].pressed.emit()
 check(ui.city.clones[1].building==office_b,"vacancy transfer targets selected duplicate instance")
 ui._close_sheet();ui.city=preload("res://city_model.gd").new();ui.city.maintenance_wait=0
 var patterns={}
 var valid_icons=true
 for kind in ui.city.SPECS:
  for issue in ui.city.SPECS[kind].get("issues",[]):
   if not ui.maintenance_icons.has(issue.to_lower()):valid_icons=false
 for key in ui.maintenance_icons:
  var pixels=ui.maintenance_icons[key].get_image().get_data().hex_encode()
  if patterns.has(pixels):valid_icons=false
  patterns[pixels]=true
 check(valid_icons and patterns.size()==23,"23 distinct pixel issue icons cover every configured issue")
 ui.city._raise_issue(0,"Plumbing");ui._refresh()
 check(ui._maintenance_badge_rect(0).size.x==36 and ui._maintenance_badge_rect(1).size==Vector2.ZERO,"only affected structure has a badge above map")
 ui._map_click(ui._maintenance_badge_rect(0).get_center());await process_frame
 check(ui.sheet_kind=="workplace" and ui.selected==0 and ui.workplace_repair_button.visible and ui.workplace_repair_button.text.contains("Repair · 60 coins") and ui.workplace_rate.text=="2/s" and ui.workplace_repair_button.text.contains("25% income"),"tap issue badge opens affected workplace and exact repair fee")
 check(ui.workplace_repair_button.icon==ui.maintenance_icons["plumbing"] and ui.sheet.size.x==400 and ui.sheet.position.y+ui.sheet.size.y<960,"correct issue icon and adaptive compact popup")
 check(ui.workplace_move.disabled and ui.workplace_rotate.disabled and ui.workplace_sell.disabled and not ui.workplace_action_button.visible and ui.workplace_slots.all(func(slot):return slot.card.disabled and slot.transfer.disabled and slot.resign.disabled),"unpaid issue disables all workplace management controls")
 ui.workplace_move.pressed.emit()
 check(ui.sheet_kind=="workplace" and ui.relocating_workplace==-1,"stale relocation action cannot bypass repair")
 ui.city.coins=0;ui._refresh()
 check(ui.workplace_repair_button.disabled,"unaffordable repairs disabled")
 ui.city.buildings[0].work_left=0;ui._refresh()
 check(ui._recharge_badge_rect(0).has_area() and ui.workplace_move.disabled and ui.workplace_timer.tooltip_text.contains("25% income"),"unpaid expired workplace can energize despite no repair coins")
 check(not ui._recharge_badge_rect(0).intersects(ui._maintenance_badge_rect(0)),"recharge and unpaid issue badges are separate")
 ui._close_sheet();ui._map_click(ui._recharge_badge_rect(0).get_center())
 check(not ui.sheet.visible,"unpaid damage can be energized without opening popup")
 ui._open_workplace(0)
 check(ui.city.coins==0 and ui.city.work_remaining(0)==300 and ui.workplace_rate.text=="2/s" and ui.workplace_repair_button.visible,"manual energizing unpaid workplace is free and retains issue")

 ui.city.coins=1000;ui._refresh();ui.workplace_repair_button.pressed.emit()
 check(ui.city.coins==940 and ui.workplace_repair_button.disabled and ui.workplace_repair_button.text.contains("01:00") and ui._maintenance_badge_rect(0).size.x==78,"repair paid once; countdown on popup and widened map badge")
 ui.city.buildings[0].work_left=0;ui._refresh()
 check(ui._recharge_badge_rect(0).has_area() and ui.workplace_timer.tooltip_text.contains("40% income"),"paid repair allows expired workplace energizing")
 check(not ui._recharge_badge_rect(0).intersects(ui._maintenance_badge_rect(0)),"recharge and repair countdown badges are separate")
 ui._close_sheet();ui._map_click(ui._recharge_badge_rect(0).get_center());ui._open_workplace(0)
 check(ui.city.work_remaining(0)==300 and ui.city.maintenance_state(0).remaining==60 and ui.workplace_rate.text=="3.2/s","energizing does not reset repair countdown")
 ui.city.advance(30);ui._refresh()
 check(ui.workplace_repair_button.text.contains("00:30") and ui.workplace_rate.text=="3.2/s" and ui.workplace_repair_button.text.contains("40% income") and ui.workplace_move.disabled and ui.workplace_rotate.disabled,"live repair countdown at 40% rate and locks management")
 ui._open_residence(1);ui.tenant_cards[0].pressed.emit()
 check(ui.detail_earnings.text=="2 (+0) coins/sec" and ui.detail_bonus.text.contains("Maintenance −60%") and ui.detail_find_button.disabled,"tenant displays reduced earnings and cannot transfer from damaged workplace")
 ui._close_sheet();ui._map_click(ui._maintenance_badge_rect(0).get_center())
 ui.city.advance_offline(30);ui._refresh()
 check(not ui.workplace_repair_button.visible and ui._maintenance_badge_rect(0).size==Vector2.ZERO and ui.workplace_rate.text=="8/s" and not ui.workplace_move.disabled and not ui.workplace_rotate.disabled and not ui.workplace_slots[0].transfer.disabled,"repair completion removes badge and restores normal income and management")
 ui._close_sheet();ui.city=preload("res://city_model.gd").new();ui.city.expansion_count=3;ui.city.capacity=60;ui.city.roads_unlocked=true
 ui.city.add_road(Vector2i(6,9));ui.city._add("Spaceport",Vector2i(6,6),3,true)
 var space_idx=ui.city.building_at(Vector2i(6,6))
 ui.city.clones[0].job="Astronaut";ui.city.clones[0].building=space_idx
 ui.city.maintenance_wait=0;ui.city._raise_issue(space_idx,"Launch systems");ui._open_workplace(space_idx);await process_frame
 check(ui.workplace_slots.size()==10 and ui.workplace_repair_button.visible and ui.sheet.get_global_rect().end.y<=901 and ui.workplace_sell.get_global_rect().end.y<=ui.sheet.get_global_rect().end.y,"damaged ten-slot workplace and all controls remain inside portrait popup")
 ui._close_sheet();ui.city=preload("res://city_model.gd").new()
 ui.daily_button.pressed.emit();await process_frame
 check(ui.sheet_kind=="rewards" and ui.reward_daily_cells.size()==7 and not ui.reward_claim_button.disabled,"seven-day calendar accessible from shortcut")
 check(ui.sheet.get_global_rect().end.y<=907 and ui.sheet.get_global_rect().end.x<=540,"daily popup portrait bounds")
 var reward_before=ui.city.coins
 ui.reward_claim_button.pressed.emit();await process_frame
 check(ui.city.daily_claim_count==1 and ui.city.coins>=reward_before+2400 and ui.reward_claim_button.disabled and ui.reward_feedback.text.contains("Received:"),"daily claim updates panel and balance")
 ui.reward_claim_button.pressed.emit()
 check(ui.city.daily_claim_count==1,"direct repeated daily signal cannot replay")
 ui.reward_view="Achievements";ui._open_rewards();await process_frame
 check(ui.reward_achievement_buttons.size()==12 and ui.reward_achievement_buttons["A007"].disabled,"achievement rows and locked state")
 ui.city.roads_unlocked=true;ui._refresh_rewards()
 check(not ui.reward_achievement_buttons["A007"].disabled,"achievement becomes claimable live")
 ui.reward_achievement_buttons["A007"].pressed.emit();await process_frame
 check(ui.city.card_quantity("C002")==1 and ui.reward_achievement_buttons["A007"].disabled and ui.reward_feedback.text.contains("Petalwing"),"achievement claim and card reveal")
 ui.city.gene_shards=7;ui._refresh()
 check(ui.shards_label.text=="Shards  7","live Gene Shard balance in header")
 ui._close_sheet()
 ui.city=preload("res://city_model.gd").new()
 ui.city.buildings[0].work_left=0
 ui._open_quick("Daily rewards");await process_frame
 check(ui.reward_status.text.contains("Max CPS 8") and ui.reward_daily_cells[0].text.contains("2,400 coins"),"daily live Max CPS and coin preview even when work timer expired")
 ui.city.resign_worker(0,0);ui._refresh_rewards()
 check(ui.reward_daily_cells[0].text.contains("900 coins"),"daily coin preview changes with staffing")
 ui._close_sheet();ui.city=preload("res://city_model.gd").new()
 ui.city._add(ui.city.ENERGY_BUILDING,Vector2i(6,2),3,true)
 ui.city.buildings[0].work_left=0;ui._map_click(ui.center(Vector2i(6,2)));await process_frame
 check(ui.sheet_kind=="workplace" and ui.workplace_title.text=="Energy Control Center" and ui.workplace_action_button.text.contains("Energize all") and not ui.workplace_action_button.disabled,"energy control center opens one-tap citywide action")
 ui.workplace_action_button.pressed.emit()
 check(ui.city.work_remaining(0)==300 and ui.workplace_action_button.disabled and ui.workplace_timer.text.contains("01:00:00"),"one tap activates work and shows one-hour cooldown")
 ui.speed=10.0;ui._process(1.0);ui.speed=1.0
 check(ui.city.energize_cooldown==3599 and ui.city.work_remaining(0)==290,"debug 10x speed does not accelerate cooldown")
 ui.city.advance_energize(44);ui._refresh_workplace()
 check(ui.workplace_timer.text.contains("00:59:15"),"live cooldown display")
 ui._close_sheet()
 ui.city=preload("res://city_model.gd").new();ui.city.gene_shards=23
 ui._open_quick("Shop")
 check(ui.shop_conversion_buttons[1].text.contains("2,400") and not ui.shop_conversion_buttons[1].disabled,"shop shows affordable exact max-CPS conversion")
 ui.shop_conversion_buttons[1].pressed.emit()
 var old_shards=ui.city.gene_shards;var old_balance=ui.city.coins
 check(ui.sheet_kind=="premium_confirm" and not ui.premium_confirm_button.disabled,"conversion requires explicit confirmation")
 ui.set_process(false)
 await process_frame
 await process_frame
 await process_frame
 check(ui.sheet.get_global_rect().end.x<=540 and ui.sheet.get_global_rect().end.y<=907 and ui.premium_back_button.get_global_rect().end.y<=ui.sheet.get_global_rect().end.y,"premium confirmation fits portrait screen")
 ui.set_process(true)
 var stale_premium=ui.premium_confirm_button
 ui.premium_back_button.pressed.emit()
 stale_premium.pressed.emit()
 check(ui.city.gene_shards==old_shards and ui.city.coins==old_balance,"cancel prevents stale confirmation from spending")
 ui.shop_conversion_buttons[1].pressed.emit();ui.premium_confirm_button.pressed.emit()
 check(ui.sheet_kind=="shop" and ui.city.gene_shards==22 and ui.city.coins==old_balance+2400,"confirmed conversion settles once and updates header")
 ui._open_expansion();ui.shard_expansion_button.pressed.emit()
 check(ui.sheet_kind=="premium_confirm" and not ui.premium_confirm_button.disabled,"expansion discount quote visible")
 ui.premium_confirm_button.pressed.emit()
 check(ui.city.capacity==40 and ui.city.gene_shards==12 and ui.sheet_kind=="expansion","discounted expansion spends ten shards")
 ui.city.build("Basic Residence",Vector2i(0,2),3)
 ui._open_residence(3);ui.house_upgrade_button.pressed.emit()
 check(ui.sheet_kind=="premium_confirm","unfinished residence offers construction skip quote")
 ui.premium_confirm_button.pressed.emit()
 check(ui.city.housing()==4 and ui.city.gene_shards==11 and ui.sheet_kind=="residential","confirmed residence skip completes housing")
 ui.city.advance(30);ui.city.splice("Mayor","Mayor");ui._open_lab(2)
 ui.lab_capsules[0].pressed.emit()
 check(ui.sheet_kind=="premium_confirm" and not ui.premium_confirm_button.disabled,"pending capsule offers finish quote")
 ui.premium_confirm_button.pressed.emit()
 check(ui.city.known.has("Builder") and ui.city.pending_splices.is_empty() and ui.city.gene_shards==10 and ui.sheet_kind=="lab","confirmed splice skip discovers only completed clone")
 ui._open_packs();check(not ui.pack_button.disabled,"pack affordable at exactly ten shards")
 ui.pack_button.pressed.emit()
 check(ui.sheet_kind=="premium_confirm","pack odds and confirmation shown before random draw")
 var stale_pack=ui.premium_confirm_button
 ui.premium_confirm_button.pressed.emit()
 check(ui.sheet_kind=="pack_results" and ui.city.gene_shards==0 and ui.city.collection_total()==5 and ui.city.premium_pack_count==1,"pack confirmation grants five cards and results")
 stale_pack.pressed.emit()
 check(ui.city.collection_total()==5 and ui.city.premium_pack_count==1,"stale pack confirmation cannot replay")
 # Move a fully staffed Town Hall without rebuilding or restarting the shift.
 ui.city=load("res://city_model.gd").new()
 ui.city.buildings[0].work_left=204.0
 ui._open_workplace(0)
 var relocation_before=ui.city.buildings[0].duplicate(true)
 ui.workplace_move.pressed.emit()
 check(ui.relocating_workplace==0 and ui.build_mode and ui.mode=="Town Hall" and ui.cancel_button.visible,"workplace relocate enters placement mode")
 ui._map_click(ui.center(Vector2i(3,3)))
 check(ui.confirmation.disabled,"relocation rejects a road tile")
 ui._map_click(ui.center(Vector2i(4,4)))
 check(not ui.confirmation.disabled and ui.confirmation.visible,"road-connected relocation preview is confirmable")
 ui.cancel_button.pressed.emit()
 check(ui.sheet_kind=="workplace" and ui.city.buildings[0]==relocation_before,"cancel leaves workplace unchanged")
 ui.workplace_move.pressed.emit()
 ui._map_click(ui.center(Vector2i(4,4)))
 ui.confirmation.pressed.emit()
 check(ui.city.buildings[0].pos==Vector2i(4,4) and ui.city.buildings[0].work_left==204.0 and ui.city.clones[0].building==0 and ui.city.clones[1].building==0,"relocation keeps both staff and exact 3:24 work time")
 check(ui.relocating_workplace==-1 and not ui.build_mode and ui.city.tile_used()==9 and ui.city.coins==50000,"relocation is free and preserves capacity")
 ui.city=load("res://city_model.gd").new();ui._open_workplace(0)
 ui.workplace_move.pressed.emit();ui._map_click(ui.center(Vector2i(4,4)))
 check(not ui.confirmation.disabled,"healthy relocation initially available")
 ui.city.maintenance_wait=0;ui.city._raise_issue(0,"Plumbing");ui._refresh()
 check(ui.confirmation.disabled and ui.rotate_button.disabled,"new issue during relocation prevents confirm or rotate")
 ui.confirmation.pressed.emit()
 check(ui.city.buildings[0].pos==Vector2i(4,1) and ui.relocating_workplace==0,"stale confirm cannot move damaged structure")
 ui.cancel_button.pressed.emit()
 check(ui.sheet_kind=="workplace" and ui.workplace_repair_button.visible and ui.workplace_move.disabled,"cancel returns to damaged workplace for repair")
 ui._close_sheet();ui.city=load("res://city_model.gd").new();ui.speed=1
 ui.city.phenomenon_tier=2;ui.city.phenomenon_wait=0
 ui._process(0.25)
 check(ui.phenomenon_dim.visible and ui.phenomenon_art.texture!=null and ui.phenomenon_title.text!="" and ui.phenomenon_effect.text!="" and ui.phenomenon_duration.text.begins_with("Duration:"),"online phenomenon opens art, title, effect, duration and confirmation")
 check(not ui.phenomenon_indicator.visible,"indicator waits for announcement confirmation")
 ui.set_process(false);await process_frame;await process_frame
 check(ui.phenomenon_confirm.get_global_rect().end.y<=960 and ui.phenomenon_confirm.get_global_rect().position.x>=0 and ui.phenomenon_confirm.get_global_rect().end.x<=540,"phenomenon confirmation fits portrait viewport")
 var event_timer=ui.city.active_phenomenon.remaining
 ui.phenomenon_confirm.pressed.emit()
 check(not ui.phenomenon_dim.visible and ui.phenomenon_indicator.visible and ui.city.active_phenomenon.remaining==event_timer,"confirm reveals icon/timer without resetting event")
 check(ui.phenomenon_indicator.get_global_rect().position.x>=72 and ui.phenomenon_indicator.get_global_rect().end.x<=480 and ui.phenomenon_indicator.position.y>ui.header.position.y+ui.header.size.y,"indicator centered below header without covering side shortcuts")
 ui.city.active_phenomenon.clear();ui.city.phenomenon_tier=2;ui.city._phenomenon_start("genetic_instability")
 ui._open_lab(2);ui._refresh()
 check(ui.lab_capsules[0].text.begins_with("Paused") and ui.phenomenon_timer.text.contains("Genetic Instability"),"genesis capsule and header indicate frozen production")
 ui.city.active_phenomenon.clear();ui.city._phenomenon_start("cyberattack")
 ui.city.buildings[0].work_left=0;ui._open_workplace(0)
 check(not ui._recharge_badge_rect(0).has_area() and ui.workplace_timer.text.contains("Hacked") and ui.workplace_repair_button.icon==ui.maintenance_icons["hacked system"],"hacked workplace shows unique badge and disabled energize")
 ui.city.advance_offline(10);ui._refresh()
 check(ui.phenomenon_indicator.visible and ui.phenomenon_timer.text.contains("hacked"),"persistent cyber indicator after announcement window")
 ui.city.start_repair(0);ui.city.advance_offline(60);ui._refresh()
 check(not ui.phenomenon_indicator.visible and ui._recharge_badge_rect(0).has_area(),"completed cyber repair removes indicator and unlocks energize")
 # Verify real settled modal rects, including switching between differently sized panels.
 ui._close_sheet();ui.city=load("res://city_model.gd").new()
 var popup_cases=[
  ["Residence",func():ui._open_residence(1)],
  ["Workplace",func():ui._open_workplace(0)],
  ["Build",func():ui._open_build(Vector2i(0,0))],
  ["Shop",func():ui._open_shop()],
  ["Expansion",func():ui._open_expansion()],
  ["Daily rewards",func():ui._open_rewards()],
  ["Gallery",func():ui._open_gallery()],
  ["Packs",func():ui._open_packs()],
  ["Surveys",func():ui._open_surveys()],
  ["Road",func():ui._open_road(Vector2i(3,7))],
  ["Test",func():ui._open_test()],
  ["Reset confirmation",func():ui._open_reset_confirm()],
  ["Offline summary",func():ui._open_offline_summary({"elapsed":20,"earned":5,"blanks":1,"status":"loaded"})],
  ["Premium confirmation",func():ui._open_premium_confirm("Finish now","Sample confirmation",1,0,func():pass,func():pass)],
  ["Genesis Lab",func():ui._open_lab(2)],
  ["Splicing Table",func():ui.city.ready_count=1;ui._open_lab(2);ui._open_lab_splice(0)],
  ["Worker picker",func():ui._open_workplace(0);ui._open_worker_picker("Secretary")]
 ]
 for entry in popup_cases:
  entry[1].call()
  await process_frame;await process_frame;await process_frame
  check(ui.sheet.visible and centered(ui.sheet),entry[0]+" centered in portrait viewport")
 ui._open_residence(1)
 await process_frame;await process_frame
 var residence_rect=ui.sheet.get_global_rect()
 var body_rect=ui.sheet_content.get_global_rect()
 check(absf((body_rect.position.x-residence_rect.position.x)-(residence_rect.end.x-body_rect.end.x))<1.1,"residential content has equal horizontal margins")
 ui._open_tenant_detail(0)
 await process_frame;await process_frame
 check(ui.tenant_detail.visible and centered(ui.tenant_detail),"tenant detail centered")
 ui._open_vacancies(0,"tenant")
 await process_frame;await process_frame
 check(ui.vacancy_panel.visible and centered(ui.vacancy_panel),"vacancy overlay centered")
 ui._close_sheet();ui._open_workplace(0)
 await process_frame;await process_frame
 check(absf(ui.workplace_title.get_global_rect().get_center().x-ui.sheet.get_global_rect().get_center().x)<1.1 and ui.workplace_full_icon.get_global_rect().end.x<=ui.workplace_rate.get_global_rect().position.x and ui.workplace_close.get_global_rect().end.x>=ui.sheet.get_global_rect().end.x-13,"workplace title center, star before CPS, close right")
 ui.workplace_close.pressed.emit();check(not ui.sheet.visible,"workplace header close works")
 ui._open_residence(1);ui.residence_close.pressed.emit();check(not ui.sheet.visible,"residential header close works")
 ui.city.phenomenon_tier=2;ui.city._phenomenon_start("productivity")
 ui._show_phenomenon(ui.city.latest_phenomenon_event)
 await process_frame;await process_frame
 check(centered(ui.phenomenon_panel),"phenomenon announcement centered")
 ui.phenomenon_confirm.pressed.emit()
 # All known professions: no highlight but regular reproduction is selectable.
 ui.city=load("res://city_model.gd").new()
 ui.city._add("Basic Residence",Vector2i(0,2),3,true)
 for job in ui.city.profession_categories:ui.city.known[job]=true
 ui.city.ready_count=1
 ui._open_lab(2);ui._open_lab_splice(0)
 for picker in ui.lab_pickers:
  check(picker.buttons.values().all(func(b):return b.modulate==Color("788681") and not b.disabled),"fully discovered category lists all dim and enabled")
 for n in range(2):
  ui._lab_picker_category(n,"Administration")
  check(ui.lab_pickers[n].buttons.values().all(func(b):return b.modulate==Color("788681") and not b.disabled),"fully discovered profession boxes all dim and enabled")
 ui._lab_picker_choose(0,"Mayor");ui._lab_picker_choose(1,"Secretary")
 check(ui.lab_action.disabled and ui.lab_notice.text.contains("Academy"),"dim known recipe gated before Academy")
 ui.city.reproduction_unlocked=true;ui._refresh_lab()
 check(not ui.lab_action.disabled and ui.lab_preview.text.contains("Merchant"),"dim known recipe remains reproducible after Academy")
 ui.lab_action.pressed.emit()
 check(ui.city.pending_splices.size()==1 and ui.sheet_kind=="lab","reproduction starts from dim selections")
 # Exercise real Window stretch transforms rather than only the 540×960 fixture.
 ui._close_sheet();ui.city=load("res://city_model.gd").new()
 check(ProjectSettings.get_setting("display/window/stretch/aspect")=="expand","project uses expand aspect without forced 9:16 letterbox")
 root.content_scale_size=Vector2i(540,960)
 root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
 root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
 for screen in [Vector2i(360,640),Vector2i(720,1600),Vector2i(1080,2340),Vector2i(800,1280),Vector2i(1200,1600)]:
  root.size=screen
  await process_frame;await process_frame;await process_frame
  var screen_name="%d×%d"%[screen.x,screen.y]
  var logical:Vector2=ui.size
  print("Screen ",screen_name," logical ",logical)
  check(absf(logical.aspect()-Vector2(screen).aspect())<0.01 and logical.x>=539 and logical.y>=959,screen_name+" expands logical viewport to actual screen ratio")
  for entry in popup_cases:
   entry[1].call()
   await process_frame;await process_frame;await process_frame
   check(ui.sheet.visible and centered(ui.sheet,logical),screen_name+" "+entry[0]+" centered")
   check((root.get_final_transform()*ui.sheet.get_global_rect().get_center()).distance_to(Vector2(screen)/2.0)<2.0,screen_name+" "+entry[0]+" physical center")
   var sheet_rect=ui.sheet.get_global_rect()
   var content_rect=ui.sheet_content.get_global_rect()
   check(absf((content_rect.position.x-sheet_rect.position.x)-(sheet_rect.end.x-content_rect.end.x))<1.1,screen_name+" "+entry[0]+" equal side margins")
  ui._open_residence(1);ui._open_tenant_detail(0)
  await process_frame;await process_frame
  check(centered(ui.sheet,logical) and centered(ui.tenant_detail,logical) and ui.detail_dim.size.is_equal_approx(logical),screen_name+" residence and tenant overlay with full dimmer")
  ui._open_vacancies(0,"tenant")
  await process_frame;await process_frame
  check(centered(ui.vacancy_panel,logical),screen_name+" vacancy centered")
  ui._close_sheet();ui.city.phenomenon_tier=2;ui.city.active_phenomenon.clear();ui.city._phenomenon_start("productivity")
  ui._show_phenomenon(ui.city.latest_phenomenon_event)
  await process_frame;await process_frame
  check(centered(ui.phenomenon_panel,logical) and ui.phenomenon_dim.size.is_equal_approx(logical),screen_name+" phenomenon centered and dimmer covers screen")
  ui.phenomenon_confirm.pressed.emit()
  ui._open_workplace(0);ui.city.maintenance_wait=0
  ui.city._raise_issue(0,"Plumbing");ui._refresh()
  await process_frame;await process_frame;await process_frame
  check(centered(ui.sheet,logical) and ui.workplace_repair_button.visible,screen_name+" damaged workplace centered after growing")
  check(ui.header.get_global_rect().end.x<=logical.x and ui.speed_label.get_global_rect().end.y<=logical.y and ui.shuttle_button.get_global_rect().end.x<=logical.x,screen_name+" HUD stays within screen")
  ui._close_sheet();ui.city=load("res://city_model.gd").new()
 # Resize while a popup is open (split-screen or device-size change).
 ui._open_lab(2)
 root.size=Vector2i(720,1600)
 await process_frame;await process_frame;await process_frame
 check(centered(ui.sheet,ui.size),"open Genesis Lab recenters on viewport resize")
 root.size=Vector2i(540,960)
 await process_frame;await process_frame;await process_frame
 check(centered(ui.sheet),"open Genesis Lab recenters on return to 9:16")
 ui._open_build(Vector2i(0,0),"Workplaces")
 await process_frame;await process_frame;await process_frame
 var scroll_test=ui.sheet_scroll.get_global_rect().get_center()
 var wheel=InputEventMouseButton.new();wheel.position=scroll_test;wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN;wheel.pressed=true
 root.push_input(wheel)
 await process_frame;await process_frame
 check(ui.sheet_scroll.scroll_vertical>0 and not ui.sheet_scroll.get_v_scroll_bar().visible,"outer popup scrolls with wheel without asymmetric scrollbar gutter")

 ui._close_sheet();ui.city=load("res://city_model.gd").new();ui.city.buildings[0].work_left=0
 var recharge_point=ui._recharge_badge_rect(0).get_center()
 ui._set_build_mode(true);ui._map_click(recharge_point)
 check(ui.city.work_remaining(0)==0,"build mode cannot activate recharge badge")
 ui._close_sheet()
 var recharge_down=InputEventMouseButton.new();recharge_down.position=recharge_point;recharge_down.button_index=MOUSE_BUTTON_LEFT;recharge_down.pressed=true
 var recharge_up=InputEventMouseButton.new();recharge_up.position=recharge_point;recharge_up.button_index=MOUSE_BUTTON_LEFT;recharge_up.pressed=false
 root.push_input(recharge_down);root.push_input(recharge_up)
 check(ui.city.work_remaining(0)==300 and not ui.sheet.visible,"actual map pointer input activates badge without popup")
 # Two eligible workplaces can be individually recharged without reopening panels.
 ui.city._add("Construction Office",Vector2i(2,0),2,true)
 var second_workplace=ui.city.buildings.size()-1
 ui.city.clones[1].building=second_workplace
 ui.city.buildings[0].work_left=1
 ui.city.buildings[second_workplace].work_left=0
 ui.city.advance(1);ui._refresh()
 check(ui._recharge_badge_rect(0).has_area() and ui._recharge_badge_rect(second_workplace).has_area(),"badges appear on both workplaces when sessions expire")
 var initial_badge=ui._recharge_badge_rect(second_workplace).get_center()
 ui.origin+=Vector2(13,21)
 check(ui._recharge_badge_rect(second_workplace).get_center().is_equal_approx(initial_badge+Vector2(13,21)),"recharge target follows map pan")
 ui._map_click(ui._recharge_badge_rect(second_workplace).get_center())
 check(ui.city.work_remaining(second_workplace)>0 and ui.city.work_remaining(0)==0 and not ui.sheet.visible,"first recharge affects only tapped workplace")
 ui._map_click(ui._recharge_badge_rect(0).get_center())
 check(ui.city.work_remaining(0)>0 and not ui.sheet.visible,"second recharge can follow immediately without popup")
 ui.city.buildings[0].work_left=0
 var body_point=ui.center(ui.city.buildings[0].pos)
 recharge_down.position=body_point;recharge_up.position=body_point
 root.push_input(recharge_down);root.push_input(recharge_up)
 check(ui.city.work_remaining(0)==300 and not ui.sheet.visible,"actual pointer first building tap recharges")
 root.push_input(recharge_down);root.push_input(recharge_up)
 check(ui.sheet_kind=="workplace" and ui.selected==0 and ui.city.work_remaining(0)==300,"actual pointer second building tap opens popup")
 ui._close_sheet();ui.city.buildings[0].work_left=300
 ui.city.maintenance_wait=0;ui.city._raise_issue(0,"Plumbing");ui.city.buildings[0].work_left=0
 check(ui._maintenance_badge_rect(0).has_area() and ui._recharge_badge_rect(0).has_area(),"ordinary failure and expired shift fixture has both badges")
 ui._map_click(ui._maintenance_badge_rect(0).get_center())
 check(ui.sheet_kind=="workplace" and ui.city.work_remaining(0)==0,"repair badge still opens issue immediately even when recharge eligible")
 ui._close_sheet();ui._map_click(body_point)
 check(ui.city.work_remaining(0)==300 and not ui.sheet.visible and is_equal_approx(ui.city.workplace_income(0),1.25),"damaged workplace body tap recharges at reduced income")
 ui._close_sheet();ui.city=load("res://city_model.gd").new();ui.city.phenomenon_tier=2;ui.city._phenomenon_start("cyberattack");ui.city.buildings[0].work_left=0
 ui._map_click(ui.center(ui.city.buildings[0].pos))
 check(ui.sheet_kind=="workplace" and ui.city.work_remaining(0)==0 and ui.city.is_hacked(0),"hacked workplace opens repair details without recharging")
 ui._close_sheet();ui.city=load("res://city_model.gd").new();ui.city.resign_worker(0,0);ui.city.resign_worker(0,1);ui.city.buildings[0].work_left=0
 ui._map_click(ui.center(ui.city.buildings[0].pos))
 check(ui.sheet_kind=="workplace" and ui.city.work_remaining(0)==0,"unstaffed workplace opens staffing details rather than charging")

 ui.origin-=Vector2(13,21)

 # Reproduce the real long-text shard quote (not just the short dummy prompt).
 ui._close_sheet();ui.city=load("res://city_model.gd").new()
 ui.city.build("Basic Residence",Vector2i(0,2),3);ui.city.advance(90)
 check(ui.city.splice("Mayor","Mayor")=="Splicing started.","real pending splice fixture for quote")
 var pending_slot=0
 for slot in range(3):
  if ui.city.lab_slots()[slot].status=="splicing":pending_slot=slot
 check(ui.city.build("Basic Residence",Vector2i(7,2),3)=="","construction quote fixture beside road")
 var construction_idx=ui.city.buildings.size()-1
 var quotes=[
  ["Finish splicing",func():ui._open_lab(2);ui._select_lab_capsule(pending_slot)],
  ["Finish construction",func():ui._open_construction_finish(construction_idx)],
  ["Discounted expansion",func():ui._open_expansion();ui._confirm_shard_expansion()],
  ["Convert Gene Shards",func():ui._open_shop();ui._confirm_conversion(1)],
  ["Open premium pack",func():ui._open_packs();ui._confirm_pack("Shop")]
 ]
 for screen in [Vector2i(360,640),Vector2i(477,839),Vector2i(720,1600),Vector2i(1200,1600)]:
  root.size=screen
  await process_frame;await process_frame
  for entry in quotes:
   ui._open_gallery() # Transition from wide menu to compact quote.
   entry[1].call()
   await process_frame
   var panel_bounds=ui.sheet.get_global_rect()
   var body_bounds=ui.sheet_content.get_global_rect()
   var scroll_bounds=ui.sheet_scroll.get_global_rect()
   var desc=ui.sheet_content.get_child(0)
   var correct=ui.sheet_kind=="premium_confirm" and ui.sheet_title.text==entry[0]
   check(correct and centered(ui.sheet,ui.size) and absf(ui.sheet.size.x-400)<1.1 and body_bounds.position.x>=panel_bounds.position.x and body_bounds.end.x<=panel_bounds.end.x and scroll_bounds.end.x<=panel_bounds.end.x,str(screen)+" "+entry[0]+" first-frame width and center")
   check(desc is Label and desc.get_line_count()>=2 and desc.get_global_rect().end.x<=panel_bounds.end.x and ui.premium_confirm_button.get_global_rect().end.y<=scroll_bounds.end.y and ui.premium_back_button.get_global_rect().end.y<=scroll_bounds.end.y,str(screen)+" "+entry[0]+" wrapped quote and both actions fully visible")
   await process_frame;await process_frame
   check(correct and is_instance_valid(ui.premium_confirm_button) and centered(ui.sheet,ui.size) and ui.sheet_content.get_global_rect().end.x<=ui.sheet.get_global_rect().end.x and ui.premium_confirm_button.disabled,str(screen)+" "+entry[0]+" settled quote with insufficient shards")
   if correct and is_instance_valid(ui.premium_back_button):ui.premium_back_button.pressed.emit()
 root.size=Vector2i(540,960)
 await process_frame;await process_frame
 ui._close_sheet();ui.city=load("res://city_model.gd").new()
 ui.city._add("Basic Residence",Vector2i(0,2),3,true)
 ui.city._add("Basic Residence",Vector2i(7,2),3,true)
 ui.city._add(ui.city.RECYCLE_BUILDING,Vector2i(6,2),3,true)
 ui.city._add(ui.city.THERAPY_BUILDING,Vector2i(6,4),3,true)
 ui.city.clones.append({"job":"Secretary","building":-1,"home":3,"name":"Nia Spare"})
 ui.city.clones.append({"job":"Secretary","building":-1,"home":3,"name":"Mia Spare"})
 ui.city.known["Merchant"]=true
 ui.city.clones.append({"job":"Merchant","building":-1,"home":4,"name":"Mer Original"})
 ui._open_workplace(5);await process_frame
 check(ui.workplace_action_button.visible and ui.workplace_action_button.text=="Retire clone","recycling center exposes action")
 ui.workplace_action_button.pressed.emit();await process_frame
 check(ui.sheet_kind=="service_picker" and centered(ui.sheet) and not ui.service_candidate_buttons[2].disabled and ui.service_candidate_buttons[4].disabled,"duplicate picker protects last clone and centers")
 ui.service_candidate_buttons[2].pressed.emit();await process_frame
 check(ui.sheet_kind=="service_confirm" and centered(ui.sheet) and not ui.service_confirm_button.disabled and ui.sheet_content.get_child(0).text.contains("Permanent retirement"),"explicit recycle confirmation")
 var stale_recycle_confirm=ui.service_confirm_button
 ui.sheet_content.get_child(ui.sheet_content.get_child_count()-1).pressed.emit()
 check(ui.sheet_kind=="service_picker" and ui.city.clone_service_index("recycle")==-1,"cancel recycling leaves clone intact")
 ui.service_candidate_buttons[2].pressed.emit()
 stale_recycle_confirm.pressed.emit()
 check(ui.city.clone_service_index("recycle")==-1,"stale confirmation cannot start treatment")
 ui.service_confirm_button.pressed.emit()
 check(ui.city.clone_service_index("recycle")==2 and ui.workplace_action_button.disabled and ui.workplace_timer.text=="00:01:00","recycling timer and busy facility")
 ui._open_residence(3);ui._open_tenant_detail(2)
 check(ui.detail_status.text=="In treatment" and ui.detail_find_button.disabled,"processing resident cannot find work")
 ui._close_sheet();ui._open_workplace(6);ui.workplace_action_button.pressed.emit()
 ui.service_candidate_buttons[3].pressed.emit();await process_frame
 check(ui.sheet_kind=="service_target" and ui.service_target_buttons.has("Merchant") and ui.service_target_buttons["Merchant"].text.contains("Mayor + Secretary") and not ui.service_target_buttons.has("Builder"),"therapy lists only discovered eligible formulas")
 ui.service_target_buttons["Merchant"].pressed.emit();await process_frame
 check(ui.sheet_kind=="service_confirm" and centered(ui.sheet) and ui.sheet_content.get_child(0).text.contains("1,000 coins"),"therapy explicit price confirmation centered")
 ui.service_confirm_button.pressed.emit()
 check(ui.city.clone_service_index("therapy")==3 and ui.workplace_timer.text=="00:02:00","therapy timer and pending target")
 ui._open_residence(3);ui.speed=1
 ui._process(60)
 check(ui.city.clones.size()==4 and not ui.sheet.visible and ui.city.residents(3).size()==1,"recycling completion releases bed and invalidates stale UI")
 ui._process(60)
 check(ui.city.clones[2].job=="Merchant" and ui.city.clones[2].building==-1 and ui.city.clones[2].home==3,"therapy completion updates profession without auto-employment")
 ui.set_process(true)
 print("UI RESULT ",count-failures," passed, ",failures," failed")
 quit(1 if failures else 0)
