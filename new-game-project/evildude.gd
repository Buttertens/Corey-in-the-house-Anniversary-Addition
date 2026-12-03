extends CharacterBody3D

var speed := 4.5
var gravity := 20.0
var hp := 100
var knockback := Vector3.ZERO
var basecolor := Color(0.85, 0.15, 0.2)
var target: Node3D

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
	velocity.x = dir.x * speed + knockback.x
	velocity.z = dir.z * speed + knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, 40.0 * delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= gravity * delta
	move_and_slide()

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
