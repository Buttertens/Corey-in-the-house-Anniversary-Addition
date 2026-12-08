extends Node3D

var plonkspot := Vector3(0.0, 0.0, 10.0)
var lookydir := Basis.looking_at(Vector3(0.0, -10.0, -18.0))
var fnorbtime := 0.0
var snoopin := false
var gawking := false
var plopped := false
var yapdone := false
var gossipid := 0
var buttspot := Vector3.ZERO
var homebase := Vector3.ZERO
var hoppyheight := 0.7
var camhome := Transform3D.IDENTITY
var camclose := Transform3D.IDENTITY
var bonkle: Label3D
var clackity: Tween
var hintwas := false
var dingwait := 0.0
var ruckus: Node3D
var yapvoice := "yapcorey"
var yaptune: Array[int] = []
var blabbermouth := [
	"",
	"",
	"Yea",
	"Nay",
	"Present",
]

@onready var lilguy: CharacterBody3D = $cory
@onready var blinky: ColorRect = $flash/white
@onready var thinkbubble: Control = $flash/dreambox
@onready var mumbles: Label = $flash/dreambox/words
@onready var gumbo: Camera3D = $camera

func _ready() -> void:
	makebonkle()
	lilguy.clompy = "softstep"
	lilguy.global_position = plonkspot
	lilguy.meatsack.rotation.y = PI
	gumbo.global_transform = Transform3D(lookydir, whereshouldcamgo())
	lilguy.wiggleok = false
	yaptune = honker.doremi
	blinky.modulate.a = 1.0
	remove_child(honker)
	ruckus = Node3D.new()
	ruckus.name = "ruckus"
	ruckus.set_script(load("res://ruckus.gd"))
	ruckus.hall = self
	add_child(ruckus)
	if ruckus.skippin:
		return
	var zoinks := create_tween()
	zoinks.tween_interval(0.3)
	zoinks.tween_property(blinky, "modulate:a", 0.0, 1.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	create_tween().tween_callback(honker.toot.bind("congress")).set_delay(1.0)
	await zoinks.finished
	lilguy.wiggleok = true

func whereshouldcamgo() -> Vector3:
	var scootx := clampf(lilguy.global_position.x * 0.65, -9.0, 9.0)
	var scootz := minf(lilguy.global_position.z + 18.0, 26.0)
	return Vector3(scootx, 12.0, scootz)

func _process(delta: float) -> void:
	fnorbtime += delta
	honker.mumble(mumbles, yapvoice, yaptune)
	if ruckus.bossin:
		bonkle.visible = false
		return
	if not gawking:
		gumbo.global_position = gumbo.global_position.lerp(whereshouldcamgo(), 1.0 - exp(-5.0 * delta))
		gumbo.global_basis = lookydir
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

func makebonkle() -> void:
	bonkle = Label3D.new()
	bonkle.font = load("res://chickenscratch.ttf")
	bonkle.text = "7"
	bonkle.font_size = 160
	bonkle.outline_size = 0
	bonkle.modulate = Color(1.0, 0.85, 0.1)
	bonkle.modulate = Color.WHITE
	bonkle.pixel_size = 0.014
	bonkle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bonkle.no_depth_test = true
	bonkle.visible = false
	add_child(bonkle)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var keyo: int = event.physical_keycode
	if ruckus.bossin:
		ruckus.mash(keyo)
		return
	var skippy := keyo == KEY_7 or keyo == KEY_SPACE or keyo == KEY_ENTER
	if skippy and clackity and clackity.is_running():
		get_viewport().set_input_as_handled()
		clackity.custom_step(100.0)
		return
	if yapdone and skippy:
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

func spinto(yaw: float) -> void:
	var meatsack: Node3D = lilguy.meatsack
	var nearyaw := meatsack.rotation.y + wrapf(yaw - meatsack.rotation.y, -PI, PI)
	create_tween().tween_property(meatsack, "rotation:y", nearyaw, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func peek(thingy: Marker3D) -> void:
	snoopin = true
	gawking = true
	lilguy.wiggleok = false
	var gawk := thingy.global_position - lilguy.global_position
	spinto(atan2(gawk.x, gawk.z))
	camhome = gumbo.global_transform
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
	if not gawking:
		snoopin = false
		return
	byebye.tween_callback(honker.toot.bind("swooshout"))
	byebye.tween_method(camslide, 1.0, 0.0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await byebye.finished
	gawking = false
	snoopin = false
	lilguy.wiggleok = true

func plop(seaty: Marker3D) -> void:
	snoopin = true
	plopped = true
	lilguy.wiggleok = false
	homebase = lilguy.global_position
	buttspot = seaty.global_position
	hoppyheight = seaty.boing
	var hangtime := clampf(0.25 + seaty.boing * 0.08, 0.33, 0.75)
	spinto(seaty.global_rotation.y)
	lilguy.jigglebox.play("sitdown", 0.1)
	var hoppy := create_tween()
	hoppy.tween_interval(0.3)
	hoppy.tween_callback(honker.toot.bind("hoppy"))
	hoppy.tween_method(hopalong.bind(homebase, buttspot), 0.0, 1.0, hangtime)
	hoppy.tween_callback(honker.toot.bind("plop"))
	hoppy.tween_interval(0.65)
	hoppy.tween_callback(func() -> void: lilguy.jigglebox.play("sitting", 0.15))
	await hoppy.finished
	var sayso: String = seaty.blurb
	if seaty.has_meta("congressy"):
		sayso = blabbermouth.pick_random()
	if sayso != "":
		await blabber(sayso)
		yapdone = true
		gossipid += 1
		var thisone := gossipid
		await get_tree().create_timer(2.5, false).timeout
		if yapdone and thisone == gossipid:
			shutup()
	else:
		snoopin = false

func hopalong(t: float, fromhere: Vector3, tothere: Vector3) -> void:
	lilguy.global_position = fromhere.lerp(tothere, t) + Vector3(0.0, sin(t * PI) * hoppyheight, 0.0)

func standup() -> void:
	if snoopin or not plopped:
		return
	snoopin = true
	if yapdone:
		yapdone = false
		thinkbubble.hide()
	var hangtime := clampf(0.27 + hoppyheight * 0.08, 0.35, 0.75)
	lilguy.jigglebox.play_backwards("sitdown", 0.15)
	var hoppy := create_tween()
	hoppy.tween_interval(0.55)
	hoppy.tween_callback(honker.toot.bind("hoppy"))
	hoppy.tween_method(hopalong.bind(buttspot, homebase), 0.0, 1.0, hangtime)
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
