extends "res://cory.gd"

@export var jump_power := 9.0
@export var jump_enabled := true
@export var jump_buffer := 0.12
var jump_wanted := 0.0

func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_SPACE:
		jump_wanted = jump_buffer

func _physics_process(delta: float) -> void:
	jump_wanted -= delta
	super._physics_process(delta)
	if jump_enabled and wiggleok and not busy() and jump_wanted > 0.0 and is_on_floor():
		jump_wanted = 0.0
		velocity = Vector3(0, jump_power, 0)
		move_and_slide()
