extends SceneTree

func _initialize() -> void:
	print("HEADLESS_OK ", Engine.get_version_info().string, " display=", DisplayServer.get_name())
	quit(0)

