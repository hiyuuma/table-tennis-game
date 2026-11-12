extends SceneTree
const Master = preload("res://src/infrastructure/master_data.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Codec = preload("res://src/domain/deterministic_json.gd")
var checks := 0
var failures: Array = []
var captures: Array = []
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label)
func _initialize() -> void:
	var master := Master.new()
	check(master.load_all() == "", "master load")
	var samples: Array = [0,0.0,1,1.0,2,2.0,0.5,"0","x",false,true,null,{},[]]
	for index in samples.size():
		var winner = samples[index]
		for reverse in [false,true]:
			var record := {"home":["C07"] if reverse else ["C15"],"away":["C15"] if reverse else ["C07"],"entry_status":"played","winner":winner}
			var before := Codec.encode(record)
			var outcomes := {}
			Story.collect_encounter(record,"C15","C07",outcomes)
			var expected := {}
			if index < 4:
				var winning_side := 0 if index < 2 else 1
				expected["won" if winning_side == (1 if reverse else 0) else "lost"] = true
			check(outcomes == expected,"winner "+str(winner)+" type "+str(typeof(winner))+" reverse "+str(reverse))
			check(Codec.encode(record) == before,"read only")
	for owner in ["C02","C03","C04","C06","C07","C08","C09","C10","C11","C12","C13","C15"]:
		for mode in ["R","F"]:
			var rid: String = "RT"+owner.substr(1)+"_"+mode
			var path: String = "res://../reports/m4_capture_"+rid+".json"
			var raw := FileAccess.get_file_as_string(path)
			var repo := Save.new(master)
			var decoded: Dictionary = repo.decode(raw)
			check(decoded.ok,rid+" actual final-chapter save decodes: "+str(decoded.get("error","")))
			if not decoded.ok: continue
			var s: Dictionary = decoded.state
			check(s.story.active.lines == Story.rendered_lines(s,master.events[s.story.active.event_id]),rid+" stored text matches actual facts")
			var again: Dictionary = repo.decode(Save.encode(s))
			check(again.ok and Codec.encode(again.get("state",{})) == Codec.encode(s),rid+" complete state/RNG roundtrip")
			captures.append({"route_id":rid,"sha256":raw.sha256_text(),"event_id":s.story.active.event_id,"encounter":Story.encounter_result(s,"C15","C07"),"status":"PASS" if again.ok else "FAIL"})
	var report := {"status":"PASS" if failures.is_empty() else "FAIL","assertions":checks,"failures":failures,"captures":captures,"scope":"valid numeric winners, invalid-type rejection, and actual recorded final-chapter save restoration; not new annual reachability"}
	var file := FileAccess.open("res://../reports/m4_2_type_guard/probe.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ",true,true)+"\n")
	print("SAVE COMPATIBILITY RESULT ",report.status," ",checks," assertions")
	quit(0 if failures.is_empty() else 1)
