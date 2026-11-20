extends RefCounted
const Story = preload("res://src/domain/story_resolver.gd")
## Viewing data is separate from the current year's state and random streams.
static func create(master) -> Dictionary:
	return {"profile_schema":1,"content_version":master.manifest.content_version,"memories":{},"segments":{},"skills":{},"endings":{}}

static func segment_key(event_id: String, stage: String, choice_id: String, lines: Array) -> String:
	return JSON.stringify([event_id,stage,choice_id,lines],"",true,true).sha256_text()

static func can_skip(profile: Dictionary, active: Dictionary) -> bool:
	if active.is_empty() or active.stage == "choices": return false
	return profile.segments.has(segment_key(active.event_id,active.stage,active.choice_id,active.lines))

static func collect(profile: Dictionary, state: Dictionary, master) -> void:
	for id in state.story.completed:
		var record: Dictionary = state.story.completed[id]
		if not record.has("lines"): continue
		var memory := {"event_id":id,"choice_id":record.choice_id,"lines":record.lines.duplicate(true),"response_lines":record.response_lines.duplicate(true),"context":record.get("view_context",{}).duplicate(true)}
		var key := JSON.stringify(memory,"",true,true).sha256_text()
		profile.memories[key] = memory
		profile.segments[segment_key(id,"lines","",memory.lines)] = true
		if not memory.response_lines.is_empty(): profile.segments[segment_key(id,"response",memory.choice_id,memory.response_lines)] = true
	for owner in state.skills:
		if state.skills[owner].learned: profile.skills[owner] = state.skills[owner].skill_id
	if not state.story.ending.is_empty(): profile.endings[state.story.ending.id] = state.story.ending.duplicate(true)

static func validate(profile, master) -> String:
	if not profile is Dictionary or profile.size() != 6 or profile.get("profile_schema") != 1 or profile.get("content_version") != master.manifest.content_version: return "周回プロフィールの版が異なります。元のファイルは保持されます。"
	for field in ["memories","segments","skills","endings"]:
		if not profile.get(field) is Dictionary: return "周回プロフィールの形式が不正です。"
	var segments := {}
	for key in profile.memories:
		var memory = profile.memories[key]
		if not memory is Dictionary or not master.events.has(memory.get("event_id", "")) or not memory.get("choice_id") is String or not memory.get("context") is Dictionary or memory.context.get("T") not in [null,"T0","T1","T2","T3"] or memory.context.get("P") not in [null,"P0","P1","P2"] or not memory.get("lines") is Array or not memory.get("response_lines") is Array: return "回想の記録が不正です。"
		if key != JSON.stringify(memory,"",true,true).sha256_text(): return "回想の本文ハッシュが一致しません。"
		var event: Dictionary = master.events[memory.event_id]
		if not valid_lines(memory.lines,event,master): return "回想に原稿外の本文があります。"
		if memory.choice_id != "":
			var choices: Array = event.choices.filter(func(c): return c.choice_id == memory.choice_id)
			if choices.size() != 1 or memory.response_lines != choices[0].response_lines: return "回想の返答が一致しません。"
		elif not memory.response_lines.is_empty(): return "回想の選択肢がありません。"
		segments[segment_key(memory.event_id,"lines","",memory.lines)] = true
		if not memory.response_lines.is_empty(): segments[segment_key(memory.event_id,"response",memory.choice_id,memory.response_lines)] = true
	if segments != profile.segments: return "既読の本文記録が不整合です。"
	for owner in profile.skills:
		if master.find("skill_runtime", str(profile.skills[owner])).get("owner_id") != owner: return "周回プロフィールの奥義所有者が不正です。"
	for id in profile.endings:
		var ending = profile.endings[id]
		if not ending is Dictionary or ending.get("id") != id or not master.events.has(ending.get("event_id","")) or master.events[ending.event_id].type != "ending": return "周回プロフィールの結末が不正です。"
	return ""

static func valid_lines(lines: Array, event: Dictionary, master = null) -> bool:
	if event.event_id == Story.YEAR_ALBUM:
		return master != null and valid_album(lines, event, master)
	if lines.slice(0,event.lines.size()) != event.lines: return false
	var start: int = event.lines.size()
	var positions := [start]
	for routes in event.get("cameos", {}).values():
		for cameo in routes.values():
			if lines.slice(start, start + cameo.size()) == cameo:
				positions.append(start + cameo.size())
	for group in event.get("result_variants", []):
		var ends: Array = []
		for position in positions:
			for variant in group.variants:
				var end: int = position + variant.lines.size()
				if lines.slice(position, end) == variant.lines and end not in ends:
					ends.append(end)
		positions = ends
	return lines.size() in positions

static func valid_album(lines: Array, event: Dictionary, master) -> bool:
	if lines.size() < event.lines.size() or lines.front() != event.lines.front() or lines.back() != event.lines.back():
		return false
	var titles := {}
	for entry in master.events.values():
		titles[entry.title] = true
	for line in lines.slice(1, lines.size() - 1):
		if not line is Dictionary or not line.get("text") is String: return false
		var pieces: PackedStringArray = line.text.split("　", true, 1)
		if pieces.size() != 2 or master.find("calendar", pieces[0]).is_empty() or not titles.has(pieces[1]):
			return false
		var expected: Dictionary = event.lines[0].duplicate()
		expected.text = line.text
		if line != expected: return false
	return true
