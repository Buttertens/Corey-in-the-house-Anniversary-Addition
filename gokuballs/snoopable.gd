extends Marker3D

@export_enum("look", "sit", "door") var vibe := "look"
@export_multiline var blurb := ""
@export var peekspot := Vector3.ZERO
@export var reachy := 2.6
@export var hintlift := 1.0
@export var boing := 0.7

func _ready() -> void:
	add_to_group("snoopable")
