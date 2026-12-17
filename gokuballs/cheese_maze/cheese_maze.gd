extends Node3D

@export var next_scene := "res://tetris_elevator/tetris_elevator.tscn"
@export var locks_required := 5

@onready var player: CharacterBody3D = $fps_player
@onready var lockpick_ui: Control = $ui_layer/lockpick_ui
@onready var speech_bubble: PanelContainer = $ui_layer/speech_bubble
@onready var objective_label: Label = $ui_layer/objective_label
@onready var stamina_bar: ProgressBar = $ui_layer/stamina_bar
@onready var prompt_label: Label = $ui_layer/prompt_label
@onready var fade_rect: ColorRect = $ui_layer/fade_rect
@onready var damage_flash: ColorRect = $ui_layer/damage_flash
@onready var exit_area: Area3D = $exit_zone

var locks_picked := 0
var active_door: Node3D = null
var in_lockpick := false
var exiting := false
var intercom_timer := 0.0
var intercom_index := 0

const INTERCOM_LINES := [
	"Welcome to the bottom floor, Cory. Smell that? Aged gouda, sharp cheddar, and pure despair.",
	"I love cheese more than life itself! Brie, parmesan, smoked provolone—cheese is my whole religion!",
	"You think a little lockpick is getting you to the top? My maze is five locks deep and crawling with teeth.",
	"Look in all those mirrors, Cory. Every reflection is just future fondue staring back at you.",
	"My rats are sniffing your footsteps and Bessie's hooves are shaking the floorboards. You won't make it!",
	"Even if you get past the cow and the Curd Golem, the Big Cheese always collects his dairy tax!"
]

func _ready() -> void:
	fade_rect.color = Color.WHITE
	fade_rect.modulate.a = 1.0
	create_tween().tween_property(fade_rect, "modulate:a", 0.0, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	damage_flash.modulate.a = 0.0
	prompt_label.visible = false
	if speech_bubble:
		speech_bubble.hide_bubble()
	exit_area.monitoring = false
	exit_area.visible = false

	exit_area.body_entered.connect(_on_exit_entered)
	lockpick_ui.unlocked.connect(_on_lock_unlocked)
	lockpick_ui.cancelled.connect(_on_lock_cancelled)
	lockpick_ui.lock_failed.connect(_on_lock_failed)
	_update_objective()

	await get_tree().create_timer(2.0).timeout
	_play_next_intercom()

func _process(delta: float) -> void:
	if player and stamina_bar and "stamina" in player:
		stamina_bar.value = player.stamina

	if exiting or in_lockpick:
		return
	intercom_timer += delta
	if intercom_timer >= 13.0:
		intercom_timer = 0.0
		_play_next_intercom()

func _play_next_intercom() -> void:
	if speech_bubble and speech_bubble.has_method("say"):
		var line: String = INTERCOM_LINES[intercom_index % INTERCOM_LINES.size()]
		intercom_index += 1
		speech_bubble.say("BIG CHEESE [INTERCOM]", line, Color(1.0, 0.85, 0.22, 1.0), 4.4, "blip")

func set_prompt(text: String) -> void:
	if prompt_label:
		prompt_label.text = text
		prompt_label.visible = text != "" and not in_lockpick

func open_lockpick(door: Node3D) -> void:
	if in_lockpick or door == null:
		return
	in_lockpick = true
	active_door = door
	prompt_label.visible = false
	if player and player.has_method("set_controls_enabled"):
		player.set_controls_enabled(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var diff: int = door.get("lock_difficulty") if door.get("lock_difficulty") != null else 1
	lockpick_ui.start_lockpick(diff)

func _on_lock_unlocked() -> void:
	in_lockpick = false
	if active_door and active_door.has_method("unlock_door"):
		active_door.unlock_door()
	active_door = null
	locks_picked += 1
	_update_objective()
	if player and player.has_method("set_controls_enabled"):
		player.set_controls_enabled(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if locks_picked >= locks_required:
		exit_area.visible = true
		exit_area.monitoring = true
		if speech_bubble and speech_bubble.has_method("say"):
			speech_bubble.say("BIG CHEESE [INTERCOM]", "NO WAY! All five locks?! The stairwell is open—run before I melt you!", Color(1.0, 0.42, 0.32, 1.0), 4.6, "alert")

func _on_lock_failed() -> void:
	in_lockpick = false
	active_door = null
	if player and player.has_method("set_controls_enabled"):
		player.set_controls_enabled(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if speech_bubble and speech_bubble.has_method("say"):
		speech_bubble.say("BIG CHEESE [INTERCOM]", "SNAP! All your lockpicks broke! Cheese 1, Cory 0!", Color(1.0, 0.85, 0.22, 1.0), 3.8, "ouch")

func _on_lock_cancelled() -> void:
	in_lockpick = false
	active_door = null
	if player and player.has_method("set_controls_enabled"):
		player.set_controls_enabled(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func trigger_jumpscare_reset(enemy_label: String = "Bessie") -> void:
	if exiting:
		return
	if in_lockpick:
		lockpick_ui.cancel_lockpick()
	_safe_toot("ouch")
	var tw := create_tween()
	damage_flash.modulate.a = 0.88
	tw.tween_property(damage_flash, "modulate:a", 0.0, 0.6)
	if player:
		player.global_position = Vector3(0, 1.0, 0)
		player.velocity = Vector3.ZERO
	if speech_bubble and speech_bubble.has_method("say"):
		speech_bubble.say("BIG CHEESE [INTERCOM]", "HAHA! %s caught you! Back to the start of the bottom floor!" % enemy_label, Color(1.0, 0.32, 0.32, 1.0), 4.2, "ouch")

func _update_objective() -> void:
	if objective_label:
		if locks_picked >= locks_required:
			objective_label.text = "ALL LOCKS PICKED — HEAD TO THE GLOWING STAIRWELL AT THE NORTH END"
		else:
			objective_label.text = "LOCKS PICKED: %d / %d  |  WASD Move  Shift Sprint  F Light  E Lockpick" % [locks_picked, locks_required]

func _on_exit_entered(body: Node3D) -> void:
	if exiting or body != player:
		return
	exiting = true
	exit_area.monitoring = false
	if player and player.has_method("set_controls_enabled"):
		player.set_controls_enabled(false)
	_safe_toot("swooshin")
	fade_rect.color = Color.WHITE
	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw.finished
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file(next_scene)

func _safe_toot(snd: String) -> void:
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot(snd)
