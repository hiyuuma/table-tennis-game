extends SceneTree
## Screens from public commands and actual prior saves; one labelled expiry fixture.
const Scene = preload("res://scenes/main.tscn")
const Bot = preload("res://tests/calendar_bot.gd")
const RouteBot = preload("res://tests/m4_bot.gd")
var dry := false
var view: Viewport
var app
var captures: Array = []
var failures: Array = []
var output := "res://../reports/screenshots_run9"

func _initialize() -> void: run.call_deferred()

func settle() -> void:
	for i in range(8): await process_frame

func capture(label: String, page: String, session, origin: String) -> void:
	for dimensions in [Vector2i(390,844),Vector2i(1280,720),Vector2i(1920,1080)]:
		for large in ([false,true] if label in ["home","event_C22","match","records","recollections","deadlines"] else [false]):
			view.size = dimensions
			app.session = session
			app.large_text = large
			app.keyboard_mode = false
			app.reset_drafts()
			app.memory_key = session.profile.memories.keys().back() if not session.profile.memories.is_empty() else ""
			app.memory_index = 0
			app.navigate(page)
			await settle()
			var scrolls := [0]
			var bottom := int(app.scroll.get_v_scroll_bar().max_value - app.scroll.get_v_scroll_bar().page) if is_instance_valid(app.scroll) else 0
			if bottom > 4: scrolls.append(bottom)
			for position in scrolls:
				if is_instance_valid(app.scroll): app.scroll.scroll_vertical = position
				await settle()
				var overflow: Array = []
				var small: Array = []
				var glyphs: Array = []
				var controls: Array = []
				for node in app.content.find_children("*","Control",true,false):
					if not node.is_visible_in_tree(): continue
					var rect: Rect2 = node.get_global_rect()
					if rect.position.x < -0.5 or rect.end.x > dimensions.x + 0.5: overflow.append(str(node.name))
					if node is BaseButton:
						if rect.size.x < 44 or rect.size.y < 44: small.append(str(node.name))
						controls.append({"id":str(node.name),"text":node.text,"rect":[rect.position.x,rect.position.y,rect.size.x,rect.size.y]})
					if node is Label:
						for letter in node.text:
							if not letter.strip_edges().is_empty() and not node.get_theme_font("font").has_char(letter.unicode_at(0)): glyphs.append(letter)
				var stem := "%s_%dx%d%s%s" % [label,dimensions.x,dimensions.y,"_large" if large else "","_bottom" if position > 0 else ""]
				if not overflow.is_empty() or not small.is_empty() or not glyphs.is_empty(): failures.append(stem + ": layout/font bounds")
				var record := {"screen":label,"page":page,"resolution":[dimensions.x,dimensions.y],"large_text":large,"scroll":position,
					"origin":origin,"day":session.state.day,"phase":session.state.phase,"state_sha256":app.Save.encode(session.state).sha256_text(),
					"content_version":app.master.manifest.content_version,"horizontal_overflow":overflow,"small_targets":small,"missing_glyphs":glyphs,"controls":controls,
					"png":"reports/screenshots_run9/"+stem+".png","rendering":"NOT_RUN" if dry else "real_X11_viewport"}
				if not dry:
					await RenderingServer.frame_post_draw
					var pixels := root.get_texture().get_image()
					if pixels == null or pixels.is_empty() or pixels.get_size() != dimensions or pixels.save_png(output.path_join(stem+".png")) != OK:
						failures.append(stem + ": pixels unavailable or dimensions differ")
					else: record["png_sha256"] = FileAccess.get_sha256(output.path_join(stem+".png"))
				var file := FileAccess.open(output.path_join(stem+("_preparation" if dry else "")+".json"),FileAccess.WRITE)
				file.store_string(JSON.stringify(record,"\t",true,true))
				captures.append(record)

func run() -> void:
	dry = "--prepare-only" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	view = root
	if dry:
		view = SubViewport.new()
		view.size = Vector2i(390,844)
		root.add_child(view)
	app = Scene.instantiate()
	view.add_child(app)
	await settle()
	app.saves = app.Save.new(app.master,"user://run9_capture_saves")
	app.profile_repo = app.ProfileRepo.new(app.master,"user://run9_capture_profile.json")
	await capture("home","home",app.Session.new(app.master,20261111),"new Session")
	for owner in ["C05","C14","C22","C24","C25"]:
		var bot := Bot.new(app.master,owner,"friendship")
		var found := false
		for i in range(1000):
			var state: Dictionary = bot.session.state
			if state.phase == "event" and state.story.active.stage != "choices" and state.story.active.lines[int(state.story.active.index)].speaker_id == owner:
				found = true
				break
			if not bot.step(): break
		if found: await capture("event_"+owner,"event",bot.session,"calendar_commands_only; first authored speaking line of "+owner)
		else: failures.append("missing event " + owner + ": " + bot.error)
	var bot := Bot.new(app.master,"C05","friendship")
	var found := {}
	for i in range(2000):
		var s: Dictionary = bot.session.state
		if s.phase == "match" and s.match.point_index >= 4 and not found.has("match"):
			await capture("match","match",bot.session,"calendar_commands_only; four scored points")
			found.match = true
		if s.phase == "event" and s.story.active.stage == "choices" and not found.has("choices"):
			await capture("choices","event",bot.session,"calendar_commands_only; common chapter choice")
			found.choices = true
		if found.size() == 2: break
		if not bot.step(): break
	if found.size() != 2: failures.append("missing match/choices: " + bot.error)
	var source := "reports/run9_start/reports/m4_capture_RT22_R.json"
	var original := "res://../" + source
	var decoded: Dictionary = app.saves.decode(FileAccess.get_file_as_string(original), FileAccess.get_sha256(original))
	if not decoded.ok: failures.append("prior save incompatible: " + decoded.error)
	else:
		var route := RouteBot.new(app.master,"C22","romance")
		route.session.state = decoded.state
		route.session.Profile.collect(route.session.profile,decoded.state,app.master)
		await capture("records","records",route.session,"real prior final-chapter save: "+source)
		for i in range(1000):
			if route.session.state.phase == "year_complete": break
			if not route.step(): break
		if route.session.state.phase != "year_complete": failures.append("year completion: " + route.error)
		await capture("year_complete","home",route.session,"actual final-chapter save replay through public commands to day365")
		await capture("recollections","recollections",route.session,"read profile from actual completed story")
		var next_year = app.Session.new(app.master,20261111,route.session.profile)
		await capture("new_year","home",next_year,"new Session with viewing profile only")
	var expiry = app.Session.new(app.master,20261111)
	expiry.state.day = 153
	expiry.state.phase = "daily_result"
	expiry.state.pending_events = ["EV_C16_COMMON_01"]
	app.StoryScreen.Story.begin_pending(expiry.state,app.master)
	await capture("deadlines","deadlines",expiry,"CONDITION_TEST_ONLY: expired deferred event; not calendar reachability")
	var report := {"status":"PASS" if failures.is_empty() else "FAIL","captures":captures,"failures":failures,"engine":Engine.get_version_info().string,
		"scope":"headless preparation only" if dry else "actual viewport screenshots; visual review separate"}
	var file := FileAccess.open("res://../reports/capture_rc_"+("preparation" if dry else "rendering")+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t",true,true))
	print("RC CAPTURE RESULT ",report.status," states=",captures.size()," failures=",failures)
	quit(0 if failures.is_empty() else 1)
