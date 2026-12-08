extends Node3D

@export_group("Lincoln Speech Bubble")
@export var lincoln_font_size := 28
@export var lincoln_bubble_width := 440.0
@export var lincoln_bubble_padding := 36.0
@export var lincoln_bubble_height_offset := 6.8
@export var lincoln_type_speed := 0.04
@export var lincoln_taunt_hold_time := 2.2
@export var yapvoice := "yaplincoln"
@export_multiline var boss_taunts: Array[String] = [
	"Four score and seven stomps ago...",
	"You cannot kick liberty!",
	"A house divided cannot stand... but I can jump!",
]

@export_group("Boss HUD & Intro")
@export var boss_title := "LINCOLN, MONOLITH OF LIBERTY"
@export var boss_bar_color := Color(0.85, 0.15, 0.2)
@export var intro_camera_zoom_time := 0.9
@export var intro_camera_return_time := 0.75
@export var intro_look_height := 3.8

var fnorbtime := 0.0
var gawking := false
var yapdone := false
var gossipid := 0
var cam_home_basis := Basis.IDENTITY
var cam_boss_basis := Basis.IDENTITY
var clackity: Tween
var yaptune: Array[int] = []
var fight_started := false

@onready var lilguy: CharacterBody3D = $cory
@onready var bigguy: CharacterBody3D = $linclon
@onready var blinky: ColorRect = $flash/white
@onready var thinkbubble: Control = $flash/dreambox
@onready var mumbles: Label = $flash/dreambox/words
@onready var gumbo: Camera3D = $camera

var boss_hud: Control
var boss_bar: ProgressBar
var boss_name_label: Label
var lincoln_bubble: Control
var lincoln_words: Label

func _ready() -> void:
	var wubbus_idx := AudioServer.get_bus_index("wubbus")
	if wubbus_idx != -1:
		AudioServer.set_bus_mute(wubbus_idx, true)

	lilguy.clompy = "hardstep"
	lilguy.wiggleok = false

	bigguy.target = lilguy
	bigguy.fight_started = false
	bigguy.boss_hp_changed.connect(_on_boss_hp_changed)
	bigguy.boss_phase_changed.connect(_on_boss_phase_changed)
	bigguy.boss_defeated.connect(_on_boss_defeated)

	_build_boss_health_bar()
	_build_lincoln_speech_bubble()

	cam_home_basis = gumbo.global_basis

	yaptune = honker.doremi
	blinky.modulate.a = 1.0
	if honker.get_parent() == self:
		remove_child(honker)

	await _play_lincoln_intro()

func _build_boss_health_bar() -> void:
	var flash_layer := $flash
	boss_hud = Control.new()
	boss_hud.name = "BossHUD"
	boss_hud.set_anchors_preset(Control.PRESET_TOP_WIDE)
	boss_hud.offset_top = 24.0
	boss_hud.offset_bottom = 96.0
	boss_hud.visible = false
	flash_layer.add_child(boss_hud)

	boss_name_label = Label.new()
	boss_name_label.text = boss_title
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	boss_name_label.add_theme_font_size_override("font_size", 24)
	boss_hud.add_child(boss_name_label)

	boss_bar = ProgressBar.new()
	boss_bar.min_value = 0
	boss_bar.max_value = bigguy.max_hp
	boss_bar.value = bigguy.hp
	boss_bar.show_percentage = false
	boss_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boss_bar.offset_left = -260.0
	boss_bar.offset_right = 260.0
	boss_bar.offset_top = 34.0
	boss_bar.offset_bottom = 60.0

	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.12, 0.1, 0.12, 0.85)
	bg_style.set_corner_radius_all(6)
	boss_bar.add_theme_stylebox_override("background", bg_style)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = boss_bar_color
	fill_style.set_corner_radius_all(6)
	boss_bar.add_theme_stylebox_override("fill", fill_style)

	boss_hud.add_child(boss_bar)

func _build_lincoln_speech_bubble() -> void:
	lincoln_bubble = thinkbubble.duplicate() as Control
	lincoln_bubble.name = "LincolnDreambox"
	lincoln_bubble.visible = false
	lincoln_bubble.custom_minimum_size.x = lincoln_bubble_width
	lincoln_bubble.size.x = lincoln_bubble_width
	$flash.add_child(lincoln_bubble)

	lincoln_words = lincoln_bubble.get_node("words") as Label
	lincoln_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lincoln_words.clip_text = false
	lincoln_words.add_theme_font_size_override("font_size", lincoln_font_size)

func _update_lincoln_bubble_pos() -> void:
	if not is_instance_valid(lincoln_bubble) or not lincoln_bubble.visible:
		return
	if not is_instance_valid(bigguy) or gumbo == null:
		return

	var head_world := bigguy.global_position + Vector3(0.0, lincoln_bubble_height_offset + sin(fnorbtime * 4.0) * 0.12, 0.0)
	if gumbo.is_position_behind(head_world):
		lincoln_bubble.modulate.a = 0.0
		return

	var screen_pos := gumbo.unproject_position(head_world)
	var view_size := get_viewport().get_visible_rect().size
	var bubble_size := lincoln_bubble.size

	var target_x := clampf(screen_pos.x - bubble_size.x * 0.5, 16.0, maxf(16.0, view_size.x - bubble_size.x - 16.0))
	var target_y := clampf(screen_pos.y - bubble_size.y, 104.0, maxf(104.0, view_size.y - bubble_size.y - 16.0))
	lincoln_bubble.position = Vector2(target_x, target_y)

func _play_lincoln_intro() -> void:
	gawking = true
	lilguy.wiggleok = false

	var to_cory := lilguy.global_position - bigguy.global_position
	to_cory.y = 0.0
	if to_cory.length_squared() > 0.01:
		bigguy.rotation.y = atan2(-to_cory.x, -to_cory.z)

	var zoinks := create_tween()
	zoinks.tween_interval(0.3)
	zoinks.tween_property(blinky, "modulate:a", 0.0, 1.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	create_tween().tween_callback(honker.toot.bind("congress")).set_delay(0.8)
	await zoinks.finished

	var statue_head := bigguy.global_position + Vector3(0.0, intro_look_height, 0.0)
	cam_boss_basis = Transform3D(Basis(), gumbo.global_position).looking_at(statue_head).basis

	honker.toot("swooshin")
	var swoosh := create_tween()
	swoosh.tween_method(_cam_rotate_to_boss, 0.0, 1.0, intro_camera_zoom_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await swoosh.finished

	bigguy._do_stomp(0.0, 0)
	bigguy._emit_particle_ring(24, 15.0)
	honker.grabbag("bonk", 3)
	boss_hud.visible = true

	if boss_taunts.size() > 0:
		await lincoln_say(boss_taunts[0])
		yapdone = true
		gossipid += 1
		var thisone := gossipid
		await get_tree().create_timer(lincoln_taunt_hold_time, false).timeout
		if yapdone and thisone == gossipid:
			await shutup()
		else:
			await _return_camera_rotation()
	else:
		await _return_camera_rotation()

func _return_camera_rotation() -> void:
	if gawking:
		honker.toot("swooshout")
		var back := create_tween()
		back.tween_method(_cam_rotate_back, 0.0, 1.0, intro_camera_return_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		await back.finished
		gawking = false
	lilguy.wiggleok = true
	bigguy.fight_started = true
	fight_started = true

func _cam_rotate_to_boss(t: float) -> void:
	gumbo.global_basis = cam_home_basis.slerp(cam_boss_basis, t)

func _cam_rotate_back(t: float) -> void:
	gumbo.global_basis = cam_boss_basis.slerp(cam_home_basis, t)

func _process(delta: float) -> void:
	fnorbtime += delta
	if is_instance_valid(lincoln_bubble) and lincoln_bubble.visible:
		_update_lincoln_bubble_pos()
		honker.mumble(lincoln_words, yapvoice, yaptune)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var keyo: int = event.physical_keycode
	var skippy := keyo == KEY_7 or keyo == KEY_SPACE or keyo == KEY_ENTER
	if skippy and clackity and clackity.is_running():
		get_viewport().set_input_as_handled()
		clackity.custom_step(100.0)
		return
	if yapdone and skippy:
		get_viewport().set_input_as_handled()
		shutup()
		return

func lincoln_say(whatsay: String) -> void:
	if thinkbubble != null:
		thinkbubble.visible = false

	lincoln_words.add_theme_font_size_override("font_size", lincoln_font_size)
	lincoln_bubble.custom_minimum_size.x = lincoln_bubble_width
	lincoln_bubble.size.x = lincoln_bubble_width

	lincoln_words.text = whatsay
	lincoln_words.visible_characters = 0
	lincoln_bubble.visible = true
	lincoln_bubble.modulate.a = 1.0

	lincoln_bubble.reset_size()
	var needed_h := lincoln_words.get_minimum_size().y + lincoln_bubble_padding
	if lincoln_bubble.size.y < needed_h:
		lincoln_bubble.size.y = needed_h

	_update_lincoln_bubble_pos()
	lincoln_bubble.pivot_offset = lincoln_bubble.size * 0.5
	lincoln_bubble.scale = Vector2(0.3, 0.3)

	honker.toot("bubble")
	var boingus := create_tween()
	boingus.tween_property(lincoln_bubble, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	clackity = create_tween()
	clackity.tween_property(lincoln_words, "visible_characters", whatsay.length(), maxf(0.6, whatsay.length() * lincoln_type_speed))
	await clackity.finished

func shutup() -> void:
	yapdone = false
	honker.toot("bubblebye")
	if is_instance_valid(lincoln_bubble) and lincoln_bubble.visible:
		var byebye := create_tween()
		byebye.tween_property(lincoln_bubble, "modulate:a", 0.0, 0.25)
		byebye.tween_callback(lincoln_bubble.hide)
		await byebye.finished
	if not fight_started:
		await _return_camera_rotation()

func _on_boss_hp_changed(current_hp: int, max_hp: int) -> void:
	if boss_bar != null:
		boss_bar.max_value = max_hp
		boss_bar.value = current_hp

func _on_boss_phase_changed(new_phase: int) -> void:
	if boss_name_label != null:
		boss_name_label.text = "%s — PHASE %d" % [boss_title, new_phase]
	if new_phase - 1 < boss_taunts.size() and not yapdone:
		await lincoln_say(boss_taunts[new_phase - 1])
		yapdone = true
		gossipid += 1
		var thisone := gossipid
		await get_tree().create_timer(lincoln_taunt_hold_time, false).timeout
		if yapdone and thisone == gossipid:
			shutup()

func _on_boss_defeated() -> void:
	if boss_hud != null:
		boss_hud.visible = false
	if is_instance_valid(lincoln_bubble):
		lincoln_bubble.visible = false
