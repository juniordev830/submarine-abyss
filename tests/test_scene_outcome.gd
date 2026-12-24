extends SceneTree

func _initialize() -> void:
	call_deferred("_check_outcomes")

func _check_outcomes() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var ocean := packed.instantiate()
	root.add_child(ocean)
	ocean.set_process(false)
	var diver := ocean.get("submarine") as CharacterBody3D
	var gems: Array = ocean.get("collectibles")
	var first := gems[0] as MeshInstance3D
	# Fictional collectible already in range; oxygen reaches zero on this frame.
	first.global_position = diver.global_position
	ocean.set("oxygen", 0.1)
	ocean.call("_process", 1.0)
	if not ocean.get("finished") or ocean.get("oxygen") != 0.0 or ocean.get("collected") != 0:
		_fail("A pearl restored oxygen after exhaustion.")
		return
	if diver.is_physics_processing():
		_fail("Finished mission still moves the player.")
		return
	if not str(ocean.get("result")).contains("ESGOTADO"):
		_fail("Exhaustion not visible in the mission result.")
		return
	ocean.call("_process", 1.0)
	if ocean.get("collected") != 0:
		_fail("Finished mission changed collection count.")
		return
	ocean.free()

	# A fresh mission is equivalent to scene reload: a valid final pearl wins.
	ocean = packed.instantiate()
	root.add_child(ocean)
	ocean.set_process(false)
	diver = ocean.get("submarine") as CharacterBody3D
	gems = ocean.get("collectibles")
	if ocean.get("oxygen") != 100.0 or ocean.get("collected") != 0 or not diver.is_physics_processing():
		_fail("Fresh scene did not reset expedition.")
		return
	first = gems[0] as MeshInstance3D
	first.global_position = diver.global_position
	ocean.set("collected", 4)
	ocean.call("_process", 0.01)
	if not ocean.get("finished") or ocean.get("collected") != 5 or diver.is_physics_processing():
		_fail("Fifth pearl did not finish the mission.")
		return
	if not str(ocean.get("result")).contains("COMPLETA"):
		_fail("Victory not visible in mission result.")
		return
	print("Underwater scene outcome: exhaustion, frozen state, reset and victory verified")
	ocean.queue_free()
	quit()

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
