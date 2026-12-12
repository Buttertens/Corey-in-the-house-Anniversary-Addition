extends AnimatableBody3D

@export var amplitude := Vector3(4, 0, 0)
@export var speed := 0.7

var home := Vector3.ZERO
var clock := 0.0

func _ready() -> void:
	home = position

func _physics_process(delta: float) -> void:
	clock += delta
	position = home + amplitude * sin(clock * speed)
