extends Node2D

signal defeated

@export var max_hp := 100
@export var stomp_every := 2.4
@export var warn_time := 1.2
@export var stuck_time := 1.6
@export var stomp_radius := 85.0
@export var stomp_damage := 1
@export var track_speed := 170.0
@export var rage_below := 0.5
@export var rage_speedup := 0.65
@export var fall_height := 1100.0
@export var hover_height := 320.0

var hp := 0
var active := false
var vulnerable := false
var hit_radius := 75.0
var director
@onready var foot: Sprite2D = $Foot
@onready var shadow: Polygon2D = $Shadow

func _enter_tree() -> void:
	director = get_tree().get_first_node_in_group("sacdirector")

func _ready() -> void:
	hp = max_hp
	foot.hide()
	shadow.hide()

func rage() -> float:
	return rage_speedup if hp < max_hp * rage_below else 1.0

func begin() -> void:
	active = true
	while active and hp > 0:
		await stomp(director.corey_pos, true)
		await get_tree().create_timer(stomp_every * rage(), false).timeout
	if hp <= 0:
		active = false
		defeated.emit()

func stomp(at: Vector2, harmful: bool, stay := -1.0) -> void:
	var warn := warn_time * rage()
	shadow.position = at
	shadow.scale = Vector2.ZERO
	shadow.show()
	foot.position = at + Vector2(0, -fall_height)
	foot.show()
	foot.modulate = Color.WHITE
	var t := 0.0
	while t < warn:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		var k := clampf(t / warn, 0.0, 1.0)
		shadow.scale = Vector2.ONE * k
		if harmful and t < warn * 0.7:
			shadow.position = shadow.position.move_toward(director.corey_pos, track_speed * dt)
		foot.position = shadow.position + Vector2(0, -lerpf(fall_height, hover_height, k))
	at = shadow.position
	var drop := create_tween()
	drop.tween_property(foot, "position", at, 0.12).set_ease(Tween.EASE_IN)
	await drop.finished
	shadow.hide()
	honker.toot("boom")
	director.shake(0.5)
	if harmful and (director.corey_pos - at).length() < stomp_radius:
		director.hurt_corey(stomp_damage)
	vulnerable = harmful
	hit_radius = 75.0
	position = Vector2.ZERO
	await get_tree().create_timer(stay if stay >= 0.0 else stuck_time, false).timeout
	vulnerable = false
	shadow.scale = Vector2.ONE
	shadow.show()
	var up := create_tween().set_parallel()
	up.tween_property(foot, "position", at + Vector2(0, -fall_height), 0.5).set_ease(Tween.EASE_IN)
	up.tween_property(shadow, "scale", Vector2.ZERO, 0.5)
	await up.finished
	shadow.hide()
	foot.hide()

func takehit(amount: int, _from: Vector2) -> void:
	if not vulnerable or hp <= 0:
		return
	hp -= amount
	foot.modulate = Color(1, 0.4, 0.4)
	create_tween().tween_property(foot, "modulate", Color.WHITE, 0.15)

func crush(at: Vector2) -> void:
	await stomp(at, false, 1.0)
