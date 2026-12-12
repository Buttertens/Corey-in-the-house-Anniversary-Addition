extends Node3D

@export_group("Next scene")
## Master Roshi's island
@export_file("*.tscn") var next_scene := ""
@export var load_screen := "res://loading.tscn"

@export_group("Dialogue")
@export var intro_lines: PackedStringArray = [
	"Corey|A boardwalk over a bottomless pit. Cool. Cool cool cool.",
	"Graggle|[graggle noises]",
]
@export var key_lines: PackedStringArray = [
	"Corey|Finally! I've got the key again!",
	"Graggle|[graggle noises]",
]
@export var voices := {"Corey": "yapcorey", "Graggle": "yapjuice"}
@export var tails := {"Corey": 0.2, "Graggle": 0.7}
@export var line_hold := 1.5

@export_group("Parkour")
@export var jump_power := 9.0
@export var own_jump := true
@export var kill_y := -14.0
@export var checkpoint_reach := 3.5
@export var bridge_travel := 4.6

@export_group("Camera")
@export var cam_height := 4.5
@export var cam_back := 8.0
@export var cam_look_ahead := 3.0
@export var cam_smooth := 6.0

@export_group("Graggle")
@export var graggle_follow := 2.4
@export var graggle_speed := 5.0

var state := "play"
var skipnow := false
var clackity: Tween
var checkpoint: Vector3
var bridged := false
var have_key := false
var last_g := Vector3.ZERO
@onready var corey = $Corey
@onready var cam: Camera3D = $Cam
@onready var graggle: Node3D = $Graggle
@onready var bubble: Control = $UI/talkbox
@onready var speaker: Label = $UI/talkbox/namelabel
@onready var words: Label = $UI/talkbox/words
@onready var curtain: ColorRect = $UI/curtain
@onready var prompt: Label3D = $Prompt

func _ready() -> void:
	corey.jump_enabled = own_jump
	corey.jump_power = jump_power
	checkpoint = $Checkpoints.get_child(0).position
	$Door.hide()
	$DoorSpot.hide()
	$Bridge.hide()
	bubble.hide()
	prompt.hide()
	corey.wiggleok = false
	curtain.color = Color.BLACK
	cam.make_current()
	camsnap()
	var fade := create_tween()
	fade.tween_property(curtain, "color:a", 0.0, 0.8)
	await fade.finished
	await say_lines(intro_lines)
	corey.wiggleok = true

func tick() -> void:
	await get_tree().physics_frame
	while get_tree().paused:
		await get_tree().physics_frame

func saywhat(who: String, whatsay: String) -> void:
	if clackity:
		clackity.kill()
	speaker.text = who
	bubble.tailside = tails.get(who, 0.5)
	words.text = whatsay
	words.visible_characters = 0
	bubble.show()
	bubble.pivot_offset = bubble.size * 0.5
	bubble.scale = Vector2(0.3, 0.3)
	honker.toot("bubble")
	create_tween().tween_property(bubble, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	clackity = create_tween()
	clackity.tween_property(words, "visible_characters", whatsay.length(), maxf(0.4, whatsay.length() * 0.045))
	await clackity.finished
	skipnow = false
	var t := 0.0
	while t < line_hold and not skipnow:
		await tick()
		t += get_physics_process_delta_time()

func hush() -> void:
	bubble.hide()
	honker.toot("bubblebye")

func say_lines(lines: PackedStringArray) -> void:
	state = "talk"
	for l in lines:
		var bits := l.split("|")
		await saywhat(bits[0], bits[-1])
	hush()
	state = "play"

func camsnap() -> void:
	cam.global_position = corey.position + Vector3(0, cam_height, cam_back)
	cam.look_at(corey.position + Vector3(0, 1.0, -cam_look_ahead))

func nearest() -> Node3D:
	var best: Node3D = null
	var closest := INF
	if state != "play" or not corey.wiggleok or corey.busy():
		return null
	for spot in get_tree().get_nodes_in_group("snoopable"):
		if not spot.is_visible_in_tree():
			continue
		var off: Vector3 = spot.global_position - corey.global_position
		var far := Vector2(off.x, off.z).length()
		if far < spot.reachy and absf(off.y) < 3.0 and far < closest:
			best = spot
			closest = far
	return best

func poke(spot: Node3D) -> void:
	state = "busy"
	corey.wiggleok = false
	corey.velocity = Vector3.ZERO
	corey.jigglebox.play("idle", 0.2)
	if spot.blurb != "" and spot.vibe != "pull":
		await saywhat("Graggle" if spot.vibe == "graggle" else "Corey", spot.blurb)
		hush()
	match spot.vibe:
		"pull":
			await pull_lever(spot)
		"key":
			await take_key(spot)
		"door":
			finish()
			return
	state = "play"
	corey.wiggleok = true

func pull_lever(spot: Node3D) -> void:
	if bridged:
		await saywhat("Corey", "It's already pulled. Don't be greedy.")
		hush()
		return
	bridged = true
	honker.toot("dooropen")
	var handle: Node3D = $Lever/Handle
	create_tween().tween_property(handle, "rotation_degrees:x", -70.0, 0.4)
	$Bridge.show()
	var out := create_tween()
	out.tween_property($Bridge, "position:z", $Bridge.position.z - bridge_travel, 1.6).set_trans(Tween.TRANS_SINE)
	await out.finished
	honker.toot("boom", -8.0)

func take_key(spot: Node3D) -> void:
	have_key = true
	spot.hide()
	$KeyProp.hide()
	honker.toot("reveal")
	await say_lines(key_lines)
	$Door.show()
	$DoorSpot.show()
	$Door.scale = Vector3.ZERO
	honker.toot("dooropen")
	var pop := create_tween()
	pop.tween_property($Door, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func finish() -> void:
	state = "busy"
	var fade := create_tween()
	fade.tween_property(curtain, "color:a", 1.0, 0.8)
	await fade.finished
	if next_scene != "":
		get_tree().set_meta("whereto", next_scene)
		get_tree().change_scene_to_file(load_screen)
	else:
		curtain.color.a = 0.0
		corey.wiggleok = false
		await saywhat("Corey", "To be continued...")

func respawn() -> void:
	honker.toot("flop")
	corey.velocity = Vector3.ZERO
	corey.position = checkpoint + Vector3(0, 1.0, 0)
	graggle.position = corey.position + Vector3(2, 0, 2)
	camsnap()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key: int = event.physical_keycode
	if state in ["talk", "busy"] and bubble.visible and key in [KEY_7, KEY_ENTER, KEY_SPACE]:
		if clackity and clackity.is_running():
			clackity.custom_step(100.0)
		else:
			skipnow = true
	elif state == "play" and key == KEY_7 and nearest():
		get_viewport().set_input_as_handled()
		poke(nearest())

func _physics_process(delta: float) -> void:
	if corey.position.y < kill_y:
		respawn()
	if corey.is_on_floor():
		for c in $Checkpoints.get_children():
			if c.position.distance_to(corey.position) < checkpoint_reach and c.position.z <= checkpoint.z + 0.01:
				checkpoint = c.position
	var back := Vector3(graggle_follow, 0.0, graggle_follow)
	graggle.position = graggle.position.lerp(corey.position + back, 1.0 - exp(-graggle_speed * delta))
	graggle.position.y = lerpf(graggle.position.y, corey.position.y, 0.2)
	var gspeed := (graggle.position - last_g).length() / maxf(delta, 0.0001)
	last_g = graggle.position
	var gmodel = graggle.get_node_or_null("Model")
	if gmodel and gmodel.has_method("run"):
		if gspeed > 1.2:
			gmodel.run()
		else:
			gmodel.idle()
	graggle.rotation.y = lerp_angle(graggle.rotation.y, atan2(corey.position.x - graggle.position.x, corey.position.z - graggle.position.z), 6.0 * delta)
	var want: Vector3 = corey.position + Vector3(0, cam_height, cam_back)
	cam.position = cam.position.lerp(want, 1.0 - exp(-cam_smooth * delta))
	cam.look_at(corey.position + Vector3(0, 1.0, -cam_look_ahead))

func _process(delta: float) -> void:
	if voices.has(speaker.text) and bubble.visible:
		honker.mumble(words, voices[speaker.text], honker.doremi)
	var spot := nearest()
	prompt.visible = spot != null
	if spot:
		prompt.global_position = spot.global_position + Vector3(0, spot.hintlift + sin(Time.get_ticks_msec() * 0.005) * 0.12, 0)
