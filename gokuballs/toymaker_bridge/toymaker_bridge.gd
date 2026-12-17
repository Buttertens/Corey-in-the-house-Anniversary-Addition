extends Node3D

@export var next_scene := "res://toymaker_stairs.tscn"

@onready var lilguy: CharacterBody3D = $cory
@onready var jean: Node3D = $jean
@onready var silver_obama: Node3D = $silver_obama
@onready var brick_wall: StaticBody3D = $brick_wall
@onready var brick_mesh: MeshInstance3D = $brick_wall/mesh
@onready var bridge_mesh: MeshInstance3D = $bridge/mesh
@onready var abyss_mesh: MeshInstance3D = $abyss/mesh
@onready var tower_first_mesh: MeshInstance3D = $toy_towers/first_tower_back/tower_body
@onready var tower_second_mesh: MeshInstance3D = $toy_towers/second_tower_front/tower_body
@onready var wall_trigger: Area3D = $wall_trigger
@onready var cutscene_trigger: Area3D = $cutscene_trigger
@onready var push_trigger: Area3D = $push_trigger
@onready var draw_puzzle: CanvasLayer = $draw_puzzle
@onready var stairs_exit: Area3D = $stairs_exit
@onready var env_node: WorldEnvironment = $worldenvironment
@onready var sun: DirectionalLight3D = $sun
@onready var moon_rim: DirectionalLight3D = $moon_rim
@onready var lightning_light: SpotLight3D = $lightning_bolt_light
@onready var lightning_flash: ColorRect = $fx_layer/lightning_flash
@onready var rain: GPUParticles3D = $rain
@onready var embers: GPUParticles3D = $storm_sparks
@onready var planes_pivot: Node3D = $planes_pivot
@onready var gumbo: Camera3D = $camera
@onready var talkbox: Control = $fx_layer/talkbox
@onready var talk_name: Label = $fx_layer/talkbox/namelabel
@onready var talk_words: Label = $fx_layer/talkbox/words
@onready var push_hint: Label3D = $jean/push_hint
@onready var lamps_root: Node3D = $lamps

var wall_broken := false
var cutscene_started := false
var cutscene_done := false
var jean_slimed := false
var storm_active := false
var exiting := false
var speaking := false
var skip_line := false
var near_wall := false
var near_jean := false
var cam_locked := false
var shake_power := 0.0
var t_acc := 0.0
var next_bolt_in := 4.5
var camoffset := Vector3(0.0, 11.5, 15.0)

const RATATOUILLE_RECIPE := """La recette de la ratatouille de Rémy :
Préparation : 30 min | Cuisson : 45 min
Ingrédients :
2 aubergines de taille moyenne, 1 courgette verte, 1 courgette jaune,
2 poivrons rouges, 2 tomates (ou coulis), 1 gousse d'ail, 1 oignon,
huile d'olive, noix de muscade, sel, poivre.
Préparation :
1. A l'aide d'une mandoline découpez de très fines tranches de courgette verte, jaune, aubergines et 1 poivron rouge.
2. Pour la sauce : retirez les grains des poivrons, faites bouillir 2 tomates 10 min pour retirer peau et pépins, mixez poivron en cube, tomates, ail, huile d'olive, oignon, sel et poivre bien lisse !
3. Versez la sauce dans un plat à gratin, recouvrez de rondelles en alternant chaque légume ! Salez et poivrez.
4. Mettre au four 45min. Servez en dôme avec filet d'huile d'olive salé, thym et branche de ciboulette !"""

# Format: [speaker, text, cam_pos, cam_look, shake]
const INTRO_BEATS := [
	["Cory", "Who are you?", Vector3(-5.5, 4.2, -17.5), Vector3(0.0, 2.0, -28.0), 0.0],
	["Jean", "I am the toymaker's servant... Long long long long ago I was a little boy living in france--", Vector3(5.0, 4.0, -22.0), Vector3(0.0, 2.2, -31.0), 0.0],
	["Cory", "GOD I HATE THE FRENCH", Vector3(-6.2, 3.0, -16.0), Vector3(0.0, 2.0, -20.0), 0.35],
	["Jean", "If you speak again during my story I'll slime you out fr tread carefully guh", Vector3(2.4, 2.8, -26.5), Vector3(0.0, 2.4, -31.0), 0.25],
	["__STAND__", "", Vector3(-7.5, 5.2, -21.0), Vector3(0.0, 3.4, -33.0), 0.65],
	["Jean", "When the toy maker scrapped the eiffel tower for parts to make his lair the toy towers my parents realised that there was no point in being french and blew their shit smooth off... I was raised by the sewer rats. I befriended them and that's where I met my best friend... Silver Obama. Together we did everything... Eat baguettes, smoke, Be mimes, Be french, Retreat, Napoleon, Ratatoui. Heh ratatoui I love that movie I remember one part it went a little sumthin like:", Vector3(-16.0, 12.0, -18.0), Vector3(-14.0, 14.0, -44.0), 0.2],
	["Jean", RATATOUILLE_RECIPE, Vector3(14.0, 13.5, -18.0), Vector3(13.0, 15.0, -52.0), 0.0],
	["Jean", "Now that you know me, you can see how we are the same and I expect a good fight from you.", Vector3(-3.5, 3.6, -24.0), Vector3(0.0, 2.2, -31.0), 0.0],
	["Jean", "Now let us DUEL.", Vector3(0.0, 4.2, -21.0), Vector3(0.0, 2.6, -32.0), 0.95],
]

const OUTRO_BEATS := [
	["__PENCIL_BREAK__", "", Vector3(-4.0, 3.5, -24.0), Vector3(0.0, 1.5, -31.0), 0.45],
	["Jean (from way down below)", "Cory... Your skills surpassed what I could ever imagine. I have no doubt you can last a few seconds during the toymaker. Bazinga.", Vector3(11.0, 6.5, -26.0), Vector3(8.0, -14.0, -31.0), 0.0],
	["Cory", "😂 Bazinga! I'll take the compliment, though I'm not sure whether to be flattered or concerned about the toymaker. A few seconds? My processing speed is impressive, but apparently my reputation is on the line! 😎", Vector3(-4.5, 3.5, -22.0), Vector3(0.0, 2.0, -30.0), 0.0],
]

func _ready() -> void:
	talkbox.visible = false
	lightning_flash.color = Color(0.75, 0.88, 1.0, 1.0)
	lightning_flash.modulate.a = 0.0
	if lightning_light:
		lightning_light.light_energy = 0.0
	rain.emitting = false
	if embers:
		embers.emitting = false
	planes_pivot.visible = false
	stairs_exit.monitoring = false
	stairs_exit.visible = false
	silver_obama.visible = false
	if push_hint:
		push_hint.visible = false
	if moon_rim:
		moon_rim.visible = false

	wall_trigger.body_entered.connect(_on_wall_entered)
	wall_trigger.body_exited.connect(_on_wall_exited)
	cutscene_trigger.body_entered.connect(_on_cutscene_trigger)
	push_trigger.body_entered.connect(_on_push_entered)
	push_trigger.body_exited.connect(_on_push_exited)
	stairs_exit.body_entered.connect(_on_stairs_entered)
	draw_puzzle.wall_smashed.connect(_on_wall_smashed)

func _process(delta: float) -> void:
	t_acc += delta
	if storm_active and planes_pivot:
		planes_pivot.rotate_y(delta * 0.7)

		# Periodic distant lightning flashes during storm
		next_bolt_in -= delta
		if next_bolt_in <= 0.0:
			next_bolt_in = randf_range(3.2, 6.8)
			_flash_lightning(0.38)

	# Flickering bridge lanterns
	if lamps_root:
		var idx := 0
		for child in lamps_root.get_children():
			if child is OmniLight3D:
				child.light_energy = (4.2 if storm_active else 2.1) + sin(t_acc * 10.0 + idx * 1.6) * 0.45
			idx += 1

	# Glowing brick cracks when player approaches
	if not wall_broken and brick_mesh and brick_mesh.material_override is ShaderMaterial:
		var mat := brick_mesh.material_override as ShaderMaterial
		var target_glow := 3.2 if near_wall else 0.45
#		mat.set_shader_parameter("crack_glow", lerpf(mat.get_shader_parameter("crack_glow"), target_glow, 4.0 * delta))

	if shake_power > 0.001:
		shake_power = maxf(0.0, shake_power - delta * 2.4)

	if not cam_locked and not exiting and lilguy and gumbo:
		var want := lilguy.global_position + camoffset
		gumbo.global_position = gumbo.global_position.lerp(want, 5.0 * delta)
		var look_at_pos := lilguy.global_position + Vector3(0.0, 1.5, -2.0)
		gumbo.look_at(look_at_pos, Vector3.UP)

	if shake_power > 0.001 and gumbo:
		gumbo.h_offset = (randf() - 0.5) * shake_power
		gumbo.v_offset = (randf() - 0.5) * shake_power
	elif gumbo:
		gumbo.h_offset = 0.0
		gumbo.v_offset = 0.0

	if push_hint:
		push_hint.visible = cutscene_done and not jean_slimed and near_jean
		if push_hint.visible:
			push_hint.position.y = 3.2 + sin(t_acc * 5.0) * 0.16

func _unhandled_input(event: InputEvent) -> void:
	if exiting:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k: int = event.physical_keycode
	if speaking:
		if k == KEY_7 or k == KEY_SPACE or k == KEY_ENTER:
			skip_line = true
			get_viewport().set_input_as_handled()
	elif near_wall and not wall_broken and not draw_puzzle.active:
		if k == KEY_7 or k == KEY_SPACE or k == KEY_ENTER:
			draw_puzzle.open_puzzle()
			get_viewport().set_input_as_handled()
	elif cutscene_done and not jean_slimed and near_jean:
		if k == KEY_7 or k == KEY_SPACE or k == KEY_ENTER or k == KEY_F:
			_slime_jean_off_bridge()
			get_viewport().set_input_as_handled()

func _on_wall_entered(body: Node3D) -> void:
	if body == lilguy and not wall_broken:
		near_wall = true
		draw_puzzle.open_puzzle()

func _on_wall_exited(body: Node3D) -> void:
	if body == lilguy:
		near_wall = false

func _on_wall_smashed() -> void:
	wall_broken = true
	near_wall = false
	wall_trigger.monitoring = false
	shake_power = 0.75
	var tw := create_tween()
	tw.tween_property(brick_wall, "position:y", -7.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(brick_wall.queue_free)
	_safe_toot("thud")

func _on_cutscene_trigger(body: Node3D) -> void:
	if body == lilguy and not cutscene_started:
		cutscene_started = true
		cutscene_trigger.monitoring = false
		_play_epic_cutscene()

func _on_push_entered(body: Node3D) -> void:
	if body == lilguy:
		near_jean = true

func _on_push_exited(body: Node3D) -> void:
	if body == lilguy:
		near_jean = false

func _cam_move(pos: Vector3, look_target: Vector3, duration: float = 0.85) -> void:
	if not gumbo:
		return
	var target_xform := Transform3D(Basis(), pos).looking_at(look_target, Vector3.UP)
	var tw := create_tween()
	tw.tween_property(gumbo, "global_transform", target_xform, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await tw.finished

func _flash_lightning(strength: float = 0.85) -> void:
	lightning_flash.color = Color(0.75, 0.88, 1.0, 1.0)
	lightning_flash.modulate.a = strength
	create_tween().tween_property(lightning_flash, "modulate:a", 0.0, 0.65).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if lightning_light:
		lightning_light.light_energy = 28.0 * strength
		create_tween().tween_property(lightning_light, "light_energy", 0.0, 0.55)

func _play_epic_cutscene() -> void:
	cam_locked = true
	if lilguy and "wiggleok" in lilguy:
		lilguy.wiggleok = false
	for beat in INTRO_BEATS:
		var who: String = beat[0]
		var what: String = beat[1]
		var cpos: Vector3 = beat[2]
		var clook: Vector3 = beat[3]
		var shk: float = beat[4]
		_cam_move(cpos, clook, 0.75)
		if shk > 0.0:
			shake_power = shk
		if who == "__STAND__":
			silver_obama.visible = true
			silver_obama.scale = Vector3(0.35, 0.35, 0.35)
			var tw := create_tween()
			tw.tween_property(silver_obama, "scale", Vector3.ONE, 1.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_safe_toot("swooshin")
			await get_tree().create_timer(1.3, false).timeout
			continue
		await say(who, what)
	talkbox.visible = false
	_trigger_midnight_storm()
	cutscene_done = true
	cam_locked = false
	if lilguy and "wiggleok" in lilguy:
		lilguy.wiggleok = true

func _trigger_midnight_storm() -> void:
	storm_active = true
	shake_power = 1.05
	_flash_lightning(1.0)
	_safe_toot("thud")

	if bridge_mesh and bridge_mesh.material_override is ShaderMaterial:
		var sm := bridge_mesh.material_override as ShaderMaterial
		create_tween().tween_method(func(v: float): sm.set_shader_parameter("wetness", v), 0.0, 1.0, 1.1)

	if abyss_mesh and abyss_mesh.material_override is ShaderMaterial:
		var am := abyss_mesh.material_override as ShaderMaterial
		create_tween().tween_method(func(v: float): am.set_shader_parameter("storm_intensity", v), 0.2, 1.8, 1.1)

	if tower_first_mesh and tower_first_mesh.material_override is ShaderMaterial:
		(tower_first_mesh.material_override as ShaderMaterial).set_shader_parameter("storm_mix", 1.0)
	if tower_second_mesh and tower_second_mesh.material_override is ShaderMaterial:
		(tower_second_mesh.material_override as ShaderMaterial).set_shader_parameter("storm_mix", 1.0)

	if env_node and env_node.environment:
		var e := env_node.environment
		e.background_color = Color(0.005, 0.006, 0.022, 1.0)
		e.ambient_light_color = Color(0.12, 0.18, 0.38, 1.0)
		e.ambient_light_energy = 0.14
		e.volumetric_fog_enabled = true
		e.volumetric_fog_density = 0.055
		e.volumetric_fog_albedo = Color(0.35, 0.48, 0.85, 1.0)
		e.glow_intensity = 1.05
	if sun:
		sun.light_color = Color(0.35, 0.5, 0.95, 1.0)
		sun.light_energy = 0.18
	if moon_rim:
		moon_rim.visible = true
	rain.emitting = true
	if embers:
		embers.emitting = true
	planes_pivot.visible = true
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("music"):
			h.music("elite_guitar_rift")

func _slime_jean_off_bridge() -> void:
	jean_slimed = true
	cam_locked = true
	if push_hint:
		push_hint.visible = false
	if lilguy and "wiggleok" in lilguy:
		lilguy.wiggleok = false

	_safe_toot("thud")
	shake_power = 0.9
	_cam_move(Vector3(10.5, 6.0, -24.0), Vector3(6.0, -8.0, -31.0), 0.7)

	var jtw := create_tween()
	jtw.set_parallel(true)
	jtw.tween_property(jean, "position", Vector3(14.0, -24.0, -31.0), 1.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	jtw.tween_property(jean, "rotation", Vector3(4.5, 8.0, 11.0), 1.45)

	var stw := create_tween()
	stw.tween_property(silver_obama, "scale", Vector3(0.01, 0.01, 0.01), 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	stw.tween_callback(func(): silver_obama.visible = false)

	await jtw.finished
	_safe_toot("ouch")

	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("stopmusic"):
			h.stopmusic()

	for beat in OUTRO_BEATS:
		var who: String = beat[0]
		var what: String = beat[1]
		var cpos: Vector3 = beat[2]
		var clook: Vector3 = beat[3]
		var shk: float = beat[4]
		_cam_move(cpos, clook, 0.65)
		if shk > 0.0:
			shake_power = shk
		if who == "__PENCIL_BREAK__":
			_safe_toot("ouch")
			await get_tree().create_timer(0.55, false).timeout
			continue
		await say(who, what)

	talkbox.visible = false
	stairs_exit.visible = true
	stairs_exit.monitoring = true
	cam_locked = false
	if lilguy and "wiggleok" in lilguy:
		lilguy.wiggleok = true

func _on_stairs_entered(body: Node3D) -> void:
	if exiting or body != lilguy:
		return
	exiting = true
	cam_locked = true
	stairs_exit.monitoring = false
	if lilguy and "wiggleok" in lilguy:
		lilguy.wiggleok = false
	_safe_toot("swooshin")
	lightning_flash.color = Color.WHITE
	var tw := create_tween()
	tw.tween_property(lightning_flash, "modulate:a", 1.0, 0.95).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw.finished
	get_tree().change_scene_to_file(next_scene)

func say(who: String, text: String) -> void:
	speaking = true
	skip_line = false
	talkbox.visible = true
	talk_name.text = who
	talk_words.text = text
	talk_words.visible_characters = 0
	var dur := maxf(0.45, text.length() * 0.015)
	var tw := create_tween()
	tw.tween_property(talk_words, "visible_characters", text.length(), dur)
	while tw.is_running():
		if skip_line:
			tw.kill()
			talk_words.visible_characters = text.length()
			skip_line = false
			break
		await get_tree().process_frame
	while not skip_line:
		await get_tree().process_frame
	speaking = false
	skip_line = false

func _safe_toot(snd: String) -> void:
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot(snd)
