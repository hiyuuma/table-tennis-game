extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
const Skill = preload("res://src/domain/skill_service.gd")
const Story = preload("res://src/domain/story_resolver.gd")

# Main task: select registered players/order, then advance one tournament round.
static func tournament(app, body: VBoxContainer) -> void:
	var s: Dictionary = app.session.state
	UI.label(body,"大会の登録とオーダー",28)
	var area: Container = UI.row(body) if app.wide else UI.column(body)
	var registration := UI.column(area)
	var orders := UI.column(area)
	UI.label(registration,"団体登録",22)
	UI.label(registration,"登録は5名以上。シングルスは各1対戦、ダブルスとの重複は可能です。欠員の対戦は不戦になります。")
	if app.team_draft.is_empty(): app.team_draft = s.year.registrations.team.duplicate(true)
	for owner in app.master.home_ids():
		var toggle := CheckButton.new()
		toggle.name = "Register_" + owner
		toggle.text = app.master.display_name(owner)
		toggle.button_pressed = owner in app.team_draft.roster
		toggle.custom_minimum_size.y = 48
		registration.add_child(toggle)
		toggle.toggled.connect(func(on):
			if on and owner not in app.team_draft.roster: app.team_draft.roster.append(owner)
			if not on: app.team_draft.roster.erase(owner))
	UI.label(orders,"オーダー",22)
	UI.label(orders,"確定済みの手動オーダーを使います。" if s.year.registrations.team.manual else "未確定の場合は、活動できる選手から自動で起用します。",16,UI.MUTED)
	var options: Array = [{"id":"","name":"欠員"}]
	for owner in app.master.home_ids():
		var activity: String = s.players[owner].activity
		options.append({"id":owner,"name":app.master.display_name(owner) + (" · 引退" if activity == "retired" else (" · 卒業" if activity == "graduated" else ""))})
	for slot in range(5):
		UI.label(orders,["S1","S2","D","S3","S4"][slot],18)
		for member in range(2 if slot == 2 else 1):
			var pair: Array = app.team_draft.order[slot]
			var selected: String = pair[member] if member < pair.size() else ""
			var option := UI.select(orders,"Order_%d_%d" % [slot,member],options,selected)
			option.item_selected.connect(func(index):
				var edited: Array = app.team_draft.order[slot].duplicate()
				while edited.size() < (2 if slot == 2 else 1): edited.append("")
				edited[member] = option.get_item_metadata(index)
				app.team_draft.order[slot] = edited)
	UI.button(orders,"登録とオーダーを確定", "ConfirmTeam",func():
		var draft: Dictionary = app.team_draft.duplicate(true)
		for i in range(5):
			if "" in draft.order[i]: draft.order[i] = []
		draft.withdrawn = false
		app.send(app.session.command("register_team",draft)),true)
	var replacement := UI.select(orders,"SubstituteOut",options.slice(1),app.substitute_out)
	replacement.item_selected.connect(func(i): app.substitute_out = replacement.get_item_metadata(i))
	var incoming := UI.select(orders,"SubstituteIn",options.slice(1),app.substitute_in)
	incoming.item_selected.connect(func(i): app.substitute_in = incoming.get_item_metadata(i))
	UI.button(orders,"上の選手を下の選手に交代", "Substitute",func():
		app.send(app.session.command("substitute",{"outgoing":app.substitute_out,"incoming":app.substitute_in}))
		app.team_draft = app.session.state.year.registrations.team.duplicate(true)
		app.render())
	UI.button(orders,"団体を棄権", "WithdrawTeam",func():
		var draft: Dictionary = s.year.registrations.team.duplicate(true)
		draft.withdrawn = true
		app.send(app.session.command("register_team",draft)))
	if s.phase == "tournament_ready":
		UI.label(orders,"残り%d校" % s.tournament.entrants.size(),22)
		UI.button(orders,"次の回戦を進める", "AdvanceTournament",func(): app.send(app.session.command("advance_tournament")),true)
		if not s.tournament.matches.is_empty():
			for encounter in s.tournament.matches:
				if "SCH_SHIOKAZE" in [encounter.home,encounter.away]: UI.label(orders,"団体 %d対%d · 未実施%d対戦" % [encounter.wins[0],encounter.wins[1],encounter.unplayed],16)
	UI.label(body,"個人種目",22)
	UI.label(body,"夏は5月19日まで、秋冬は9月1日から11月19日まで参加希望を変更できます。団体登録とは別に保存します。")
	var individual_area: Container = UI.row(body) if app.wide else UI.column(body)
	for kind in ["singles","open"]:
		var box := UI.column(individual_area)
		UI.label(box,"シングルス" if kind == "singles" else "地域オープン",20)
		for owner in app.master.home_ids():
			var entered: bool = owner in s.year.registrations[kind]
			UI.button(box,app.master.display_name(owner) + (" · 参加" if entered else " · 不参加"),"Entry_" + kind + "_" + owner,func():
				var entries: Array = s.year.registrations[kind].duplicate()
				if entered: entries.erase(owner)
				else: entries.append(owner)
				app.send(app.session.command("register_individual",{"kind":kind,"entries":entries})))
	UI.label(body,"ダブルス登録",20)
	if app.doubles_draft.is_empty(): app.doubles_draft = s.year.registrations.doubles.duplicate(true)
	for i in range(6):
		var row: Container = UI.row(body) if app.wide else UI.column(body)
		for j in range(2):
			var value: String = app.doubles_draft[i][j] if i < app.doubles_draft.size() else ""
			var option := UI.select(row,"Doubles_%d_%d" % [i,j],options,value)
			option.item_selected.connect(func(index):
				while app.doubles_draft.size() <= i: app.doubles_draft.append(["",""])
				app.doubles_draft[i][j] = option.get_item_metadata(index))
	UI.button(body,"ダブルスの参加希望を確定", "ConfirmDoubles",func(): app.send(app.session.command("register_individual",{"kind":"doubles","entries":app.doubles_draft.filter(func(pair): return "" not in pair)})))
	UI.label(body,"支援役",20)
	for owner in ["C24","C25"]:
		UI.button(body,app.master.display_name(owner) + (" · 選択中" if s.year.support_owner == owner else "を選ぶ"),"Support_" + owner,func(): app.send(app.session.command("support_owner",{"owner_id":owner})))
	UI.label(body,"交流試合の出場者",22)
	UI.label(body,"4月7日・7月15日・11月15日の交流試合で使います。双方1名ならシングルス、双方2名ならダブルスです。")
	var selection: Dictionary = s.year.practice_lineup if not s.year.practice_lineup.is_empty() else {"home":["C05"],"away":["C14"]}
	if app.practice_draft.is_empty(): app.practice_draft = selection.duplicate(true)
	for side in ["home","away"]:
		var choices: Array = [{"id":"","name":"2人目なし"}]
		for person in app.master.tables.characters:
			if person.group == ("home_player" if side == "home" else "rival_player"): choices.append({"id":person.id,"name":person.name})
		for index in range(2):
			var pair: Array = app.practice_draft[side]
			var option := UI.select(body,"Practice_%s_%d" % [side,index],choices.slice(1) if index == 0 else choices,pair[index] if index < pair.size() else "")
			option.item_selected.connect(func(i):
				while app.practice_draft[side].size() <= index: app.practice_draft[side].append("")
				app.practice_draft[side][index] = option.get_item_metadata(i))
	UI.button(body,"交流試合の出場者を確定", "ConfirmPractice",func(): app.send(app.session.command("practice_lineup",{"home":app.practice_draft.home.filter(func(id): return id != ""),"away":app.practice_draft.away.filter(func(id): return id != "")})))

# Main task: inspect all schools and choose the senior's recorded plans.
static func schools(app, body: VBoxContainer) -> void:
	var s: Dictionary = app.session.state
	UI.label(body,"学校と進路",28)
	var area: Container = UI.row(body) if app.wide else UI.column(body)
	var schools := UI.column(area)
	var students := UI.column(area)
	for school in app.master.tables.schools:
		var progress: Dictionary = s.year.schools[school.id]
		UI.label(schools,school.name,20)
		UI.label(schools,"活動%d日 · 大会記録%d件" % [progress.days,progress.result_ids.size()],16)
		if school.id != "SCH_SHIOKAZE":
			for id in school.named_player_ids: UI.label(schools,app.master.display_name(id) + (" · 奥義習得済み" if s.skills[id].learned else " · 所属校で課題に取り組んでいる"),16)
			if not progress.log.is_empty(): UI.label(schools,"公開練習：" + app.master.rules.menu_names[progress.log.back().menu],16,UI.MUTED)
	for owner in app.master.annual.seniors:
		var student: Dictionary = s.year.students[owner]
		UI.label(students,app.master.display_name(owner),22)
		UI.label(students,{"active":"現役","retired":"公式戦を引退。相談や交流は続けられます。","graduated":"卒業しました。年度末まで連絡で交流できます。"}[student.status],16)
		UI.label(students,"進路：" + {"undecided":"検討中","study":"進学","competition":"競技を続ける","work":"就職"}[student.career],16)
		UI.label(students,"10月から卒業前まで、本人が話した希望を記録できます。未定のまま卒業しても年間は進みます。",16,UI.MUTED)
		for choice in ["study","competition","work","undecided"]:
			UI.button(students,{"study":"進学の希望を記録","competition":"競技継続の希望を記録","work":"就職の希望を記録","undecided":"検討中と記録"}[choice],"Career_" + owner + "_" + choice,func(): app.send(app.session.command("career",{"owner_id":owner,"choice":choice})))

# Main task: read a previously completed event exactly as it was seen.
static func recollections(app, body: VBoxContainer) -> void:
	UI.label(body,"回想と周回プロフィール",28)
	var profile: Dictionary = app.session.profile
	if profile.memories.is_empty():
		UI.label(body,"会話を読み終えると回想に登録されます。")
	else:
		var area: Container = UI.row(body) if app.wide else UI.column(body)
		var list := UI.column(area)
		var reading := UI.column(area)
		for key in profile.memories:
			var memory: Dictionary = profile.memories[key]
			var title: String = app.master.events[memory.event_id].title
			if memory.get("context",{}).get("T") != null: title += " · " + str(memory.context.T) + " / " + str(memory.context.P)
			for choice in app.master.events[memory.event_id].choices:
				if choice.choice_id == memory.choice_id: title += " · " + choice.label
			UI.button(list,title,"Memory_" + key.substr(0,12),func():
				app.memory_key = key
				app.memory_index = 0
				app.render())
		if profile.memories.has(app.memory_key):
			var memory: Dictionary = profile.memories[app.memory_key]
			var lines: Array = memory.lines + memory.response_lines
			var line: Dictionary = lines[app.memory_index]
			UI.label(reading,app.master.events[memory.event_id].title,22)
			if line.speaker_id != "NARRATOR": UI.label(reading,app.master.display_name(line.speaker_id),20)
			UI.label(reading,line.text,18)
			if app.memory_index > 0: UI.button(reading,"前へ","MemoryPrevious",func():
				app.memory_index -= 1
				app.render())
			if app.memory_index + 1 < lines.size(): UI.button(reading,"次へ","MemoryNext",func():
				app.memory_index += 1
				app.render())
	UI.label(body,"奥義の閲覧記録",22)
	for owner in profile.skills: UI.label(body,app.master.display_name(owner) + " · " + app.master.find("skills",profile.skills[owner]).name_proposal,16)
	UI.button(body,"周回プロフィールを書き出す","ExportProfile",func(): app.export_profile())
	UI.button(body,"プロフィールの前世代を復元","RestoreProfile",func(): app.restore_profile())
	UI.label(body,"周回プロフィールの読込み",20)
	var input := TextEdit.new()
	input.custom_minimum_size.y = 120
	input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	body.add_child(input)
	UI.button(body,"プロフィールを検証して読み込む","ImportProfile",func(): app.import_profile(input.text))
