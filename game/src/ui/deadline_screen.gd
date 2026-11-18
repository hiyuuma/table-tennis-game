extends RefCounted
## Read-only notices derived from existing saved dates and deferrals.
## No new save keys, acknowledgements, or unseen story text.
const UI = preload("res://src/ui/ui_theme.gd")
const Story = preload("res://src/domain/story_resolver.gd")

static func items(state: Dictionary, master) -> Array:
	var result: Array = []
	var today := Story.date(state, master)
	if state.focus_character_id == "" and today >= "Y1-09-27":
		result.append({"key":"route", "expired":today > master.annual.route_deadline,
			"title":"主要ルートの選択", "deadline":"9月30日",
			"next":"この一年はチームの物語を続けられます。別の一年で主要ルートを選べます。" if today > master.annual.route_deadline else "交流と主要ルートで、共通交流・絆・信頼の条件を確認して選んでください。"})
	if state.route_mode == "romance" and state.focus_character_id != "" and today >= "Y1-12-28":
		var owner: String = state.focus_character_id
		if state.relationships[owner].romance_status != "accepted":
			result.append({"key":"friendship", "expired":today > master.annual.reconsider_deadline,
				"title":"友達ルートへの見直し", "deadline":"12月31日",
				"next":"今の関係のまま一年を続けられます。友達ルートが自動で成立することはありません。" if today > master.annual.reconsider_deadline else "相手との交流で、本人の同意と友情側の条件を確かめてください。"})
	var seen := {}
	var deferred: Array = state.story.deferrals.duplicate()
	for id in state.pending_events: deferred.append({"event_id":id})
	for entry in deferred:
		var id: String = entry.event_id
		if seen.has(id) or state.story.completed.has(id): continue
		var event: Dictionary = master.events[id]
		var deadline: String = event.get("guarantee_day", event.window.end)
		var last_day: int = master.tables.calendar.find_custom(func(d): return d.id == deadline)
		if event.window.on_expire == "reschedule_equivalent" or state.day < last_day - 3: continue
		seen[id] = true
		var expired: bool = today > deadline
		result.append({"key":id, "expired":expired, "title":event.title if event.window.on_expire == "notify_and_skip" else master.display_name(event.owner_id) + "との保留した会話",
			"deadline":deadline.trim_prefix("Y1-").trim_prefix("Y2-"),
			"next":"開催期間を過ぎたため、この会話は再開できません。今日の計画や、ほかの交流は続けられます。" if expired else "期限までに今日の計画を進め、保留した会話を再開してください。"})
	return result

static func banner(app, body: VBoxContainer) -> void:
	var notices := items(app.session.state, app.master)
	if notices.is_empty(): return
	var expired: int = notices.filter(func(n): return n.expired).size()
	UI.label(body, "期限を過ぎた予定があります" if expired > 0 else "期限が近づいています", 18, UI.WARM)
	UI.button(body, "期限のお知らせを確認", "OpenDeadlines", func(): app.navigate("deadlines"))

static func build(app, body: VBoxContainer) -> void:
	UI.label(body, "期限のお知らせ", 28)
	var notices := items(app.session.state, app.master)
	if notices.is_empty(): UI.label(body, "期限が近い予定や、期限を過ぎた保留会話はありません。")
	for entry in notices:
		UI.label(body, entry.title, 20)
		UI.label(body, ("期限終了 · " if entry.expired else "期限 · ") + entry.deadline, 16, UI.WARM)
		UI.label(body, entry.next)
	UI.button(body, "今日の計画へ", "DeadlineHome", func(): app.navigate("home"), true)
	UI.button(body, "交流の条件を確認", "DeadlineRoutes", func(): app.navigate("routes"))
