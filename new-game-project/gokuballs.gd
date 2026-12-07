extends CharacterBody3D

var vroomie := 7.0
var plopforce := 20.0
var smackzone := 3.0
var ouchie := 10
var wiggleok := true

@onready var beanbag: MeshInstance3D = $mesh

func _physics_process(delta: float) -> void:
	if not wiggleok:
		return
	var whichaway := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		whichaway.z -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		whichaway.z += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		whichaway.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		whichaway.x += 1.0
	whichaway = whichaway.normalized()
	velocity.x = whichaway.x * vroomie
	velocity.z = whichaway.z * vroomie
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= plopforce * delta
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if wiggleok and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_G:
		hit()

func hit() -> void:
	honker.grabbag("kickswing", 3)
	var boing := create_tween()
	boing.tween_property(beanbag, "scale", Vector3.ONE * 1.4, 0.06)
	boing.tween_property(beanbag, "scale", Vector3.ONE, 0.1)
	for schmoe in get_tree().get_nodes_in_group("evildude"):
		if global_position.distance_to(schmoe.global_position) <= smackzone:
			schmoe.takehit(ouchie, global_position)
