extends CharacterBody3D
# Side view run and gun Cory. A/D run, SPACE jump, J or left click shoot, W aim up.

@export var run_speed := 9.0
@export var jump_force := 10.0
@export var gravity := 24.0
@export var fire_delay := 0.12
@export var bullet_speed := 35.0
@export var bullet_damage := 10
@export var push_force := 1.2
@export var max_hp := 6
@export var gun_model: PackedScene # left empty, uses res://uzi.glb
@export var gun_scale := 1.15
@export var gun_offset := Vector3(0.0, 0.2, 0.04)
@export var gun_turn := Vector3.ZERO # degrees, if it points the wrong way
@export var cam_offset := Vector3(3.0, 4.0, 14.0)

var wiggleok := true
var hp := 6
var facing := 1.0
var cooldown := 0.0
var safe_time := 0.0
var cam: Camera3D
var uzi: Node3D

@onready var meatsack: Node3D = $model
@onready var jigglebox: AnimationPlayer = $model/AnimationPlayer

func _ready() -> void:
	hp = max_hp
	for loopy in ["idle", "walk"]:
		jigglebox.get_animation(loopy).loop_mode = Animation.LOOP_LINEAR
	jigglebox.play("idle")
	if gun_model == null and ResourceLoader.exists("res://uzi.glb"):
		gun_model = load("res://uzi.glb")
	if gun_model == null:
		push_warning("No uzi found. Drag it into Gun Model.")
	else:
		var rig: Skeleton3D = meatsack.find_child("Skeleton3D", true, false)
		var hand := BoneAttachment3D.new()
		rig.add_child(hand)
		hand.bone_name = "hand.R"
		uzi = gun_model.instantiate()
		hand.add_child(uzi)
		uzi.scale = Vector3.ONE * gun_scale
		uzi.position = gun_offset
		uzi.rotation_degrees = gun_turn
	cam = Camera3D.new()
	cam.top_level = true
	add_child(cam)
	cam.current = true
	cam.global_position = global_position + cam_offset

func _physics_process(delta: float) -> void:
	cooldown -= delta
	safe_time -= delta
	meatsack.visible = safe_time <= 0.0 or int(safe_time * 14.0) % 2 == 0
	var move := 0.0
	if wiggleok:
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
			move -= 1.0
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
			move += 1.0
	if move != 0.0:
		facing = move
	velocity.x = move * run_speed
	velocity.z = 0.0
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif wiggleok and Input.is_physical_key_pressed(KEY_SPACE):
		velocity.y = jump_force
	move_and_slide()

	# shove boxes we walk into
	for i in get_slide_collision_count():
		var bump := get_slide_collision(i)
		var thing := bump.get_collider()
		if thing is RigidBody3D and absf(bump.get_normal().y) < 0.5:
			thing.apply_central_impulse(-bump.get_normal() * push_force)

	meatsack.rotation.y = lerp_angle(meatsack.rotation.y, facing * PI * 0.5, 15.0 * delta)
	var anim := "walk" if move != 0.0 else "idle"
	if jigglebox.current_animation != anim:
		jigglebox.play(anim, 0.15)
	cam.global_position = cam.global_position.lerp(global_position + cam_offset, 1.0 - exp(-6.0 * delta))

	if wiggleok and cooldown <= 0.0 and (Input.is_physical_key_pressed(KEY_J) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		shoot()

func shoot() -> void:
	cooldown = fire_delay
	var up := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
	var aim := Vector3.UP if up else Vector3(facing, 0.0, 0.0)
	var shot := Shot.new()
	shot.velocity = aim * bullet_speed
	shot.damage = bullet_damage
	shot.owner_rid = get_rid()
	get_parent().add_child(shot)
	shot.global_position = global_position + Vector3.UP * 1.3
	honker.grabbag("uzi", 4, -6.0)

func takehit(_damage: int, from: Vector3) -> void:
	if safe_time > 0.0:
		return
	hp -= 1
	safe_time = 1.5
	velocity.y = 6.0
	global_position.x += signf(global_position.x - from.x) * 0.4
	honker.toot("owie")
	if hp <= 0:
		get_tree().reload_current_scene.call_deferred()

class Shot extends Node3D:
	var velocity := Vector3.ZERO
	var damage := 10
	var owner_rid: RID
	var life := 1.2

	func _ready() -> void:
		var look := MeshInstance3D.new()
		var ball := SphereMesh.new()
		ball.radius = 0.12
		ball.height = 0.24
		look.mesh = ball
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.75, 0.2)
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		look.material_override = mat
		add_child(look)

	func _physics_process(delta: float) -> void:
		life -= delta
		var next := global_position + velocity * delta
		# a ray along this frame's path, so fast bullets can't skip through boxes
		var ray := PhysicsRayQueryParameters3D.create(global_position, next)
		ray.exclude = [owner_rid]
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if not hit.is_empty():
			if hit.collider.has_method("takehit"):
				hit.collider.takehit(damage, global_position)
			queue_free()
			return
		global_position = next
		if life <= 0.0:
			queue_free()
