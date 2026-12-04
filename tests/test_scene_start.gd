extends SceneTree


func _initialize() -> void:
	call_deferred("_check_scene")


func _check_scene() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fail("Main underwater scene could not be loaded.")
		return

	var ocean := packed.instantiate()
	root.add_child(ocean)
	await physics_frame
	await process_frame
	await process_frame

	var diver := ocean.get("submarine") as CharacterBody3D
	var camera := ocean.get("camera") as Camera3D
	var hud := ocean.get("hud") as Label
	if diver == null or camera == null or hud == null:
		_fail("Submarine, camera or HUD did not initialize.")
		return
	if not camera.current or not hud.text.contains("PEROLAS: 0 / 5"):
		_fail("The initial mission did not show an active camera and the collection counter.")
		return
	var oxygen: Variant = ocean.get("oxygen")
	if not (oxygen is float and oxygen > 0.0 and oxygen < 100.0):
		_fail("The simulated oxygen counter did not start.")
		return

	print("Underwater scene: submarine, camera, HUD and oxygen verified")
	quit()


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
