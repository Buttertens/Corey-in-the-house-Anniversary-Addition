extends CharacterBody3D

var scootch := 4.5
var plopforce := 20.0
var lifejuice := 100
var bonkback := Vector3.ZERO
var tomatoey := Color(0.85, 0.15, 0.2)
var victimo: Node3D

@onready var blobby: MeshInstance3D = $mesh
@onready var numbo: Label3D = $hplabel

func _ready() -> void:
	victimo = get_tree().get_first_node_in_group("player")
	numbo.text = "hp %d" % lifejuice

func _physics_process(delta: float) -> void:
	var wayzo := Vector3.ZERO
	if is_instance_valid(victimo):
		wayzo = victimo.global_position - global_position
		wayzo.y = 0.0
		if wayzo.length() > 1.2:
			wayzo = wayzo.normalized()
		else:
			wayzo = Vector3.ZERO
	velocity.x = wayzo.x * scootch + bonkback.x
	velocity.z = wayzo.z * scootch + bonkback.z
	bonkback = bonkback.move_toward(Vector3.ZERO, 40.0 * delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= plopforce * delta
	move_and_slide()

func takehit(owwie: int, yeeter: Vector3) -> void:
	lifejuice -= owwie
	honker.grabbag("bonk", 3)
	numbo.text = "hp %d" % max(lifejuice, 0)
	var shovey := global_position - yeeter
	shovey.y = 0.0
	bonkback = shovey.normalized() * 12.0
	var paintjob := blobby.material_override as StandardMaterial3D
	paintjob.albedo_color = Color.WHITE
	create_tween().tween_property(paintjob, "albedo_color", tomatoey, 0.15)
	if lifejuice <= 0:
		if not is_queued_for_deletion():
			honker.toot("victory")
		queue_free()
