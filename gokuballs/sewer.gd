extends Node3D

signal nevermind

var squonk := 0.0
var plopnext := 0
var plopspots: Array[Vector4] = []
var wakewait := 0.0
var dripwait := 1.0
var jiggly := 0.0
var camok := false
var gunny: Node3D
var gunspot := Vector3(5.2, 0.0, 0.6)
var gunlanded := false
var grabbin := false
var boomer: Node3D
var hud: Control
var bonkle: Label3D
var gurgle: AudioStreamPlayer
var clackity: Tween
var skipnow := false

@onready var lilguy: CharacterBody3D = $cory
@onready var gumbo: Camera3D = $camera
@onready var blinky: ColorRect = $flash/white
@onready var thinkbubble: Control = $flash/dreambox
@onready var mumbles: Label = $flash/dreambox/words
@onready var soup: ShaderMaterial = $water.mesh.surface_get_material(0)
@onready var beamy: SpotLight3D = $hole/beam

func _ready() -> void:
	for i in 8:
		plopspots.append(Vector4(0.0, 0.0, -99.0, 0.0))
	boomer = Node3D.new()
	boomer.set_script(load("res://fwoosh.gd"))
	add_child(boomer)
	var glassy := CanvasLayer.new()
	glassy.layer = 8
	add_child(glassy)
	hud = Control.new()
	hud.set_script(load("res://fighthud.gd"))
	glassy.add_child(hud)
	makebonkle()
	$post/screen.material.set_shader_parameter("aberration", 0.0025)
	gurgle = AudioStreamPlayer.new()
	gurgle.stream = honker.loopy("sewerloop")
	gurgle.bus = &"squeaks"
	add_child(gurgle)
	gurgle.play()
	if not honker.oalgo:
		honker.jam("missrage" if honker.ragefile() != "" else "ragebeat", -6.0)
	honker.muffly = 1.0
	$flash/dreambox/namelabel.text = "Corey"
	blinky.color = Color.BLACK
	blinky.modulate.a = 1.0
	nevermind.disconnect(splashdown)
	splashdown()

func _exit_tree() -> void:
	honker.muffly = 0.0
	honker.unjam(0.4)

func makebonkle() -> void:
	bonkle = Label3D.new()
	bonkle.font = load("res://chickenscratch.ttf")
	bonkle.text = "7"
	bonkle.font_size = 160
	bonkle.outline_size = 0
	bonkle.modulate = Color(1.0, 0.85, 0.1)
	bonkle.pixel_size = 0.012
	bonkle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bonkle.no_depth_test = true
	bonkle.visible = false
	add_child(bonkle)

func tick() -> void:
	while true:
		if not is_inside_tree():
			await nevermind
		await get_tree().physics_frame
		if is_inside_tree() and not get_tree().paused:
			return

func doze(mississippis: float) -> void:
	if not is_inside_tree():
		await nevermind
	await get_tree().create_timer(mississippis, false).timeout
	if not is_inside_tree():
		await nevermind

func ripple(where: Vector3, big: float) -> void:
	plopspots[plopnext] = Vector4(where.x, where.z, squonk, big)
	plopnext = (plopnext + 1) % 8

func splash(where: Vector3, big: float) -> void:
	for i in 3:
		boomer.sparks(where + Vector3(randf_range(-0.6, 0.6), 0.3, randf_range(-0.6, 0.6)) * big, Color(0.28, 0.42, 0.2), big * 1.3)
	boomer.smoke(where, big)
	ripple(where, big * 1.6)

func splashdown() -> void:
	lilguy.wiggleok = false
	lilguy.global_position = Vector3(0.0, 17.0, 0.0)
	lilguy.meatsack.rotation.y = 0.3
	lilguy.layinstant()
	gumbo.global_transform = Transform3D(Basis(), Vector3(-3.4, 2.4, 9.0)).looking_at(Vector3(0.0, 2.4, 0.0))
	create_tween().tween_property(blinky, "modulate:a", 0.0, 0.5)
	await doze(0.5)
	var drop := create_tween()
	drop.tween_property(lilguy, "global_position:y", 0.0, 0.62).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await drop.finished
	honker.toot("splashy")
	honker.toot("flop")
	jiggly = 1.0
	splash(lilguy.global_position, 1.8)
	await doze(1.5)
	ripple(lilguy.global_position, 0.8)
	lilguy.getup()
	while lilguy.busy():
		await tick()
	await saywhat("Ow")
	thinkbubble.hide()
	honker.toot("bubblebye")
	camok = true
	lilguy.wiggleok = true
	if not menu.gotuzi:
		await doze(1.3)
		gundrop()

func saywhat(whatsay: String) -> void:
	mumbles.text = whatsay
	mumbles.visible_characters = 0
	thinkbubble.visible = true
	thinkbubble.modulate.a = 1.0
	thinkbubble.pivot_offset = thinkbubble.size * 0.5
	thinkbubble.scale = Vector2(0.3, 0.3)
	honker.toot("bubble")
	create_tween().tween_property(thinkbubble, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	clackity = create_tween()
	clackity.tween_property(mumbles, "visible_characters", whatsay.length(), maxf(0.4, whatsay.length() * 0.045))
	await clackity.finished
	skipnow = false
	var t := 0.0
	while t < 1.5 and not skipnow:
		await tick()
		t += get_physics_process_delta_time()

func gundrop() -> void:
	gunny = load("res://uzi.glb").instantiate()
	add_child(gunny)
	gunny.scale = Vector3.ONE * 1.9
	gunny.global_position = Vector3(1.2, 15.0, 0.2)
	var t := 0.0
	var from := gunny.global_position
	while t < 0.8:
		await tick()
		t += get_physics_process_delta_time()
		var u := minf(t / 0.8, 1.0)
		gunny.global_position = Vector3(lerpf(from.x, gunspot.x, u), lerpf(from.y, 0.3, u * u), lerpf(from.z, gunspot.z, u))
		gunny.rotation += Vector3(0.21, 0.1, 0.16)
	honker.toot("splashy", -5.0, 1.4)
	honker.toot("medalhit1", -3.0, 0.8)
	splash(gunspot, 1.0)
	jiggly = 0.35
	await doze(0.5)
	gunny.rotation = Vector3(0.0, 0.6, 0.0)
	var glowy := OmniLight3D.new()
	glowy.light_color = Color(1.0, 0.7, 0.3)
	glowy.light_energy = 3.0
	glowy.omni_range = 4.5
	gunny.add_child(glowy)
	gunny.global_position.y = 0.2
	var up := create_tween()
	up.tween_property(gunny, "global_position:y", 1.75, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	honker.toot("hint")
	await up.finished
	gunlanded = true

func nearby() -> bool:
	return gunlanded and not grabbin and lilguy.wiggleok and not lilguy.busy() and Vector2(lilguy.global_position.x - gunspot.x, lilguy.global_position.z - gunspot.z).length() < 2.6

func yoinkgun() -> void:
	grabbin = true
	gunlanded = false
	lilguy.wiggleok = false
	lilguy.velocity = Vector3.ZERO
	lilguy.jigglebox.play("idle", 0.15)
	var yaw: float = lilguy.meatsack.rotation.y
	create_tween().tween_property(lilguy.meatsack, "rotation:y", yaw + wrapf(-yaw, -PI, PI), 0.25)
	camok = false
	var here := lilguy.global_position
	var from := gumbo.global_transform
	var to := Transform3D(Basis(), here + Vector3(0.0, 2.6, 7.4)).looking_at(here + Vector3(0.0, 2.9, 0.0))
	create_tween().tween_method(func(t: float) -> void: gumbo.global_transform = from.interpolate_with(to, t), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	gunny.queue_free()
	menu.gotuzi = true
	lilguy.strapuzi()
	var p: Node3D = lilguy.pewy
	var oldpose: Dictionary = p.pointy
	p.armwiggle.posey = {"upperarm.L": Vector3(-168, -8, 0), "forearm.L": Vector3(-8, 0, 0), "hand.L": Vector3(60, 0, 0), "head": Vector3(-14, 0, 12)}
	p.holdup = true
	honker.toot("cockit")
	await doze(0.35)
	honker.toot("medalget")
	hud.titlecard("YOU GOT THE UZI", "", Color(1.0, 0.65, 0.2), 2.4, 0.82)
	boomer.sparks(here + Vector3(0.6, 4.6, 0.3), Color(1.0, 0.85, 0.4), 1.4)
	await doze(2.5)
	p.holdup = false
	await doze(0.2)
	p.armwiggle.posey = oldpose
	lilguy.wiggleok = true
	camok = true

func _process(delta: float) -> void:
	squonk += delta
	honker.mumble(mumbles, "yapcorey", honker.doremi)
	soup.set_shader_parameter("plopspots", plopspots)
	soup.set_shader_parameter("clocky", squonk)
	beamy.light_energy = 8.0 + honker.wubby * 12.0
	dripwait -= delta
	if dripwait <= 0.0:
		dripwait = randf_range(0.7, 2.6)
		honker.grabbag("drippy", 3)
		ripple(lilguy.global_position + Vector3(randf_range(-8.0, 8.0), 0.0, randf_range(-3.0, 3.0)), 0.3)
	wakewait -= delta
	if lilguy.wiggleok and Vector2(lilguy.velocity.x, lilguy.velocity.z).length() > 1.0 and wakewait <= 0.0:
		wakewait = 0.24
		ripple(lilguy.global_position, 0.45)
	if gunlanded:
		gunny.rotation.y += delta * 2.2
		gunny.global_position.y = 1.75 + sin(squonk * 2.6) * 0.15
	bonkle.visible = nearby()
	bonkle.global_position = gunspot + Vector3(0.0, 3.5 + sin(squonk * 5.0) * 0.12, 0.0)
	jiggly = maxf(0.0, jiggly - delta * 1.6)
	gumbo.h_offset = randf_range(-1.0, 1.0) * jiggly * 0.4
	gumbo.v_offset = randf_range(-1.0, 1.0) * jiggly * 0.4
	if camok:
		var want := Vector3(clampf(lilguy.global_position.x, -6.0, 31.0) + 0.8, 5.4, 13.6)
		var t := Transform3D(Basis(), want).looking_at(want + Vector3(0.0, -3.0, -13.6))
		var k := 1.0 - exp(-4.0 * delta)
		gumbo.global_transform = Transform3D(gumbo.global_basis.slerp(t.basis, k), gumbo.global_position.lerp(want, k))

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if not event.physical_keycode in [KEY_7, KEY_SPACE, KEY_ENTER]:
		return
	if clackity and clackity.is_running():
		clackity.custom_step(100.0)
	elif event.physical_keycode == KEY_7 and nearby():
		get_viewport().set_input_as_handled()
		yoinkgun()
	else:
		skipnow = true