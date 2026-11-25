extends SceneTree
const Master = preload("res://src/infrastructure/master_data.gd")
const Session = preload("res://src/application/game_session.gd")
const Bot = preload("res://tests/m3_bot.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
const ProfileRepo = preload("res://src/infrastructure/profile_repository.gd")
const Profile = preload("res://src/domain/profile_service.gd")
const Validator = preload("res://src/infrastructure/state_validator.gd")
const Skill = preload("res://src/domain/skill_service.gd")
const Objectives = preload("res://src/domain/objective_service.gd")
const Tournament = preload("res://src/domain/tournament_service.gd")
const MatchSim = preload("res://src/domain/match_simulator.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Training = preload("res://src/domain/training_resolver.gd")
var master = Master.new()
var failures: Array = []
var checks := 0
var skills: Array = []
var paths: Array = []
var objective_cases: Array = []
var snapshots := {}

func _initialize() -> void: run.call_deferred()
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures.append(message)
		printerr("FAIL ",message)
func report(path: String, data) -> void:
	var file := FileAccess.open("res://../reports/" + path,FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"  ",true,true) + "\n")
func canonical(value) -> String: return Save.encode(value)
func reject(session, kind: String, payload: Dictionary, label: String) -> void:
	var before := canonical(session.state)
	var profile_before := JSON.stringify(session.profile)
	check(not session.dispatch(session.command(kind,payload)).ok,label + " rejected")
	check(before == canonical(session.state) and profile_before == JSON.stringify(session.profile),label + " atomic, RNG/profile unchanged")

func ready_fixture(owner: String) -> Dictionary:
	var s: Dictionary = Session.new(master).state
	s.relationships[owner].bond = 60.0
	s.relationships[owner].trust = 50.0
	s.skills[owner].skill_task = "in_progress"
	s.year.owner_training_days[owner] = {}
	for menu in master.balance.menus:
		s.year.training_days[menu.id] = 5
		s.year.owner_training_days[owner][menu.id] = 5
	for school in s.year.schools: s.year.schools[school].days = 5
	s.year.rival_training_days = 5
	s.year.analysis_reports = [{"verified":true},{"verified":true}]
	for step in ["equipment","schedule","contacts","delegated","handover"]:
		s.year.operations.append({"owner_id":"C25","kind":"activity","step":step,"day":0,"cancelled":false})
	s.year.support_prepared = true
	s.year.support_owner = owner if owner in ["C24","C25"] else "C24"
	return s

func rejected_activation(s: Dictionary, owner: String, rival: bool, label: String) -> void:
	var before := canonical(s)
	check(Skill.apply(s,owner,master,rival) != "" and canonical(s) == before,owner + " rejected activation, no mutation: " + label)

func activation_boundaries(state: Dictionary, spec: Dictionary, rival: bool) -> void:
	var owner: String = spec.owner_id
	var side := 1 if rival else 0
	var s := state.duplicate(true)
	s.skills[owner].learned = false
	rejected_activation(s,owner,rival,"unlearned")
	s = state.duplicate(true)
	s.match.phase = "finished"
	rejected_activation(s,owner,rival,"not between points")
	if spec.kind == "support":
		s = state.duplicate(true)
		s.year.support_attending = false
		rejected_activation(s,owner,rival,"not attending")
		s = state.duplicate(true)
		if owner == "C24": s.year.support_prepared = false
		else: s.year.operations.clear()
		rejected_activation(s,owner,rival,"not prepared")
		s = state.duplicate(true)
		s.match.support_used = true
		rejected_activation(s,owner,rival,"other support already used")
	else:
		s = state.duplicate(true)
		s.match.kind = "doubles" if spec.kind == "singles" else "singles"
		rejected_activation(s,owner,rival,"wrong discipline")
		s = state.duplicate(true)
		s.players[owner].activity = "retired"
		rejected_activation(s,owner,rival,"retired")
	var c: Dictionary = spec.conditions
	if c.get("server_only",false) or c.get("receiver_only",false):
		s = state.duplicate(true)
		s.match.first_server = 1-int(s.match.first_server)
		rejected_activation(s,owner,rival,"wrong service turn")
	if c.has("observed_points"):
		s = state.duplicate(true)
		s.match.point_index = int(c.observed_points)-1
		rejected_activation(s,owner,rival,"insufficient observations")
	if c.has("fatigue_max"):
		s = state.duplicate(true)
		s.players[owner].fatigue = c.fatigue_max
		check(Skill.unavailable(s,owner,master,rival) == "",owner + " fatigue exact limit")
		s.players[owner].fatigue += 0.01
		rejected_activation(s,owner,rival,"fatigue beyond limit")
	if c.has("opponent_attack_min"):
		s = state.duplicate(true)
		var opponent: String = s.match.home_id if rival else s.match.away_id
		s.players[opponent].attributes.drive = c.opponent_attack_min
		check(Skill.unavailable(s,owner,master,rival) == "",owner + " opponent attack exact limit")
		s.players[opponent].attributes.drive -= 0.01
		rejected_activation(s,owner,rival,"opponent attack below limit")
	if c.get("after_lost_point",false):
		s = state.duplicate(true)
		s.match.log.back().winner = side
		rejected_activation(s,owner,rival,"last point won")
	if c.get("game_interval",false):
		s = state.duplicate(true)
		s.match.points = [1,0]
		rejected_activation(s,owner,rival,"during a game")
	if spec.kind == "doubles":
		s = state.duplicate(true)
		s.match.coordination[side] = 49.99
		rejected_activation(s,owner,rival,"coordination below 50")
		s = state.duplicate(true)
		s.match.agreed[side] = false
		rejected_activation(s,owner,rival,"partner has not agreed")

func skill_conditions() -> void:
	for spec in master.tables.skill_runtime:
		var owner: String = spec.owner_id
		var s := ready_fixture(owner)
		check(Skill.ready(s,owner,master),owner + " exact learning boundary")
		s.relationships[owner].bond = 59
		check(not Skill.ready(s,owner,master),owner + " bond59")
		s.relationships[owner].bond = 60
		s.relationships[owner].trust = 49
		check(not Skill.ready(s,owner,master),owner + " trust49")
		s = ready_fixture(owner)
		s.skills[owner].skill_task = "not_started"
		check(not Skill.ready(s,owner,master),owner + " separate skill task")
		s = ready_fixture(owner)
		var task: Dictionary = spec.task
		if task.has("training_menu"):
			if owner == "C05": s.year.training_days[task.training_menu] = 4
			else: s.year.owner_training_days[owner][task.training_menu] = 4
		elif task.has("rival_training_days"): s.year.rival_training_days = 4
		elif task.has("school_training_days"): s.year.schools[master.person(owner).school_id].days = 4
		elif task.has("verified_reports"): s.year.analysis_reports.pop_back()
		else: s.year.operations.pop_back()
		check(not Skill.ready(s,owner,master),owner + " task below boundary")
		var effects: Array = []
		for mode in ["unselected","romance","friendship"]:
			var session := Session.new(master)
			session.state = ready_fixture(owner)
			session.state.route_mode = mode
			check(session.dispatch(session.command("learn_skill",{"owner_id":owner})).ok,owner + " learns " + mode)
			check(session.state.relationships[owner].growth_status == "not_started",owner + " learning does not complete G")
			s = session.state
			var rival: bool = master.person(owner).group == "rival_player"
			var home: Array = ["C05"] if rival or spec.kind == "support" else [owner]
			var away: Array = [owner] if rival else ["C14"]
			if spec.kind == "doubles":
				home.append("C06")
				away.append("C15")
			for id in home + away:
				for attribute in s.players[id].attributes: s.players[id].attributes[attribute] = 70.0
				s.players[id].fatigue = 10.0
			s.match = MatchSim.create_pairs(s,master,home,away)
			s.match.coordination = [50.0,50.0]
			s.phase = "match"
			# Advance actual points until the skill's observable context is valid.
			for i in range(500):
				if Skill.unavailable(s,owner,master,rival) == "": break
				s.skills[owner].learned = false
				MatchSim.point(s,master)
				s.skills[owner].learned = true
				if s.match.phase == "finished": break
			check(Skill.unavailable(s,owner,master,rival) == "",owner + " valid activation context")
			if Skill.unavailable(s,owner,master,rival) != "": continue
			if mode == "unselected": activation_boundaries(s,spec,rival)
			var before := canonical(s)
			var cost_side: String = "away_cp" if rival else "cp"
			var cp: int = s.match[cost_side]
			s.match[cost_side] = 1
			var low_cp := canonical(s)
			check(Skill.apply(s,owner,master,rival) != "" and canonical(s) == low_cp,owner + " CP1 rejected without mutation")
			s.match[cost_side] = cp
			if rival: reject(session,"skill",{"owner_id":owner},owner + " opponent control")
			check(Skill.apply(s,owner,master,rival) == "",owner + " effect applied")
			check(s.match[cost_side] == cp-2 and s.match.skill_used[owner],owner + " cost and ownership")
			effects.append(s.match.active_skills.duplicate(true))
			check(Skill.apply(s,owner,master,rival) != "",owner + " once per match")
			if spec.has("recovery"):
				for record in s.match.skill_history.back().recovery.values(): check(record.before-record.after <= 4.80001 and record.bonus == 0.8,owner + " recovery capped")
			var side := 1 if rival else 0
			var attributes: Dictionary = s.players[(away if rival else home)[0]].attributes
			for key in spec.bonuses:
				check(Skill.bonuses(s.match,side).get(key,0) == spec.bonuses[key],owner + " declared effect " + key)
				var player: Dictionary = s.players[(away if rival else home)[0]]
				check(Training.effective(player,master,Skill.bonuses(s.match,side))[key] > Training.effective(player,master)[key],owner + " real effective attribute " + key)
			for i in range(int(spec.duration)): Skill.finish_point(s.match,false,master)
			check(s.match.active_skills.is_empty(),owner + " effect expires")
		check(effects.size() == 3 and effects[0] == effects[1] and effects[1] == effects[2],owner + " R/F/common same performance")

func objective_fixture(owner: String, metrics: Dictionary) -> Dictionary:
	var s: Dictionary = Session.new(master).state
	var spec: Dictionary = master.find("objective_runtime","RP" + owner.substr(1))
	var record := Tournament.individual_record(owner,spec.series_id,spec.discipline,"national" if metrics.has("national_rank") or metrics.has("national_entry") else "prefecture",false,"TEST",master)
	record.merge(metrics,true)
	record.actual_wins = int(metrics.get("wins",0))
	record.games_won = int(metrics.get("games",0))
	record.opponent_ids = ["SUP_01_1"]
	s.competition_records = [record]
	return s

func result_boundaries() -> void:
	for spec in master.tables.objective_runtime:
		if spec.kind != "competition": continue
		var owner: String = spec.owner_id
		for boundary in ["below","exact","above"]:
			var metrics := {}
			for rule in [spec.p1,spec.p2]:
				var rank: bool = str(rule.metric).ends_with("rank")
				var delta := 1 if boundary == "below" else (-1 if boundary == "above" else 0)
				metrics[rule.metric] = maxi(1,int(rule.threshold)+delta) if rank else maxi(0,int(rule.threshold)-delta)
			var s := objective_fixture(owner,metrics)
			if spec.p2.metric == "national_entry" and boundary == "below": s.competition_records[0].stage = "prefecture"
			var result := Objectives.evaluation(s,owner,master)
			check(result.p2_met == (boundary != "below"),owner + " P2 " + boundary)
			objective_cases.append({"owner_id":owner,"case":boundary,"result":result,"method":"CONDITION_TEST_ONLY"})
		for delta in [-1,0,1]:
			var rank: bool = str(spec.p1.metric).ends_with("rank")
			var threshold: int = int(spec.p1.threshold) + (-delta if rank else delta)
			var boundary_state := objective_fixture(owner,{spec.p1.metric:maxi(0,threshold)})
			check(Objectives.evaluation(boundary_state,owner,master).p1_met == (delta >= 0),owner + " P1 boundary " + str(delta))
		# P1 and P2 are independent predicates, and P2 must also satisfy P1.
		var s := objective_fixture(owner,{spec.p2.metric:spec.p2.threshold})
		if spec.p1.metric != spec.p2.metric:
			check(not Objectives.evaluation(s,owner,master).p2_met,owner + " P2 requires P1")
		for status in ["not_entered","absent","bench","withdrawn"]:
			s.competition_records[0].entry_status = status
			check(not Objectives.evaluation(s,owner,master).p1_met,owner + " ignores " + status)
		s = objective_fixture(owner,{spec.p1.metric:spec.p1.threshold,spec.p2.metric:spec.p2.threshold})
		var personal := canonical(Objectives.evaluation(s,owner,master))
		for t in ["T0","T1","T2","T3"]:
			s.summer.T = t
			check(personal == canonical(Objectives.evaluation(s,owner,master)),owner + " P independent of " + t)
		s.competition_records[0].school_id = "WRONG_SCHOOL"
		check(not Objectives.evaluation(s,owner,master).p1_met,owner + " wrong school excluded")
		s = objective_fixture(owner,{spec.p1.metric:spec.p1.threshold,spec.p2.metric:spec.p2.threshold})
		s.competition_records[0].official = false
		check(not Objectives.evaluation(s,owner,master).p1_met,owner + " practice excluded")
		if spec.p1.metric == "wins" or spec.p1.metric == "games":
			s.competition_records[0].official = true
			s.competition_records[0].entry_status = "walkover"
			s.competition_records[0].actual_wins = 0
			s.competition_records[0].games_won = 0
			check(not Objectives.evaluation(s,owner,master).p1_met,owner + " walkover not actual first victory/game")

func manager_boundaries_and_independence() -> void:
	for count in range(9):
		var state: Dictionary = Session.new(master).state
		for i in range(count):
			state.year.operations.append({"owner_id":"C25","kind":"activity","day":i,"cancelled":false,"step":["equipment","schedule","contacts","delegated","handover","project","feedback","improvement"][i]})
		var result := Objectives.evaluation(state,"C25",master)
		check(result.p1_met == (count >= 5) and result.p2_met == (count == 8),"Honoka work boundary " + str(count))
		var before := canonical(result)
		for t in ["T0","T1","T2","T3"]:
			state.summer.T = t
			check(before == canonical(Objectives.evaluation(state,"C25",master)),"Honoka work independent of " + t)
		if count == 8:
			state.year.operations.back().day = 153
			check(not Objectives.evaluation(state,"C25",master).p2_met and Objectives.evaluation(state,"C25",master,"year").p2_met,"Honoka summer/year cutoff")
	for count in range(3):
		var state: Dictionary = Session.new(master).state
		for i in range(count): state.year.analysis_reports.append({"owner_id":"C24","kind":"activity","submitted_day":i,"verified":true,"verification":[{"day":i+1}]})
		check(Objectives.evaluation(state,"C24",master).p1_met == (count == 2),"Kaedeko report boundary " + str(count))
		for i in range(3):
			state.year.explanations.append({"owner_id":"C24","kind":"activity","day":3,"player_id":"C%02d" % (i+5),"explained":true,"trial":true,"confirmed":true})
			check(Objectives.evaluation(state,"C24",master).p2_met == (count == 2 and i >= 1),"Kaedeko explanation boundary " + str(count) + ":" + str(i))
	var peers: Array = []
	for training in ["TR_REST","TR_BASIC"]:
		var session := Session.new(master)
		session.dispatch(session.command("plan_actions",{"actions":["rest" if training == "TR_REST" else "coach"],"night":"journal"}))
		session.dispatch(session.command("plan_training",{"primary":training,"secondary":"","intensity":"light","rest_ids":[],"focus":{}}))
		check(session.dispatch(session.command("resolve_day")).ok,"independence daily input " + training)
		peers.append(session.state)
	for school in master.annual.schools:
		if school.id == "SCH_SHIOKAZE": continue
		check(canonical(peers[0].year.schools[school.id]) == canonical(peers[1].year.schools[school.id]),school.id + " independent school state and RNG")
		for owner in master.find("schools",school.id).named_player_ids: check(peers[0].players[owner] == peers[1].players[owner],owner + " independent growth")

func orders_and_atomicity() -> void:
	var session := Session.new(master)
	var reg: Dictionary = session.state.year.registrations.team.duplicate(true)
	reg.order = [["C02"],["C03"],["C02","C04"],["C05"],["C06"]]
	check(session.dispatch(session.command("register_team",reg)).ok,"legal S/D overlap")
	var cmd: Dictionary = session.command("substitute",{"outgoing":"C02","incoming":"C07"})
	check(session.dispatch(cmd).ok,"registered substitute accepted")
	var after := canonical(session.state)
	check(session.dispatch(cmd).get("duplicate",false) and canonical(session.state) == after,"substitution idempotent")
	reg.order[1] = ["C02"]
	reject(session,"register_team",reg,"duplicate singles")
	reg = session.state.year.registrations.team.duplicate(true)
	reg.roster = ["C02","C03"]
	reject(session,"register_team",reg,"roster less than five")
	reject(session,"register_individual",{"kind":"doubles","entries":[["C12","C12"]]},"duplicate partner")
	reject(session,"register_individual",{"kind":"singles","entries":["C14"]},"opponent entry")
	reg = session.state.year.registrations.team.duplicate(true)
	reg.order = [[],[],[],["C05"],["C06"]]
	check(session.dispatch(session.command("register_team",reg)).ok,"vacancies accepted")
	var encounter := Tournament.team_encounter(session.state,master,"SCH_SHIOKAZE","SCH_A")
	check(encounter.wins == [0,3] and encounter.matches.size() == 3 and encounter.unplayed == 2,"3 vacancies lose, S3/S4 not played")
	check(encounter.matches.all(func(m): return m.entry_status == "walkover" and m.point_count == 0),"forfeit not actual points")
	reject(session,"career",{"owner_id":"C02","choice":"study"},"career before October")
	reject(session,"learn_skill",{"owner_id":"C11"},"unmet learning")
	var repo := Save.new(master,"user://m3_atomic")
	check(repo.save("manual1",session.state).ok,"schema3 valid native save")
	var original: String = FileAccess.get_file_as_string(repo.slot_path("manual1"))
	for version in [1,2]:
		var old: Dictionary = session.state.duplicate(true)
		old.save_schema_version = version
		check(not repo.decode(Save.encode(old)).ok,"schema%d refused" % version)
		check(FileAccess.get_file_as_string(repo.slot_path("manual1")) == original,"old version does not alter source")
	for field in ["schools","students","operations","registrations"]:
		var broken: Dictionary = session.state.duplicate(true)
		broken.year[field] = null
		check(not repo.decode(Save.encode(broken)).ok,"malformed " + field + " rejected")
	var no_manual: Dictionary = session.state.duplicate(true)
	no_manual.year.registrations.team.erase("manual")
	check(not repo.decode(Save.encode(no_manual)).ok,"missing order mode rejected")

func skill_playthrough(owner: String) -> void:
	var bot := Bot.new(master,owner,"friendship")
	bot.skip_route = true
	bot.target_skill = owner
	print("M3 SKILL PLAY ",owner)
	var reached := false
	for i in range(4000):
		var s: Dictionary = bot.session.state
		if s.day > 106 or bot.error != "": break
		if s.practice_records.any(func(record): return record.get("skill_history",[]).any(func(entry): return entry.owner_id == owner)):
			reached = true
			break
		if not bot.step(): break
		if i % 80 == 0: await process_frame
	check(bot.error == "",owner + " commands " + bot.error)
	check(reached and bot.session.state.skills[owner].learned,owner + " learned and activated via calendar commands")
	var evidence: Dictionary = bot.evidence()
	evidence["target_skill"] = owner
	evidence["status"] = "PASS" if reached and bot.error == "" else "FAIL"
	evidence["skill_state"] = bot.session.state.skills[owner]
	report("m3_skill_" + owner + ".json",evidence)
	skills.append({"owner_id":owner,"status":evidence.status,"day":bot.session.state.day,"evidence":"reports/m3_skill_" + owner + ".json"})

func annual_path(policy: String, seed_value: int = 20261111) -> void:
	var owner := "C14" if policy == "both_absent" else ("C25" if policy == "manager" else "C05")
	var bot := Bot.new(master,owner,"friendship",seed_value)
	bot.policy = policy
	bot.skip_route = policy == "manager"
	if policy == "manager": bot.target_skill = "C25"
	var frozen := ""
	var restored := false
	print("M3 ANNUAL ",policy)
	for i in range(10000):
		var s: Dictionary = bot.session.state
		if s.phase == "year_complete" or bot.error != "": break
		if s.day == 153 and s.phase == "planning": frozen = canonical(s.summer)
		if s.phase == "tournament_ready" and s.tournament.entrants.size() == 16 and not restored:
			var repo := Save.new(master,"user://m3_tournament")
			var saved := repo.save("manual1",s)
			check(saved.ok,policy + " tournament checkpoint " + str(saved.get("error","")))
			if saved.ok:
				var back := repo.read("manual1")
				check(back.ok and canonical(back.state) == canonical(s),policy + " tournament exact restore")
				var a := Session.new(master)
				a.state = s.duplicate(true)
				var b := Session.new(master)
				b.state = back.state
				var cmd: Dictionary = a.command("advance_tournament")
				var first := a.dispatch(cmd)
				var second := b.dispatch(cmd)
				if canonical(a.state) != canonical(b.state):
					for key in a.state:
						if canonical({"v":a.state[key]}) != canonical({"v":b.state[key]}): print("ROUND DIFFERENCE ",key)
				check(first.ok and second.ok and canonical(a.state) == canonical(b.state),policy + " resumed round deterministic")
				bot.session.state = back.state
				restored = true
		if not bot.step(): break
		if i % 80 == 0: await process_frame
	var s: Dictionary = bot.session.state
	check(bot.error == "" and s.day == 365 and s.phase == "year_complete",policy + " complete year " + bot.error)
	check(frozen == canonical(s.summer),policy + " summer frozen")
	check(s.summer.evaluated_owners.size() == 24 and s.summer.personal.values().all(func(p): return p.P != null),policy + " summer all24")
	check(s.year.final_results.get("personal",{}).size() == 24,policy + " final all24")
	check(s.year.schools.values().all(func(school): return school.days == 365),policy + " six independent annual clocks")
	check(s.year.regional_results.size() == 8 and s.year.school_results.size() == 2 and s.year.seasonal_school_results.size() == 1,policy + " regional/national/autumn tournaments")
	check(s.year.students.values().all(func(student): return student.status == "graduated" and student.interaction == "remote"),policy + " all four graduate, contact remains")
	for id in master.annual.seniors:
		check(s.autumn_winter_records.filter(func(r): return r.owner_id == id).all(func(r): return r.entry_status in ["absent","not_entered"]),policy + " retired no official play " + id)
		if policy in ["both_absent","manager"]:
			for day in [160+master.annual.seniors.find(id),340+master.annual.seniors.find(id)]:
				var visited: bool = s.daily_history.any(func(d): return d.day == day and ("visit_"+id) in d.actions)
				var contact: bool = s.event_history.has("contact:%d:%s" % [day,id])
				var read_chapter: bool = s.story.completed.keys().any(func(eid): return eid.begins_with("EV_"+id+"_") and s.story.completed[eid].day == day)
				check(visited and (contact or read_chapter),policy + " post-retirement/graduation contact " + id + " day " + str(day))
	if policy == "both_absent":
		var national: Dictionary = s.year.school_results[1]
		check(not national.ranks.has("SCH_SHIOKAZE") and not national.ranks.has("SCH_A"),"both Shio and Yunagi absent from national")
		check(s.story.ending_read and s.story.ending.success,"both absent keeps C14 friendship ending reachable")
	if policy == "manager":
		check(s.summer.personal.C25.P == "P2" and s.summer.personal.C24.P == "P2","both manager work outcomes independently reached")
		check((s.competition_records + s.autumn_winter_records).all(func(r): return r.owner_id not in ["C24","C25"]),"managers never compete")
		check(s.practice_records.any(func(r): return r.get("skill_history",[]).any(func(e): return e.owner_id == "C25")),"Honoka support actual calendar use")
	var error := Validator.validate(s,master)
	check(error == "",policy + " final validator " + error)
	var repo := Save.new(master,"user://m3_annual")
	var stored := repo.save("manual1",s)
	check(stored.ok,policy + " year native save " + str(stored.get("error","")))
	if stored.ok: check(canonical(repo.read("manual1").state) == canonical(s),policy + " entire final state+RNG")
	for memory in bot.session.profile.memories.values():
		var event: Dictionary = master.events[memory.event_id]
		if not Profile.valid_lines(memory.lines, event, master):
			print("M3 INVALID MEMORY ", memory.event_id, " lines=", memory.lines.size(), " base=", event.lines.size(), " cameos=", event.get("cameos", {}).keys())
	check(Profile.validate(bot.session.profile,master) == "",policy + " all completed result variants valid for recollection")
	var profile_repo := ProfileRepo.new(master,"user://m3_annual_profile_" + policy + ".json")
	check(profile_repo.save(bot.session.profile).ok,policy + " full annual profile native save")
	var profile_back := profile_repo.read()
	check(profile_back.ok and canonical(profile_back.profile) == canonical(bot.session.profile),policy + " full annual profile exact restore")
	var evidence: Dictionary = bot.evidence()
	evidence["policy"] = policy
	evidence["summer"] = s.summer
	evidence["final_results"] = s.year.final_results
	evidence["schools"] = s.year.schools
	evidence["graduates"] = s.year.students
	evidence["native_bytes"] = Save.encode(s).to_utf8_buffer().size()
	report("m3_annual_" + policy + ".json",evidence)
	paths.append({"policy":policy,"day":s.day,"phase":s.phase,"evidence":"reports/m3_annual_" + policy + ".json","T":s.summer.T,"national_schools":s.year.school_results[1].ranks.keys(),"save_bytes":evidence.native_bytes})
	snapshots[policy] = s.duplicate(true)

func viewing_tests() -> void:
	var bot := Bot.new(master,"C05","friendship")
	var event_id := "EV_C05_COMMON_04"
	check(bot.until(func(s): return s.story.completed.has(event_id)), "read the authored scene with a choice")
	var original: Dictionary = bot.session.state.duplicate(true)
	var profile: Dictionary = bot.session.profile.duplicate(true)
	check(profile.memories.values().any(func(memory): return memory.event_id == event_id)
		and Profile.validate(profile,master) == "", "memory collected and validated")
	var repo := ProfileRepo.new(master,"user://m3_profile_test.json")
	var stored := repo.save(profile)
	var loaded := repo.read()
	check(stored.ok and loaded.ok and canonical(loaded.profile) == canonical(profile),"separate native profile exact restore " + str(stored) + " / " + str(loaded.get("error","")))
	for field in ["choice_id","context","lines"]:
		var malformed: Dictionary = profile.duplicate(true)
		malformed.memories.values()[0].erase(field)
		check(not repo.decode(JSON.stringify(malformed)).ok,"malformed memory " + field + " rejected")
	var next := Bot.new(master,"C05","friendship")
	next.session = Session.new(master,20261111,profile)
	check(next.session.state.day == 0 and next.session.state.relationships.C05.bond == 0 and not next.session.state.skills.C05.learned,"new run keeps only viewing data")
	check(next.until(func(s): return s.phase == "event" and s.story.active.event_id == event_id),
		"next run reaches the same read scene normally")
	var active: Dictionary = next.session.state.story.active
	check(Profile.can_skip(next.session.profile,active),"same read text skippable")
	var manual := Session.new(master,20261111,profile)
	manual.state = next.session.state.duplicate(true)
	while manual.state.phase == "event" and manual.state.story.active.event_id == event_id and manual.state.story.active.stage == "lines":
		if not manual.dispatch(manual.command("advance_event")).ok: break
	check(next.send("skip_read"),"skip text command")
	check(next.session.state.phase == manual.state.phase and next.session.state.story.active == manual.state.story.active and next.session.state.rng == manual.state.rng and next.session.state.relationships == manual.state.relationships,"skip has identical gameplay effects and stops at choices")
	if next.session.state.phase == "event" and next.session.state.story.active.stage == "choices": reject(next.session,"skip_read",{},"choice not skipped")
	var unread := Session.new(master)
	unread.state = manual.state.duplicate(true)
	unread.state.story.active = active.duplicate(true)
	reject(unread,"skip_read",{},"unread not skipped")
	var different: Dictionary = active.duplicate(true)
	different.lines.append({"speaker_id":"NARRATOR","text":"different result branch"})
	check(not Profile.can_skip(profile,different),"unread T/P variant not skipped")
	for key in profile.memories:
		var replay: Dictionary = profile.memories[key].duplicate(true)
		for line in replay.lines + replay.response_lines: check(line.has("text"),"recollection returns stored text")
	check(canonical(bot.session.state) == canonical(original),"recollection leaves day, stats, results and RNG unchanged")
	check(repo.save(profile).ok,"second profile generation")
	var file := FileAccess.open(repo.path,FileAccess.WRITE)
	file.store_string("broken")
	file.close()
	check(not repo.read().ok and repo.read(true).ok,"profile corruption retains good previous generation")
	check(repo.save(profile).ok and FileAccess.get_file_as_string(repo.path + ".corrupt") == "broken","profile repair retains corrupt original")

func run() -> void:
	check(master.load_all() == "","masters load")
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--pattern="):
			await annual_path(argument.trim_prefix("--pattern="))
			print("M3 ANNUAL RESULT ","PASS" if failures.is_empty() else "FAIL"," ",checks," ",failures)
			quit(0 if failures.is_empty() else 1)
			return
	check(master.tables.skill_runtime.size() == 24 and master.tables.objective_runtime.size() == 24,"24 runtime skills/profiles")
	skill_conditions()
	result_boundaries()
	manager_boundaries_and_independence()
	orders_and_atomicity()
	viewing_tests()
	if "--conditions-only" in OS.get_cmdline_user_args():
		print("M3 CONDITION RESULT ","PASS" if failures.is_empty() else "FAIL"," ",checks," ",failures)
		quit(0 if failures.is_empty() else 1)
		return
	for owner in master.annual.evaluation_owners:
		if owner not in ["C05","C14","C24"]: await skill_playthrough(owner)
	for policy in ["normal","both_absent","manager"]: await annual_path(policy)
	report("m3_objective_boundaries.json",{"method":"CONDITION_TEST_ONLY, not annual reachability","cases":objective_cases})
	report("m3_playthroughs.json",{"method":"new Session -> public commands and native save restore only","annual_patterns":paths,"skill_paths":skills,"m2_regression":"reports/m2_playthroughs.json","content_version":master.manifest.content_version})
	report("m3_tests.json",{"status":"PASS" if failures.is_empty() else "FAIL","assertions":checks,"failures":failures,"content_version":master.manifest.content_version})
	print("M3 RESULT ","PASS" if failures.is_empty() else "FAIL"," ",checks," assertions")
	quit(0 if failures.is_empty() else 1)
