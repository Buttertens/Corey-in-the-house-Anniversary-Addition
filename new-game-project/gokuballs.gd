extends CharacterBody3D

var speed := 7.0
var gravity := 20.0
@export var hitrange := 3.0
var hitdamage := 10

@onready var mesh: MeshInstance3D = $mesh

func _physics_process(delta: float) -> void:
	var dir := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		dir.z -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		dir.z += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	dir = dir.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= gravity * delta
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_G:
		hit()

func hit() -> void:
	var pulse := create_tween()
	pulse.tween_property(mesh, "scale", Vector3.ONE * 1.4, 0.06)
	pulse.tween_property(mesh, "scale", Vector3.ONE, 0.1)
	for dude in get_tree().get_nodes_in_group("evildude"):
		if global_position.distance_to(dude.global_position) <= hitrange:
			dude.takehit(hitdamage, global_position)
