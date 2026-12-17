extends StaticBody3D

@export var lock_difficulty := 1
@export var door_name := "Vault Door"
var unlocked := false

func _ready() -> void:
	add_to_group("locked_door")

func unlock_door() -> void:
	if unlocked:
		return
	unlocked = true
	var tw := create_tween()
	tw.tween_property(self, "position:y", position.y + 4.2, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot("victory")
