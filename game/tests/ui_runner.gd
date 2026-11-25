extends SceneTree
## Runs actual Control layout and input routing with the headless display driver.
## This does not prove rendered pixels, browser persistence, or device touch input.
const Scene = preload("res://scenes/main.tscn")
var viewport: SubViewport
var app
var checks := 0
var failures: Array = []
var layouts: Array = []
var click_path: Array = []

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
		printerr("UI FAIL: ", message)

func settle() -> void:
	for i in range(5): await process_frame

func wait_for_story_input() -> void:
	var remaining: int = 150 - (Time.get_ticks_msec() - app.last_story_input_ms)
	if remaining > 0:
		await create_timer((remaining + 5) / 1000.0).timeout

func click(id: String) -> void:
	if id == "AdvanceEvent": await wait_for_story_input()
	var target: BaseButton = app.content.find_child(id, true, false)
	check(target != null, "control exists: " + id)
	if target == null: return
	check(not target.disabled, "control enabled: " + id)
	if target.disabled: return
	if is_instance_valid(app.scroll): app.scroll.scroll_vertical = maxi(0, int(target.get_global_rect().position.y) + app.scroll.scroll_vertical - 180)
	await settle()
	var position := target.get_global_rect().get_center()
	check(position.y >= 0 and position.y < viewport.size.y, "scroll reaches control: " + id)
	var motion := InputEventMouseMotion.new()
	motion.position = position
	motion.global_position = position
	viewport.push_input(motion, true)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = position
		event.global_position = position
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		viewport.push_input(event, true)
		await process_frame
	await settle()
	click_path.append({"button":id,"day":app.session.state.day,"phase":app.session.state.phase,"page":app.page})

func measure(label: String) -> void:
	var overs: Array = []
	var small: Array = []
	var min_font := 1000
	var controls := 0
	for node in app.content.find_children("*", "Control", true, false):
		if not node.is_visible_in_tree(): continue
		var rect: Rect2 = node.get_global_rect()
		if rect.position.x < -0.5 or rect.end.x > viewport.size.x + 0.5:
			overs.append({"node":str(node.name),"x":rect.position.x,"width":rect.size.x})
		if node is BaseButton:
			controls += 1
			if rect.size.y < 44 or rect.size.x < 44: small.append(str(node.name))
		if node is Label:
			min_font = mini(min_font,node.get_theme_font_size("font_size"))
	check(overs.is_empty(), label + " horizontal bounds: " + JSON.stringify(overs))
	check(small.is_empty(), label + " tap targets >=44: " + JSON.stringify(small))
	check(min_font >= 16, label + " text >=16")
	layouts.append({"screen":label,"size":[viewport.size.x,viewport.size.y],"horizontal_overflow":overs,
		"small_targets":small,"min_font_size":min_font,"button_count":controls,"large_text":app.large_text})

func finish_open_story() -> void:
	for i in range(128):
		if app.page != "event": return
		if app.content.find_child("AdvanceEvent", true, false) != null:
			await click("AdvanceEvent")
		else:
			var options: Array[Node] = app.content.find_children("Choice_*", "Button", true, false)
			var index := options.find_custom(func(option): return not option.disabled)
			check(index >= 0, "advance event or choose an available response")
			if index < 0: return
			await click(str(options[index].name))
	check(false, "story traversal within 128 clicks")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	viewport = SubViewport.new()
	viewport.size = Vector2i(390,844)
	viewport.gui_disable_input = false
	root.add_child(viewport)
	app = Scene.instantiate()
	viewport.add_child(app)
	app.text_delay = 0.0
	app.reduced_motion = false
	app.navigate("home")
	await settle()
	app.saves = app.Save.new(app.master,"user://ui_test_m1_saves")
	measure("initial_home")
	var headings: Array = app.content.find_children("*", "Label", true, false).map(func(node): return node.text)
	check("交流と育成" in headings, "home subtitle covers current authored cast without a fixed count")
	check(not headings.any(func(text): return "3人の物語" in text), "home has no stale three-person subtitle")
	var initial: Dictionary = app.session.state.duplicate(true)
	await click("OpenTournament")
	await click("ConfirmTeam")
	check(app.session.state.year.registrations.team.manual,"UI confirms manual order")
	await click("Substitute")
	check(app.session.state.year.registrations.team.order[0] == ["C06"],"UI substitution changes actual order")
	await click("Entry_singles_C05")
	check("C05" not in app.session.state.year.registrations.singles,"UI individual withdrawal independent of team")
	await click("Entry_singles_C05")
	await click("ConfirmDoubles")
	await click("Support_C25")
	check(app.session.state.year.support_owner == "C25","UI selects manager support")
	await click("Support_C24")
	await click("ConfirmPractice")
	await click("BackHome")
	var day_result: Dictionary = {}
	var match_ready: Dictionary = {}
	for day in range(7):
		await click("OpenActions")
		check(app.page == "actions", "action screen by pointer")
		await click("ConfirmActions")
		await click("OpenTraining")
		check(app.page == "training", "training screen by pointer")
		await click("ConfirmTraining")
		await click("ResolveDay")
		check(app.session.state.day == day, "resolved day index")
		await finish_open_story()
		if day == 0: day_result = app.session.state.duplicate(true)
		if day == 6:
			match_ready = app.session.state.duplicate(true)
			await click("StartMatch")
			await click("ChooseCheer")
			check(not app.auto_play, "cheer selection pauses timer")
			await click("Cheer_calm")
			check(app.session.state.match.cp == 2, "pointer cheer consumes exactly one CP")
			await click("NextPoint")
			check(app.session.state.match.point_index >= 1, "pointer point advances")
			app.finish_without_cheers()
			await settle()
			check(app.session.state.phase == "match_result", "automatic match finishes through UI controller")
		await finish_open_story()
		await click("NextDay")
	check(app.session.state.phase == "planning", "pointer path completes seven days; year continues")
	var final_state: Dictionary = app.session.state.duplicate(true)
	var resolutions := [Vector2i(360,800),Vector2i(390,844),Vector2i(430,932),Vector2i(699,720),Vector2i(700,720),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(844,390)]
	if "--requested-sizes" in args:
		resolutions = [Vector2i(390,844), Vector2i(1280,720)]
	for dimensions in resolutions:
		viewport.size = dimensions
		for enlarge in [false,true]:
			app.large_text = enlarge
			for page in ["home","actions","training","members","save","result","match","tournament","schools","recollections","routes","records","deadlines"]:
				app.session.state = (day_result if page == "result" else (match_ready if page == "match" else initial)).duplicate(true)
				app.reset_drafts()
				app.show_individuals = page == "training"
				app.navigate(page)
				await settle()
				measure(page)
				check(app.wide == (dimensions.x >= 700),page + " wide threshold")
			app.session.state = match_ready.duplicate(true)
			app.send(app.session.command("start_match"))
			app.auto_play = false
			app.choosing_cheer = true
			app.render()
			await settle()
			measure("match_playing")
			app.session.state = final_state.duplicate(true)
			app.navigate("home")
			await settle()
			measure("week_complete")
	var report := {"status":"PASS" if failures.is_empty() else "FAIL","scope":"Godot headless Control geometry and synthetic pointer input; no rendered-pixel or actual-device verification",
		"engine":Engine.get_version_info().string,"assertions":checks,"failures":failures,"layouts":layouts,"pointer_path":click_path}
	var output := args[0] if not args.is_empty() else "res://../reports/ui_tests.json"
	var file := FileAccess.open(output, FileAccess.WRITE)
	if file == null: quit(2); return
	file.store_string(JSON.stringify(report,"\t",true,true))
	file.close()
	print("UI_RESULT ",report.status," | layouts=",layouts.size()," assertions=",checks," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)

