extends "res://tests/m4_runner.gd"
## Finish the user-confirmed interrupted M4 stage without repeating completed years.
## Gameplay and the existing annual/condition test functions are inherited unchanged.
const RECOVERY := "reports/m4_4_checks_restart_3/"

func recorded(path: String) -> Dictionary:
	var value = JSON.parse_string(FileAccess.get_file_as_string("res://../"+path))
	check(value is Dictionary,"recovery JSON "+path)
	return value if value is Dictionary else {}

func run() -> void:
	execution_source_hashes=route_source_hashes()
	check(master.load_all()=="","master load")
	var proof := recorded(RECOVERY+"restart.json")
	check(proof.get("status")=="SOURCE_MATCH_CONFIRMED" and proof.get("content_version")==master.manifest.content_version,"recorded restart and content match")
	for file in proof.get("snapshots",{}):
		check(FileAccess.get_sha256("res://../"+file)==proof.snapshots[file],"preserved evidence hash "+file)
	for file in proof.get("unchanged_full_calendar_transcripts",{}):
		check(FileAccess.get_sha256("res://../"+file)==proof.unchanged_full_calendar_transcripts[file],"full calendar hash "+file)
	if not failures.is_empty():
		print("M4 RESULT FAIL: recovery evidence changed")
		quit(1)
		return
	for owner in master.annual.owners:
		if owner in ["C05","C14","C24"]: continue
		selected_owners.append(owner)
		for mode in ["R","F"]:
			var rid: String="RT"+owner.substr(1)+"_"+mode
			var saved := recorded(RECOVERY+"before/reports/m4_resume/route_"+rid+".json")
			check(saved.get("content_version")==master.manifest.content_version,"checkpoint content "+rid)
			check(canonical(saved.runtime_source_hashes)==canonical(execution_source_hashes),"unchanged gameplay and test sources "+rid)
			check(saved.paths.size()==1 and saved.paths[0].route_id==rid and saved.paths[0].status=="PASS","completed route checkpoint "+rid)
			check(saved.saves.size()==4 and saved.saves.all(func(item):return item.status=="PASS" and item.route.begins_with(rid+":")),"completed four save checks "+rid)
			var evidence := recorded("reports/playthrough_"+rid+".json")
			check(evidence.content_version==master.manifest.content_version and evidence.manuscript_sha256==master.manifest.story_hashes["content/story/"+owner+".json"],"current full-year evidence "+rid)
			check(evidence.method=="calendar_commands_only" and evidence.error=="" and evidence.final_day==365 and evidence.phase=="year_complete" and evidence.ending_read and evidence.ending.success,"completed full calendar "+rid)
			check(evidence.command_count==evidence.commands.size() and evidence.daily_history.size()==365,"full recorded commands and days "+rid)
			var item: Dictionary=saved.paths[0].duplicate(true)
			item["reuse"]="retained completed current-content full calendar and final-chapter save replay; verified before third restart"
			item["checkpoint_retained_from"]=RECOVERY+"before/reports/m4_resume/route_"+rid+".json"
			paths.append(item)
			saves.append_array(saved.saves)
			reused_routes.append(rid)
			baselines[rid]=condition_baseline(owner,evidence)
	var independent := recorded(RECOVERY+"before/reports/m4_independent_paths.json")
	check(independent.content_version==master.manifest.content_version and independent.status=="PASS" and independent.paths.size()==17,"seventeen completed independent years")
	var completed := {}
	for item in independent.paths:
		var key: String=item.owner_id+":"+item.mode
		check(not completed.has(key) and item.status=="PASS","unique completed independent year "+key)
		var evidence := recorded(RECOVERY+"before/"+item.evidence)
		check(evidence.content_version==master.manifest.content_version and evidence.manuscript_sha256==master.manifest.story_hashes["content/story/"+item.owner_id+".json"],"current independent content "+key)
		check(evidence.method=="calendar_commands_only" and evidence.policy=="both_absent" and evidence.error=="" and evidence.final_day==365 and evidence.phase=="year_complete" and evidence.ending_read and evidence.ending.success,"completed independent calendar "+key)
		check(evidence.owner_id==item.owner_id and evidence.mode==item.mode and evidence.command_count==evidence.commands.size() and evidence.daily_history.size()==365,"independent owner, mode, commands and days "+key)
		check(not evidence.national_schools.is_empty() and "SCH_SHIOKAZE" not in evidence.national_schools and master.person(item.owner_id).school_id not in evidence.national_schools,"recorded both-school absence "+key)
		check(FileAccess.get_sha256("res://../"+item.evidence)==FileAccess.get_sha256("res://../"+RECOVERY+"before/"+item.evidence),"retained independent transcript unchanged "+key)
		var retained: Dictionary=item.duplicate(true)
		retained["retained_from"]=RECOVERY+"before/reports/m4_independent_paths.json"
		independent_paths.append(retained)
		completed[key]=true
	check(selected_owners.size()==21 and paths.size()==42 and saves.size()==168,"all completed normal routes and saves retained")
	check(not completed.has("C23:friendship"),"last independent year is unfinished")
	if not failures.is_empty():
		print("M4 RESULT FAIL: completed checkpoint validation")
		quit(1)
		return
	print("M4 RETAINED 42 normal routes, 168 save checks and 17 independent years; no completed calendar repeated")
	var newly_executed: Array=[]
	for owner in selected_owners:
		if master.person(owner).group!="rival_player": continue
		for mode in ["romance","friendship"]:
			var key: String=owner+":"+mode
			if completed.has(key): continue
			newly_executed.append(key)
			await run_independent_path(owner,mode)
	check(newly_executed==["C23:friendship"] and independent_paths.size()==18,"only missing independent year executed; all eighteen present")
	condition_tests()
	write_report("m4_all_playthroughs.json",{"method":"calendar_commands_only; completed current-content paths and save checks retained from source-bound checkpoints; missing independent year and all conditions executed","paths":paths,"saves":saves,"reused_routes":reused_routes,"content_version":master.manifest.content_version,"recovery_evidence":RECOVERY+"compatibility.json"})
	write_report("m4_all_tests.json",{"status":"PASS" if failures.is_empty() else "FAIL","assertions":checks,"assertion_scope":"checks executed in this recovery, including checkpoint validation, the missing year, and all condition tests; historical assertions are not recounted","failures":failures,"content_version":master.manifest.content_version,"retained_normal_routes":42,"retained_save_checks":168,"retained_independent_years":17,"executed_independent_years":newly_executed,"condition_owners":selected_owners,"recovery_evidence":RECOVERY+"compatibility.json"})
	print("M4 RESULT ","PASS" if failures.is_empty() else "FAIL"," ",checks," assertions in recovery; completed records retained separately")
	quit(0 if failures.is_empty() else 1)
