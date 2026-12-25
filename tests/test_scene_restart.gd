extends SceneTree

func _initialize() -> void:
	call_deferred("_check_restart")

func _check_restart() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	for frame in range(8):
		await process_frame
		if current_scene != null:
			break
	if current_scene == null:
		push_error("Initial scene did not start.")
		quit(1)
		return
	var ocean := current_scene
	var ocean_id := ocean.get_instance_id()
	ocean.set("oxygen", 35.0)
	ocean.set("sonar_active", 2.0)
	ocean.call("_finish_mission", "TESTE")
	var hud := ocean.get("hud") as Label
	ocean.call("_refresh_hud")
	if not hud.text.contains("SONAR: EXPEDICAO ENCERRADA"):
		push_error("Finished mission still advertises sonar.")
		quit(1)
		return
	var key := InputEventKey.new()
	key.keycode = KEY_R
	key.pressed = true
	Input.parse_input_event(key)
	await process_frame
	await process_frame
	if current_scene == null or current_scene.get_instance_id() == ocean_id:
		push_error("Pressing R did not restart the actual scene.")
		quit(1)
		return
	var restarted := current_scene
	var count := InputMap.action_get_events("sonar").size()
	if count != 1 or restarted.get("collected") != 0 or restarted.get("finished"):
		push_error("Restart did not reset mission/input state.")
		quit(1)
		return
	# Holding R generates repeat events; a fresh expedition must not restart.
	key.echo = true
	Input.parse_input_event(key)
	await process_frame
	await process_frame
	if current_scene != restarted:
		push_error("Holding R restarted repeatedly.")
		quit(1)
		return
	key.pressed = false
	key.echo = false
	Input.parse_input_event(key)
	await process_frame
	print("Restart input, held key, HUD, and clean mission state verified")
	quit()
