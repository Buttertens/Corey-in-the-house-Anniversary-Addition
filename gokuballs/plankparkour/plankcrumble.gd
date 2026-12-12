extends StaticBody3D

@export var wobble_time := 0.7
@export var respawn_time := 3.0

var busy := false

func _ready() -> void:
	$Trigger.body_entered.connect(stepped)

func stepped(who: Node3D) -> void:
	if busy or not who.has_method("liedown"):
		return
	busy = true
	var home := position
	var shake := create_tween()
	for i in 6:
		shake.tween_property($Mesh, "position:x", 0.06 * (1 if i % 2 == 0 else -1), wobble_time / 6.0)
	await shake.finished
	$Mesh.position.x = 0.0
	$Shape.set_deferred("disabled", true)
	var fall := create_tween()
	fall.tween_property(self, "position:y", home.y - 12.0, 0.9).set_ease(Tween.EASE_IN)
	await fall.finished
	hide()
	await get_tree().create_timer(respawn_time, false).timeout
	position = home
	show()
	$Shape.set_deferred("disabled", false)
	busy = false
