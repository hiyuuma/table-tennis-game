extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
const Story = preload("res://src/domain/story_resolver.gd")

static func next_schedule(s: Dictionary, master) -> String:
	var schedule := {"Y1-04-07":"4月7日　夕凪との練習試合", "Y1-05-20":"5月20日　夏季個人県大会", "Y1-06-15":"6月15日　夏季団体県予選", "Y1-07-15":"7月15日　夕凪とのシングルス交流", "Y1-08-10":"8月10日　夏季全国団体", "Y1-08-31":"8月31日　夏の成績確定", "Y1-09-30":"9月30日　主要ルートの選択期限", "Y1-11-15":"11月15日　夕凪とのダブルス交流", "Y1-11-20":"11月20日　秋冬個人大会", "Y1-12-31":"12月31日　友情を見直す期限", "Y2-03-25":"3月25日から　個別の終章"}
	for date in schedule:
		if date >= Story.date(s, master): return schedule[date]
	return "3月31日　年度の振り返り"

static func build(app, body: VBoxContainer) -> void:
	var s: Dictionary = app.session.state
	UI.label(body, "交流と主要ルート", 28)
	UI.label(body, "5月1日から9月30日までに、1人と恋愛・友達のどちらかを選びます。交際の返事は、その後の会話で確かめます。")
	var options: Array = []
	for id in app.master.annual.evaluation_owners: options.append({"id":id,"name":app.master.display_name(id)})
	var select := UI.select(body, "ContactSelect", options, app.selected_contact)
	select.item_selected.connect(func(index):
		app.selected_contact = select.get_item_metadata(index)
		app.render())
	var owner: String = app.selected_contact
	var relation: Dictionary = s.relationships[owner]
	UI.label(body, app.master.person(owner).role_and_playstyle, 18)
	UI.label(body, "共通交流 %d / 6　絆 %.0f　信頼 %.0f" % [Story.common_count(s, owner), relation.bond, relation.trust], 16)
	var candidates: Array = Story.candidates(s, owner, app.master)
	if not candidates.is_empty(): UI.label(body, "次の交流：" + candidates[0].title, 18)
	else:
		for event in app.master.events.values():
			if event.owner_id == owner and event.slot == "major" and not s.story.completed.has(event.event_id) and event.window.start > Story.date(s, app.master):
				UI.label(body, "次の時期：" + event.window.start.trim_prefix("Y1-").trim_prefix("Y2-"), 16, UI.MUTED)
				break
	var contact := UI.button(body, "主人公行動で交流を選ぶ", "PlanContact", func():
		app.action_draft[0] = "visit_" + owner
		app.navigate("actions"))
	contact.disabled = app.action_draft.is_empty() or s.phase != "planning"
	for mode in ["romance", "friendship"]:
		var label := "恋愛" if mode == "romance" else "友達"
		var error := Story.route_error(s, owner, mode, app.master)
		var cmd: Dictionary = app.session.command("select_route", {"owner_id":owner,"mode":mode})
		var button := UI.button(body, label + "ルートを選ぶ", "Select_" + mode, func(): app.confirm(app.master.display_name(owner) + "の" + label + "ルートを、この一年の主な物語として選びます。", func(): app.send(cmd, "routes")), true)
		button.disabled = error != ""
		if error != "": UI.label(body, error, 16, UI.MUTED)
	if s.focus_character_id != "":
		UI.label(body, "選択中：" + app.master.display_name(s.focus_character_id) + (" · 友達" if s.route_mode == "friendship" else " · 恋愛"), 20)
		UI.label(body, "交際：" + {"not_confessed":"未告白","accepted":"成立","declined":"不成立","reconsidering":"見直し中"}[s.relationships[s.focus_character_id].romance_status], 16)
		if s.route_mode == "romance" and s.phase == "planning" and Story.date(s, app.master) <= app.master.annual.reconsider_deadline:
			if s.relationships[s.focus_character_id].romance_status == "accepted":
				UI.label(body, "交際が成立した後は、友情への見直しは選べません。", 16, UI.MUTED)
			else:
				UI.button(body, "次の交流で友情への見直しを相談する", "RequestFriendship", func(): app.send(app.session.command("request_friendship")))
	var skill: Dictionary = s.skills[owner]
	var spec: Dictionary = app.master.find("skill_runtime", skill.skill_id)
	UI.label(body, app.master.find("skills", skill.skill_id).name_proposal + (" · 習得済み" if skill.learned else " · 習得前"), 20)
	UI.label(body, "習得：共通交流・絆60・信頼50・固有課題。恋愛や主対象への選択は不要です。", 16)
	if owner not in app.master.annual.owners: UI.label(body,"この人物の個別本文は未制作です。交流と奥義課題には取り組めます。",16,UI.MUTED)
	var task: Dictionary = spec.task
	if task.has("training_menu"): UI.label(body,app.master.rules.menu_names[task.training_menu] + "を%d日" % task.minimum_days,16)
	elif task.has("verified_reports"): UI.label(body,"分析報告2件の事後検証",16)
	elif task.has("prepared_operations"): UI.label(body,"準備3項目と分担・引継ぎの記録",16)
	else: UI.label(body,"所属校で5日以上の練習",16)
	UI.label(body,"発動条件：" + condition_text(spec),16)
	if s.phase == "planning" and not skill.learned:
		if skill.skill_task == "not_started": UI.button(body,"奥義課題に取り組む","StartSkillTask",func(): app.send(app.session.command("start_skill_task",{"owner_id":owner})))
		else:
			var learn := UI.button(body,"奥義の習得を確認","LearnSkill",func(): app.send(app.session.command("learn_skill",{"owner_id":owner})))
			learn.disabled = not Story.skill_ready(s,owner,app.master)
	UI.label(body, "年間の課題：" + {"not_started":"未着手","in_progress":"進行中","reached":"到達"}[relation.growth_status], 16, UI.MUTED)

static func records(app, body: VBoxContainer) -> void:
	var s: Dictionary = app.session.state
	UI.label(body, "大会と活動の記録", 28)
	UI.label(body, "夏の団体：" + str(s.summer.T if s.summer.T != null else "未判定") + (" · 8月31日固定" if s.summer.frozen else " · 途中経過"), 20)
	for school in s.year.school_results:
		UI.label(body, ("全国団体" if school.id.ends_with("NATIONAL") else "県団体") + " · " + school.date, 18)
		for spec in app.master.tables.schools:
			var id: String = spec.id
			UI.label(body, spec.name + ("：順位 %d" % int(school.ranks[id]) if school.ranks.has(id) else "：全国不出場"), 16)
	for owner in app.master.annual.evaluation_owners:
		UI.label(body, app.master.display_name(owner) + "　" + str(s.summer.personal[owner].P if s.summer.personal[owner].P != null else "8月31日に判定"), 20)
		var profile: Dictionary = app.master.find("result_profiles", "RP" + owner.substr(1))
		UI.label(body, "P1：" + profile.P1_text + "\nP2：" + profile.P2_text, 16)
	for record in s.competition_records + s.autumn_winter_records:
		UI.label(body, "%s · %s\n%s　%s　順位 %d / 実戦 %d勝" % ["夏" if record.season == "summer" else "秋冬", "個人県大会", app.master.display_name(record.owner_id), {"played":"出場", "not_entered":"未出場", "absent":"欠場", "bench":"控え", "walkover":"不戦", "withdrawn":"棄権"}[record.entry_status], int(record.get("prefecture_rank", 0)), int(record.actual_wins)], 16)
	UI.label(body,"ほのかの準備と運営",22)
	UI.label(body,"準備・分担・引継ぎ・企画の記録 %d件" % s.year.operations.size(),16)
	if not s.year.final_results.is_empty():
		UI.label(body,"年度末の本人評価",22)
		for owner in app.master.annual.evaluation_owners: UI.label(body,app.master.display_name(owner) + " · " + s.year.final_results.personal[owner].P,16)
	UI.label(body, "楓子の分析活動", 22)
	UI.label(body, "報告 %d件 · 事後検証 %d件 · 説明と試行 %d人" % [s.year.analysis_reports.size(), s.year.analysis_reports.filter(func(r): return r.verified).size(), s.year.explanations.size()], 16)
	UI.label(body, "『楓子と分析・検証』と映像共有の練習を組み合わせると、提出、翌日以降の検証、選手への説明・試行を順に進められます。", 16)
	if s.phase == "planning":
		if Story.date(s, app.master) < app.master.annual.dates.singles:
			UI.button(body, "桜の個人戦：参加する" if s.year.personal_entry else "桜の個人戦：参加しない", "PersonalEntry", func(): app.send(app.session.command("personal_entry", {"enter":not s.year.personal_entry})))
		UI.button(body, "支援役：楓子が同行" if s.year.support_attending else "支援役：同行なし", "SupportAttendance", func(): app.send(app.session.command("support_attendance", {"attend":not s.year.support_attending})))
	if not s.story.ending.is_empty():
		UI.label(body, "読了した結末", 22)
		UI.label(body, app.master.events[s.story.ending.event_id].title, 16)
	UI.label(body, "会話履歴", 22)
	for id in s.story.completed:
		var completed: Dictionary = s.story.completed[id]
		UI.label(body, completed.date + "　" + app.master.events[id].title, 16)

static func condition_text(spec: Dictionary) -> String:
	var text: Array = ["CP2", "1対戦1回", "ダブルス" if spec.kind == "doubles" else ("支援" if spec.kind == "support" else "シングルス")]
	for key in spec.conditions:
		match key:
			"observed_points": text.append("%d得点を観測" % spec.conditions[key])
			"server_only": text.append("自分のサーブ")
			"receiver_only": text.append("相手のサーブ")
			"fatigue_max": text.append("疲労%d以下" % spec.conditions[key])
			"after_lost_point": text.append("失点後")
			"opponent_attack_min": text.append("相手のドライブ%d以上" % spec.conditions[key])
			"minimum_coordination": text.append("連携%d以上" % spec.conditions[key])
			"agreement_required": text.append("相棒と事前合意")
			"prepared_required": text.append("準備と同行")
			"game_interval": text.append("ゲーム間の休息")
	return "・".join(text)
