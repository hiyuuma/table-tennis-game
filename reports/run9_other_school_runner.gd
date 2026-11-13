extends "res://tests/m4_runner.gd"
## Supplement AC21's C14 romance/friendship nonqualification cases without
## changing the frozen game or replacing the main 23-stage suite's reports.
func write_report(path: String, data) -> void:
	var base := "res://../reports/run9_independent/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
	if data is Dictionary and data.has("paths"):
		data = data.duplicate(true)
		for item in data.paths:
			if item.has("evidence"):
				item.evidence = item.evidence.replace("reports/", "reports/run9_independent/")
	var file := FileAccess.open(base + path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "  ", true, true) + "\n")

func run() -> void:
	execution_source_hashes = route_source_hashes()
	check(master.load_all() == "", "master load")
	for mode in ["romance", "friendship"]:
		await run_independent_path("C14", mode)
	write_report("result.json", {
		"status": "PASS" if failures.is_empty() else "FAIL",
		"assertions": checks, "failures": failures,
		"runtime_source_hashes": execution_source_hashes,
		"content_version": master.manifest.content_version,
		"supplement_script_sha256": FileAccess.get_sha256("res://../reports/run9_other_school_runner.gd"),
		"scope": "AC21 C14 R/F; fresh Session and ordinary calendar commands; no condition injection or evidence inheritance"
	})
	print("RUN9 AC21 SUPPLEMENT ", "PASS" if failures.is_empty() else "FAIL", " ", checks, " assertions")
	quit(0 if failures.is_empty() else 1)
