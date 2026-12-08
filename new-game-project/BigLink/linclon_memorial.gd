extends Node3D

signal goku_map_received()

@export_group("Dialogue Bubbles")
@export var lincoln_font_size := 28
@export var lincoln_bubble_width := 460.0
@export var lincoln_bubble_padding := 36.0
@export var lincoln_bubble_height_offset := 6.8
@export var type_speed := 0.038
@export var auto_advance_delay := 1.6
@export var lincoln_voice := "yaplincoln"
@export var cory_voice := "yapcorey"

@export_group("Taunts")
@export_multiline var phase_taunts: Array[String] = [
	"Four score and seven stomps ago...",
	"You cannot kick liberty!",
	"A house divided cannot stand... but I can jump!",
]

@export_group("After The Fight")
@export var guide_model: PackedScene # your own Graggle model
@export var guide_scale := 2.5 # how big Graggle is
@export_file("*.tscn") var parkour_scene := "res://goop_parkour.tscn"

@export_group("Phase Music")
@export var phase_music: Array[AudioStream] = []
@export var music_volume_db := 0.0
@export var music_fade_time := 0.8
@export var music_bus := "Master"

@export_group("Boss HUD & Camera")
@export var boss_title := "LINCOLN, MONOLITH OF LIBERTY"
@export var intro_camera_zoom_time := 0.9
@export var intro_camera_return_time := 0.75
@export var intro_look_height := 3.8

var fnorbtime := 0.0
var gawking := false
var line_ready_to_advance := false
var _advance_pressed := false
var cam_home_basis := Basis.IDENTITY
var cam_boss_basis := Basis.IDENTITY
var clackity: Tween
var yaptune: Array[int] = []
var fight_started := false
var goku_map_collected := false

var _active_speaker := "" # "lincoln" or "cory"
var _lincoln_final_pos := Vector3.ZERO

@onready var lilguy: CharacterBody3D = $cory
@onready var bigguy: CharacterBody3D = $linclon
@onready var blinky: ColorRect = $flash/white
@onready var thinkbubble: Control = $flash/dreambox
@onready var mumbles: Label = $flash/dreambox/words
@onready var gumbo: Camera3D = $camera

var buckus: Node
var _bubble_anchor: Node3D # who the big bubble follows, Lincoln if empty
var lincoln_bubble: Control
var lincoln_words: Label
var music_player: AudioStreamPlayer
var _music_tween: Tween
var _current_music_phase := -1

func _ready() -> void:
	var wubbus_idx := AudioServer.get_bus_index("wubbus")
	if wubbus_idx != -1:
		AudioServer.set_bus_mute(wubbus_idx, true)

	lilguy.clompy = "hardstep"
	lilguy.wiggleok = false

	# Cory has the uzi by this point. If menu.gotuzi was already true, cory.gd strapped it on.
	if not menu.gotuzi:
		menu.gotuzi = true
		lilguy.strapuzi()

	# Lincoln stands where you placed him in the scene
	_lincoln_final_pos = bigguy.global_position
	bigguy.target = lilguy
	bigguy.fight_started = false

	bigguy.boss_hp_changed.connect(_on_boss_hp_changed)
	bigguy.boss_phase_changed.connect(_on_boss_phase_changed)
	bigguy.boss_defeated.connect(_on_boss_defeated)

	_build_music_player()
	_build_lincoln_speech_bubble()
	_build_buckus()

	cam_home_basis = gumbo.global_basis
	yaptune = honker.doremi
	blinky.modulate.a = 1.0
	if honker.get_parent() == self:
		remove_child(honker)

	await _play_lincoln_intro()

func _build_buckus() -> void:
	buckus = Node.new()
	buckus.name = "buckus"
	buckus.set_script(load("res://buckus.gd"))
	buckus.hall = self
	add_child(buckus)

func _build_music_player() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "BossMusicPlayer"
	music_player.bus = music_bus if AudioServer.get_bus_index(music_bus) != -1 else "Master"
	music_player.volume_db = music_volume_db
	add_child(music_player)

func _play_phase_music(phase_number: int) -> void:
	if phase_music.is_empty():
		return
	var idx := clampi(phase_number - 1, 0, phase_music.size() - 1)
	var next_stream := phase_music[idx]
	if next_stream == null:
		return
	if _current_music_phase == idx and music_player.playing:
		return

	_current_music_phase = idx
	if _music_tween != null and _music_tween.is_running():
		_music_tween.kill()

	if music_player.playing and music_fade_time > 0.0:
		_music_tween = create_tween()
		_music_tween.tween_property(music_player, "volume_db", -40.0, music_fade_time * 0.5)
		_music_tween.tween_callback(func() -> void:
			music_player.stream = next_stream
			music_player.play()
		)
		_music_tween.tween_property(music_player, "volume_db", music_volume_db, music_fade_time * 0.5)
	else:
		music_player.stream = next_stream
		music_player.volume_db = music_volume_db
		music_player.play()

func _stop_phase_music() -> void:
	if music_player == null or not music_player.playing:
		return
	if _music_tween != null and _music_tween.is_running():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.tween_property(music_player, "volume_db", -45.0, maxf(0.2, music_fade_time))
	_music_tween.tween_callback(music_player.stop)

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
	if gumbo == null:
		return

	var anchor_pos := _bubble_anchor.global_position if _bubble_anchor else bigguy.global_position
	var head_world := anchor_pos + Vector3(0.0, (2.0 * guide_scale + 1.0 if _bubble_anchor else lincoln_bubble_height_offset) + sin(fnorbtime * 4.0) * 0.12, 0.0)
	if gumbo.is_position_behind(head_world):
		lincoln_bubble.modulate.a = 0.0
		return

	lincoln_bubble.modulate.a = 1.0
	var screen_pos := gumbo.unproject_position(head_world)
	var view_size := get_viewport().get_visible_rect().size
	var bubble_size := lincoln_bubble.size

	var target_x := clampf(screen_pos.x - bubble_size.x * 0.5, 16.0, maxf(16.0, view_size.x - bubble_size.x - 16.0))
	var target_y := clampf(screen_pos.y - bubble_size.y, 104.0, maxf(104.0, view_size.y - bubble_size.y - 16.0))
	lincoln_bubble.position = Vector2(target_x, target_y)

# --- SCRIPTED INTRO SEQUENCE ---

func _play_lincoln_intro() -> void:
	# Retrying after a loss skips the cutscene
	if get_tree().has_meta("lincolnretry"):
		get_tree().remove_meta("lincolnretry")
		blinky.modulate.a = 0.0
		await _start_fight()
		return

	gawking = true
	lilguy.wiggleok = false

	# 1. Fade in on Cory
	var zoinks := create_tween()
	zoinks.tween_interval(0.25)
	zoinks.tween_property(blinky, "modulate:a", 0.0, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await zoinks.finished
	await get_tree().create_timer(0.5, false).timeout

	# 2. Camera turns toward Lincoln
	var statue_head := _lincoln_final_pos + Vector3(0.0, intro_look_height, 0.0)
	cam_boss_basis = Transform3D(Basis(), gumbo.global_position).looking_at(statue_head).basis

	honker.toot("swooshin")
	var swoosh := create_tween()
	swoosh.tween_method(_cam_rotate_to_boss, 0.0, 1.0, intro_camera_zoom_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await swoosh.finished

	# 3. Statue turns to Cory, Cory jolts
	var to_cory := lilguy.global_position - bigguy.global_position
	to_cory.y = 0.0
	if to_cory.length_squared() > 0.01:
		var look_yaw := atan2(-to_cory.x, -to_cory.z)
		var turn_tw := create_tween()
		turn_tw.tween_property(bigguy, "rotation:y", look_yaw, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await turn_tw.finished

	lilguy.velocity.y = 7.5
	honker.toot("hoppy")
	await get_tree().create_timer(0.45, false).timeout

	# 4. Dialogue
	await _play_dialogue_beat("lincoln", "What's wrong Corey, do you feel lost?")
	await _play_dialogue_beat("cory", "How do you know my name!?!")
	await _play_dialogue_beat("lincoln", "I know lots of things Corey, under my hat is a mind 3 times the size of any ordinary human.")
	await _play_dialogue_beat("cory", "Wait, are you Abraham Lincoln?")
	await _play_dialogue_beat("lincoln", "In the stone.")
	await _play_dialogue_beat("cory", "Are you able to help me out? The president just died... or something, I dunno.")
	await _play_dialogue_beat("lincoln", "Hmm, maybe, if you can prove you're worthy.")
	await _play_dialogue_beat("cory", "And how should I do that?")
	await _play_dialogue_beat("lincoln", "By fighting me.")

	await _hide_all_bubbles()

	# 5. Fight
	await _start_fight()

func _start_fight() -> void:
	_play_phase_music(1)
	await _return_camera_rotation()
	bigguy.fight_started = true
	fight_started = true
	buckus.startfight()

# --- DIALOGUE HELPERS ---

func _play_dialogue_beat(speaker: String, line: String) -> void:
	_advance_pressed = false
	line_ready_to_advance = false

	if speaker == "lincoln":
		await lincoln_say(line)
	else:
		await cory_say(line)

	line_ready_to_advance = true
	var elapsed := 0.0
	var hold := maxf(auto_advance_delay, line.length() * 0.025)
	while elapsed < hold and not _advance_pressed:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	line_ready_to_advance = false

func lincoln_say(whatsay: String) -> void:
	_active_speaker = "lincoln"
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
	boingus.tween_property(lincoln_bubble, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	clackity = create_tween()
	clackity.tween_property(lincoln_words, "visible_characters", whatsay.length(), maxf(0.5, whatsay.length() * type_speed))
	await clackity.finished
	_active_speaker = ""

func cory_say(whatsay: String) -> void:
	_active_speaker = "cory"
	if is_instance_valid(lincoln_bubble):
		lincoln_bubble.visible = false

	mumbles.text = whatsay
	mumbles.visible_characters = 0
	thinkbubble.visible = true
	thinkbubble.modulate.a = 1.0
	thinkbubble.pivot_offset = thinkbubble.size * 0.5
	thinkbubble.scale = Vector2(0.3, 0.3)

	honker.toot("bubble")
	var boingus := create_tween()
	boingus.tween_property(thinkbubble, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	clackity = create_tween()
	clackity.tween_property(mumbles, "visible_characters", whatsay.length(), maxf(0.5, whatsay.length() * type_speed))
	await clackity.finished
	_active_speaker = ""

func _hide_all_bubbles() -> void:
	_active_speaker = ""
	honker.toot("bubblebye")
	var tw := create_tween().set_parallel(true)
	var any_visible := false
	if is_instance_valid(lincoln_bubble) and lincoln_bubble.visible:
		any_visible = true
		tw.tween_property(lincoln_bubble, "modulate:a", 0.0, 0.2)
	if thinkbubble != null and thinkbubble.visible:
		any_visible = true
		tw.tween_property(thinkbubble, "modulate:a", 0.0, 0.2)
	if any_visible:
		await tw.finished
	else:
		tw.kill()
	if is_instance_valid(lincoln_bubble):
		lincoln_bubble.visible = false
	if thinkbubble != null:
		thinkbubble.visible = false

# --- CAMERA ROTATION & FRAME LOOP ---

func _return_camera_rotation() -> void:
	if gawking:
		honker.toot("swooshout")
		var back := create_tween()
		back.tween_method(_cam_rotate_back, 0.0, 1.0, intro_camera_return_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		await back.finished
		gawking = false
	lilguy.wiggleok = true

func _cam_rotate_to_boss(t: float) -> void:
	gumbo.global_basis = cam_home_basis.slerp(cam_boss_basis, t)

func _cam_rotate_back(t: float) -> void:
	gumbo.global_basis = cam_boss_basis.slerp(cam_home_basis, t)

func _process(delta: float) -> void:
	fnorbtime += delta

	if is_instance_valid(lincoln_bubble) and lincoln_bubble.visible:
		_update_lincoln_bubble_pos()

	if _active_speaker == "lincoln":
		honker.mumble(lincoln_words, lincoln_voice, yaptune)
	elif _active_speaker == "cory":
		honker.mumble(mumbles, cory_voice, yaptune)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var keyo: int = event.physical_keycode
	if buckus.cooked:
		buckus.mash(keyo)
		return
	var skippy := keyo == KEY_7 or keyo == KEY_SPACE or keyo == KEY_ENTER
	if skippy and clackity and clackity.is_running():
		get_viewport().set_input_as_handled()
		clackity.custom_step(100.0)
		return
	if skippy and line_ready_to_advance:
		get_viewport().set_input_as_handled()
		_advance_pressed = true

# --- BOSS SIGNALS & POST-FIGHT VICTORY SCENE ---

func _on_boss_hp_changed(current_hp: int, _max_hp: int) -> void:
	buckus.bosschanged(maxi(current_hp, 0))

func _on_boss_phase_changed(new_phase: int) -> void:
	_play_phase_music(new_phase)
	var taunt_idx := new_phase - 1
	if taunt_idx >= 0 and taunt_idx < phase_taunts.size() and _active_speaker == "":
		await lincoln_say(phase_taunts[taunt_idx])
		await get_tree().create_timer(1.6, false).timeout
		# don't hide the victory dialogue if the fight ended meanwhile
		if fight_started:
			await _hide_all_bubbles()

func _on_boss_defeated() -> void:
	buckus.win()
	fight_started = false
	_stop_phase_music()

	lilguy.wiggleok = false
	gawking = true
	var look_point := (bigguy.global_position if is_instance_valid(bigguy) else _lincoln_final_pos) + Vector3(0.0, intro_look_height * 0.85, 0.0)
	cam_boss_basis = Transform3D(Basis(), gumbo.global_position).looking_at(look_point).basis
	var swoosh := create_tween()
	swoosh.tween_method(_cam_rotate_to_boss, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await swoosh.finished

	await _play_dialogue_beat("lincoln", "Heh, you're stronger than I thought. I guess I'll help you out then.")
	_spawn_goku_map()
	await _play_dialogue_beat("lincoln", "Here, this will lead you to a man who can train you to be strong enough. His name is Goku, and he's the strongest man I know.")

	await _hide_all_bubbles()
	await _graggle_scene()

func _graggle_scene() -> void:
	# The map lands on the floor and glows an eerie green
	var spot := lilguy.global_position + Vector3(2.5, 0.0, 0.0)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.3, 1.0, 0.2)
	glow.light_energy = 0.0
	glow.omni_range = 9.0
	add_child(glow)
	glow.global_position = spot + Vector3.UP * 0.5
	var scroll := MeshInstance3D.new()
	var flat := BoxMesh.new()
	flat.size = Vector3(1.4, 0.05, 1.0)
	scroll.mesh = flat
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.3, 1.0, 0.2)
	paint.emission_enabled = true
	paint.emission = paint.albedo_color
	scroll.material_override = paint
	add_child(scroll)
	scroll.global_position = spot + Vector3.UP * 0.05

	var look := Transform3D(Basis(), gumbo.global_position).looking_at(spot + Vector3.UP).basis
	var turn := create_tween()
	turn.tween_property(gumbo, "global_basis", look, 0.7)
	turn.parallel().tween_property(glow, "light_energy", 6.0, 1.5)
	honker.toot("evilup")
	await turn.finished

	# Graggle crawls up out of the map
	var graggle: Node3D = guide_model.instantiate() if guide_model else _placeholder_guide()
	add_child(graggle)
	graggle.scale *= guide_scale
	graggle.global_position = spot + Vector3.DOWN * 2.0 * guide_scale
	var crawl := create_tween()
	crawl.tween_property(graggle, "global_position", spot, 2.0)
	await crawl.finished

	_bubble_anchor = graggle
	await _play_dialogue_beat("lincoln", "Follow me dee")
	await _play_dialogue_beat("lincoln", "scee dee i know where goku poku lives dives")
	await _hide_all_bubbles()
	_bubble_anchor = null

	var fade := create_tween()
	blinky.color = Color(0.05, 0.25, 0.05)
	fade.tween_property(blinky, "modulate:a", 1.0, 1.0)
	await fade.finished
	get_tree().change_scene_to_file(parkour_scene)

func _placeholder_guide() -> Node3D:
	var holder := Node3D.new()
	var body := MeshInstance3D.new()
	var pill := CapsuleMesh.new()
	pill.radius = 0.5
	pill.height = 1.8
	body.mesh = pill
	body.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 1.0, 0.2)
	body.material_override = mat
	holder.add_child(body)
	return holder

func _spawn_goku_map() -> void:
	# A glowing golden map scroll arcs from Lincoln to Cory
	var start_pos := (bigguy.global_position if is_instance_valid(bigguy) else _lincoln_final_pos) + Vector3(0.0, 2.5, 0.0)
	var end_pos := lilguy.global_position + Vector3(0.0, 1.2, 0.0)

	var map_prop := Node3D.new()
	map_prop.name = "GokuMap"
	var mesh_inst := MeshInstance3D.new()
	var scroll := CylinderMesh.new()
	scroll.top_radius = 0.14
	scroll.bottom_radius = 0.14
	scroll.height = 0.85
	mesh_inst.mesh = scroll
	mesh_inst.rotation_degrees = Vector3(0.0, 0.0, 75.0)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.9, 0.55)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.82, 0.25)
	mat.emission_energy_multiplier = 2.2
	mesh_inst.material_override = mat
	map_prop.add_child(mesh_inst)

	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.85, 0.3)
	light.light_energy = 2.0
	light.omni_range = 4.0
	map_prop.add_child(light)

	add_child(map_prop)
	map_prop.global_position = start_pos

	honker.toot("bubble")
	var arc := create_tween().set_parallel(true)
	arc.tween_property(map_prop, "global_position:x", end_pos.x, 0.85).set_trans(Tween.TRANS_SINE)
	arc.tween_property(map_prop, "global_position:z", end_pos.z, 0.85).set_trans(Tween.TRANS_SINE)
	arc.tween_property(map_prop, "global_position:y", end_pos.y, 0.85).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	arc.tween_property(mesh_inst, "rotation_degrees:y", 720.0, 0.85)
	await arc.finished

	goku_map_collected = true
	if "has_goku_map" in lilguy:
		lilguy.has_goku_map = true
	goku_map_received.emit()
	honker.toot("victory")
	map_prop.queue_free()
