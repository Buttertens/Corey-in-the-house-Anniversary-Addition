extends Node3D

signal nevermind

var hall: Node3D
var lilguy: CharacterBody3D
var gumbo: Camera3D
var bossin := false
var fightin := false
var skippin := false
var chapter := 0
var pissman := false
var brains := 0
var squonk := 0.0

var juicy: Node3D
var exy: Node3D
var jarona: Node3D
var uzi: Node3D
var sippy: Node3D
var whip: Node3D
var boomer: Node3D
var hud: Control
var brass: MultiMeshInstance3D
var pillz: MultiMeshInstance3D
var orbz: MultiMeshInstance3D

var hp := 6
var bosshp := 1.0
var ouchwait := 0.0
var cooked := false
var pooky := 0.0
var lobby: Array[Dictionary] = []
var whackos: Array[Dictionary] = []
var snacks: Array[Dictionary] = []
var speakies: Array[Dictionary] = []
var jiggly := 0.0
var camok := false
var lastyap := false
var skipnow := false
var shota := Vector3.ZERO
var shotb := Vector3.ZERO
var looka := Vector3.ZERO
var lookb := Vector3.ZERO
var zorp: Tween
var postfx: ShaderMaterial
var vibe: Environment
var bulbs: Array[Light3D] = []
var bulbjuice: Array[float] = []
var bulbpaint: Array[Color] = []
var moody := 0.0
var moodpaint := Color.WHITE
var beatglow := 0.0
var flyers: Array[Dictionary] = []
var chairbits: Array[MultiMeshInstance3D] = []
var chairclock := -1.0
var banter := 0
var banterwait := 1.6
var tilez: MultiMeshInstance3D
var tileclock := -1.0
var tilefall: Array[Dictionary] = []
var spotty: Array[SpotLight3D] = []
var facey: OmniLight3D
var pillpaints: Array[Color] = [Color(0.62, 0.07, 0.09), Color(0.8, 0.52, 0.08), Color(0.11, 0.25, 0.5), Color(0.2, 0.36, 0.22)]
var wobblycam := 0.0
var halftime := false

var gold := Color(1.0, 0.62, 0.1)
var ruby := Color(1.0, 0.08, 0.14)
var beefs := [
	["j", "garcia"],
	["x", "nueva"],
]

func _ready() -> void:
	lilguy = hall.lilguy
	gumbo = hall.gumbo
	chapter = get_tree().get_meta("ruckusphase", 0)
	skippin = chapter > 0
	postfx = hall.get_node("post/screen").material
	vibe = hall.get_node("worldenvironment").environment
	for l in hall.get_node("lights").get_children() + [hall.get_node("sun")]:
		bulbs.append(l)
		bulbjuice.append(l.light_energy)
		bulbpaint.append(l.light_color)
	boomer = Node3D.new()
	boomer.set_script(load("res://fwoosh.gd"))
	add_child(boomer)
	facey = OmniLight3D.new()
	facey.omni_range = 16.0
	facey.omni_attenuation = 0.7
	facey.light_energy = 0.0
	facey.light_specular = 0.2
	facey.light_volumetric_fog_energy = 0.0
	gumbo.add_child(facey)
	for i in 3:
		var l := SpotLight3D.new()
		l.spot_range = 17.0
		l.spot_angle = 17.0
		l.spot_attenuation = 0.4
		l.spot_angle_attenuation = 1.6
		l.light_energy = 0.0
		l.light_volumetric_fog_energy = 0.4
		l.rotation.x = -1.2
		add_child(l)
		spotty.append(l)
	brass = pool(load("res://pewpew.gd").bulletshape(0.2, 0.76), false, 0.17, 0.0)
	brass.makereal()
	var lampy := DirectionalLight3D.new()
	lampy.light_cull_mask = 2
	lampy.light_energy = 0.5
	lampy.light_color = Color(1.0, 0.95, 0.88)
	lampy.light_volumetric_fog_energy = 0.0
	lampy.light_bake_mode = Light3D.BAKE_DISABLED
	lampy.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	lampy.rotation = Vector3(-1.0, 0.35, 0.0)
	add_child(lampy)
	var tablet := CapsuleMesh.new()
	tablet.radius = 0.2
	tablet.height = 0.72
	tablet.radial_segments = 12
	tablet.rings = 4
	pillz = pool(tablet, true, 0.2, 7.0)
	orbz = pool(load("res://pewpew.gd").discshape(0.42), false, 0.22, 9.0)
	orbz.makereal("discy")
	var glassy := CanvasLayer.new()
	glassy.layer = 8
	add_child(glassy)
	hud = Control.new()
	hud.set_script(load("res://fighthud.gd"))
	glassy.add_child(hud)
	juicy = dude("JUICEWRLD", "juice", Vector3(-1.45, 0.0, -4.9), 1.0)
	exy = dude("XXXTENTACION", "ex", Vector3(1.45, 0.0, -4.7), 1.0)
	sippy = juicy.holdthis("juicebox", 0.78, Vector3(0.0, 0.2, 0.06))
	sippy.rotate_object_local(Vector3.RIGHT, -0.15)
	uzi = juicy.holdthis("uzi", 1.15, Vector3(0.0, 0.2, 0.04))
	uzi.visible = false
	if not skippin:
		juicy.lookspot = exy.global_position
		exy.lookspot = juicy.global_position
		juicy.rotation.y = PI * 0.5
		exy.rotation.y = -PI * 0.5
		juicy.doit("sipargue")
		exy.doit("beef")
	else:
		bossin = true
		hall.gawking = true
		hall.blinky.modulate.a = 1.0
		again.call_deferred()

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	menu.hpstick.chunkies = 3
	menu.hpstick.hpgoo = 3

func pool(shapey: Mesh, pilly: bool, fatty: float, wobble: float) -> MultiMeshInstance3D:
	var p := MultiMeshInstance3D.new()
	p.set_script(load("res://pewpew.gd"))
	add_child(p)
	p.cook(shapey, pilly, fatty, wobble)
	return p

func dude(who: String, whatglb: String, where: Vector3, size: float) -> Node3D:
	var d := Node3D.new()
	d.set_script(load("res://rapper.gd"))
	add_child(d)
	d.bossguy = self
	d.hatch(who, whatglb, size)
	d.barky.modulate = {"juice": Color(1.0, 0.55, 0.15), "ex": Color(0.2, 0.6, 1.0)}.get(whatglb, ruby)
	d.global_position = where
	return d

func tick() -> void:
	while true:
		if not is_inside_tree():
			await nevermind
		await get_tree().physics_frame
		if is_inside_tree() and not get_tree().paused:
			return

func nap(mississippis: float) -> bool:
	var t := 0.0
	while t < mississippis:
		await tick()
		t += get_physics_process_delta_time()
		if pissman:
			return false
	return not pissman

func doze(mississippis: float) -> void:
	if not is_inside_tree():
		await nevermind
	await get_tree().create_timer(mississippis, false).timeout
	if not is_inside_tree():
		await nevermind

func mash(keyo: int) -> void:
	if cooked:
		if pooky > 0.9 and keyo in [KEY_7, KEY_SPACE, KEY_ENTER]:
			pooky = -999.0
			honker.toot("clicky")
			get_tree().set_meta("ruckusphase", chapter)
			get_tree().reload_current_scene()
		return
	if keyo in [KEY_7, KEY_SPACE, KEY_ENTER]:
		if hall.clackity and hall.clackity.is_running():
			hall.clackity.custom_step(100.0)
		else:
			skipnow = true

func saywhat(who: String, line: String, howlong := 1.5) -> void:
	var name2: Label = hall.thinkbubble.get_node("namelabel")
	name2.text = who
	hall.thinkbubble.tailside = {"Corey": 0.2, "Juice WRLD": 0.35, "XXXTENTACION": 0.7}.get(who, 0.5)
	hall.yapvoice = {"Corey": "yapcorey", "Juice WRLD": "yapjuice", "XXXTENTACION": "yapex", "Trippie Redd": "yaptrip"}.get(who, "yapcorey")
	hall.yaptune = honker.doremi if who in ["Corey", "Trippie Redd"] else honker.grumbly
	await hall.blabber(line)
	skipnow = false
	var t := 0.0
	while t < howlong and not skipnow:
		await tick()
		t += get_physics_process_delta_time()
	skipnow = false

func shutup() -> void:
	honker.toot("bubblebye")
	hall.thinkbubble.hide()

func shot(a: Vector3, b: Vector3, la: Vector3, lb: Vector3, mississippis: float) -> void:
	shota = a
	shotb = b
	looka = la
	lookb = lb
	if zorp:
		zorp.kill()
	zorp = create_tween()
	zorp.tween_method(camzoop, 0.0, 1.0, mississippis).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	camzoop(0.0)

func camzoop(t: float) -> void:
	gumbo.global_transform = Transform3D(Basis(), shota.lerp(shotb, t)).looking_at(looka.lerp(lookb, t))

func camswing(b: Vector3, lb: Vector3, mississippis: float) -> void:
	var f := -gumbo.global_basis.z
	shot(gumbo.global_position, b, gumbo.global_position + f * 10.0, lb, mississippis)

func _process(delta: float) -> void:
	squonk += delta
	jiggly = maxf(0.0, jiggly - delta * 1.8)
	gumbo.h_offset = randf_range(-1.0, 1.0) * jiggly * 0.5 + (sin(squonk * 1.9) * 0.07 + sin(squonk * 4.3 + 1.0) * 0.03) * wobblycam
	gumbo.v_offset = randf_range(-1.0, 1.0) * jiggly * 0.5 + (sin(squonk * 2.6 + 2.0) * 0.05 + sin(squonk * 5.7) * 0.025) * wobblycam
	if camok:
		fightcam(delta)
	if not bossin:
		lurk(delta)
	mood(delta)
	spotlighty(delta)
	chairflight(delta)
	tiledrop(delta)
	for s in speakies:
		var pump := honker.wubby
		s.big.position.z = s.bigz + pump * 0.3
		s.a.position.z = s.smallz + pump * 0.16
		s.b.position.z = s.smallz + pump * 0.16
		s.node.scale = Vector3(1.0 + pump * 0.035, 1.0 - pump * 0.025, 1.0 + pump * 0.035) * s.size
	if cooked:
		pooky += delta
		hud.cookedness = clampf(pooky * 1.4, 0.0, 1.0)

func lurk(delta: float) -> void:
	if hall.snoopin or not lilguy.wiggleok:
		return
	var near := lilguy.global_position.distance_to(Vector3(0.0, 0.0, -4.6))
	banterwait -= delta
	if banterwait <= 0.0 and near < 18.0:
		banterwait = 2.5
		var b: Array = beefs[banter % beefs.size()]
		banter += 1
		var who := juicy if b[0] == "j" else exy
		who.bark(b[1], 2.3)
		honker.toot("yapjuice" if b[0] == "j" else "yapex", -8.0, 1.0)
	if near < 5.2 and not hall.plopped:
		meetgreet()

func fightcam(delta: float) -> void:
	var mid := Vector3.ZERO
	var n := 0
	for g in get_tree().get_nodes_in_group("evildude"):
		mid += g.global_position
		n += 1
	var me := lilguy.global_position
	var focus := me if n == 0 else me.lerp(mid / n, 0.42)
	var want := Vector3(focus.x * 0.66, 14.8, clampf(focus.z + 11.6, 9.0, 16.2))
	var look := Vector3(focus.x * 0.8, 0.8, minf(focus.z - 0.6, 4.6))
	var t := Transform3D(Basis(), want).looking_at(look)
	var k := 1.0 - exp(-4.5 * delta)
	gumbo.global_transform = Transform3D(gumbo.global_basis.slerp(t.basis, k), gumbo.global_position.lerp(want, k))

func mood(delta: float) -> void:
	if moody <= 0.0:
		return
	beatglow = maxf(honker.wubby if chapter == 3 else 0.0, beatglow - delta * 4.0)
	for i in bulbs.size():
		var pulse := 1.0
		if chapter == 3:
			pulse = 0.55 + beatglow * 1.0
		bulbs[i].light_energy = bulbjuice[i] * lerpf(1.0, 0.85, moody) * pulse
		bulbs[i].light_color = bulbpaint[i].lerp(moodpaint, moody * 0.55)
	vibe.ambient_light_color = Color(1.0, 0.95, 0.88).lerp(moodpaint, moody * 0.6)
	vibe.ambient_light_energy = lerpf(0.45, 0.85, moody)

func spotlighty(delta: float) -> void:
	facey.light_energy = move_toward(facey.light_energy, (3.4 if chapter == 3 else 2.0) if bossin and not camok else 0.0, delta * 4.0)
	if whip:
		hud.mehwant = camok and not cooked
	var stars: Array[Node3D] = [lilguy]
	for d in [juicy, exy, jarona]:
		if is_instance_valid(d):
			if d.visible and stars.size() < 3:
				stars.append(d)
	for i in 3:
		var want := 0.0
		if camok and i < stars.size():
			want = 9.0 if i == 0 else 13.0
			spotty[i].global_position = Vector3(stars[i].global_position.x, 12.5, stars[i].global_position.z + 4.6)
			spotty[i].light_color = Color(0.9, 0.96, 1.0) if i == 0 else Color(1.0, 0.86, 0.8)
		spotty[i].light_energy = move_toward(spotty[i].light_energy, want, delta * 14.0)

func setmood(howmuch: float, crayon: Color, mississippis: float) -> void:
	var t := create_tween().set_parallel()
	t.tween_property(self, "moody", howmuch, mississippis)
	t.tween_property(self, "moodpaint", crayon, mississippis)

func fightlook() -> void:
	(gumbo.attributes as CameraAttributesPractical).dof_blur_far_enabled = false
	postfx.set_shader_parameter("aberration", 0.0025)
	postfx.set_shader_parameter("vignette", 0.35)
	postfx.set_shader_parameter("grain", 0.035)
	vibe.ssr_enabled = false
	vibe.ssil_enabled = false
	vibe.volumetric_fog_density = 0.006

func meetgreet() -> void:
	bossin = true
	hall.gawking = true
	hall.bonkle.visible = false
	lilguy.wiggleok = false
	lilguy.velocity = Vector3.ZERO
	lilguy.jigglebox.play("idle", 0.2)
	juicy.barky.visible = false
	exy.barky.visible = false
	juicy.barkclock = 0.0
	exy.barkclock = 0.0
	honker.toot("swooshin")
	var spot := Vector3(0.0, 0.0, 0.4)
	var scoot := create_tween()
	scoot.tween_property(lilguy, "global_position", spot, 0.7)
	hall.spinto(PI)
	(gumbo.attributes as CameraAttributesPractical).dof_blur_far_enabled = false
	camswing(Vector3(0.0, 3.3, -0.7), Vector3(0.0, 2.7, -5.0), 1.0)
	await doze(1.1)
	honker.toot("slurp")
	await saywhat("Juice WRLD", "Nah estabon garcia was working in malice bro")
	shot(Vector3(-1.5, 3.4, -1.2), Vector3(-1.0, 3.4, -1.5), Vector3(1.5, 3.0, -4.7), Vector3(1.5, 3.0, -4.7), 4.0)
	await saywhat("XXXTENTACION", "Nah estabon nueva was worse he terrorized his family forreal")
	shot(Vector3(0.0, 3.2, -4.6), Vector3(0.0, 2.9, -3.6), Vector3(0.0, 2.9, 0.4), Vector3(0.0, 3.0, 0.4), 4.0)
	await saywhat("Corey", "Who is estobon")
	shutup()
	honker.toot("reccy")
	juicy.doit("idle", 0.3)
	exy.doit("idle", 0.3)
	juicy.lookspot = lilguy.global_position
	exy.lookspot = lilguy.global_position
	shot(Vector3(0.0, 3.3, -0.2), Vector3(0.0, 3.2, -1.3), Vector3(0.0, 3.0, -5.0), Vector3(0.0, 3.0, -5.0), 2.6)
	await doze(1.9)
	shot(Vector3(-0.8, 3.2, -2.2), Vector3(-1.2, 3.2, -3.1), Vector3(-1.45, 3.15, -4.9), Vector3(-1.45, 3.2, -4.9), 3.4)
	setmood(1.0, Color(1.0, 0.55, 0.3), 2.5)
	await saywhat("Juice WRLD", "I still see your shadows in my room", 1.4)
	shutup()
	await pullout()
	lockandload()

func pullout() -> void:
	var here: Vector3 = lilguy.global_position
	shot(Vector3(1.2, 2.2, -1.4), Vector3(0.6, 2.0, -1.8), Vector3(-1.45, 2.4, -4.9), Vector3(-1.45, 3.0, -4.9), 1.5)
	juicy.doit("pullgun", 0.12)
	exy.lookspot = Vector3(9.0, 0.0, -6.0)
	await doze(0.36)
	var toss: Node3D = load("res://juicebox.glb").instantiate()
	add_child(toss)
	toss.global_position = sippy.global_position
	toss.scale = Vector3.ONE * 0.78
	sippy.visible = false
	var fling := create_tween().set_parallel()
	fling.tween_property(toss, "global_position:x", toss.global_position.x + 3.0, 0.8)
	fling.tween_property(toss, "global_position:z", toss.global_position.z + 6.0, 0.8)
	fling.tween_property(toss, "global_position:y", 0.2, 0.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	fling.tween_property(toss, "rotation", Vector3(9.0, 4.0, 7.0), 0.8)
	fling.chain().tween_callback(toss.queue_free)
	await doze(0.32)
	uzi.visible = true
	honker.toot("cockit")
	await doze(0.5)
	exy.doit("walk", 0.1)
	create_tween().tween_property(exy, "global_position", Vector3(13.0, 0.0, -7.0), 1.4)
	hud.titlecard("JUICEWRLD", "", Color(1.0, 0.55, 0.15), 2.4, 0.82)
	honker.toot("bosshit")
	jiggly = 0.8
	lilguy.jigglebox.play("idle", 0.1)
	await doze(1.5)
	juicy.doit("blast", 0.08)
	shot(Vector3(0.0, 9.0, 13.5), Vector3(0.0, 12.0, 16.0), Vector3(0.0, 0.5, 0.0), Vector3(0.0, 0.5, 1.5), 3.2)
	exy.visible = false
	seatsgoboom()
	for i in 34:
		juicy.lookspot = juicy.global_position + Vector3(sin(i * 0.37) * 8.0, 0.0, 8.0)
		bangbang(juicy, atan2(sin(i * 0.37), 1.0), 16.0, 3)
		await doze(0.06)
	brass.poofall()
	lilguy.global_position = here

func seatsgoboom() -> void:
	fightlook()
	for s in hall.get_node("snoopables").find_children("*", "Marker3D", true, false):
		s.remove_from_group("snoopable")
	var seats: Node3D = hall.get_node("seats")
	seats.get_node("bumpers").queue_free()
	chairclock = 0.0
	for c in seats.get_children():
		if c is MultiMeshInstance3D:
			chairbits.append(c)
			c.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			c.multimesh = c.multimesh.duplicate()
	var many: int = chairbits[0].multimesh.instance_count
	for p in chairbits.size():
		for i in many:
			var t := chairbits[p].multimesh.get_instance_transform(i)
			var base := chairbits[0].multimesh.get_instance_transform(i).origin
			var away := base - Vector3(0.0, 0.0, -5.0)
			away.y = 0.0
			flyers.append({"bit": p, "i": i, "t": t, "wait": away.length() * 0.065 - 0.2 + randf() * 0.06, "v": away.normalized() * randf_range(3.0, 11.0) + Vector3(randf_range(-6.0, 6.0), randf_range(7.0, 17.0), randf_range(-6.0, 6.0)), "axis": Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized(), "spin": randf_range(4.0, 16.0), "base": base})
	for i in many:
		var base: Vector3 = chairbits[0].multimesh.get_instance_transform(i).origin
		if i % 3 == 0:
			var away := (base - Vector3(0.0, 0.0, -5.0)).length()
			get_tree().create_timer(maxf(0.01, away * 0.065 - 0.2), false).timeout.connect(chairpop.bind(Vector3(base.x, 0.8, base.z), i))
	for side in ["tableleft", "tableright"]:
		var t: Node3D = hall.get_node("tables/" + side)
		boomer.kaboom(t.global_position + Vector3(0.0, 1.0, 0.0), 1.6)
		t.queue_free()
	var wall := StaticBody3D.new()
	var lumpy := CollisionShape3D.new()
	var boxy := BoxShape3D.new()
	boxy.size = Vector3(30.0, 8.0, 0.4)
	lumpy.shape = boxy
	wall.add_child(lumpy)
	add_child(wall)
	wall.global_position = Vector3(0.0, 4.0, -7.9)

func chairpop(where: Vector3, i: int) -> void:
	boomer.kaboom(where, randf_range(0.9, 1.4))
	jiggly = minf(1.0, jiggly + 0.25)
	if i % 9 == 0:
		honker.grabbag("chairboom", 3, -3.0)

func chairflight(delta: float) -> void:
	if chairclock < 0.0:
		return
	chairclock += delta
	for f in flyers:
		if chairclock < f.wait:
			continue
		f.v.y -= 24.0 * delta
		f.t.origin += f.v * delta
		f.t.basis = Basis(f.axis, f.spin * delta) * f.t.basis
		if f.t.origin.y < 0.15 and f.v.y < 0.0:
			f.t.origin.y = 0.15
			f.v = Vector3(f.v.x * 0.5, -f.v.y * 0.34, f.v.z * 0.5)
			f.spin *= 0.5
		var old: float = chairclock - f.wait
		var small := 1.0 - smoothstep(1.7, 2.5, old)
		chairbits[f.bit].multimesh.set_instance_transform(f.i, f.t.scaled_local(Vector3.ONE * maxf(small, 0.001)))
	if chairclock > 5.0:
		chairclock = -1.0
		flyers.clear()
		hall.get_node("seats").queue_free()

func strapmedal() -> void:
	if whip:
		return
	lilguy.strapmedal(false)
	whip = lilguy.whippy
	whip.clearguy = sweeper
	whip.smacky.connect(smacked)

func lockandload() -> void:
	chapter = 1
	strapmedal()
	exy.visible = false
	exy.global_position = Vector3(0.0, 40.0, 0.0)
	if skippin:
		hud.titlecard("JUICEWRLD", "", Color(1.0, 0.55, 0.15), 2.0)
	honker.toot("medalget")
	honker.jam("fightloop")
	camok = true
	lilguy.wiggleok = true
	hud.mehwant = true
	juicy.lookspot = Vector3.INF
	juicy.lookat = lilguy
	startround([juicy], "JUICEWRLD", 520.0)
	await doze(1.4)
	think(juicebrain)

func startround(who: Array, title: String, howtough: float) -> void:
	pissman = false
	fightin = true
	bosshp = howtough
	halftime = false
	for w in who:
		w.add_to_group("evildude")
		w.overlayup()
	hud.bossbar(title, howtough)

func think(brainy: Callable) -> void:
	brains += 1
	await brainy.call()
	brains -= 1

func again() -> void:
	honker.muffly = 0.0
	fightlook()
	for s in hall.get_node("snoopables").find_children("*", "Marker3D", true, false):
		s.remove_from_group("snoopable")
	hall.get_node("seats").queue_free()
	hall.get_node("tables").queue_free()
	strapmedal()
	var wall := StaticBody3D.new()
	var lumpy := CollisionShape3D.new()
	var boxy := BoxShape3D.new()
	boxy.size = Vector3(30.0, 8.0, 0.4)
	lumpy.shape = boxy
	wall.add_child(lumpy)
	add_child(wall)
	wall.global_position = Vector3(0.0, 4.0, -7.9)
	sippy.visible = false
	uzi.visible = true
	lilguy.global_position = Vector3(0.0, 0.0, 6.0)
	juicy.global_position = Vector3(0.0, 0.0, -4.0)
	gumbo.global_transform = Transform3D(Basis(), Vector3(0.0, 16.2, 16.0)).looking_at(Vector3(0.0, 0.8, 1.0))
	create_tween().tween_property(hall.blinky, "modulate:a", 0.0, 0.5)
	camok = true
	hud.mehwant = true
	if chapter == 1:
		moody = 1.0
		moodpaint = Color(1.0, 0.55, 0.3)
		lockandload()
	elif chapter == 2:
		moody = 1.0
		moodpaint = Color(0.75, 0.5, 1.0)
		exy.global_position = Vector3(7.0, 0.0, -4.5)
		juicy.global_position = Vector3(-7.0, 0.0, -4.5)
		honker.jam("fightloop")
		doubletrouble()
	else:
		juicy.queue_free()
		exy.queue_free()
		juicy = null
		exy = null
		moody = 1.0
		moodpaint = ruby
		jarona = dude("TRIPPIE REDD", "trippie", Vector3(0.0, 0.0, -4.0), 1.45)
		jarona.skinny.set_shader_parameter("paint", Color(1.0, 0.05, 0.1))
		jarona.lookat = lilguy
		speakersup(0.5)
		ragetime()

func pewyaw(from: Node3D, to: Vector3) -> float:
	var d := to - from.global_position
	return atan2(d.x, d.z)

func muzzle() -> Vector3:
	return uzi.global_transform * Vector3(0.0, 0.2, 0.75)

func bangbang(_who: Node3D, yaw: float, zippy: float, howloud := 1) -> void:
	var m := muzzle()
	brass.spit(m, yaw, zippy, gold)
	boomer.blink(m, Color(1.0, 0.75, 0.35), 3.0, 0.06)
	honker.grabbag("uzi", 4, -6.0 if howloud < 2 else -3.0)

func goto(who: Node3D, where: Vector3, zippy: float, moveo := "walk") -> bool:
	who.lookspot = where if moveo == "walk" else Vector3.INF
	var rate: float = zippy / (8.0 * who.bigness)
	var side := 1.0
	if moveo != "walk":
		var rel: Vector3 = (where - who.global_position).rotated(Vector3.UP, -who.rotation.y)
		side = 1.0 if rel.x > 0.0 else -1.0
		rate = zippy / (6.4 * who.bigness) * side
	who.doit(moveo, 0.12, rate)
	who.zoomin = true
	var ok := true
	while who.global_position.distance_to(where) > 0.2:
		await tick()
		who.global_position = who.global_position.move_toward(where, zippy * get_physics_process_delta_time())
		if pissman:
			ok = false
			break
	who.zoomin = false
	who.lookspot = Vector3.INF
	return ok

func juicebrain() -> void:
	var deck := [spray, pinwheel, ringburst, drivebys]
	var n := 0
	while not pissman:
		var moves := 2 if bosshp > 200.0 else 3
		for k in moves:
			if not await deck[n % deck.size()].call(juicy, 1.0):
				return
			n += 1
			if not await nap(0.35):
				return
		if not await reload(juicy, 3.0):
			return

func reload(who: Node3D, mississippis: float) -> bool:
	who.lookat = null
	who.doit("tired", 0.2)
	who.seestars(true)
	honker.toot("emptyclick")
	var ok := await nap(mississippis)
	who.seestars(false)
	who.lookat = lilguy
	if not ok:
		return false
	who.doit("idle", 0.15)
	honker.toot("cockit")
	return await getoffme(who, 4.2)

func getoffme(who: Node3D, reachy: float) -> bool:
	if lilguy.global_position.distance_to(who.global_position) > reachy + 2.0:
		return await nap(0.2)
	who.doit("kick", 0.1, 1.5)
	if not await nap(0.46):
		return false
	var d: Vector3 = lilguy.global_position - who.global_position
	d.y = 0.0
	if d.length() < reachy and not whip.slippery():
		honker.toot("shovey")
		ouch(who.global_position)
		lilguy.shovey = d.normalized() * 24.0
	if not await nap(0.4):
		return false
	who.doit("idle", 0.2)
	return true

func spray(who: Node3D, hard: float) -> bool:
	if not await goto(who, Vector3(randf_range(-7.0, 7.0), 0.0, randf_range(-6.0, -1.0)), 11.0):
		return false
	who.doit("blast", 0.15)
	if not await nap(randf_range(0.35, 0.55)):
		return false
	var t := 0.0
	var drip := 0.0
	var huff := randf_range(0.5, 0.9)
	var swing := randf() * TAU
	while t < 2.8:
		await tick()
		if pissman:
			return false
		var dt := get_physics_process_delta_time()
		t += dt
		huff -= dt
		if huff < -0.2:
			huff = randf_range(0.3, 0.9)
		if huff < 0.0:
			continue
		drip += dt * 17.0 * hard
		while drip >= 1.0:
			drip -= 1.0
			var yaw := pewyaw(who, lilguy.global_position) + sin(t * 3.4 + swing) * 0.4 + randf_range(-0.13, 0.13)
			if randf() < 0.22:
				yaw += randf_range(-0.55, 0.55)
			bangbang(who, yaw, randf_range(9.0, 11.8))
	who.doit("idle", 0.2)
	return true

func pinwheel(who: Node3D, hard: float) -> bool:
	if not await goto(who, Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-1.5, 1.5)), 12.0):
		return false
	who.doit("blast", 0.15)
	if not await nap(0.45):
		return false
	who.lookat = null
	for k in 9:
		var yaw := pewyaw(who, lilguy.global_position) + randf_range(-0.9, 0.9)
		var drifty := randf_range(-0.1, 0.1)
		who.lookspot = who.global_position + Vector3(sin(yaw), 0.0, cos(yaw)) * 6.0
		for i in int(randi_range(5, 11) * hard):
			bangbang(who, yaw + drifty * i + randf_range(-0.09, 0.09), randf_range(7.0, 10.5))
			if not await nap(0.045):
				who.lookspot = Vector3.INF
				who.lookat = lilguy
				return false
		if not await nap(randf_range(0.04, 0.2)):
			break
	who.lookspot = Vector3.INF
	who.lookat = lilguy
	who.doit("idle", 0.2)
	return not pissman

func ringburst(who: Node3D, hard: float) -> bool:
	if not await goto(who, Vector3(randf_range(-6.0, 6.0), 0.0, randf_range(-4.0, 2.0)), 11.0):
		return false
	who.doit("blast", 0.1)
	for k in 4:
		if not await nap(randf_range(0.28, 0.5)):
			return false
		who.lookat = null
		var from: float = who.rotation.y
		var way := 1.0 if randf() > 0.5 else -1.0
		var many := int(randi_range(20, 27) * hard)
		var long := randf_range(0.5, 0.7)
		var t := 0.0
		var drip := 0.0
		while t < long:
			await tick()
			if pissman:
				who.lookat = lilguy
				return false
			var dt := get_physics_process_delta_time()
			t += dt
			who.rotation.y = from + TAU * minf(1.0, t / long) * way
			drip += dt * many / long
			while drip >= 1.0:
				drip -= 1.0
				brass.spit(muzzle(), who.rotation.y + randf_range(-0.1, 0.1), randf_range(5.6, 7.8), gold)
				if randf() < 0.4:
					honker.grabbag("uzi", 4, -6.0)
		who.lookat = lilguy
	who.doit("idle", 0.2)
	return true

func drivebys(who: Node3D, hard: float) -> bool:
	var side := 1.0 if who.global_position.x < 0.0 else -1.0
	if not await goto(who, Vector3(-11.0 * side, 0.0, -5.8), 13.0):
		return false
	who.lookat = null
	for sweepy in 2:
		var goal := Vector3(11.0 * side, 0.0, -5.8)
		who.doit("strafe", 0.1, side * 1.5)
		who.zoomin = true
		var drip := 0.0
		while who.global_position.distance_to(goal) > 0.2:
			await tick()
			if pissman:
				who.zoomin = false
				who.lookat = lilguy
				return false
			var dt := get_physics_process_delta_time()
			who.rotation.y = lerp_angle(who.rotation.y, 0.0, 0.2)
			who.global_position = who.global_position.move_toward(goal, 9.5 * dt)
			drip += dt * 11.0 * hard
			while drip >= 1.0:
				drip -= 1.0
				bangbang(who, randf_range(-0.16, 0.16), 8.5)
				if sweepy == 1:
					brass.spit(muzzle(), pewyaw(who, lilguy.global_position), 7.0, Color(1.0, 0.25, 0.1))
		side = -side
		if not await nap(0.2):
			break
	who.zoomin = false
	who.lookat = lilguy
	who.doit("idle", 0.2)
	return not pissman

func bossowie(who: Node3D, owwie: int, yeeter: Vector3) -> void:
	if not fightin or pissman:
		return
	var ow := float(owwie) * (1.7 if who.pooped else 0.8)
	bosshp -= ow
	hud.bosshp = bosshp
	who.boingy = 1.0
	honker.grabbag("medalhit" if owwie > 11 else "bonk" if owwie > 5 else "pingy", 3, 1.0 if owwie > 5 else -2.0)
	whip.valory = minf(1.0, whip.valory + 0.045 * minf(1.0, owwie / 11.0))
	var away: Vector3 = who.global_position - yeeter
	away.y = 0.0
	if who.pooped and away.length() > 0.1:
		var to: Vector3 = who.global_position + away.normalized() * 0.25
		who.global_position = Vector3(clampf(to.x, -12.5, 12.5), who.global_position.y, clampf(to.z, -6.8, 11.0))
	var low := 0.0
	if chapter == 3:
		low = hud.bossmax * 0.1
	if chapter > 1 and not halftime and bosshp < hud.bossmax * 0.5 and bosshp > low:
		halftime = true
		dropsnack(Vector3(clampf(-lilguy.global_position.x, -9.0, 9.0), 0.0, 7.0))
	if bosshp <= low:
		pissman = true
		nextbit.call_deferred()

func smacked(where: Vector3, strong: bool) -> void:
	boomer.sparks(where, Color(1.0, 0.8, 0.5), 0.3 if strong else 0.18)
	jiggly = maxf(jiggly, 0.3 if strong else 0.08)
	if strong:
		freezy(0.06)

func freezy(howlong: float) -> void:
	if not is_inside_tree():
		return
	Engine.time_scale = 0.06
	await get_tree().create_timer(howlong, true, false, true).timeout
	Engine.time_scale = 1.0

func sweeper(where: Vector3, reachy: float, yaw: float, wide: float, everything: bool) -> void:
	var total := 0
	for p in [brass, pillz, orbz]:
		var gone: PackedVector3Array = p.sweep(where, reachy, yaw, wide)
		total += gone.size()
		for i in mini(gone.size(), 2):
			boomer.sparks(gone[i], Color(1.0, 0.8, 0.5), 0.16)
	if total > 0:
		whip.valory = minf(1.0, whip.valory + (0.0 if everything else 0.007 * total))
		honker.grabbag("pingy", 3, -5.0)
	for w in whackos:
		if w.back or w.node.global_position.distance_to(where + Vector3(0.0, 1.6, 0.0)) > reachy + 0.5:
			continue
		var d: Vector3 = w.node.global_position - where
		if absf(angle_difference(atan2(d.x, d.z), yaw)) < wide + 0.3:
			w.back = true
			w.zip = 27.0
			honker.toot("homerun")
			jiggly = maxf(jiggly, 0.25)
			freezy(0.05)

func ouch(fromwhere: Vector3) -> void:
	if not fightin or pissman or cooked or ouchwait > 0.0 or whip.slippery():
		return
	hp -= 1
	ouchwait = 1.5
	hud.flinchy = 1.0
	jiggly = 0.8
	honker.toot("owie")
	var away := lilguy.global_position - fromwhere
	away.y = 0.0
	lilguy.shovey = away.normalized() * 13.0
	for p in [brass, pillz, orbz]:
		p.sweep(lilguy.global_position, 2.6, 0.0, PI)
	if hp <= 0:
		getcooked()
	else:
		freezy(0.11)

func getcooked() -> void:
	cooked = true
	fightin = false
	pissman = true
	lilguy.wiggleok = false
	whip.hopeless = true
	whip.whipclock = -1.0
	whip.rollclock = -1.0
	whip.straighten()
	cleanup.call_deferred()
	lilguy.jigglebox.play("liedown", 0.1)
	honker.toot("cooked")
	honker.robotify(false)
	honker.muffly = 0.85
	hud.mehwant = false
	for g in get_tree().get_nodes_in_group("evildude"):
		g.doit("laugh", 0.3)
		g.seestars(false)
	Engine.time_scale = 1.0

func _physics_process(delta: float) -> void:
	ouchwait -= delta
	if whip:
		hud.guts = whip.valory
		hud.hpstick.hpgoo = maxi(hp, 0)
		menu.hpstick.chunkies = 6
		menu.hpstick.hpgoo = maxi(hp, 0)
		lilguy.meatsack.visible = ouchwait <= 0.0 or cooked or int(ouchwait * 14.0) % 2 == 0
	if not fightin:
		return
	var me := lilguy.global_position
	var tum := me + Vector3(0.0, 1.6, 0.0)
	if not pissman:
		for p in [brass, pillz, orbz]:
			var hit: int = p.poked(me, 0.26)
			if hit >= 0 and not whip.slippery():
				ouch(Vector3(p.spots[hit].x, 0.0, p.spots[hit].y))
			var lucky: int = p.closeshaves(me, 1.15)
			if lucky > 0 and ouchwait <= 0.0:
				whip.valory = minf(1.0, whip.valory + 0.005 * lucky)
		if boomer.zapped(me) and not whip.slippery():
			ouch(me + Vector3(0.0, 0.0, -1.0))
	lobs(delta, me)
	whackstuff(delta, tum)
	snacktime(delta, me)

func bigpill(crayon: Color, size: float) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var c := CapsuleMesh.new()
	c.radius = 0.42
	c.height = 1.5
	n.mesh = c
	var paint := ShaderMaterial.new()
	paint.shader = load("res://pewpew.gdshader")
	paint.set_shader_parameter("pilly", 1.0)
	paint.set_shader_parameter("paint", crayon)
	n.material_override = paint
	n.scale = Vector3.ONE * size
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n

func lob(fromhere: Vector3, tothere: Vector3, hang: float, crayon: Color, bits: int) -> void:
	tothere.x = clampf(tothere.x, -13.5, 13.5)
	tothere.z = clampf(tothere.z, -7.0, 12.0)
	tothere.y = 0.0
	boomer.uhohcircle(tothere, 2.0, hang)
	lobby.append({"node": bigpill(crayon, 1.0), "from": fromhere, "to": tothere, "t": 0.0, "hang": hang, "paint": crayon, "bits": bits, "turn": Vector3(randf_range(5.0, 11.0), randf_range(2.0, 6.0), 0.0)})

func lobs(delta: float, me: Vector3) -> void:
	for i in range(lobby.size() - 1, -1, -1):
		var l := lobby[i]
		l.t += delta
		var u: float = l.t / l.hang
		l.node.global_position = l.from.lerp(l.to, u) + Vector3(0.0, sin(u * PI) * 7.0, 0.0)
		l.node.rotation += l.turn * delta
		if u >= 1.0:
			honker.grabbag("pillpop", 3, -2.0)
			if Vector2(me.x - l.to.x, me.z - l.to.z).length() < 1.9:
				ouch(l.to)
			var off := randf() * TAU
			for k in l.bits:
				pillz.spit(l.to + Vector3(0.0, 1.0, 0.0), off + TAU * k / l.bits + randf_range(-0.35, 0.35), randf_range(3.6, 6.4), l.paint, 0.0, 0.0, 9.0, randf_range(0.85, 1.1))
			l.node.queue_free()
			lobby.remove_at(i)

func whackpill(fromhere: Vector3, crayon: Color) -> void:
	whackos.append({"node": bigpill(crayon, 1.15), "v": Vector3.ZERO, "zip": 8.5, "back": false, "t": 0.0})
	var n: Node3D = whackos[-1].node
	n.global_position = fromhere
	whackos[-1].v = (lilguy.global_position + Vector3(0.0, 1.6, 0.0) - fromhere).normalized()

func whackstuff(delta: float, tum: Vector3) -> void:
	for i in range(whackos.size() - 1, -1, -1):
		var w := whackos[i]
		w.t += delta
		var n: Node3D = w.node
		n.rotate_x(delta * 9.0)
		n.rotate_y(delta * 5.0)
		var gone: bool = w.t > 6.0
		if w.back:
			var goal := exy if is_instance_valid(exy) and exy.is_in_group("evildude") else jarona
			if goal and is_instance_valid(goal):
				var to: Vector3 = goal.global_position + Vector3(0.0, 2.0, 0.0)
				w.v = (to - n.global_position).normalized()
				if n.global_position.distance_to(to) < 1.4:
					gone = true
					honker.toot("shovey")
					var was: bool = goal.pooped
					goal.pooped = false
					bossowie(goal, 46, tum)
					goal.pooped = was
		else:
			var to := (tum - n.global_position).normalized()
			w.v = w.v.lerp(to, 1.0 - exp(-1.1 * delta)).normalized()
			if n.global_position.distance_to(tum) < 0.95 and not pissman:
				if not whip.slippery():
					ouch(n.global_position)
					gone = true
		n.global_position += w.v * w.zip * delta
		if gone or pissman:
			n.queue_free()
			whackos.remove_at(i)

func dropsnack(where: Vector3) -> void:
	var n: Node3D = load("res://juicebox.glb").instantiate()
	add_child(n)
	n.scale = Vector3.ONE * 2.2
	n.global_position = where + Vector3(0.0, 9.0, 0.0)
	snacks.append({"node": n, "spot": where, "t": 0.0})

func snacktime(delta: float, me: Vector3) -> void:
	for i in range(snacks.size() - 1, -1, -1):
		var s := snacks[i]
		s.t += delta
		var y: float = 0.42 + (8.6 - 14.0 * s.t * s.t if s.t < 0.784 else absf(sin((s.t - 0.784) * 9.0)) * 1.1 * exp(-(s.t - 0.784) * 4.5))
		s.node.global_position = Vector3(s.spot.x, y, s.spot.z)
		s.node.rotation = Vector3(PI * 0.5 * minf(1.0, s.t / 1.0), s.spot.x * 3.0 + 2.7, 0.0)
		if y < 2.5 and Vector2(me.x - s.spot.x, me.z - s.spot.z).length() < 1.5:
			hp = mini(6, hp + 2)
			honker.toot("slurp")
			honker.toot("coin", -2.0)
			s.node.queue_free()
			snacks.remove_at(i)

func cleanup() -> void:
	for p in [brass, pillz, orbz]:
		p.poofall()
	for l in lobby:
		l.node.queue_free()
	lobby.clear()
	for w in whackos:
		w.node.queue_free()
	whackos.clear()
	for n in snacks:
		n.node.queue_free()
	snacks.clear()
	boomer.hushup()

func nextbit() -> void:
	cleanup()
	jiggly = 0.4
	honker.toot("bosshit")
	freezy(0.12)
	for g in get_tree().get_nodes_in_group("evildude"):
		g.remove_from_group("evildude")
		g.seestars(false)
		g.barkclock = 0.0
		g.barky.visible = false
		g.zoomin = false
		g.lookspot = Vector3.INF
		g.lookat = lilguy
	while brains > 0:
		await tick()
	fightin = false
	hud.bosswant = false
	if chapter == 1:
		callexy()
	elif chapter == 2:
		merge()
	else:
		sewertime()

func callexy() -> void:
	chapter = 2
	lilguy.wiggleok = false
	camok = false
	juicy.doit("ouch", 0.05)
	var j: Vector3 = juicy.global_position
	var f := (Vector3(0.0, 0.0, 3.5) - j)
	f.y = 0.0
	f = f.normalized() if f.length() > 0.6 else Vector3.BACK
	var aside := j + f * 8.0
	create_tween().tween_property(lilguy, "global_position", Vector3(clampf(aside.x, -13.0, 13.0), 0.0, clampf(aside.z, -6.5, 12.0)), 0.5)
	lilguy.jigglebox.play("idle", 0.2)
	camswing(j + f * 4.6 + Vector3(0.0, 3.3, 0.0), j + Vector3(0.0, 3.0, 0.0), 0.9)
	await doze(0.9)
	juicy.lookat = lilguy
	juicy.doit("tired", 0.2)
	setmood(1.0, Color(0.55, 0.75, 1.0), 1.5)
	await doze(0.8)
	var sidey := 1.0 if j.x < 0.0 else -1.0
	var land := Vector3(6.4 * sidey, 0.0, -3.1)
	exy.visible = true
	exy.global_position = Vector3(15.5 * sidey, 0.0, -5.6)
	exy.lookat = null
	exy.lookspot = land
	exy.rotation.y = -PI * 0.5 * sidey
	exy.doit("walk", 0.0)
	exy.zoomin = true
	wobblycam = 1.0
	shot(land + Vector3(-3.4 * sidey, 2.6, 4.6), land + Vector3(-3.0 * sidey, 2.7, 4.2), land + Vector3(4.5 * sidey, 2.0, -1.5), land + Vector3(0.2 * sidey, 2.6, 0.0), 1.2)
	var jog := create_tween()
	jog.tween_property(exy, "global_position", land, 1.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	await jog.finished
	exy.zoomin = false
	exy.lookspot = j
	exy.doit("idle", 0.25)
	await doze(0.45)
	await saywhat("XXXTENTACION", "bro you suck", 1.2)
	shutup()
	wobblycam = 0.0
	doubletrouble()

func doubletrouble() -> void:
	chapter = 2
	exy.visible = true
	for g in [juicy, exy]:
		g.lookspot = Vector3.INF
		g.lookat = lilguy
		g.doit("idle", 0.2)
	camok = true
	lilguy.wiggleok = true
	dropsnack(Vector3(clampf(lilguy.global_position.x - 2.9, -9.0, 9.0), 0.0, 8.0))
	hud.titlecard("JUICEWRLD & XXXTENTACION", "", Color(0.2, 0.6, 1.0), 1.7)
	honker.toot("medalget")
	startround([juicy, exy], "JUICEWRLD & XXXTENTACION", 700.0)
	await doze(1.3)
	think(duobrain)

func duobrain() -> void:
	var n := 0
	var jdeck := [spray, ringburst, drivebys]
	var xdeck := [pitcher, pillrain, pitcher]
	while not pissman:
		for k in 2:
			think(quietly.bind(jdeck[n % jdeck.size()], juicy, 0.62))
			if not await xdeck[n % xdeck.size()].call(exy):
				return
			n += 1
			while brains > 1:
				await tick()
			if not await nap(0.3):
				return
		think(quietly.bind(nappy, juicy, 0.0))
		if not await reload(exy, 3.2):
			return
		while brains > 1:
			await tick()

func quietly(what: Callable, who: Node3D, hard: float) -> void:
	if what == nappy:
		await nappy(who)
	else:
		await what.call(who, hard)

func nappy(who: Node3D) -> void:
	await reload(who, 3.0)

func pitcher(who: Node3D) -> bool:
	if not await goto(who, Vector3(randf_range(-9.0, 9.0), 0.0, randf_range(-5.5, 0.0)), 12.0):
		return false
	for k in 4:
		who.doit("chuck", 0.08, 1.05)
		if not await nap(0.43):
			return false
		var hand: Vector3 = who.boneat("hand.R")
		honker.grabbag("throwy", 2)
		whackpill(hand, pillpaints.pick_random())
		var yaw := pewyaw(who, lilguy.global_position)
		for i in randi_range(4, 7):
			pillz.spit(hand, yaw + randf_range(-0.65, 0.65), randf_range(6.2, 9.6), pillpaints.pick_random())
		if not await nap(0.62):
			return false
	who.doit("idle", 0.2)
	return true

func pillrain(who: Node3D) -> bool:
	if not await goto(who, Vector3(randf_range(-6.0, 6.0), 0.0, -5.6), 12.0):
		return false
	for k in 3:
		who.doit("scoop", 0.1)
		if not await nap(0.6):
			return false
		honker.grabbag("throwy", 2)
		var me := lilguy.global_position
		for i in 6:
			var where := me if i == 0 else me + Vector3(randf_range(-8.0, 8.0), 0.0, randf_range(-6.0, 6.0))
			lob(who.boneat("hand.L" if i % 2 == 0 else "hand.R"), where, randf_range(1.05, 1.5), pillpaints.pick_random(), 8)
		if not await nap(1.05):
			return false
	who.doit("idle", 0.2)
	return true

func merge() -> void:
	lilguy.wiggleok = false
	camok = false
	honker.unjam(1.2)
	for g in [juicy, exy]:
		g.lookat = null
	create_tween().tween_property(lilguy, "global_position", Vector3(0.0, 0.0, 10.6), 0.5)
	hall.spinto(PI)
	lilguy.jigglebox.play("idle", 0.2)
	exy.global_position = Vector3(8.5, 0.0, -3.0)
	juicy.global_position = Vector3(-8.0, 0.0, -1.4)
	juicy.lookspot = exy.global_position
	juicy.rotation.y = PI * 0.5
	exy.lookspot = Vector3(6.0, 0.0, 9.0)
	juicy.doit("idle", 0.1)
	exy.doit("tired", 0.2)
	wobblycam = 1.0
	var squint := gumbo.fov
	gumbo.fov = squint * 0.6
	shot(Vector3(-12.6, 3.5, 1.5), Vector3(-12.4, 3.5, 1.3), Vector3(2.0, 2.2, -2.2), Vector3(2.4, 2.2, -2.3), 3.5)
	await doze(0.8)
	await saywhat("Juice WRLD", "yo X. you good", 1.0)
	hall.thinkbubble.hide()
	gumbo.fov = squint
	exy.doit("meltdown", 0.2)
	honker.toot("evilup")
	setmood(1.0, Color(1.0, 0.05, 0.08), 2.4)
	shot(Vector3(6.3, 2.7, 1.8), Vector3(6.6, 2.6, 1.3), Vector3(8.4, 2.2, -3.0), Vector3(8.5, 2.5, -3.0), 3.2)
	await doze(1.8)
	honker.toot("evilroar")
	await doze(1.15)
	exy.doit("evil", 0.15)
	jarona = dude("TRIPPIE REDD", "trippie", Vector3(0.0, 0.0, -30.0), 1.45)
	jarona.skinny.set_shader_parameter("paint", Color(1.0, 0.05, 0.1))
	jarona.visible = false
	await doze(0.8)
	exy.lookspot = juicy.global_position
	await doze(0.35)
	setmood(0.45, Color(1.0, 0.25, 0.18), 0.5)
	exy.doit("sprint", 0.12, 1.08)
	exy.zoomin = true
	zorp.kill()
	var zoomies := create_tween()
	zoomies.tween_method(dashy, 0.0, 0.955, 0.955)
	await zoomies.finished
	var oof: Vector3 = (juicy.global_position + exy.global_position) * 0.5
	honker.toot("mergeslam")
	juicy.queue_free()
	exy.queue_free()
	juicy = null
	exy = null
	jarona.global_position = oof
	jarona.rotation.y = -PI * 0.36
	jarona.visible = true
	jarona.doit("ouch", 0.0, 0.8)
	var skid := create_tween()
	skid.tween_property(jarona, "global_position", oof + Vector3(-2.1, 0.0, 0.5), 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	shot(gumbo.global_position, gumbo.global_position + Vector3(-0.5, 0.2, -0.4), oof + Vector3(0.0, 2.4, 0.0), oof + Vector3(-2.0, 2.9, 0.4), 0.8)
	await doze(0.62)
	jarona.doit("tired", 0.3)
	await doze(1.5)
	chapter = 3
	jarona.doit("idle", 0.35)
	shot(oof + Vector3(0.2, 2.7, 8.0), oof + Vector3(-0.2, 2.8, 7.4), oof + Vector3(-1.7, 2.9, 0.5), oof + Vector3(-1.8, 3.0, 0.5), 2.2)
	await doze(0.5)
	setmood(1.0, Color(1.0, 0.05, 0.08), 1.2)
	jarona.lookat = lilguy
	await doze(0.9)
	await speakershow()
	wobblycam = 0.0
	ragetime()

func dashy(t: float) -> void:
	var xgone := 14.0 * (t * t / 0.9 if t < 0.45 else t - 0.225)
	var late := maxf(0.0, t - 0.27)
	if late > 0.0 and not juicy.zoomin:
		juicy.zoomin = true
		juicy.lookspot = Vector3.INF
		juicy.doit("sprint", 0.14, 0.94)
	var jgone := 12.5 * (late * late / 0.9 if late < 0.45 else late - 0.225)
	exy.global_position = Vector3(8.5 - xgone, 0.0, lerpf(-3.0, -2.0, smoothstep(0.0, 0.9, t)))
	juicy.global_position = Vector3(-8.0 + jgone, 0.0, lerpf(-1.4, -2.0, smoothstep(0.3, 0.95, t)))
	exy.lookspot = juicy.global_position
	var peek := maxf(0.0, t - 0.09)
	var lookx := lerpf(7.4, -1.6, smoothstep(0.05, 0.85, peek))
	gumbo.global_transform = Transform3D(Basis(), Vector3(1.3 - t * 0.9, 2.3, 6.4)).looking_at(Vector3(lookx, 2.2, -2.2))

func speakershow() -> void:
	jarona.doit("summon", 0.2)
	honker.toot("speakerup")
	await doze(0.75)
	shot(Vector3(0.0, 4.0, 11.5), Vector3(0.0, 6.5, 14.0), Vector3(0.0, 3.0, -4.0), Vector3(0.0, 3.6, -5.0), 2.6)
	lilguy.visible = false
	speakersup(1.7)
	await doze(1.9)
	lilguy.visible = true

func speakersup(mississippis: float) -> void:
	for l in [[Vector3(-34.0, 28.0, 0.0), Color(1.0, 0.95, 0.88), 1.05], [Vector3(-12.0, -52.0, 0.0), Color(1.0, 0.45, 0.35), 0.6]]:
		var shiny := DirectionalLight3D.new()
		shiny.light_volumetric_fog_energy = 0.0
		shiny.light_cull_mask = 4
		shiny.light_color = l[1]
		shiny.light_energy = 0.0
		shiny.rotation_degrees = l[0]
		shiny.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		add_child(shiny)
		create_tween().tween_property(shiny, "light_energy", l[2], mississippis)
	for s in [[Vector3(-11.0, 0.0, -5.6), 1.5, 0.55], [Vector3(11.0, 0.0, -5.6), 1.5, -0.55], [Vector3(-4.6, 1.7, -9.0), 1.15, 0.12], [Vector3(4.6, 1.7, -9.0), 1.15, -0.12]]:
		var n: Node3D = load("res://speaker.glb").instantiate()
		add_child(n)
		for blob in n.find_children("*", "MeshInstance3D", true, false):
			blob.layers = 5
		n.rotation.y = s[2]
		n.scale = Vector3.ONE * s[1]
		n.global_position = s[0] - Vector3(0.0, 9.0, 0.0)
		var up := create_tween()
		up.tween_property(n, "global_position", s[0], mississippis).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		up.parallel().tween_callback(boomer.smoke.bind(Vector3(s[0].x, 0.4, s[0].z + 1.5), 2.4)).set_delay(mississippis * 0.3)
		up.tween_callback(func() -> void: jiggly = 1.0)
		var big: Node3D = n.find_child("conebig", true, false)
		var a: Node3D = n.find_child("conea", true, false)
		speakies.append({"node": n, "big": big, "a": a, "b": n.find_child("coneb", true, false), "bigz": big.position.z, "smallz": a.position.z, "size": s[1], "spot": s[0]})
		if absf(s[0].x) > 8.0:
			var bod := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = Vector3(4.9, 8.0, 3.2)
			cs.shape = sh
			bod.add_child(cs)
			add_child(bod)
			bod.global_position = s[0] + Vector3(0.0, 4.0, 0.0)
			bod.rotation.y = s[2]

func ragetime() -> void:
	chapter = 3
	hall.get_node("lights/discoball")
	camok = true
	lilguy.wiggleok = true
	honker.muffly = 0.0
	honker.unjam(0.02)
	honker.jam("missrage" if honker.ragefile() != "" else "ragebeat", -6.0)
	honker.robotify(true)
	setmood(1.0, ruby, 0.4)
	dropsnack(Vector3(clampf(lilguy.global_position.x + 3.4, -9.0, 9.0), 0.0, 8.5))
	hud.titlecard("TRIPPIE REDD", "", ruby, 1.8)
	jarona.lookspot = Vector3.INF
	jarona.lookat = lilguy
	jarona.doit("perform", 0.25)
	startround([jarona], "TRIPPIE REDD", 850.0)
	await doze(1.6)
	think(tripbrain)

func beaty(howmany: float) -> bool:
	var was := floorf(honker.beatpos() / howmany)
	var t := 0.0
	while floorf(honker.beatpos() / howmany) == was and t < howmany * honker.beatlong() + 0.1:
		await tick()
		t += get_physics_process_delta_time()
		if pissman:
			return false
	return true

func angry() -> bool:
	return bosshp < hud.bossmax * 0.5

func tripbrain() -> void:
	var deck := [slinger, lasers, hopper, flower, subwoofer, hopper]
	var n := 0
	while not pissman:
		if not await deck[n % deck.size()].call():
			return
		n += 1
		if not await beaty(2.0):
			return

func slinger() -> bool:
	if not await goto(jarona, Vector3(randf_range(-6.0, 6.0), 0.0, randf_range(-4.5, 1.0)), 13.0):
		return false
	if not await beaty(4.0):
		return false
	for k in 8:
		jarona.doit("sling", 0.06, 1.15)
		if not await beaty(1.0):
			return false
		var yaw := pewyaw(jarona, lilguy.global_position)
		var many := 9 if not angry() else 11
		var hand: Vector3 = jarona.boneat("hand.R")
		for i in many:
			var s := (float(i) - float(many - 1) * 0.5) * 0.17 + (0.085 if k % 2 == 1 else 0.0)
			orbz.spit(hand, yaw + s + randf_range(-0.09, 0.09), randf_range(7.2, 9.6), Color.WHITE, randf_range(-0.22, 0.22))
		honker.toot("orbshot", -2.0, honker.doot([0, 1, 6, 7][k % 4]))
		if not await beaty(1.0):
			return false
	return await swagger(2.2)

func swagger(mississippis: float) -> bool:
	jarona.doit("perform", 0.25)
	return await nap(mississippis * 0.5)

func lasers() -> bool:
	if not await goto(jarona, Vector3(0.0, 0.0, -5.2), 14.0):
		return false
	jarona.doit("perform", 0.2)
	if not await beaty(4.0):
		return false
	var lanes := 7
	var wide := 28.0 / lanes
	var safe := clampi(int((lilguy.global_position.x + 14.0) / wide), 0, lanes - 1)
	for k in (4 if not angry() else 5):
		safe = clampi(safe + [-2, -1, 1, 2].pick_random(), 0, lanes - 1)
		var sideways := k % 2 == 1
		if sideways:
			var rows := 5
			var keep := clampi(roundi((lilguy.global_position.z + 5.4) / 4.1) + [-1, 1].pick_random(), 0, rows - 1)
			for i in rows:
				if i != keep:
					boomer.uhohlane(Vector3(0.0, 0.0, -5.4 + i * 4.1), PI * 0.5, 3.7, 29.0, honker.beatlong() * 4.0, 0.45)
		else:
			for i in lanes:
				if i != safe:
					boomer.uhohlane(Vector3(-14.0 + wide * (i + 0.5), 0.0, 2.6), 0.0, wide * 0.92, 21.0, honker.beatlong() * 4.0, 0.45)
		honker.toot("warny", -3.0)
		if not await beaty(4.0):
			return false
		honker.toot("lazer")
		jiggly = maxf(jiggly, 0.5)
		if angry():
			var off := randf() * TAU
			for i in 12:
				orbz.spit(jarona.global_position + Vector3(0.0, 3.0, 0.0), off + TAU * i / 12.0 + randf_range(-0.22, 0.22), randf_range(4.8, 7.0), Color.WHITE)
		if not await beaty(1.0):
			return false
	return true

func hopper() -> bool:
	for k in (3 if not angry() else 4):
		jarona.doit("hopslam", 0.08, 1.1)
		if not await nap(0.36):
			return false
		var from: Vector3 = jarona.global_position
		var to := lilguy.global_position + lilguy.velocity * 0.18
		to = Vector3(clampf(to.x, -12.0, 12.0), 0.0, clampf(to.z, -5.0, 11.0))
		boomer.uhohcircle(to, 3.4, 0.6)
		honker.toot("hoppy", 2.0, 0.6)
		var t := 0.0
		while t < 0.6:
			await tick()
			t += get_physics_process_delta_time()
			jarona.global_position = from.lerp(to, smoothstep(0.0, 1.0, t / 0.6))
			if pissman:
				jarona.global_position.y = 0.0
				return false
		honker.toot("slammy")
		jiggly = 0.6
		boomer.shocky(to, 10.5, 24.0)
		if Vector2(lilguy.global_position.x - to.x, lilguy.global_position.z - to.z).length() < 3.1:
			ouch(to)
		var off := randf() * TAU
		var many := 14 if not angry() else 20
		for i in many:
			orbz.spit(to + Vector3(0.0, 1.0, 0.0), off + TAU * i / many + randf_range(-0.2, 0.2), randf_range(4.6, 6.8), Color.WHITE)
		if not await nap(0.75):
			return false
	jarona.lookat = null
	jarona.doit("tired", 0.2)
	jarona.seestars(true)
	var ok := await nap(3.4)
	jarona.seestars(false)
	jarona.lookat = lilguy
	if not ok:
		return false
	return await getoffme(jarona, 4.8)

func flower() -> bool:
	if not await goto(jarona, Vector3(randf_range(-3.0, 3.0), 0.0, randf_range(-1.0, 1.5)), 13.0):
		return false
	var t := 0.0
	var drip := 0.0
	var flick := 0.0
	var lefty := false
	while t < 4.2:
		await tick()
		if pissman:
			return false
		var dt := get_physics_process_delta_time()
		t += dt
		flick -= dt
		if flick <= 0.0:
			flick = randf_range(0.4, 0.55)
			jarona.doit("sling", 0.08, 1.5)
		drip += dt * (19.0 if not angry() else 24.0)
		while drip >= 1.0:
			drip -= 1.0
			lefty = not lefty
			var way := -1.0 if lefty else 1.0
			orbz.spit(jarona.boneat("hand.L" if lefty else "hand.R"), pewyaw(jarona, lilguy.global_position) + way * randf_range(0.0, 1.0), randf_range(5.0, 8.4), Color.WHITE, way * randf_range(-0.1, 0.45), 0.0, 7.0)
			if randf() < 0.45:
				honker.toot("orbshot", -9.0, honker.doot([0, 1, 6, 7, 12].pick_random()))
	return true

func subwoofer() -> bool:
	if not await goto(jarona, Vector3(0.0, 0.0, -5.4), 14.0):
		return false
	jarona.doit("perform", 0.2)
	if not await beaty(4.0):
		return false
	for k in 5:
		var s: Dictionary = speakies[k % 2]
		var where: Vector3 = s.spot + Vector3(0.0, 0.0, 1.5)
		boomer.shocky(where, 11.5, 31.0)
		honker.toot("subby")
		jiggly = maxf(jiggly, 0.5)
		var yaw := atan2(lilguy.global_position.x - where.x, lilguy.global_position.z - where.z)
		for i in 5:
			orbz.spit(where + Vector3(0.0, 2.5, 0.0), yaw + randf_range(-0.6, 0.6), randf_range(6.0, 8.6), Color.WHITE)
		if not await beaty(4.0 if not angry() else 3.0):
			return false
	return true

func sewertime() -> void:
	lilguy.wiggleok = false
	camok = false
	jarona.doit("ouch", 0.05)
	whip.whipclock = -1.0
	whip.rollclock = -1.0
	whip.straighten()
	lilguy.jigglebox.play("idle", 0.2)
	create_tween().tween_property(jarona, "global_position", Vector3(0.0, 0.0, -3.5), 0.5)
	create_tween().tween_property(lilguy, "global_position", Vector3(0.0, 0.0, 4.5), 0.6)
	hall.spinto(PI)
	shot(Vector3(-2.4, 3.6, 2.6), Vector3(-1.6, 3.4, 1.6), Vector3(0.0, 3.6, -3.5), Vector3(0.0, 4.0, -3.5), 3.0)
	await doze(0.8)
	jarona.doit("tired", 0.2)
	await doze(1.3)
	jarona.doit("idle", 0.3)
	await doze(0.4)
	shot(Vector3(4.6, 1.5, 4.4), Vector3(4.0, 1.2, 3.4), Vector3(0.0, 3.2, -3.5), Vector3(0.0, 2.5, -3.4), 1.5)
	jarona.doit("floorstomp", 0.15)
	await doze(1.2)
	honker.toot("stompy")
	honker.robotify(false)
	jiggly = 1.0
	freezy(0.16)
	boomer.smoke(Vector3(-0.4, 0.3, -2.7), 2.2)
	tileup()
	create_tween().tween_property(honker, "muffly", 1.0, 2.6)
	await doze(0.45)
	shot(Vector3(0.0, 4.4, -0.6), Vector3(0.0, 5.4, 0.4), Vector3(0.0, 2.0, 4.5), Vector3(0.0, 1.0, 4.5), 1.5)
	honker.toot("floorcrack")
	await doze(0.55)
	await doze(0.4)
	tileclock = 0.0
	honker.toot("falling")
	hall.get_node("room/floor").use_collision = false
	var t := 0.0
	var dropzip := 0.0
	whip.hopeless = true
	whip.armwiggle.oomph = 1.0
	shot(Vector3(0.0, 8.5, 5.4), Vector3(0.0, 5.0, 5.0), Vector3(0.0, 0.0, 4.4), Vector3(0.0, -14.0, 4.4), 2.0)
	while t < 2.1:
		await tick()
		var dt := get_physics_process_delta_time()
		t += dt
		if t > 0.18:
			dropzip += 24.0 * dt
			lilguy.global_position.y -= dropzip * dt
			lilguy.meatsack.rotation.x = -t * 0.9
		whip.armwiggle.posey = {"upperarm.L": Vector3(-120.0 + sin(t * 21.0) * 50.0, -50.0, 0.0), "upperarm.R": Vector3(-120.0 + sin(t * 23.0 + 2.0) * 50.0, 50.0, 0.0), "forearm.L": Vector3(-30.0, 0.0, 0.0), "forearm.R": Vector3(-30.0, 0.0, 0.0), "thigh.L": Vector3(-40.0 + sin(t * 19.0) * 40.0, 0.0, 0.0), "thigh.R": Vector3(-40.0 - sin(t * 19.0) * 40.0, 0.0, 0.0), "shin.L": Vector3(50.0, 0.0, 0.0), "shin.R": Vector3(50.0, 0.0, 0.0)}
		if t > 1.35:
			hall.blinky.color = Color.BLACK
			hall.blinky.modulate.a = clampf((t - 1.35) / 0.6, 0.0, 1.0)
	get_tree().remove_meta("ruckusphase")
	get_tree().set_meta("whereto", "res://sewer.tscn")
	get_tree().set_meta("lazyness", 14.4)
	get_tree().change_scene_to_file("res://loading.tscn")

func tileup() -> void:
	var flooring: CSGBox3D = hall.get_node("room/floor")
	var rug: ShaderMaterial = flooring.material.duplicate()
	var recipe := Shader.new()
	recipe.code = rug.shader.code.replace("localpos = VERTEX;", "localpos = VERTEX + INSTANCE_CUSTOM.xyz;")
	rug.shader = recipe
	tilez = MultiMeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = Vector3(1.5, 0.5, 1.5)
	slab.material = rug
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = slab
	mm.instance_count = 24 * 18
	var hit := Vector3(0.0, 0.0, 1.5)
	for i in mm.instance_count:
		var spot := Vector3(-17.25 + 1.5 * (i % 24), -0.25, -13.25 + 1.5 * floorf(i / 24.0))
		mm.set_instance_transform(i, Transform3D(Basis(), spot))
		mm.set_instance_custom_data(i, Color(spot.x, 0.0, spot.z + 0.5, 0.0))
		var far := Vector2(spot.x - hit.x, spot.z - hit.z).length()
		tilefall.append({"spot": spot, "wait": maxf(0.0, far - 2.0) * 0.13 + randf() * 0.1, "stays": far > 8.2, "v": 0.0, "axis": Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized(), "spin": randf_range(0.5, 3.0), "ang": 0.0, "wobble": randf_range(-0.07, 0.07) * clampf(1.4 - far * 0.12, 0.0, 1.0), "sink": randf_range(0.0, 0.2) * clampf(1.2 - far * 0.12, 0.0, 1.0)})
	tilez.multimesh = mm
	add_child(tilez)
	for f in tilefall.size():
		var o := tilefall[f]
		mm.set_instance_transform(f, Transform3D(Basis(o.axis, o.wobble), o.spot - Vector3(0.0, o.sink, 0.0)))
	flooring.visible = false
	var pit := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = 10.5
	tube.bottom_radius = 7.0
	tube.height = 60.0
	tube.cap_top = false
	tube.flip_faces = true
	pit.mesh = tube
	var brick := StandardMaterial3D.new()
	brick.albedo_color = Color(0.1, 0.13, 0.09)
	brick.emission_enabled = true
	brick.emission = Color(0.02, 0.07, 0.02)
	pit.material_override = brick
	add_child(pit)
	pit.global_position = Vector3(hit.x, -30.6, hit.z)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.4, 1.0, 0.35)
	glow.light_energy = 6.0
	glow.omni_range = 26.0
	add_child(glow)
	glow.global_position = Vector3(hit.x, -16.0, hit.z)

func tiledrop(delta: float) -> void:
	if tileclock < 0.0:
		return
	tileclock += delta
	for i in tilefall.size():
		var o := tilefall[i]
		if o.stays or tileclock < o.wait:
			continue
		o.v += 26.0 * delta
		o.spot.y -= o.v * delta
		o.ang += o.spin * delta
		tilez.multimesh.set_instance_transform(i, Transform3D(Basis(o.axis, o.wobble + o.ang), o.spot))
