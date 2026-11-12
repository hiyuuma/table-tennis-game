extends "res://tests/m2_runner.gd"
## Reuses save/check/report helpers; reachability and injected fixtures stay separate.
const RouteBot = preload("res://tests/m4_bot.gd")
const Objectives = preload("res://src/domain/objective_service.gd")
var selected_owners: Array = []
var owner_failures := 0
var reused_routes: Array = []

func condition_baseline(owner: String, evidence: Dictionary) -> Dictionary:
	# Synthetic eligibility fixture only; never counted as calendar reachability.
	var s := State.create(master)
	s.day = 153
	s.focus_character_id = owner
	s.route_mode = "romance"
	s.relationships[owner].bond = 100
	s.relationships[owner].trust = 100
	s.relationships[owner].affection = 50
	s.skills[owner].skill_task = "completed"
	s.skills[owner].learned = true
	s.year.owner_training_days[owner] = {master.find("skill_runtime","SK"+owner.substr(1)).task.training_menu:10}
	for eid in evidence.completed_events:
		if evidence.completed_events[eid].day < 153: s.story.completed[eid] = evidence.completed_events[eid].duplicate(true)
	return s

func save_path_checkpoint(rid: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../reports/m4_resume"))
	write_report("m4_resume/route_"+rid+".json",{"content_version":master.manifest.content_version,"paths":paths.filter(func(p):return p.route_id==rid),"saves":saves.filter(func(s):return s.route.begins_with(rid+":")),"scope":"Persisted route result; each reused save retains its original content version"})

func reuse_path(owner: String, mode: String) -> bool:
	var rid := "RT"+owner.substr(1)+("_R" if mode=="romance" else "_F")
	var evidence_path := "res://../reports/playthrough_"+rid+".json"
	if not FileAccess.file_exists(evidence_path): return false
	var evidence: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(evidence_path))
	if evidence.get("content_version") != master.manifest.content_version or evidence.get("manuscript_sha256") != master.manifest.story_hashes["content/story/"+owner+".json"]: return false
	if evidence.get("method") != "calendar_commands_only" or evidence.get("final_day") != 365 or evidence.get("error") != "" or not evidence.get("ending_read",false) or not evidence.get("ending",{}).get("success",false): return false
	var guard_path := "res://../reports/m4_resume/baseline.json"
	if not FileAccess.file_exists(guard_path): return false
	var guard: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(guard_path))
	for path in guard.source_files_at_restart:
		if path.begins_with("game/src/") and FileAccess.get_sha256("res://../"+path) != guard.source_files_at_restart[path]: return false
	var summary_path := ""
	var summary: Dictionary = {}
	var early_saves: Array = []
	for candidate in ["res://../reports/m4_resume/route_"+rid+".json","res://../reports/m4_resume/before_resume_m4_"+owner+"_playthroughs.json","res://../reports/m4_"+owner+"_playthroughs.json"]:
		if not FileAccess.file_exists(candidate): continue
		var found: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(candidate))
		var prior: Array = found.paths.filter(func(p):return p.route_id==rid and p.status=="PASS" and p.get("manuscript_sha256")==evidence.manuscript_sha256)
		var saved: Array = found.saves.filter(func(p):return p.route.begins_with(rid+":") and not p.route.ends_with(":year_complete") and p.status=="PASS")
		if prior.size()==1 and saved.size()==3:
			summary_path=candidate;summary=found;early_saves=saved
			break
	if summary.is_empty(): return false
	var repo := Save.new(master,"user://m4_resume_verify")
	var decoded: Dictionary = repo.decode(FileAccess.get_file_as_string("res://../reports/m4_capture_"+rid+".json"))
	if not decoded.ok: return false
	var bot := RouteBot.new(master,owner,mode)
	bot.session.state=decoded.state # Real command-driven save, not injected game facts.
	if bot.session.state.phase != "event" or bot.session.state.story.active.event_id != "EV_"+owner+"_END_"+rid.right(1): return false
	print("M4 RESUME ",rid," recorded year; replay from final-chapter save")
	var before := failures.size()
	var start_revision: int = bot.session.state.revision
	var summer := canonical(bot.session.state.summer)
	for command in evidence.commands:
		if int(command.revision) < start_revision: continue
		var result: Dictionary = bot.session.dispatch(command)
		check(result.ok,rid+" replay recorded command "+str(command.id))
		if not result.ok: break
	var s: Dictionary = bot.session.state
	check(s.day==365 and s.phase=="year_complete",rid+" resumed year complete")
	check(s.story.ending_read and s.story.ending.success,rid+" resumed ending read")
	check(canonical(s.story.ending)==canonical(evidence.ending),rid+" recorded ending agrees")
	check(canonical(s.story.completed)==canonical(evidence.completed_events),rid+" all recorded chapters agree")
	# Reports use decimal JSON; exact floating-point equality belongs to native
	# Save roundtrips below. Compare all discrete plans against the annual record.
	var plans_match: bool = s.daily_history.size()==evidence.daily_history.size()
	for day in range(mini(s.daily_history.size(),evidence.daily_history.size())):
		for key in ["day","date","actions","night","training","transaction_id"]:
			plans_match=plans_match and canonical({"v":s.daily_history[day][key]})==canonical({"v":evidence.daily_history[day][key]})
	check(plans_match,rid+" all recorded daily plans agree")
	check(summer==canonical(s.summer),rid+" resumed summer frozen")
	check(Validator.validate(s,master)=="",rid+" resumed final state valid")
	check(s.skills[owner].learned and s.practice_records.any(func(r):return r.get("skill_history",[]).any(func(k):return k.owner_id==owner)),rid+" learned and activated skill")
	if owner in master.annual.seniors:
		check(s.year.students[owner].status=="graduated",rid+" resumed graduation")
		check(s.autumn_winter_records.filter(func(r):return r.owner_id==owner).all(func(r):return r.entry_status in ["absent","not_entered"]),rid+" no retired official play")
	for saved in early_saves:
		var item: Dictionary = saved.duplicate(true)
		if not item.has("source_content_version"): item["source_content_version"]=summary.content_version
		item["reused_from"]=summary_path.trim_prefix("res://../")
		saves.append(item)
	restore_checkpoint(bot,rid+":year_complete")
	saves[-1]["source_content_version"]=master.manifest.content_version
	baselines[rid]=condition_baseline(owner,evidence)
	paths.append({"route_id":rid,"status":"PASS" if failures.size()==before else "FAIL","evidence":evidence_path.trim_prefix("res://../"),"command_count":evidence.command_count,"read_lines":evidence.transcript.size(),"ending":evidence.ending,"choices":evidence.choices,"manuscript_sha256":evidence.manuscript_sha256,"reuse":"existing current-content full calendar; actual final-chapter save replayed to year end"})
	reused_routes.append(rid)
	save_path_checkpoint(rid)
	return true

func run_path(owner: String, mode: String) -> void:
	var before := failures.size()
	var bot := RouteBot.new(master, owner, mode)
	if mode == "romance": bot.career_choice = "competition" if owner == "C03" else "study"
	var rid := "RT" + owner.substr(1) + ("_R" if mode == "romance" else "_F")
	print("M4 PLAY ",rid)
	var stages := {}
	var summer := ""
	for i in range(14000):
		var s: Dictionary = bot.session.state
		if s.phase == "year_complete" or bot.error != "": break
		if s.day == 153 and s.phase == "planning":
			baselines[rid] = s.duplicate(true)
			summer = canonical(s.summer)
		if s.phase == "event" and s.story.active.event_id == "EV_%s_END_%s" % [owner,rid.right(1)] and s.story.active.index == 0 and s.story.active.stage == "lines":
			var file := FileAccess.open("res://../reports/m4_capture_"+rid+".json",FileAccess.WRITE)
			file.store_string(Save.encode(s))
		if s.phase == "event" and s.story.active.event_id == "EV_%s_%s_02" % [owner,rid.right(1)]:
			var stage: String = s.story.active.stage
			if not stages.has(stage):
				restore_checkpoint(bot,rid + ":" + stage)
				stages[stage] = true
		if not bot.step(): break
		if i % 100 == 0: await process_frame
	var s: Dictionary = bot.session.state
	check(bot.error == "",rid + " commands " + bot.error)
	check(s.day == 365 and s.phase == "year_complete",rid + " 365 days")
	check(s.story.ending_read and s.story.ending.get("success",false),rid + " successful final chapter read")
	check(s.story.ending.get("event_id") == "EV_%s_END_%s" % [owner,rid.right(1)],rid + " distinct ending")
	check(stages.size() == 3,rid + " save lines choices response")
	check(Story.common_count(s,owner) == 6,rid + " six common chapters")
	for suffix in ["SKILL_01","SKILL_02",rid.right(1) + "_01",rid.right(1) + "_02",rid.right(1) + "_03",rid.right(1) + "_04"]:
		check(s.story.completed.has("EV_" + owner + "_" + suffix),rid + " read " + suffix)
	check(s.skills[owner].learned,rid + " learned own skill")
	check(s.practice_records.any(func(r): return r.get("skill_history",[]).any(func(k): return k.owner_id == owner)),rid + " skill activated")
	check(summer == canonical(s.summer),rid + " summer frozen")
	check(Validator.validate(s,master) == "",rid + " valid final state " + Validator.validate(s,master))
	if owner in master.annual.seniors:
		for suffix in ["CAREER_01","GRADUATION_01"]: check(s.story.completed.has("EV_" + owner + "_" + suffix),rid + " read " + suffix)
		check(s.year.students[owner].status == "graduated",rid + " graduation")
		check(s.year.students[owner].career == bot.career_choice,rid + " planned/undecided preserved")
		check(s.autumn_winter_records.filter(func(r): return r.owner_id == owner).all(func(r): return r.entry_status in ["absent","not_entered"]),rid + " no retired official play")
	restore_checkpoint(bot,rid + ":year_complete")
	var evidence: Dictionary = bot.evidence()
	evidence["daily_history"] = s.daily_history
	evidence["students"] = s.year.students
	evidence["content_version"] = master.manifest.content_version
	evidence["manuscript_sha256"] = master.manifest.story_hashes["content/story/" + owner + ".json"]
	write_report("playthrough_" + rid + ".json",evidence)
	paths.append({"route_id":rid,"status":"PASS" if failures.size() == before else "FAIL","evidence":"reports/playthrough_" + rid + ".json","command_count":bot.commands.size(),"read_lines":bot.transcript.size(),"ending":s.story.ending,"choices":bot.choices,"manuscript_sha256":evidence.manuscript_sha256})
	for saved in saves:
		if saved.route.begins_with(rid+":"): saved["source_content_version"]=master.manifest.content_version
	save_path_checkpoint(rid)

func result_fixture(base: Dictionary, owner: String, t: int, p: int) -> Dictionary:
	var s := base.duplicate(true)
	s.summer.frozen = false
	s.summer.frozen_date = ""
	var rank := 1 if t >= 2 else (8 if t == 1 else 32)
	check(Ledger.record_team_summary(s,{"school_id":"SCH_SHIOKAZE","discipline":"team","entry_status":"played","national_champion":t==3,"national_qualified":t>=2,"prefecture_rank":rank,"evidence_ids":["CONDITION_TEAM"]}) == "","fixture T")
	s.competition_records = s.competition_records.filter(func(r): return r.owner_id != owner)
	var profile: Dictionary = master.find("objective_runtime","RP"+owner.substr(1))
	var record := {"id":"CONDITION_"+owner,"event_id":"SUMMER_SINGLES","series_id":"SUMMER_SINGLES","goal_series":"SUMMER_SINGLES","owner_id":owner,"school_id":"SCH_SHIOKAZE","discipline":"singles","entry_status":"played","outcome":"eliminated","opponent_ids":["SUP_01_1"],"actual_wins":0 if p==0 else 1,"official":true,"season":"summer","prefecture_rank":32,"national_rank":0}
	if p >= 1 and profile.p1.metric == "prefecture_rank": record.prefecture_rank = profile.p1.threshold
	if p == 2:
		if profile.p2.metric == "prefecture_rank": record.prefecture_rank = profile.p2.threshold
		elif profile.p2.metric == "national_rank": record.national_rank = profile.p2.threshold
	check(Ledger.add_competition(s,record,master) == "","fixture personal accepted")
	for id in master.annual.evaluation_owners: check(Ledger.record_personal_evaluation(s,id,Annual.evaluation(s,id,master),master) == "","fixture evaluation " + id)
	check(Ledger.freeze_summer(s,"Y1-08-31",master.annual.evaluation_owners) == "","fixture freeze")
	check(Validator.validate(s,master) == "","legal fixture " + Validator.validate(s,master))
	check(s.summer.T == "T%d" % t and s.summer.personal[owner].P == "P%d" % p,"automatic fixture T/P")
	return s

func condition_tests() -> void:
	for owner in selected_owners:
		if not baselines.has("RT"+owner.substr(1)+"_R"): continue
		var condition_start := checks
		var failure_start := failures.size()
		var base: Dictionary = baselines["RT"+owner.substr(1)+"_R"]
		var local: Array = []
		for t in range(4):
			for p in range(3):
				var s := result_fixture(base,owner,t,p)
				for suffix in ["COMMON_05","R_02","F_02","END_R","END_F","END_R_OPEN","END_F_OPEN"]:
					var eid: String = "EV_"+owner+"_"+suffix
					local.append({"owner_id":owner,"event_id":eid,"T":s.summer.T,"P":s.summer.personal[owner].P,"lines":Story.rendered_lines(s,master.events[eid]),"evidence":s.summer.personal[owner].evidence,"team":s.summer.team})
		for suffix in ["COMMON_05","R_02","F_02","END_R","END_F","END_R_OPEN","END_F_OPEN"]:
			var eid: String = "EV_"+owner+"_"+suffix
			var group := local.filter(func(x): return x.event_id == eid)
			for t in range(4):
				for p in range(2): check(group[t*3+p].lines != group[t*3+p+1].lines,eid+" P-only")
			for p in range(3):
				for t in range(3): check(group[t*3+p].lines != group[(t+1)*3+p].lines,eid+" T-only")
			for status in ["not_entered","absent","bench","walkover","withdrawn","played"]:
				var s := result_fixture(base,owner,0,0)
				for r in s.competition_records:
					if r.owner_id == owner:
						r.entry_status = status
						if status != "played": r.opponent_ids = []
						r.outcome = "not_played" if status in ["not_entered","absent","bench"] else ("walkover_win" if status == "walkover" else ("withdrawn" if status == "withdrawn" else "eliminated"))
				s.summer.frozen = false
				Ledger.record_personal_evaluation(s,owner,Annual.evaluation(s,owner,master),master)
				Ledger.freeze_summer(s,"Y1-08-31",master.annual.evaluation_owners)
				check(Validator.validate(s,master) == "",eid + " entry fixture valid " + status + ": " + Validator.validate(s,master))
				var entry_group: Dictionary = master.events[eid].result_variants.filter(func(g):return g.group == "entry")[0]
				var chosen := -1
				for i in entry_group.variants.size():
					if Story.matches(s,entry_group.variants[i].requires): chosen=i;break
				check(chosen == (0 if status in ["not_entered","absent","bench"] else (1 if status=="walkover" else (2 if status=="withdrawn" else 3))),eid+" correct entry " + status)
				local.append({"owner_id":owner,"event_id":eid,"entry":status,"lines":Story.rendered_lines(s,master.events[eid])})
		# Collision: fixed tournament has precedence; queued skill and route remain.
		var session := Session.new(master)
		var s: Dictionary = session.state
		s.story = base.story.duplicate(true)
		s.relationships = base.relationships.duplicate(true)
		s.skills = base.skills.duplicate(true)
		s.focus_character_id = owner
		s.route_mode = "romance"
		s.year.owner_training_days = base.year.owner_training_days.duplicate(true)
		s.day = 75 # June 15
		s.summer.frozen = false
		s.year.processed.erase("team_prefecture")
		s.story.completed.erase("EV_"+owner+"_SKILL_02")
		s.story.completed.erase("EV_"+owner+"_R_01")
		s.pending_events = ["EV_"+owner+"_R_01","EV_"+owner+"_SKILL_02"]
		s.phase = "planning"
		s.plan = State.create(master,1).plan.duplicate(true)
		var actions: Array=[]
		for i in master.tables.calendar[int(s.day)].major_slots: actions.append("rest")
		check(session.dispatch(session.command("plan_actions",{"actions":actions,"night":"journal"})).ok,"collision actions")
		check(session.dispatch(session.command("plan_training",State.training_plan())).ok,"collision training")
		var collision: Dictionary = session.dispatch(session.command("resolve_day"))
		check(collision.ok,"collision day " + str(collision.get("error","")))
		s = session.state
		check(s.phase == "tournament_ready" and s.pending_events.size()==2,owner+" fixed tournament before story")
		while session.state.phase == "tournament_ready": check(session.dispatch(session.command("advance_tournament")).ok,"collision tournament")
		s = session.state
		check(s.phase=="event" and s.story.active.event_id.ends_with("SKILL_02"),owner+" skill priority")
		var defer := session.command("defer_event")
		check(session.dispatch(defer).ok,owner+" defer")
		check(session.dispatch(defer).get("duplicate",false),owner+" idempotent defer")
		check(session.dispatch(session.command("next_day")).ok,owner+" deferred next day")
		s = session.state
		actions=[]
		for i in master.tables.calendar[int(s.day)].major_slots: actions.append("rest")
		session.dispatch(session.command("plan_actions",{"actions":actions,"night":"journal"}))
		session.dispatch(session.command("plan_training",State.training_plan()))
		check(session.dispatch(session.command("resolve_day")).ok and session.state.phase=="event",owner+" deferred resume without visit")
		var reconsider: Dictionary = master.events["EV_"+owner+"_RECONSIDER"]
		var fixture := base.duplicate(true)
		fixture.story.flags[owner+"_reconsider_requested"] = true
		fixture.day = 274
		check(Story.eligible(fixture,reconsider,master),owner+" December31 allowed")
		fixture.day = 275
		check(not Story.eligible(fixture,reconsider,master),owner+" January1 closed")
		fixture = base.duplicate(true)
		fixture.focus_character_id = ""
		fixture.phase = "planning"
		fixture.story.flags[owner+"_interest"] = true
		fixture.day = 182
		check(Story.route_error(fixture,owner,"romance",master) == "",owner+" September30 route allowed")
		fixture.day = 183
		check(Story.route_error(fixture,owner,"romance",master) != "",owner+" October1 route closed")
		if owner in master.annual.seniors:
			fixture = base.duplicate(true)
			var first: String = "EV_"+owner+"_COMMON_01"
			fixture.story.completed.erase(first)
			fixture.day = 152
			check(Story.eligible(fixture,master.events[first],master),owner+" August31 active scene allowed")
			fixture.day = 153
			check(not Story.eligible(fixture,master.events[first],master),owner+" September1 active scene expired")
			for suffix in ["COMMON_01","COMMON_02","COMMON_03","COMMON_04","SKILL_01","SKILL_02"]:
				check(master.events["EV_"+owner+"_"+suffix].window.end == "Y1-08-31",owner+" active-period limit "+suffix)
			fixture.pending_events = [first]
			fixture.phase = "daily_result"
			fixture.story.active = {}
			Story.begin_pending(fixture,master)
			check(fixture.pending_events.is_empty() and fixture.phase == "daily_result",owner+" expired queue does not open active scene")
			check(fixture.story.deferrals.any(func(d):return d.event_id == first and d.day == 153 and not d.reason.is_empty()),owner+" expired queue keeps reason")
		for mode in ["R","F"]:
			fixture = base.duplicate(true)
			fixture.day=364
			fixture.route_mode="romance" if mode=="R" else "friendship"
			fixture.relationships[owner].growth_status="not_started"
			check(Story.eligible(fixture,master.events["EV_"+owner+"_END_"+mode+"_OPEN"],master),owner+" unfinished " + mode)
			check(not Story.eligible(fixture,master.events["EV_"+owner+"_END_"+mode],master),owner+" no automatic success " + mode)
		if owner in master.annual.seniors:
			for career in ["study","competition","work","undecided"]:
				fixture=base.duplicate(true)
				fixture.year.students[owner].career=career
				for key in ["CAREER_01","GRADUATION_01","END_R","END_F"]:
					var e: Dictionary=master.events["EV_"+owner+"_"+key]
					var g: Dictionary=e.result_variants.filter(func(x):return x.group=="career")[0]
					check(g.variants.filter(func(v):return Story.matches(fixture,v.requires)).size()==1,owner+" career exclusive "+career)
					local.append({"owner_id":owner,"event_id":e.event_id,"career":career,"lines":Story.rendered_lines(fixture,e)})
		variants.append_array(local)
		write_report("m4_"+owner+"_variants.json",{"status":"PASS" if failures.size()==failure_start else "FAIL","assertions":checks-condition_start,"method":"CONDITION_TEST_ONLY; copied or synthetic baseline, synthetic results, automatic P evaluation; not annual reachability","manuscript_sha256":master.manifest.story_hashes["content/story/"+owner+".json"],"checks":["T4 x P3 x 7 scenes","six entry states x 7 scenes","tournament/skill/route collision","defer and duplicate command","route and reconsider deadlines","senior active-scene expiry and retained reason","unfinished G","senior four career branches"],"variants":local})

func run() -> void:
	check(master.load_all()=="","master load")
	var args := OS.get_cmdline_user_args()
	var filtered: Array = Array(args).filter(func(a):return a.begins_with("C"))
	for id in ["C02","C03","C04","C06","C07","C08"]:
		if id in master.annual.owners and (filtered.is_empty() or id in filtered): selected_owners.append(id)
	if "--conditions-only" in args:
		for owner in selected_owners:
			var s := State.create(master)
			s.day = 153
			s.focus_character_id = owner
			s.route_mode = "romance"
			s.relationships[owner].bond = 100
			s.relationships[owner].trust = 100
			s.relationships[owner].affection = 50
			s.skills[owner].skill_task = "completed"
			s.skills[owner].learned = true
			s.year.owner_training_days[owner] = {master.find("skill_runtime","SK"+owner.substr(1)).task.training_menu:10}
			var text := FileAccess.get_file_as_string("res://../reports/playthrough_RT"+owner.substr(1)+"_R.json")
			var evidence: Dictionary = JSON.parse_string(text)
			for eid in evidence.completed_events:
				if evidence.completed_events[eid].day < 153: s.story.completed[eid] = evidence.completed_events[eid].duplicate(true)
			baselines["RT"+owner.substr(1)+"_R"] = s
		condition_tests()
		write_report("m4_condition_recheck.json",{"status":"PASS" if failures.is_empty() else "FAIL","assertions":checks,"failures":failures})
		print("M4 CONDITION RESULT ","PASS" if failures.is_empty() else "FAIL"," ",checks," assertions")
		quit(0 if failures.is_empty() else 1)
		return
	for owner in selected_owners:
		owner_failures=failures.size()
		for mode in ["romance","friendship"]:
			if "--resume" in args and reuse_path(owner,mode): continue
			await run_path(owner,mode)
	condition_tests()
	var suffix: String = selected_owners[0] if selected_owners.size()==1 else "all"
	write_report("m4_"+suffix+"_playthroughs.json",{"method":"calendar_commands_only; new Session, public commands, save/read only; completed current-content paths may resume from recorded saves","paths":paths,"saves":saves,"reused_routes":reused_routes,"content_version":master.manifest.content_version})
	write_report("m4_"+suffix+"_tests.json",{"status":"PASS" if failures.is_empty() else "FAIL","assertions":checks,"failures":failures,"content_version":master.manifest.content_version})
	print("M4 RESULT ","PASS" if failures.is_empty() else "FAIL"," ",checks," assertions")
	quit(0 if failures.is_empty() else 1)
