extends Node3D

var snoozepad := Vector3(-4.5, 1.25, -1.9)
var plonkspot := Vector3(-1.4, 0.0, -2.2)

var fnorbtime := 0.0
var zoinks: Tween
var snoopin := false
var plopped := false
var yapdone := false
var gossipid := 0
var buttspot := Vector3.ZERO
var homebase := Vector3.ZERO
var camhome := Transform3D.IDENTITY
var camclose := Transform3D.IDENTITY
var bonkle: Label3D
var clackity: Tween
var hintwas := false
var dingwait := 0.0

@onready var lilguy: CharacterBody3D = $cory
@onready var blinky: ColorRect = $flash/white
@onready var toasty: OmniLight3D = $fireplace/firelight
@onready var thinkbubble: Control = $flash/dreambox
@onready var mumbles: Label = $flash/dreambox/words
@onready var gumbo: Camera3D = $camera
@onready var swingything: Node3D = $door/doorhinge
@onready var portalio: Area3D = $door/exit
@onready var doorlamp: OmniLight3D = $door/doorglow

func _process(delta: float) -> void:
	fnorbtime += delta
	toasty.light_energy = 2.6 + sin(fnorbtime * 13.0) * 0.8 + sin(fnorbtime * 29.0) * 0.5 + sin(fnorbtime * 4.0) * 0.6
	var sniffed := nosiest()
	if plopped and not snoopin:
		bonkle.visible = true
		bonkle.global_position = lilguy.global_position + Vector3(0.0, 3.6 + sin(fnorbtime * 5.0) * 0.12, 0.0)
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_D):
			standup()
	elif sniffed and lilguy.wiggleok and not snoopin and not lilguy.busy():
		bonkle.visible = true
		bonkle.global_position = sniffed.global_position + Vector3(0.0, sniffed.hintlift + sin(fnorbtime * 5.0) * 0.12, 0.0)
	else:
		bonkle.visible = false
	if bonkle.visible and not hintwas and fnorbtime > dingwait:
		dingwait = fnorbtime + 1.0
		honker.toot("hint")
	hintwas = bonkle.visible
	honker.mumble(mumbles, "yapcorey", honker.doremi)

func _ready() -> void:
	camhome = gumbo.global_transform
	makebonkle()
	crackly()
	lilguy.clompy = "softstep"
	lilguy.wiggleok = false
	lilguy.global_position = snoozepad
	lilguy.layinstant()
	blinky.modulate.a = 1.0
	lilguy.jigglebox.get_animation("yawny")
	zoinks = create_tween()
	zoinks.tween_interval(0.4)
	zoinks.tween_callback(honker.toot.bind("wake"))
	zoinks.tween_property(blinky, "modulate:a", 0.0, 1.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	zoinks.tween_interval(0.5)
	zoinks.tween_callback(lilguy.getup)
	zoinks.tween_interval(2.6)
	zoinks.tween_callback(honker.toot.bind("hoppy"))
	zoinks.tween_property(lilguy, "global_position", Vector3(plonkspot.x, 3.4, plonkspot.z), 0.35).set_ease(Tween.EASE_OUT)
	zoinks.tween_property(lilguy, "global_position", plonkspot, 0.3).set_ease(Tween.EASE_IN)
	zoinks.tween_callback(honker.toot.bind("flop", -5.0))
	zoinks.tween_interval(0.3)
	zoinks.tween_callback(popbubble.bind("it was only a dream"))
	zoinks.tween_property(mumbles, "visible_characters", mumbles.text.length(), 1.3).from(0)
	zoinks.tween_callback(func() -> void: lilguy.wiggleok = true)
	zoinks.tween_interval(2.2)
	zoinks.tween_callback(honker.toot.bind("bubblebye"))
	zoinks.tween_property(thinkbubble, "modulate:a", 0.0, 0.5)
	zoinks.tween_callback(thinkbubble.hide)

func crackly() -> void:
	var sizzle := AudioStreamPlayer3D.new()
	sizzle.stream = honker.loopy("fireloop")
	sizzle.unit_size = 9.0
	sizzle.panning_strength = 0.6
	toasty.add_child(sizzle)
	sizzle.play()

func makebonkle() -> void:
	bonkle = Label3D.new()
	bonkle.font = load("res://chickenscratch.ttf")
	bonkle.text = "7"
	bonkle.font_size = 160
	bonkle.outline_size = 0
	bonkle.modulate = Color(1.0, 0.85, 0.1)
	bonkle.modulate = Color.WHITE
	bonkle.pixel_size = 0.011
	bonkle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bonkle.no_depth_test = true
	bonkle.visible = false
	add_child(bonkle)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var keyo: int = event.physical_keycode
	var skippy := keyo == KEY_7 or keyo == KEY_SPACE or keyo == KEY_ENTER
	if skippy and clackity and clackity.is_running():
		get_viewport().set_input_as_handled()
		clackity.custom_step(100.0)
		return
	if yapdone and (keyo == KEY_7 or keyo == KEY_SPACE or keyo == KEY_ENTER):
		get_viewport().set_input_as_handled()
		shutup()
		return
	if keyo != KEY_7:
		return
	get_viewport().set_input_as_handled()
	if snoopin:
		return
	if plopped:
		standup()
		return
	if not lilguy.wiggleok or lilguy.busy():
		return
	var sniffed := nosiest()
	if sniffed == null:
		return
	if sniffed.vibe == "sit":
		plop(sniffed)
	elif sniffed.vibe == "door":
		knockknock(sniffed)
	else:
		peek(sniffed)

func nosiest() -> Marker3D:
	var winner: Marker3D = null
	var closest := INF
	for doohickey in get_tree().get_nodes_in_group("snoopable"):
		var gap: Vector3 = doohickey.global_position - lilguy.global_position
		gap.y = 0.0
		var howfar := gap.length()
		if howfar <= doohickey.reachy and howfar < closest:
			closest = howfar
			winner = doohickey
	return winner

func hushwake() -> void:
	if zoinks and zoinks.is_valid():
		zoinks.kill()
	thinkbubble.hide()

func spinto(yaw: float) -> void:
	var meatsack: Node3D = lilguy.meatsack
	var nearyaw := meatsack.rotation.y + wrapf(yaw - meatsack.rotation.y, -PI, PI)
	create_tween().tween_property(meatsack, "rotation:y", nearyaw, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func peek(thingy: Marker3D) -> void:
	hushwake()
	snoopin = true
	lilguy.wiggleok = false
	var gawk := thingy.global_position - lilguy.global_position
	spinto(atan2(gawk.x, gawk.z))
	camclose = Transform3D(Basis(), thingy.peekspot).looking_at(thingy.global_position)
	honker.toot("swooshin")
	var swoosh := create_tween()
	swoosh.tween_method(camslide, 0.0, 1.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await swoosh.finished
	await blabber(thingy.blurb)
	yapdone = true
	gossipid += 1
	var thisone := gossipid
	await get_tree().create_timer(4.5, false).timeout
	if yapdone and thisone == gossipid:
		shutup()

func camslide(t: float) -> void:
	gumbo.global_transform = camhome.interpolate_with(camclose, t)
	lilguy.meatsack.visible = t < 0.4

func blabber(whatsay: String) -> void:
	mumbles.text = whatsay
	mumbles.visible_characters = 0
	popbubble(whatsay)
	clackity = create_tween()
	clackity.tween_property(mumbles, "visible_characters", whatsay.length(), maxf(0.6, whatsay.length() * 0.045))
	await clackity.finished

func shutup() -> void:
	yapdone = false
	honker.toot("bubblebye")
	var byebye := create_tween()
	byebye.tween_property(thinkbubble, "modulate:a", 0.0, 0.25)
	byebye.tween_callback(thinkbubble.hide)
	if plopped:
		snoopin = false
		return
	byebye.tween_callback(honker.toot.bind("swooshout"))
	byebye.tween_method(camslide, 1.0, 0.0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await byebye.finished
	snoopin = false
	lilguy.wiggleok = true

func plop(seaty: Marker3D) -> void:
	hushwake()
	snoopin = true
	plopped = true
	lilguy.wiggleok = false
	homebase = lilguy.global_position
	buttspot = seaty.global_position
	spinto(seaty.global_rotation.y)
	lilguy.jigglebox.play("sitdown", 0.1)
	var hoppy := create_tween()
	hoppy.tween_interval(0.3)
	hoppy.tween_callback(honker.toot.bind("hoppy"))
	hoppy.tween_method(hopalong.bind(homebase, buttspot), 0.0, 1.0, 0.33)
	hoppy.tween_callback(honker.toot.bind("plop"))
	hoppy.tween_interval(0.65)
	hoppy.tween_callback(func() -> void: lilguy.jigglebox.play("sitting", 0.15))
	await hoppy.finished
	if seaty.blurb != "":
		await blabber(seaty.blurb)
		yapdone = true
		gossipid += 1
		var thisone := gossipid
		await get_tree().create_timer(2.5, false).timeout
		if yapdone and thisone == gossipid:
			shutup()
	else:
		snoopin = false

func knockknock(doory: Marker3D) -> void:
	hushwake()
	snoopin = true
	lilguy.wiggleok = false
	if portalio.swungopen:
		await blabber(doory.blurb)
		await quickfade(1.6)
		return
	var startyspot := lilguy.global_position
	var pullspot := Vector3(-6.4, 0.0, 3.2)
	var knobby := Vector3(-7.8, 0.0, 3.95)
	var hoppy := create_tween()
	honker.toot("hoppy")
	hoppy.tween_method(hopalong.bind(startyspot, pullspot), 0.0, 1.0, 0.3)
	await hoppy.finished
	spinto(atan2(knobby.x - pullspot.x, knobby.z - pullspot.z))
	lilguy.jigglebox.play("dooropen", 0.1)
	honker.toot("dooropen")
	var creaky := create_tween()
	creaky.tween_interval(0.55)
	creaky.tween_property(swingything, "rotation:y", deg_to_rad(-100.0), 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	creaky.tween_property(swingything, "rotation:y", deg_to_rad(-88.0), 0.25).set_trans(Tween.TRANS_SINE)
	var shiney := create_tween()
	shiney.tween_interval(0.6)
	shiney.tween_property(doorlamp, "light_energy", 6.0, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(1.7, false).timeout
	lilguy.jigglebox.play("idle", 0.2)
	portalio.swungopen = true
	await blabber("Wow the door opened. I did that")
	await quickfade(1.4)

func quickfade(waity: float) -> void:
	await get_tree().create_timer(waity, false).timeout
	honker.toot("bubblebye")
	var byebye := create_tween()
	byebye.tween_property(thinkbubble, "modulate:a", 0.0, 0.25)
	byebye.tween_callback(thinkbubble.hide)
	snoopin = false
	lilguy.wiggleok = true

func hopalong(t: float, fromhere: Vector3, tothere: Vector3) -> void:
	lilguy.global_position = fromhere.lerp(tothere, t) + Vector3(0.0, sin(t * PI) * 0.7, 0.0)

func standup() -> void:
	if snoopin or not plopped:
		return
	snoopin = true
	if yapdone:
		yapdone = false
		thinkbubble.hide()
	lilguy.jigglebox.play_backwards("sitdown", 0.15)
	var hoppy := create_tween()
	hoppy.tween_interval(0.55)
	hoppy.tween_callback(honker.toot.bind("hoppy"))
	hoppy.tween_method(hopalong.bind(buttspot, homebase), 0.0, 1.0, 0.35)
	hoppy.tween_callback(honker.grabbag.bind("softstep", 4, 5.0))
	hoppy.tween_interval(0.35)
	hoppy.tween_callback(func() -> void: lilguy.jigglebox.play("idle", 0.2))
	await hoppy.finished
	plopped = false
	snoopin = false
	lilguy.wiggleok = true

func popbubble(whatsay: String) -> void:
	mumbles.text = whatsay
	thinkbubble.visible = true
	thinkbubble.modulate.a = 1.0
	thinkbubble.pivot_offset = thinkbubble.size * 0.5
	thinkbubble.scale = Vector2(0.3, 0.3)
	honker.toot("bubble")
	var boingus := create_tween()
	boingus.tween_property(thinkbubble, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
