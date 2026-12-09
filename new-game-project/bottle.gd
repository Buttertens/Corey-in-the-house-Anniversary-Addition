extends Node3D

var tubby := 0.3

func takehit(_owwie: int, _yeeter: Vector3) -> void:
	remove_from_group("evildude")
	honker.grabbag("glassy", 3)
	var shardy := StandardMaterial3D.new()
	shardy.albedo_color = ($body.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color
	shardy.emission_enabled = true
	shardy.emission = shardy.albedo_color * 0.5
	for c in get_children():
		c.visible = false
	for i in 12:
		var bit := MeshInstance3D.new()
		var tri := PrismMesh.new()
		tri.size = Vector3(0.13, 0.17, 0.02) * randf_range(0.6, 1.4)
		bit.mesh = tri
		bit.material_override = shardy
		add_child(bit)
		bit.position = Vector3(0.0, randf_range(0.1, 0.8), 0.0)
		var yeet := Vector3(randf_range(-2.2, 2.2), 0.0, randf_range(-2.2, 2.2))
		var t := create_tween().set_parallel()
		t.tween_property(bit, "position:x", yeet.x, 0.7)
		t.tween_property(bit, "position:z", yeet.z, 0.7)
		t.tween_property(bit, "position:y", randf_range(1.0, 2.0), 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_property(bit, "position:y", -1.6, 0.48).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(0.22)
		t.tween_property(bit, "rotation", Vector3(randf(), randf(), randf()) * 20.0, 0.7)
	await get_tree().create_timer(0.8, false).timeout
	queue_free()