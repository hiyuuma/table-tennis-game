extends SceneTree
## This script is also run from an extracted RC1 source tree.
const Master = preload("res://src/infrastructure/master_data.gd")
const Bot = preload("res://tests/calendar_bot.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
const Codec = preload("res://src/domain/deterministic_json.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3:
		quit(2)
		return
	var master := Master.new()
	if master.load_all() != "":
		quit(1)
		return
	var bot := Bot.new(master, "C05", "friendship", 20261111)
	var repo := Save.new(master, args[1])
	if args[0] == "record":
		if not bot.until(func(s): return s.phase == "planning" and s.day == 110):
			printerr(bot.error)
			quit(1)
			return
		if not repo.save("manual1", bot.session.state).ok:
			quit(1)
			return
	else:
		var loaded := repo.read("manual1")
		if not loaded.ok:
			printerr(loaded.error)
			quit(1)
			return
		bot.session.state = loaded.state
	bot.commands.clear()
	if not bot.until(func(s): return s.phase == "planning" and s.day == 140):
		printerr(bot.error)
		quit(1)
		return
	var hashes := {}
	for key in ["players", "summer", "tournament", "competition_records", "year", "rng", "visual_rng"]:
		hashes[key] = Codec.encode(bot.session.state[key]).sha256_text()
	var commands := Codec.encode(bot.commands)
	var file := FileAccess.open(args[2], FileAccess.WRITE)
	file.store_string(Codec.encode({"command_count": bot.commands.size(), "commands_sha256": commands.sha256_text(), "state": hashes}))
	file.close()
	quit()
