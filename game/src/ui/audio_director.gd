extends Node
## Files are optional until the soundtrack is integrated.
const ROOT := "res://assets/audio/"
var music := AudioStreamPlayer.new()
var incoming := AudioStreamPlayer.new()
var effects := AudioStreamPlayer.new()
var transition: Tween
var current := ""
var current_event_key := ""
var cues: Dictionary = {}

func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://assets/AUDIO_CUES.json"))
	if parsed is Dictionary: cues = parsed
	for bus_name in ["BGM", "SE"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
	for player in [music, incoming, effects]: add_child(player)
	music.bus = "BGM"
	incoming.bus = "BGM"
	effects.bus = "SE"
	for player in [music, incoming]:
		player.finished.connect(func(): player.play())

func levels(bgm: float, se: float, muted: bool) -> void:
	for pair in [["BGM", bgm], ["SE", se]]:
		var bus := AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(pair[1], 0.0001)))
		AudioServer.set_bus_mute(bus, muted or pair[1] == 0)

func music_id(page: String, state: String, event_id: String) -> String:
	var bgm: Dictionary = cues.get("bgm", {})
	var event_music: String = bgm.get("events", {}).get(event_id, "")
	if event_music != "": return event_music
	return bgm.get("states", {}).get(state, bgm.get("pages", {}).get(page, bgm.get("default", "")))

func scene(page: String, state: String, event_id: String, instant: bool) -> void:
	cue(music_id(page, state, event_id), instant)
	var key := "" if event_id == "" else page + ":" + event_id
	if key == current_event_key: return
	current_event_key = key
	effect(cues.get("se", {}).get("event_entry", {}).get(event_id, ""))

func signal_effect(signal_id: String) -> void:
	effect(cues.get("se", {}).get("signals", {}).get(signal_id, ""))

func stream(id: String) -> AudioStream:
	if id.is_empty() or not id.is_valid_identifier(): return null
	for extension in [".ogg", ".wav", ".mp3"]:
		var path: String = ROOT + id + extension
		if ResourceLoader.exists(path, "AudioStream"): return load(path) as AudioStream
	return null

func cue(id: String, instant: bool) -> void:
	if id == current: return
	current = id
	if transition and transition.is_valid(): transition.custom_step(1.0)
	var next := stream(id)
	incoming.stop()
	if next:
		incoming.stream = next
		incoming.volume_db = 0 if instant else -40
		incoming.play()
	if instant:
		music.stop()
	else:
		var outgoing := music
		transition = create_tween().set_parallel()
		transition.tween_property(outgoing, "volume_db", -40.0, 0.32)
		transition.tween_property(incoming, "volume_db", 0.0, 0.32)
		transition.tween_callback(outgoing.stop).set_delay(0.32)
	var previous := music
	music = incoming
	incoming = previous

func effect(id: String) -> void:
	var sound := stream(id)
	if sound == null: return
	effects.stream = sound
	effects.play()
