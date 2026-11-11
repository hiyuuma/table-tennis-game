extends SceneTree
## QA tool: renders the real game under a virtual display (Xvfb) and saves
## viewport screenshots as visual evidence. Not used by gameplay code.
## Usage:
##   xvfb-run -a godot --path game --resolution 390x844 \
##     -s res://tests/capture_screens.gd -- <output_dir>

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir := "/home/hatch/workspace/table-tennis-game/reports/screenshots"
	if args.size() > 0:
		out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	var packed: PackedScene = load("res://scenes/main.tscn")
	if packed == null:
		push_error("capture: main scene failed to load")
		quit(2)
		return
	var scene := packed.instantiate()
	root.add_child(scene)
	# Let the UI build and render real frames.
	for i in 90:
		await process_frame
	var img := root.get_texture().get_image()
	var path := out_dir + "/home_390x844.png"
	var err := img.save_png(path)
	print("capture saved: ", path, " err=", err, " size=", img.get_size())
	quit(0 if err == OK else 3)
