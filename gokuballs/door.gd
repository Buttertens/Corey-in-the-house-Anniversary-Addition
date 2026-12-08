extends Area3D

@export var goesto := "res://arena.tscn"
@export var swungopen := false
var skedaddled := false

func _physics_process(_delta: float) -> void:
	if not swungopen or skedaddled:
		return
	for bumper in get_overlapping_bodies():
		if bumper.is_in_group("player") and bumper.wiggleok:
			byebye(bumper)
			return

func byebye(bumper: Node3D) -> void:
	skedaddled = true
	bumper.wiggleok = false
	honker.toot("leave")
	get_tree().set_meta("whereto", goesto)
	var curtainy := CanvasLayer.new()
	curtainy.layer = 50
	var inky := ColorRect.new()
	inky.color = Color.BLACK
	inky.set_anchors_preset(Control.PRESET_FULL_RECT)
	inky.modulate.a = 0.0
	curtainy.add_child(inky)
	add_child(curtainy)
	var fadey := create_tween()
	fadey.tween_property(inky, "modulate:a", 1.0, 0.35)
	fadey.tween_callback(func() -> void: get_tree().change_scene_to_file("res://loading.tscn"))
