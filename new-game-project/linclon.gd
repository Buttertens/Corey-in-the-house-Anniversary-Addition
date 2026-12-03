extends CharacterBody3D

var speed := 4.5
var gravity := 20.0
var hp := 100
var knockback := Vector3.ZERO
var basecolor := Color(0.85, 0.15, 0.2)
var target: Node3D

# Jump and stomp settings
var jump_force := 9.0
var jump_cooldown := 1.2
var jump_timer := 0.5
var was_on_floor := false
var stomp_radius := 2.5
var stomp_damage := 15

@onready var mesh: MeshInstance3D = $mesh
@onready var hplabel: Label3D = $hplabel

func _ready() -> void:
	target = get_tree().get_first_node_in_group("gokuballs")
	hplabel.text = "hp %d" % hp

func _physics_process(delta: float) -> void:
	var dir := Vector3.ZERO
	if is_instance_valid(target):
		dir = target.global_position - global_position
		dir.y = 0.0
		if dir.length() > 1.2:
			dir = dir.normalized()
		else:
			dir = Vector3.ZERO

	# Handle floor state, jumping, and landing stomps
	if is_on_floor():
		# Trigger stomp the exact frame it hits the ground
		if not was_on_floor:
			_do_stomp()
			jump_timer = jump_cooldown

		velocity.y = 0.0
		jump_timer -= delta

		# Jump toward the target when the timer runs out
		if jump_timer <= 0.0 and dir != Vector3.ZERO:
			velocity.y = jump_force
			velocity.x = dir.x * speed * 1.3
			velocity.z = dir.z * speed * 1.3
			_squash_mesh(Vector3(0.8, 1.3, 0.8)) # Stretch up on jump
		else:
			# Stop sliding while waiting on the ground to jump again
			velocity.x = move_toward(velocity.x, 0.0, 25.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 25.0 * delta)
	else:
		velocity.y -= gravity * delta
		# Keep horizontal air control toward target
		velocity.x = dir.x * speed + knockback.x
		velocity.z = dir.z * speed + knockback.z

	# Apply knockback on top of movement
	if knockback.length() > 0.1:
		velocity.x += knockback.x
		velocity.z += knockback.z
		knockback = knockback.move_toward(Vector3.ZERO, 40.0 * delta)

	was_on_floor = is_on_floor()
	move_and_slide()

func _do_stomp() -> void:
	# Squash down on impact
	_squash_mesh(Vector3(1.4, 0.6, 1.4))
	$CPUParticles3D.emitting = true
	# Check if the target is within stomp range and damage/push them
	if is_instance_valid(target):
		var dist := global_position.distance_to(target.global_position)
		if dist <= stomp_radius and target.has_method("takehit"):
			target.takehit(stomp_damage, global_position)

func _squash_mesh(target_scale: Vector3) -> void:
	var tween := create_tween()
	tween.tween_property(mesh, "scale", target_scale, 0.08)
	tween.tween_property(mesh, "scale", Vector3.ONE, 0.15)

func takehit(amount: int, source: Vector3) -> void:
	hp -= amount
	hplabel.text = "hp %d" % max(hp, 0)
	var push := global_position - source
	push.y = 0.0
	knockback = push.normalized() * 12.0
	var mat := mesh.material_override as StandardMaterial3D
	mat.albedo_color = Color.WHITE
	create_tween().tween_property(mat, "albedo_color", basecolor, 0.15)
	if hp <= 0:
		queue_free()
