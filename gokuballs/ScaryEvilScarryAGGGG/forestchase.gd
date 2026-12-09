extends Node3D

@export_group("Scenes")
## Leave empty to keep the same Corey for the chase
@export var chase_corey_model: PackedScene
@export_file("*.tscn") var next_scene := ""

@export_group("Music")
@export var pre_chase_song: AudioStream
@export var chase_song: AudioStream
@export var post_chase_song: AudioStream
@export var song_fade_time := 0.5

@export_group("Dialogue")
## Format is Speaker|Line
@export var lines: PackedStringArray = [
	"Graggle|Come on bon, we need tea get out of the forest",
	"Corey (Mockingly™)|Heh, I ain't afraid of no forest",
	"Slimer|But ru you afraid of no ghost",
	"Graggle|Oh no boo, the ghost of the forest corset has found us bust",
	"Corey|What?",
	"Slimer|MWAHAHAHA, I'LL SLIME YOU WITH MY RADIOACTIVE GREEN GOOOOOOOOO!",
]
@export var ghost_appears_on_line := 2

## Which sound honker mumbles for each speaker
@export var voices := {"Corey": "yapcorey", "Corey (Mockingly™)": "yapcorey", "Slimer": "yapex", "Graggle": "yapjuice", "???": "yaptrip"}
## Where the bubble tail points for each speaker (0 = left, 1 = right)
@export var tails := {"Corey": 0.2, "Corey (Mockingly™)": 0.2, "Slimer": 0.7, "Graggle": 0.35}
@export var line_hold := 1.5

@export var shot_time := 2.2
@export var shake_on_last_line := 0.35

@export_group("Exploring")
@export var roam_min := Vector2(-9, -10)
@export var roam_max := Vector2(9, 12)

@export_group("Running")
@export var lane_half := 4.0
@export var run_speed := 10.0
@export var steer_speed := 8.0
@export var jump_power := 9.0
@export var gravity := 22.0
@export var run_anim_speed := 1.7
@export var stumble_time := 0.8
@export_range(0.1, 1.0) var stumble_slow := 0.45

@export_group("Ghost")
@export var ghost_start_gap := 9.0
@export var ghost_catch_gap := 2.0
@export var ghost_gain := 4.5
@export var ghost_recover := 0.6
@export var ghost_height := 2.2
@export var ghost_bob := 0.4
@export var goo_every := 2.5
@export var goo_lead := 16.0
@export var laugh_sound := "reveal"

@export_group("Finish")
@export var safe_end := 25.0
@export var window_bottom := 0.8

@export_group("Camera and finish")
@export var cam_height := 4.0
@export var cam_distance := 8.0
@export var leap_distance := 5.0
@export var leap_time := 0.9

@onready var corey = $Corey
var course_length := 0.0
var start_spot := Vector3.ZERO
@onready var spooky: Node3D = $Ghost
@onready var cam: Camera3D = $Camera
@onready var bubble: Control = $UI/talkbox
@onready var speaker: Label = $UI/talkbox/namelabel
@onready var words: Label = $UI/talkbox/words
@onready var curtain: ColorRect = $UI/Curtain
@onready var glassy: Node3D = $Cabin/Glass
@onready var music_player: AudioStreamPlayer = $MusicPlayer
var song_tween: Tween
var state := "roam"
var clackity: Tween
var skipnow := false
var prompt: Label3D
var jiggly := 0.0
var glorp: Tween
var gap := 0.0
var stumble := 0.0
var gooclock := 0.0
var jumpwanted := false
var swapped := false
var hazards: Array[Dictionary] = []

func _ready() -> void:
	play_song(pre_chase_song)
	start_spot = corey.position
	course_length = $Cabin.position.z
	for h in $Obstacles.get_children():
		hazards.append({"x": h.position.x, "z": h.position.z, "wide": h.wide, "tall": h.tall})
	spooky.visible = false
	$GooTemplate.hide()
	$ShardTemplate.hide()
	bubble.hide()
	prompt = $Prompt
	prompt.hide()
	cam.make_current()
	followcam()
	letterbox(false)
	curtain.color = Color.WHITE
	create_tween().tween_property(curtain, "color:a", 0.0, 2.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

func tick() -> void:
	await get_tree().physics_frame
	while get_tree().paused:
		await get_tree().physics_frame

# same bubble behaviour as saywhat() in sewer.gd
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

func nearest() -> Node3D:
	var best: Node3D = null
	var closest := INF
	if state != "roam" or not corey.wiggleok or corey.busy():
		return null
	for spot in get_tree().get_nodes_in_group("snoopable"):
		var off: Vector3 = spot.global_position - corey.global_position
		var far := Vector2(off.x, off.z).length()
		if far < spot.reachy and far < closest:
			best = spot
			closest = far
	return best

func poke(spot: Node3D) -> void:
	state = "busy"
	corey.wiggleok = false
	corey.velocity = Vector3.ZERO
	corey.jigglebox.play("sitting" if spot.vibe == "sit" else "idle", 0.2)
	if spot.peekspot != Vector3.ZERO:
		cam.global_position = spot.peekspot
		cam.look_at(spot.global_position)
	if spot.blurb != "":
		await saywhat("Corey", spot.blurb)
		hush()
	if spot.vibe == "door":
		talk()
		return
	followcam()
	state = "roam"
	corey.wiggleok = true

func letterbox(on: bool) -> void:
	$UI/topbar.visible = on
	$UI/bottombar.visible = on

func shot(spot: Node3D, peek: Vector3) -> void:
	if glorp:
		glorp.kill()
	var from := cam.global_transform
	var to := Transform3D(Basis(), spot.global_position).looking_at(peek)
	glorp = create_tween()
	glorp.tween_method(func(t: float): cam.global_transform = from.interpolate_with(to, t), 0.0, 1.0, shot_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func talk() -> void:
	state = "talk"
	corey.wiggleok = false
	corey.jigglebox.play("idle", 0.2)
	letterbox(true)
	corey.position = $TalkSpot.position
	corey.meatsack.rotation.y = 0.0
	var shots := $Shots.get_children()
	for i in lines.size():
		if i == ghost_appears_on_line:
			spooky.position = corey.position + Vector3(0, ghost_height, -ghost_start_gap)
			spooky.show()
			corey.meatsack.rotation.y = PI
			if laugh_sound != "":
				honker.toot(laugh_sound)
		var bits := lines[i].split("|")
		if shots.size() > 0:
			var peek: Vector3 = spooky.global_position if bits[0] == "Slimer" else corey.global_position + Vector3(0, 2, 0)
			shot(shots[i % shots.size()], peek)
		if i == lines.size() - 1:
			jiggly = shake_on_last_line
			honker.toot("boom")
		await saywhat(bits[0], bits[-1])
	hush()
	if glorp:
		glorp.kill()
	letterbox(false)
	startrun()

func swapcorey() -> void:
	if swapped or not chase_corey_model:
		return
	swapped = true
	for mesh in corey.meatsack.find_children("*", "MeshInstance3D", true, false):
		mesh.hide()
	var fresh: Node3D = chase_corey_model.instantiate()
	corey.meatsack.add_child(fresh)
	var anims := fresh.find_children("*", "AnimationPlayer", true, false)
	if anims.size() > 0 and anims[0].has_animation("walk"):
		anims[0].get_animation("walk").loop_mode = Animation.LOOP_LINEAR
		anims[0].play("walk", -1.0, run_anim_speed)

func startrun() -> void:
	play_song(chase_song)
	swapcorey()
	$Graggle.hide()
	$Bon.hide()
	state = "run"
	corey.wiggleok = false
	corey.position.z = maxf(corey.position.z, 0.0) if corey.position.z < safe_end * 0.5 else 0.0
	spooky.visible = true
	gap = ghost_start_gap
	stumble = 0.0
	gooclock = goo_every
	jumpwanted = false
	corey.meatsack.rotation.y = 0.0
	corey.jigglebox.speed_scale = run_anim_speed
	corey.jigglebox.play("walk", 0.15)
	saywhat("RUN!", "A/D to dodge, Space to jump")
	get_tree().create_timer(3.0, false).timeout.connect(func():
		if state == "run":
			bubble.hide())

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key: int = event.physical_keycode
	if state in ["talk", "busy"] and key in [KEY_7, KEY_SPACE, KEY_ENTER]:
		if clackity and clackity.is_running():
			clackity.custom_step(100.0)
		else:
			skipnow = true
	elif state == "roam" and key == KEY_7 and nearest():
		get_viewport().set_input_as_handled()
		poke(nearest())
	elif state == "run" and key == KEY_SPACE:
		jumpwanted = true

func _physics_process(delta: float) -> void:
	if state != "run":
		return
	var steer := 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		steer -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		steer += 1.0
	stumble -= delta
	var speedy := run_speed * (stumble_slow if stumble > 0.0 else 1.0)
	corey.velocity.x = steer * steer_speed
	corey.velocity.z = speedy
	if corey.is_on_floor():
		corey.velocity.y = jump_power if jumpwanted else 0.0
	else:
		corey.velocity.y -= gravity * delta
	jumpwanted = false
	corey.move_and_slide()
	corey.position.x = clampf(corey.position.x, -lane_half, lane_half)

	for h in hazards:
		if stumble <= 0.0 and absf(corey.position.z - h.z) < 0.8 and absf(corey.position.x - h.x) < h.wide and corey.position.y < h.tall:
			stumble = stumble_time
			honker.toot("flop")

	if stumble > 0.0:
		gap -= ghost_gain * delta
	else:
		gap = minf(gap + ghost_recover * delta, ghost_start_gap)
	gooclock -= delta
	if gooclock <= 0.0:
		gooclock = goo_every
		spitgoo()
	if gap <= ghost_catch_gap:
		slimed()
	elif corey.position.z >= course_length - leap_distance:
		leap()

func _process(delta: float) -> void:
	cam.h_offset = randf_range(-1.0, 1.0) * jiggly
	cam.v_offset = randf_range(-1.0, 1.0) * jiggly
	jiggly = move_toward(jiggly, 0.0, delta * 0.6)
	if voices.has(speaker.text):
		var deep: bool = speaker.text in ["Slimer", "Graggle"]
		honker.mumble(words, voices[speaker.text], honker.grumbly if deep else honker.doremi)
	var spot := nearest()
	prompt.visible = spot != null
	if spot:
		prompt.global_position = spot.global_position + Vector3(0, spot.hintlift + sin(Time.get_ticks_msec() * 0.005) * 0.12, 0)
	if state == "roam":
		corey.position.x = clampf(corey.position.x, roam_min.x, roam_max.x)
		corey.position.z = clampf(corey.position.z, roam_min.y, roam_max.y)
		followcam()
	if state == "run":
		var wobble := sin(Time.get_ticks_msec() * 0.005) * ghost_bob
		spooky.position = Vector3(lerpf(spooky.position.x, corey.position.x, 0.05), ghost_height + wobble, corey.position.z - gap)
		followcam()
		if cam.position.z >= course_length - 1.0:
			cabincam()

func cabincam() -> void:
	cam.global_position = $Cabin/CabinCam.global_position
	cam.look_at(Vector3(0, 1.8, course_length))

func followcam() -> void:
	cam.position = Vector3(corey.position.x * 0.5, cam_height, corey.position.z + cam_distance)
	cam.look_at(Vector3(corey.position.x * 0.5, 1.2, corey.position.z - 2.0))

func spitgoo() -> void:
	var z: float = corey.position.z + goo_lead
	if z > course_length - safe_end:
		return
	var x: float = corey.position.x
	var glob: Node3D = $GooTemplate.duplicate()
	add_child(glob)
	glob.position = spooky.position
	glob.show()
	glob.add_to_group("goo")
	var fly := glob.create_tween()
	fly.tween_property(glob, "position", Vector3(x, 0.1, z), 0.6)
	fly.tween_property(glob, "scale", Vector3(2.5, 0.3, 2.5), 0.15)
	hazards.append({"x": x, "z": z, "wide": 1.0, "tall": 0.4, "goo": true})

func slimed() -> void:
	state = "caught"
	corey.jigglebox.speed_scale = 1.0
	corey.liedown()
	saywhat("SLIMED!", "Try again...")
	await get_tree().create_timer(2.0, false).timeout
	get_tree().call_group("goo", "queue_free")
	hazards = hazards.filter(func(h): return not h.has("goo"))
	corey.flopped = false
	corey.splatready = false
	corey.position = start_spot
	spooky.position.x = 0.0
	followcam()
	startrun()

func leap() -> void:
	play_song(post_chase_song)
	state = "leap"
	bubble.hide()
	letterbox(true)
	cabincam()
	var start: Vector3 = corey.position
	var land: Vector3 = $Cabin.position + $Cabin/LandSpot.position
	var wallbit := clampf((course_length - start.z) / (land.z - start.z), 0.05, 0.95)
	var fly := create_tween()
	fly.tween_method(func(t: float):
		var spot := start.lerp(land, t)
		spot.x = lerpf(start.x, 0.0, minf(t / wallbit, 1.0))
		spot.y += sin(t * PI) * (window_bottom + 1.0)
		corey.position = spot
		corey.meatsack.rotation.x = sin(t * PI) * 1.2
		if t >= wallbit and glassy.visible:
			smash()
	, 0.0, 1.0, leap_time)
	await fly.finished
	corey.meatsack.rotation.x = 0.0
	corey.jigglebox.speed_scale = 1.0
	corey.velocity = Vector3.ZERO
	corey.liedown()
	spooky.position = Vector3(0, ghost_height, course_length - 2.0)
	await get_tree().create_timer(2.5, false).timeout
	honker.toot("whiteout")
	curtain.color = Color(1, 1, 1, 0)
	var fade := create_tween()
	fade.tween_property(curtain, "color:a", 1.0, 0.9).set_ease(Tween.EASE_IN)
	await fade.finished
	if next_scene != "":
		get_tree().set_meta("whereto", next_scene)
		get_tree().change_scene_to_file("res://loading.tscn")
	else:
		curtain.color.a = 0.0
		saywhat("Corey", "Safe... for now.")

func smash() -> void:
	glassy.visible = false
	honker.toot("flop", 0.0, 1.8)
	for i in 24:
		var shard: Node3D = $ShardTemplate.duplicate()
		add_child(shard)
		shard.position = $Cabin.position + glassy.position
		shard.show()
		var where := Vector3(randf_range(-2.5, 2.5), 0.05, course_length + randf_range(0.5, 4.0))
		var fall := shard.create_tween().set_parallel()
		fall.tween_property(shard, "position", where, randf_range(0.4, 0.8))
		fall.tween_property(shard, "rotation", Vector3(randf(), randf(), randf()) * TAU, 0.6)

func play_song(stream: AudioStream, fade_time: float = song_fade_time) -> void:
	if not music_player:
		return
	if music_player.stream == stream and music_player.playing:
		return
	if song_tween and song_tween.is_running():
		song_tween.kill()
	if stream == null:
		if not music_player.playing or fade_time <= 0.0:
			music_player.stop()
			music_player.stream = null
			return
		song_tween = create_tween()
		song_tween.tween_property(music_player, "volume_db", -80.0, fade_time)
		await song_tween.finished
		music_player.stop()
		music_player.stream = null
		music_player.volume_db = 0.0
		return

	if music_player.playing and fade_time > 0.0:
		song_tween = create_tween()
		song_tween.tween_property(music_player, "volume_db", -80.0, fade_time * 0.5)
		await song_tween.finished

	music_player.stream = stream
	music_player.volume_db = -80.0 if fade_time > 0.0 else 0.0
	music_player.play()
	if fade_time > 0.0:
		song_tween = create_tween()
		song_tween.tween_property(music_player, "volume_db", 0.0, fade_time * 0.5)
