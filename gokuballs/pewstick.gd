extends Node3D

var bigguy: CharacterBody3D
var armwiggle: SkeletonModifier3D
var gunny: Node3D
var estoto: MultiMeshInstance3D
var boomer: Node3D
var itchy := 0.0
var hotness := 0.0
var holdup := false
var aimyaw := 0.0
var zippy := 34.0
var farness := 22.0
var pointy := {"upperarm.L": Vector3(-88, -4, 0), "forearm.L": Vector3(-4, 0, 0), "hand.L": Vector3(0, 0, 0)}

func strapon(who: CharacterBody3D) -> void:
	bigguy = who
	who.pewy = self
	top_level = true
	global_transform = Transform3D.IDENTITY
	armwiggle = SkeletonModifier3D.new()
	armwiggle.set_script(load("res://armwiggle.gd"))
	who.rattly.add_child(armwiggle)
	armwiggle.posey = pointy
	var pinny := BoneAttachment3D.new()
	pinny.bone_name = "hand.L"
	who.rattly.add_child(pinny)
	gunny = load("res://uzi.glb").instantiate()
	pinny.add_child(gunny)
	gunny.transform = Transform3D(Basis(Vector3.RIGHT, Vector3(0.0, 0.0, -1.0), Vector3(0.0, 1.0, 0.0)).scaled_local(Vector3.ONE * 1.1), Vector3(0.0, 0.2, 0.04))
	boomer = Node3D.new()
	boomer.set_script(load("res://fwoosh.gd"))
	add_child(boomer)
	estoto = MultiMeshInstance3D.new()
	estoto.set_script(load("res://pewpew.gd"))
	add_child(estoto)
	estoto.maxy = 80
	estoto.fence = Rect2(-500.0, -500.0, 1000.0, 1000.0)
	estoto.cook(estoto.bulletshape(0.1, 0.4), false, 0.15, 0.0)
	estoto.multimesh.custom_aabb = AABB(Vector3(-500.0, -50.0, -500.0), Vector3(1000.0, 100.0, 1000.0))
	estoto.makereal()

func shootin() -> bool:
	return hotness > 0.0

func canshoot() -> bool:
	if not bigguy.wiggleok or bigguy.busy():
		return false
	var w: Node3D = bigguy.whippy
	return not w or not w.hopeless and w.whipclock < 0.0 and w.rollclock < 0.0 and w.bigspin < 0.0

func whereaim() -> float:
	var best := farness
	var yaw: float = bigguy.meatsack.rotation.y
	var go := yaw
	for goober in get_tree().get_nodes_in_group("evildude"):
		var d: Vector3 = goober.global_position - bigguy.global_position
		d.y = 0.0
		if d.length() < best:
			best = d.length()
			go = atan2(d.x, d.z)
	return go

func _physics_process(delta: float) -> void:
	itchy -= delta
	hotness -= delta
	estoto.tummyheight = bigguy.global_position.y + 1.35
	gunny.visible = not bigguy.busy()
	if Input.is_physical_key_pressed(KEY_F) and canshoot():
		hotness = 0.28
		aimyaw = whereaim()
		bigguy.meatsack.rotation.y = lerp_angle(bigguy.meatsack.rotation.y, aimyaw, 1.0 - exp(-26.0 * delta))
		if itchy <= 0.0 and absf(angle_difference(bigguy.meatsack.rotation.y, aimyaw)) < 0.3 and armwiggle.oomph > 0.7:
			itchy = 0.09
			pow1()
	elif not canshoot():
		hotness = 0.0
	armwiggle.oomph = move_toward(armwiggle.oomph, 1.0 if hotness > 0.0 or holdup else 0.0, delta * 9.0)
	for goober in get_tree().get_nodes_in_group("evildude"):
		var tubby: float = goober.tubby if "tubby" in goober else 0.6
		var i: int = estoto.poked(goober.global_position, tubby)
		if i >= 0:
			var ouchspot := Vector3(estoto.spots[i].x, estoto.tally[i], estoto.spots[i].y)
			estoto.yoink(i)
			boomer.sparks(ouchspot, Color(1.0, 0.8, 0.4), 0.25)
			goober.takehit(2 if "bossguy" in goober else 5, bigguy.global_position)

func pow1() -> void:
	var hole := gunny.global_transform * Vector3(0.0, 0.2, 0.75)
	var yaw := aimyaw + randf_range(-0.02, 0.02)
	var way := Vector3(sin(yaw), 0.0, cos(yaw))
	var tum := bigguy.global_position + Vector3(0.0, 1.35, 0.0)
	var peeky := PhysicsRayQueryParameters3D.create(tum, tum + way * farness)
	peeky.exclude = [bigguy.get_rid()]
	var bump := get_world_3d().direct_space_state.intersect_ray(peeky)
	var far := farness
	if bump:
		far = tum.distance_to(bump.position)
		if bump.collider.is_in_group("evildude"):
			far += 2.5
		else:
			create_tween().tween_callback(boomer.sparks.bind(bump.position, Color(1.0, 0.75, 0.4), 0.2)).set_delay(far / zippy)
	estoto.spit(hole, yaw, zippy, Color(1.0, 0.7, 0.2), 0.0, 0.0, maxf(0.1, far / zippy) + 0.09)
	if estoto.howmany > 0:
		estoto.oldness[estoto.howmany - 1] = 0.09
	boomer.blink(hole, Color(1.0, 0.75, 0.35), 1.4, 0.06)
	honker.grabbag("uzi", 4, -4.0)
