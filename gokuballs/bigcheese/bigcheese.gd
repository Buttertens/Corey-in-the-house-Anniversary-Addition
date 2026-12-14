extends Node3D

signal nevermind

@export_group("Models (drag scenes in; placeholders show if empty)")
@export var burj_model: PackedScene
@export var wolf_model: PackedScene
@export var kitten_model: PackedScene
@export var chocolate_model: PackedScene
## Hands-only wolf used for the crush attack
@export var hand_model: PackedScene
@export var hand_scale := 16.0
@export var hand_tip_radius := 1.3

@export_group("Animation names (logical name -> name in your model)")
@export var burj_anims := {"idle": "idle", "walk": "strut", "slam": "kick", "throw": "wave", "tired": "sitting", "sad": "sitting", "chocolate": "perform", "howl": "perform", "grab": "kick", "lying": "lying", "crush": "kick", "yell": "wave", "aura": "perform"}
@export var wolf_anims := {"idle": "idle", "walk": "walk", "slam": "crush", "throw": "throw", "tired": "tired", "howl": "howl", "lying": "tired", "crush": "crush", "pounce": "pounce", "aura": "howl"}
@export var kitten_anims := {"idle": "idle", "walk": "walk", "yell": "jump", "pet": "idle", "dash": "run", "throw": "jump", "dead": "dead"}

@export_group("Fight")
@export var cheese_hp := 700.0
@export var wolf_hp := 600.0
@export var player_hp := 6
@export var kitten_count := 6
@export var kitten_hp := 50.0
@export var kitten_heal_per_sec := 14.0
## Kittens can heal him up to this fraction of the bar
@export var kitten_heal_cap := 0.62
@export var platform_height := 1.6
@export var burj_height := 8.0
@export var wolf_height := 6.5
@export var kitten_height := 2.2
@export var hit_fee := 120.0
@export var commission := 30.0
@export var arena_min := Vector2(-14.0, -7.0)
@export var arena_max := Vector2(14.0, 12.0)
@export var wolf_title := "THE WEREWOLF OF WALLSTREET"
@export var cheese_title := "THE BIG CHEESE"

@export_group("Dialogue (Speaker|Line)")
@export var intro_a: PackedStringArray = [
	"The Big Cheese|Ah, you're nearing the top floor. Well I won’t let you go any further. Toymaker is offering me a 90% bond of the entire world, I can’t let that slip.",
	"Corey|Out of the way, I don’t want to hurt you.",
	"The Big Cheese|That’s the thing, you should.",
]
@export var intro_b: PackedStringArray = [
	"The Big Cheese|I’m the toymakers #1 financier, and not only that, I’m the alpha around here.",
	"The Big Cheese|Oh, and I opened a little portfolio for you. Try not to go broke.",
]
@export var sad_lines: PackedStringArray = [
	"The Big Cheese|...I can't do this. Nobody understands the pressure I'm under.",
	"The Big Cheese|Kittens... come here. Daddy needs a little help.",
]
@export var mirror_a: PackedStringArray = [
	"The Big Cheese|I wish I could be who I really am, a Sigma wolf, I don’t need my kittens or to be loyal like a dog to the Toymaker",
]
@export var mirror_b: PackedStringArray = ["The Big Cheese|You know what, I am Sigma"]
@export var mirror_c: PackedStringArray = ["The Big Cheese|Man I love cheese"]
@export var ending_lines: PackedStringArray = [
	"The Big Cheese|You know what, I've been lying to myself.",
	"The Big Cheese|I’m not the alpha, I’m just another beta being manipulated like a pawn.",
	"The Big Cheese|I wish you luck Cory, you’re a real Sigma male.",
]
@export var cheesy_lines: PackedStringArray = ["Time to cut the cheese!", "You're about to get grated!", "Don't be so Brie-ve now!", "This is gonna be gouda!"]
@export var yell_lines: PackedStringArray = ["SELL SELL SELL!", "BUY THE DIP!", "WHERE'S MY BONUS?!", "CIRCLE BACK!", "PER MY LAST EMAIL!"]
@export var voices := {"Corey": "yapcorey", "The Big Cheese": "yapex", "Kitten": "yaptrip"}
@export var tails := {"Corey": 0.2, "The Big Cheese": 0.7}

@export_group("Sound names (honker names; add new files in honker)")
@export var fight_music := "fightloop"
@export var wolf_music := "ragebeat"
@export var sfx_howl := "evilroar"
@export var sfx_crunch := "slurp"
@export var sfx_warn := "warny"
@export var sfx_yell := "orbshot"
@export var sfx_slam := "slammy"
@export var sfx_crush := "stompy"
@export var sfx_stock_up := "coin"
@export var sfx_stock_down := "emptyclick"

@export_group("Next")
@export_file("*.tscn") var next_scene := ""
@export var load_screen := "res://loading.tscn"

const SIGMA := Color(0.55, 0.7, 1.0)

var chapter := 0
var skippin := false
var lilguy
var gumbo: Camera3D
var whip
var hud: Control
var boomer: Node3D
var stocks: Control
var postfx: ShaderMaterial
var vibe: Environment
var boss
var kittens: Array = []
var brass
var pillz
var orbz
var bosshp := 0.0
var hp := 6
var fightin := false
var pissman := false
var cooked := false
var camok := false
var brains := 0
var ouchwait := 0.0
var jiggly := 0.0
var squonk := 0.0
var pooky := 0.0
var skipnow := false
var lobby: Array[Dictionary] = []
var fingers: Array[Dictionary] = []
var shota := Vector3.ZERO
var shotb := Vector3.ZERO
var looka := Vector3.ZERO
var lookb := Vector3.ZERO
var zorp: Tween
var moody := 0.0
var moodpaint := SIGMA
var bulbs: Array[Light3D] = []
var bulbjuice: Array[float] = []
var bulbpaint: Array[Color] = []
var thinkbubble: Control
var mumbles: Label
var clackity: Tween
var yapvoice := "yapcorey"
var yaptune: Array[int] = []
var platform: Node3D
var cubicles: Array[Node3D] = []
var heldcash := 0.0

func _ready() -> void:
	lilguy = $cory
	gumbo = $camera
	chapter = get_tree().get_meta("cheesephase", 0)
	skippin = chapter > 0
	postfx = $post/screen.material
	vibe = $worldenvironment.environment
	stocks = $hudlayer/stocks
	platform = $platform
	for c in $cubicles.get_children():
		cubicles.append(c)
	for l in $lights.get_children() + [$sun]:
		bulbs.append(l)
		bulbjuice.append(l.light_energy)
		bulbpaint.append(l.light_color)
	boomer = Node3D.new()
	boomer.set_script(load("res://fwoosh.gd"))
	add_child(boomer)
	brass = pool(load("res://pewpew.gd").bulletshape(0.2, 0.76), false, 0.17, 0.0)
	brass.makereal()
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
	thinkbubble = $flash/dreambox
	mumbles = $flash/dreambox/words
	thinkbubble.hide()
	yaptune = honker.doremi
	hp = player_hp
	setup_mirror()
	boss = dude("The Big Cheese", burj_model, "cheese", 1.0, burj_anims, burj_height)
	boss.raise = platform_height
	boss.tubby = 2.6
	boss.global_position = Vector3(0.0, 0.0, -5.0)
	boss.lookat = lilguy
	for i in cubicles.size():
		var k := dude("Kitten", kitten_model, "kitten", 1.0, kitten_anims, kitten_height)
		k.global_position = cubicles[i].get_node("Seat").global_position
		k.rotation.y = cubicles[i].rotation.y
		k.doit("idle", 0.0)
		kittens.append(k)
	for k in kittens:
		k.hp = kitten_hp
	if not skippin:
		intro.call_deferred()
	else:
		resume.call_deferred()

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

func dude(who: String, scene: PackedScene, what: String, size: float, anims: Dictionary, theight := 0.0) -> Node3D:
	var d := Node3D.new()
	d.set_script(load("res://bigcheese/cheesedude.gd"))
	add_child(d)
	d.bossguy = self
	d.hatch(who, scene, size, what, anims, theight)
	return d

# ---------------------------------------------------------------- timing helpers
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

# ---------------------------------------------------------------- dialogue (same bubble as the rest of the game)
func blabber(whatsay: String) -> void:
	mumbles.text = whatsay
	mumbles.visible_characters = 0
	thinkbubble.visible = true
	thinkbubble.modulate.a = 1.0
	thinkbubble.pivot_offset = thinkbubble.size * 0.5
	thinkbubble.scale = Vector2(0.3, 0.3)
	honker.toot("bubble")
	create_tween().tween_property(thinkbubble, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	clackity = create_tween()
	clackity.tween_property(mumbles, "visible_characters", whatsay.length(), maxf(0.6, whatsay.length() * 0.045))
	await clackity.finished

func saywhat(who: String, line: String, howlong := 1.5) -> void:
	var name2: Label = thinkbubble.get_node("namelabel")
	name2.text = who
	thinkbubble.tailside = tails.get(who, 0.5)
	yapvoice = voices.get(who, "yapcorey")
	yaptune = honker.doremi if who in ["Corey", "Kitten"] else honker.grumbly
	await blabber(line)
	skipnow = false
	var t := 0.0
	while t < howlong and not skipnow:
		await tick()
		t += get_physics_process_delta_time()
	skipnow = false

func say_lines(lines: PackedStringArray, howlong := 1.5) -> void:
	for l in lines:
		var bits := l.split("|")
		await saywhat(bits[0], bits[-1], howlong)
	shutup()

func shutup() -> void:
	honker.toot("bubblebye")
	var byebye := create_tween()
	byebye.tween_property(thinkbubble, "modulate:a", 0.0, 0.25)
	byebye.tween_callback(thinkbubble.hide)

func mash(keyo: int) -> void:
	if cooked:
		if pooky > 0.9 and keyo in [KEY_7, KEY_SPACE, KEY_ENTER]:
			pooky = -999.0
			honker.toot("clicky")
			get_tree().set_meta("cheesephase", chapter)
			get_tree().reload_current_scene()
		return
	if keyo in [KEY_7, KEY_SPACE, KEY_ENTER]:
		if clackity and clackity.is_running():
			clackity.custom_step(100.0)
		else:
			skipnow = true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		mash(event.physical_keycode)

# ---------------------------------------------------------------- camera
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

func fightcam(delta: float) -> void:
	var mid := Vector3.ZERO
	var n := 0
	for g in get_tree().get_nodes_in_group("evildude"):
		mid += g.global_position
		n += 1
	var me: Vector3 = lilguy.global_position
	var focus := me if n == 0 else me.lerp(mid / n, 0.42)
	var want := Vector3(focus.x * 0.66, 14.8, clampf(focus.z + 11.6, 9.0, 16.2))
	var look := Vector3(focus.x * 0.8, 0.8, minf(focus.z - 0.6, 4.6))
	var t := Transform3D(Basis(), want).looking_at(look)
	var k := 1.0 - exp(-4.5 * delta)
	gumbo.global_transform = Transform3D(gumbo.global_basis.slerp(t.basis, k), gumbo.global_position.lerp(want, k))

func setmood(howmuch: float, crayon: Color, mississippis: float) -> void:
	var t := create_tween().set_parallel()
	t.tween_property(self, "moody", howmuch, mississippis)
	t.tween_property(self, "moodpaint", crayon, mississippis)

func mood() -> void:
	if moody <= 0.0:
		return
	for i in bulbs.size():
		bulbs[i].light_energy = bulbjuice[i] * lerpf(1.0, 0.75, moody)
		bulbs[i].light_color = bulbpaint[i].lerp(moodpaint, moody * 0.55)
	vibe.ambient_light_color = Color(1.0, 0.95, 0.88).lerp(moodpaint, moody * 0.6)

var mirrorvp: SubViewport
var mirrorcam: Camera3D

func setup_mirror() -> void:
	mirrorvp = $mirrorview
	mirrorcam = $mirrorview/cam
	var glass: MeshInstance3D = $mirror/Glass
	var m: ShaderMaterial = glass.material_override
	m.set_shader_parameter("reflect_tex", mirrorvp.get_texture())
	mirrorvp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	mirrorcam.current = true
	mirrorcam.cull_mask = 1048575 & ~6

# planar reflection: render the room from the camera reflected across the mirror
func update_mirror() -> void:
	var focus: Vector3 = $mirror.global_position + Vector3(0.0, 3.2, 0.0)
	if not gumbo.is_position_in_frustum(focus):
		mirrorvp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	var want := Vector2i(get_viewport().get_visible_rect().size)
	if mirrorvp.size != want:
		mirrorvp.size = want
	mirrorvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var n: Vector3 = $mirror.global_basis.z.normalized()
	var p0: Vector3 = $mirror.global_position
	var refl := func(v: Vector3) -> Vector3:
		return v - 2.0 * (v - p0).dot(n) * n
	var cpos: Vector3 = gumbo.global_position
	var fwd: Vector3 = -gumbo.global_basis.z
	var up: Vector3 = gumbo.global_basis.y
	var rpos: Vector3 = refl.call(cpos)
	var rtarget: Vector3 = refl.call(cpos + fwd * 10.0)
	var rup: Vector3 = up - 2.0 * up.dot(n) * n
	mirrorcam.global_transform = Transform3D(Basis(), rpos).looking_at(rtarget, rup)
	mirrorcam.fov = gumbo.fov

func _process(delta: float) -> void:
	squonk += delta
	update_mirror()
	jiggly = maxf(0.0, jiggly - delta * 1.8)
	gumbo.h_offset = randf_range(-1.0, 1.0) * jiggly * 0.5
	gumbo.v_offset = randf_range(-1.0, 1.0) * jiggly * 0.5
	if camok:
		fightcam(delta)
	mood()
	if is_instance_valid(boss):
		platform.global_position = Vector3(boss.global_position.x, platform_height - 0.2, boss.global_position.z)
		platform.visible = boss.visible and boss.kind == "cheese" and not ending
	if thinkbubble.visible:
		honker.mumble(mumbles, yapvoice, yaptune)
	if pov:
		gumbo.global_transform = Transform3D(Basis(), povfrom).looking_at(lilguy.global_position)
	if cooked:
		pooky += delta
		hud.cookedness = clampf(pooky * 1.4, 0.0, 1.0)
	if whip:
		hud.mehwant = camok and not cooked

# ---------------------------------------------------------------- combat core (same rules as the Trippie fight)
func strapmedal() -> void:
	if whip:
		return
	lilguy.strapmedal(false)
	whip = lilguy.whippy
	whip.clearguy = sweeper
	whip.smacky.connect(smacked)

func startround(who: Array, title: String, howtough: float) -> void:
	pissman = false
	fightin = true
	bosshp = howtough
	for w in who:
		w.add_to_group("evildude")
	hud.bossbar(title, howtough)

func think(brainy: Callable) -> void:
	brains += 1
	await brainy.call()
	brains -= 1

func pewyaw(from: Node3D, to: Vector3) -> float:
	var d := to - from.global_position
	return atan2(d.x, d.z)

func alive(k) -> bool:
	return is_instance_valid(k) and not k.get_meta("dead", false)

func bossowie(who, owwie: int, yeeter: Vector3) -> void:
	if not fightin or pissman:
		return
	var m: float = stocks.mult()
	var ow := float(owwie) * (1.7 if who.pooped else 0.8)
	who.boingy = 1.0
	honker.grabbag("medalhit" if owwie > 11 else "bonk" if owwie > 5 else "pingy", 3, 1.0 if owwie > 5 else -2.0)
	if m < 0.0:
		bosshp = minf(hud.bossmax, bosshp - ow * m)
		who.blinkwhite(0.5)
		honker.toot(sfx_stock_down, -2.0)
	else:
		bosshp -= ow * m
		whip.valory = minf(1.0, whip.valory + 0.045 * minf(1.0, owwie / 11.0))
	stocks.commission(commission * minf(1.0, owwie / 11.0))
	var low := 0.0
	if chapter == 1:
		low = hud.bossmax * 0.5
	elif chapter == 2:
		low = hud.bossmax * 0.3
	bosshp = maxf(bosshp, low)
	hud.bosshp = bosshp
	if chapter == 1 and bosshp <= low:
		pissman = true
		nextbit.call_deferred()
	elif chapter == 3 and bosshp <= 0.0:
		pissman = true
		nextbit.call_deferred()

func kittenhit(who, owwie: int, yeeter: Vector3) -> void:
	if not fightin or not alive(who):
		return
	who.hp -= float(owwie)
	who.boingy = 1.0
	who.blinkwhite(0.6)
	honker.grabbag("bonk", 3, 1.0)
	whip.valory = minf(1.0, whip.valory + 0.03)
	var away: Vector3 = who.global_position - yeeter
	away.y = 0.0
	who.global_position += away.normalized() * 0.6
	if who.hp <= 0.0:
		who.set_meta("dead", true)
		who.remove_from_group("evildude")
		who.doit("dead", 0.1)
		who.bark("MY BONUS!", 1.2)
		boomer.kaboom(who.global_position + Vector3(0, 1, 0), 0.8)
		var vanish := create_tween()
		vanish.tween_interval(0.6)
		vanish.tween_callback(who.hide)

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

func ouch(fromwhere: Vector3) -> void:
	if not fightin or pissman or cooked or ouchwait > 0.0 or whip.slippery():
		return
	hp -= 1
	ouchwait = 1.5
	hud.flinchy = 1.0
	jiggly = 0.8
	honker.toot("owie")
	stocks.penalty(hit_fee)
	var away: Vector3 = lilguy.global_position - fromwhere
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
		g.doit("yell", 0.3)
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
	var me: Vector3 = lilguy.global_position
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
	fingerz(delta, me)
	if chapter == 2 and not pissman and alive_kittens() == 0 and kittens_out:
		pissman = true
		mirrorscene.call_deferred()

func cleanup() -> void:
	for p in [brass, pillz, orbz]:
		p.poofall()
	for l in lobby:
		l.node.queue_free()
	lobby.clear()
	for f in fingers:
		f.node.queue_free()
	fingers.clear()
	boomer.hushup()

func goto(who: Node3D, where: Vector3, zippy: float, moveo := "walk") -> bool:
	where.y = who.global_position.y
	who.lookspot = where
	who.doit(moveo, 0.12, zippy / (8.0 * who.bigness))
	who.zoomin = true
	var ok := true
	while who.global_position.distance_to(where) > 0.2:
		await tick()
		who.global_position = who.global_position.move_toward(where, zippy * get_physics_process_delta_time())
		if pissman or not alive(who):
			ok = false
			break
	who.zoomin = false
	who.lookspot = Vector3.INF
	return ok

## Cutscene walk: not cancelled by the phase ending
func walkto(who: Node3D, where: Vector3, secs: float) -> void:
	var isme: bool = who == lilguy
	if isme:
		var d: Vector3 = where - who.global_position
		who.meatsack.rotation.y = atan2(d.x, d.z)
		who.jigglebox.play("walk", 0.12)
	else:
		who.lookspot = where
		who.doit("walk", 0.12)
	var t := create_tween()
	t.tween_property(who, "global_position", Vector3(where.x, who.global_position.y, where.z), secs)
	await t.finished
	if isme:
		who.jigglebox.play("idle", 0.15)
	else:
		who.lookspot = Vector3.INF
		who.doit("idle", 0.15)

func tired(who: Node3D, mississippis: float) -> bool:
	who.lookat = null
	who.doit("tired", 0.2)
	who.seestars(true)
	var ok := await nap(mississippis)
	who.seestars(false)
	who.lookat = lilguy
	if not ok:
		return false
	who.doit("idle", 0.15)
	return await getoffme(who, 4.6)

func getoffme(who: Node3D, reachy: float) -> bool:
	if lilguy.global_position.distance_to(who.global_position) > reachy + 2.0:
		return await nap(0.2)
	who.doit("slam", 0.1, 1.5)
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

func bigbond() -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(1.1, 0.08, 0.75)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.25, 0.75, 0.35)
	m.emission_enabled = true
	m.emission = Color(0.1, 0.4, 0.15)
	b.material = m
	n.mesh = b
	add_child(n)
	return n

func lob(fromhere: Vector3, tothere: Vector3, hang: float, bits: int) -> void:
	tothere.x = clampf(tothere.x, arena_min.x, arena_max.x)
	tothere.z = clampf(tothere.z, arena_min.y, arena_max.y)
	tothere.y = 0.0
	boomer.uhohcircle(tothere, 2.0, hang)
	lobby.append({"node": bigbond(), "from": fromhere, "to": tothere, "t": 0.0, "hang": hang, "bits": bits, "turn": Vector3(randf_range(5.0, 11.0), randf_range(2.0, 6.0), 0.0)})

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
				pillz.spit(l.to + Vector3(0.0, 1.0, 0.0), off + TAU * k / l.bits + randf_range(-0.35, 0.35), randf_range(3.6, 6.4), Color(0.25, 0.75, 0.35), 0.0, 0.0, 9.0, randf_range(0.85, 1.1))
			l.node.queue_free()
			lobby.remove_at(i)

# Wolf's-eye view crush: fingers fall from the camera's side of the screen
func finger(target: Vector3, hang: float) -> void:
	target.x = clampf(target.x, arena_min.x, arena_max.x)
	target.z = clampf(target.z, arena_min.y, arena_max.y)
	target.y = 0.0
	boomer.uhohcircle(target, 2.4, hang)
	var n := MeshInstance3D.new()
	var c := CapsuleMesh.new()
	c.radius = 0.95
	c.height = 9.0
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.45, 0.45, 0.55)
	c.material = m
	n.mesh = c
	add_child(n)
	n.global_position = target + Vector3(0.0, 18.0, 0.0)
	fingers.append({"node": n, "to": target, "t": 0.0, "hang": hang, "hit": false, "stay": 0.0})

func fingerz(delta: float, me: Vector3) -> void:
	for i in range(fingers.size() - 1, -1, -1):
		var f := fingers[i]
		f.t += delta
		var u: float = minf(1.0, f.t / f.hang)
		if not f.hit:
			f.node.global_position = f.to + Vector3(0.0, lerpf(18.0, 4.6, u * u * u), 0.0)
			if u >= 1.0:
				f.hit = true
				boomer.kaboom(f.to, 1.3)
				jiggly = maxf(jiggly, 0.6)
				honker.toot(sfx_crush)
				if Vector2(me.x - f.to.x, me.z - f.to.z).length() < 2.3:
					ouch(f.to)
		else:
			f.stay += delta
			if f.stay > 0.45:
				f.node.global_position += Vector3(0.0, 30.0 * delta, 0.0)
			if f.stay > 1.2:
				f.node.queue_free()
				fingers.remove_at(i)

# ---------------------------------------------------------------- story
var kittens_out := false
var pov := false
var povfrom := Vector3.ZERO
var ending := false

func fade_white(to: float, secs: float) -> void:
	var t := create_tween()
	t.tween_property($flash/white, "modulate:a", to, secs)
	await t.finished

func intro() -> void:
	lilguy.wiggleok = false
	$flash/white.modulate.a = 1.0
	lilguy.global_position = Vector3(0.0, 0.0, 15.0)
	shot(Vector3(0.0, 9.5, 19.0), Vector3(0.0, 8.0, 16.0), Vector3(0.0, 2.0, -4.0), Vector3(0.0, 3.0, -4.0), 5.0)
	fade_white(0.0, 1.2)
	for i in kittens.size():
		kittens[i].bark(yell_lines[i % yell_lines.size()], 2.4)
		await doze(0.25)
	await walkto(lilguy, Vector3(0.0, 0.0, 8.0), 2.4)
	await doze(0.4)
	var bossat: Vector3 = boss.global_position
	shot(Vector3(2.5, 4.4, 6.0), Vector3(1.5, 4.0, 5.0), Vector3(0.0, 4.2, -5.0), Vector3(0.0, 4.6, -5.0), 2.0)
	await say_lines(intro_a)
	boss.doit("chocolate", 0.15)
	var bar := chocolate()
	bar.global_position = boss.global_position + Vector3(1.6, boss.height * 0.4 + boss.raise, 1.4)
	var nom := create_tween()
	nom.tween_property(bar, "global_position", boss.global_position + Vector3(0.0, boss.height * 0.85 + boss.raise, 1.2), 0.9)
	await nom.finished
	for i in 3:
		honker.toot(sfx_crunch)
		boss.blinkwhite(0.6)
		bar.scale *= 0.6
		await doze(0.3)
	bar.queue_free()
	jiggly = 0.5
	setmood(0.5, Color(1.0, 0.8, 0.35), 0.6)
	await say_lines(intro_b)
	lockandload()

func chocolate() -> Node3D:
	var n: Node3D
	if chocolate_model:
		n = chocolate_model.instantiate()
	else:
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.5, 0.9, 0.12)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.35, 0.2, 0.1)
		b.material = m
		mi.mesh = b
		n = mi
	add_child(n)
	return n

func lockandload() -> void:
	chapter = 1
	strapmedal()
	stocks.open()
	hp = player_hp
	honker.toot("medalget")
	honker.jam(fight_music)
	camok = true
	lilguy.wiggleok = true
	hud.mehwant = true
	boss.lookat = lilguy
	boss.doit("idle", 0.2)
	startround([boss], cheese_title, cheese_hp)
	hud.titlecard(cheese_title, "", Color(1.0, 0.85, 0.2), 2.2)
	await doze(1.4)
	think(cheesebrain)

func resume() -> void:
	strapmedal()
	lilguy.global_position = Vector3(0.0, 0.0, 9.0)
	for k in kittens:
		k.set_meta("dead", false)
	match chapter:
		1:
			lockandload()
		2:
			stocks.open()
			chapter = 2
			honker.jam(fight_music)
			camok = true
			lilguy.wiggleok = true
			hud.mehwant = true
			hp = player_hp
			hud.bossbar(cheese_title, cheese_hp)
			bosshp = cheese_hp * 0.5
			hud.bosshp = bosshp
			kitten_battle()
		_:
			stocks.open()
			boss.kind = "wolf"
			boss.anim_map = wolf_anims
			boss.raise = 0.0
			boss.tubby = 2.8
			boss.set_model(wolf_model, wolf_height)
			for k in kittens:
				k.visible = false
			wolfstart()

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
		kittenphase()
	else:
		endbit()

# ---- phase 1: the Big Cheese on his platform
func cheesebrain() -> void:
	var deck := [yells, bonds, spire, slam, coinrain, margincall]
	var n := 0
	while not pissman:
		if not await deck[n % deck.size()].call():
			return
		n += 1
		if n % 3 == 0:
			if not await tired(boss, 3.2):
				return
		elif not await nap(0.5):
			return

func yells() -> bool:
	boss.doit("yell", 0.1)
	var order: Array = range(cubicles.size())
	order.shuffle()
	var many := 3 if bosshp > hud.bossmax * 0.75 else 4
	for k in mini(many, order.size()):
		var c: Node3D = cubicles[order[k]]
		var kit = kittens[order[k]]
		var where: Vector3 = c.get_node("Seat").global_position
		where.y = 0.0
		boomer.uhohcircle(where, 3.0, 0.8)
		honker.toot(sfx_warn, -3.0)
		kit.bark(yell_lines[randi() % yell_lines.size()], 1.3)
		kit.doit("yell", 0.08)
		if not await nap(0.8):
			return false
		boomer.shocky(where, 9.5, 26.0)
		honker.toot(sfx_yell, -2.0)
		jiggly = maxf(jiggly, 0.45)
		if not await nap(0.4):
			return false
	return await nap(0.9)

func bonds() -> bool:
	if not await goto(boss, Vector3(randf_range(-8.0, 8.0), 0.0, randf_range(-6.0, -2.0)), 9.0):
		return false
	boss.doit("throw", 0.1)
	for k in 6:
		if not await nap(0.42):
			return false
		var to: Vector3 = lilguy.global_position + lilguy.velocity * 0.4 + Vector3(randf_range(-2.0, 2.0), 0.0, randf_range(-2.0, 2.0))
		lob(boss.global_position + Vector3(0.0, 4.5, 0.0), to, 0.95, 8)
		honker.toot("orbshot", -2.0)
	return await nap(1.2)

func spire() -> bool:
	if not await goto(boss, Vector3(0.0, 0.0, -5.2), 10.0):
		return false
	boss.doit("throw", 0.2)
	var lanes := 7
	var wide := 28.0 / lanes
	var safe := clampi(int((lilguy.global_position.x + 14.0) / wide), 0, lanes - 1)
	for k in 4:
		safe = clampi(safe + [-2, -1, 1, 2].pick_random(), 0, lanes - 1)
		if k % 2 == 1:
			var keep := clampi(roundi((lilguy.global_position.z + 5.4) / 4.1) + [-1, 1].pick_random(), 0, 4)
			for i in 5:
				if i != keep:
					boomer.uhohlane(Vector3(0.0, 0.0, -5.4 + i * 4.1), PI * 0.5, 3.7, 29.0, 1.1, 0.45)
		else:
			for i in lanes:
				if i != safe:
					boomer.uhohlane(Vector3(-14.0 + wide * (i + 0.5), 0.0, 2.6), 0.0, wide * 0.92, 21.0, 1.1, 0.45)
		honker.toot(sfx_warn, -3.0)
		if not await nap(1.1):
			return false
		honker.toot("lazer")
		jiggly = maxf(jiggly, 0.5)
		if not await nap(0.7):
			return false
	return true

func slam() -> bool:
	for k in 3:
		boss.doit("slam", 0.08, 1.1)
		if not await nap(0.36):
			return false
		var from: Vector3 = boss.global_position
		var to: Vector3 = lilguy.global_position + lilguy.velocity * 0.18
		to = Vector3(clampf(to.x, -12.0, 12.0), 0.0, clampf(to.z, -5.0, 11.0))
		boomer.uhohcircle(to, 3.4, 0.7)
		honker.toot(sfx_warn, -3.0)
		var t := 0.0
		while t < 0.7:
			await tick()
			t += get_physics_process_delta_time()
			boss.global_position = from.lerp(to, smoothstep(0.0, 1.0, t / 0.7))
			if pissman:
				return false
		honker.toot(sfx_slam)
		jiggly = 0.6
		boomer.shocky(to, 10.5, 24.0)
		if Vector2(lilguy.global_position.x - to.x, lilguy.global_position.z - to.z).length() < 3.1:
			ouch(to)
		var off := randf() * TAU
		for i in 14:
			orbz.spit(to + Vector3(0.0, 1.0, 0.0), off + TAU * i / 14.0 + randf_range(-0.2, 0.2), randf_range(4.6, 6.8), Color(1.0, 0.85, 0.2))
		if not await nap(0.75):
			return false
	return true

func coinrain() -> bool:
	if not await goto(boss, Vector3(randf_range(-3.0, 3.0), 0.0, randf_range(-5.0, -1.0)), 10.0):
		return false
	boss.doit("throw", 0.1)
	var t := 0.0
	var drip := 0.0
	var spin := randf() * TAU
	while t < 3.6:
		await tick()
		if pissman:
			return false
		var dt := get_physics_process_delta_time()
		t += dt
		spin += dt * 3.2
		drip += dt * 18.0
		while drip >= 1.0:
			drip -= 1.0
			orbz.spit(boss.global_position + Vector3(0.0, 3.5, 0.0), spin + randf_range(-0.2, 0.2), randf_range(5.0, 8.0), Color(1.0, 0.85, 0.2), randf_range(-0.2, 0.2))
			if randf() < 0.3:
				honker.toot("orbshot", -9.0, honker.doot([0, 1, 6, 7].pick_random()))
	return true

func margincall() -> bool:
	boss.bark("MARGIN CALL!", 2.0)
	boss.doit("aura", 0.1)
	boomer.uhohcircle(boss.global_position, 4.0, 0.9)
	honker.toot(sfx_warn, -2.0)
	if not await nap(0.9):
		return false
	stocks.crash()
	boss.doit("slam", 0.05)
	honker.toot(sfx_slam)
	jiggly = 0.7
	boomer.shocky(boss.global_position, 11.0, 30.0)
	for i in 3:
		await nap(0.5)
		if pissman:
			return false
		boomer.shocky(boss.global_position, 11.0, 30.0)
	return await nap(0.8)

# ---- phase 2: he gets depressed, the kittens come
func alive_kittens() -> int:
	var n := 0
	for k in kittens:
		if k.visible and alive(k):
			n += 1
	return n

func kittenphase() -> void:
	chapter = 2
	lilguy.wiggleok = false
	hud.mehwant = false
	setmood(0.7, Color(0.45, 0.5, 0.85), 1.0)
	boss.lookat = null
	await walkto(boss, Vector3(0.0, 0.0, -4.5), 1.4)
	boss.doit("sad", 0.3)
	shot(gumbo.global_position, Vector3(3.0, 4.5, 4.0), -gumbo.global_basis.z * 10.0 + gumbo.global_position, Vector3(0.0, 3.0, -4.5), 1.6)
	camok = false
	await say_lines(sad_lines)
	camok = true
	lilguy.wiggleok = true
	hud.mehwant = true
	kitten_battle()

func kitten_battle() -> void:
	pissman = false
	fightin = true
	kittens_out = false
	boss.lookat = lilguy
	boss.add_to_group("evildude")
	var slot := 0
	for i in kittens.size():
		var k = kittens[i]
		k.visible = i < kitten_count
		if not k.visible:
			continue
		k.hp = kitten_hp
		k.set_meta("dead", false)
		k.set_meta("slot", slot)
		slot += 1
		k.scale = Vector3.ONE
		k.show()
		k.add_to_group("evildude")
		k.lookat = lilguy
		think(kittenbrain.bind(k))
	kittens_out = true
	think(sadbrain)

func kittenbrain(k) -> void:
	await doze(randf_range(0.2, 1.4))
	while not pissman and alive(k):
		var d: float = k.global_position.distance_to(lilguy.global_position)
		var ok := true
		if d < 9.0 and randf() < 0.7:
			ok = await kitten_dash(k) if randf() < 0.5 else await kitten_staples(k)
		else:
			ok = await kitten_pet(k)
		if not ok:
			return
		await nap(0.3)

func kitten_pet(k) -> bool:
	var a: float = float(k.get_meta("slot", 0)) * TAU / maxf(kitten_count, 1.0)
	var spot: Vector3 = boss.global_position + Vector3(cos(a), 0.0, sin(a)) * 3.2
	if not await goto(k, spot, 7.0):
		return false
	k.lookspot = boss.global_position
	k.doit("pet", 0.2)
	var t := 0.0
	var beat := 0.0
	while t < 4.0 and alive(k):
		await tick()
		if pissman:
			return false
		var dt := get_physics_process_delta_time()
		t += dt
		beat += dt
		bosshp = minf(bosshp + kitten_heal_per_sec * dt, hud.bossmax * kitten_heal_cap)
		hud.bosshp = bosshp
		if beat > 0.5:
			beat = 0.0
			boomer.sparks(boss.global_position + Vector3(0, 4.5, 0), Color(1.0, 0.5, 0.7), 0.2)
		if lilguy.global_position.distance_to(k.global_position) < 4.0:
			break
	k.lookspot = Vector3.INF
	k.lookat = lilguy
	return true

func kitten_dash(k) -> bool:
	var from: Vector3 = k.global_position
	var yaw := pewyaw(k, lilguy.global_position)
	var to: Vector3 = from + Vector3(sin(yaw), 0.0, cos(yaw)) * 12.0
	to = Vector3(clampf(to.x, arena_min.x, arena_max.x), 0.0, clampf(to.z, arena_min.y, arena_max.y))
	k.doit("yell", 0.1)
	k.bark("!!!", 0.8)
	boomer.uhohlane(from.lerp(to, 0.5), yaw, 2.0, from.distance_to(to), 0.8, 0.5)
	if not await nap(0.8):
		return false
	k.doit("dash", 0.1, 1.6)
	var hit := false
	while k.global_position.distance_to(to) > 0.3 and alive(k):
		await tick()
		if pissman:
			return false
		k.global_position = k.global_position.move_toward(to, 18.0 * get_physics_process_delta_time())
		if not hit and k.global_position.distance_to(lilguy.global_position) < 1.4:
			hit = true
			ouch(k.global_position)
	k.doit("idle", 0.1)
	return await nap(0.5)

func kitten_staples(k) -> bool:
	k.doit("throw", 0.1)
	for v in 3:
		if not await nap(0.45):
			return false
		var yaw := pewyaw(k, lilguy.global_position)
		for s in 3:
			brass.spit(k.global_position + Vector3(0.0, 1.2, 0.0), yaw + (s - 1) * 0.16, 8.5, Color(0.8, 0.8, 0.85))
		honker.toot("orbshot", -6.0, 1.4)
	return true

func sadbrain() -> void:
	await doze(2.0)
	while not pissman:
		boss.bark("WAAAAH!", 1.5)
		for i in 2:
			boomer.uhohcircle(boss.global_position, 4.0, 0.8)
			honker.toot(sfx_warn, -4.0)
			if not await nap(0.8):
				return
			boomer.shocky(boss.global_position, 8.5, 24.0)
			jiggly = maxf(jiggly, 0.35)
			if not await nap(0.6):
				return
		if not await bonds():
			return
		if not await nap(2.5):
			return

# ---- the mirror cutscene
func mirrorscene() -> void:
	cleanup()
	fightin = false
	camok = false
	hud.bosswant = false
	hud.mehwant = false
	lilguy.wiggleok = false
	lilguy.jigglebox.play("idle", 0.2)
	honker.unjam(1.2)
	boss.remove_from_group("evildude")
	boss.seestars(false)
	boss.lookat = null
	await doze(0.8)
	setmood(0.9, Color(0.4, 0.5, 1.0), 1.0)
	var front: Vector3 = $mirror/Front.global_position
	await walkto(boss, front, 2.2)
	boss.rotation.y = -PI * 0.5
	var mirrorpos: Vector3 = $mirror.global_position
	shot(front + Vector3(5.0, 4.0, 3.0), front + Vector3(4.2, 4.2, 2.4), mirrorpos + Vector3(0.0, 3.5, 0.0), mirrorpos + Vector3(0.0, 3.6, 0.0), 3.0)
	await say_lines(mirror_a)
	await howl(2.0)
	await say_lines(mirror_b)
	var moon: Node3D = $moon
	var shine: Light3D = $moonlight
	create_tween().tween_property(shine, "light_energy", 6.0, 1.0)
	shot(gumbo.global_position, Vector3(front.x + 6.0, 5.0, front.z + 6.0), mirrorpos, moon.global_position, 1.5)
	await doze(1.4)
	boss.doit("grab", 0.1)
	var mouth: Vector3 = boss.global_position + Vector3(0.0, boss.height * 0.85 + boss.raise, 0.0)
	var grab := create_tween().set_parallel()
	grab.tween_property(moon, "global_position", mouth, 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	grab.tween_property(moon, "scale", Vector3.ONE * 0.25, 1.4)
	await grab.finished
	for i in 4:
		honker.toot(sfx_crunch)
		moon.scale *= 0.6
		boss.blinkwhite(0.8)
		jiggly = 0.4
		await doze(0.3)
	moon.hide()
	create_tween().tween_property(shine, "light_energy", 0.0, 0.6)
	await say_lines(mirror_c)
	await fade_white(1.0, 0.5)
	boss.kind = "wolf"
	boss.anim_map = wolf_anims
	boss.raise = 0.0
	boss.tubby = 2.8
	boss.set_model(wolf_model, wolf_height)
	await doze(0.4)
	fade_white(0.0, 0.8)
	await howl(2.4)
	for k in kittens:
		k.visible = false
	wolfstart()

func howl(secs: float) -> void:
	boss.doit("howl", 0.15)
	boss.bark("AWOOOOOOO!", secs)
	honker.toot(sfx_howl)
	jiggly = 0.8
	await doze(secs)

# ---- phase 3: the Werewolf of Wallstreet
func wolfstart() -> void:
	chapter = 3
	setmood(1.0, Color(0.35, 0.45, 1.0), 0.4)
	camok = true
	lilguy.wiggleok = true
	hp = player_hp
	hud.mehwant = true
	honker.jam(wolf_music, -6.0)
	boss.lookspot = Vector3.INF
	boss.lookat = lilguy
	boss.doit("idle", 0.2)
	startround([boss], wolf_title, wolf_hp)
	hud.titlecard(wolf_title, "", Color(0.6, 0.75, 1.0), 2.2)
	await doze(1.6)
	think(wolfbrain)

func wolfbrain() -> void:
	var deck := [wolf_pounce, howl_rings, spire, fingercrush, margincall, wolf_pounce, fingercrush]
	var n := 0
	while not pissman:
		if not await deck[n % deck.size()].call():
			return
		n += 1
		if n % 3 == 0:
			if not await tired(boss, 2.8):
				return
		elif not await nap(0.4):
			return

func wolf_pounce() -> bool:
	for k in 4:
		boss.doit("pounce", 0.08, 1.2)
		if not await nap(0.3):
			return false
		var from: Vector3 = boss.global_position
		var to: Vector3 = lilguy.global_position + lilguy.velocity * 0.2
		to = Vector3(clampf(to.x, -12.0, 12.0), 0.0, clampf(to.z, -5.0, 11.0))
		boomer.uhohcircle(to, 3.6, 0.55)
		honker.toot(sfx_warn, -3.0)
		var t := 0.0
		while t < 0.55:
			await tick()
			t += get_physics_process_delta_time()
			boss.global_position = from.lerp(to, smoothstep(0.0, 1.0, t / 0.55))
			boss.global_position.y = sin(t / 0.55 * PI) * 3.0
			if pissman:
				boss.global_position.y = 0.0
				return false
		boss.global_position.y = 0.0
		honker.toot(sfx_slam)
		jiggly = 0.7
		boomer.shocky(to, 11.0, 26.0)
		if Vector2(lilguy.global_position.x - to.x, lilguy.global_position.z - to.z).length() < 3.4:
			ouch(to)
		var off := randf() * TAU
		for i in 18:
			orbz.spit(to + Vector3(0.0, 1.0, 0.0), off + TAU * i / 18.0 + randf_range(-0.2, 0.2), randf_range(4.6, 7.0), Color(0.75, 0.85, 1.0))
		if not await nap(0.55):
			return false
	return true

func howl_rings() -> bool:
	if not await goto(boss, Vector3(0.0, 0.0, -4.0), 12.0):
		return false
	boss.doit("howl", 0.1)
	for k in 5:
		boomer.uhohcircle(boss.global_position, 4.0, 0.6)
		honker.toot(sfx_warn, -3.0)
		if not await nap(0.6):
			return false
		honker.toot(sfx_howl, -6.0)
		boomer.shocky(boss.global_position, 11.5, 32.0)
		jiggly = maxf(jiggly, 0.5)
		var off := randf() * TAU
		for i in 12:
			orbz.spit(boss.global_position + Vector3(0.0, 3.0, 0.0), off + TAU * i / 12.0, randf_range(4.8, 7.0), Color(0.75, 0.85, 1.0))
		if not await nap(0.55):
			return false
	return true

func hand_slam(target: Vector3, left: bool, warn: float) -> bool:
	target.x = clampf(target.x, arena_min.x + 1.5, arena_max.x - 1.5)
	target.z = clampf(target.z, arena_min.y + 1.5, arena_max.y - 1.5)
	target.y = 0.0
	if not hand_model:
		finger(target, warn)
		return await nap(warn + 1.0)
	var gh: Node3D = hand_model.instantiate()
	add_child(gh)
	var side := "L" if left else "R"
	for mi in gh.find_children("*", "MeshInstance3D", true, false):
		mi.visible = mi.name.ends_with("_" + side)
	var sk: Skeleton3D = gh.find_children("*", "Skeleton3D", true, false)[0]
	var yaw := randf() * TAU
	# fingers point down at the floor
	gh.basis = Basis(Vector3.UP, yaw) * Basis(Vector3(0, 0, 1), deg_to_rad(-90.0 if left else 90.0)) * Basis.from_scale(Vector3.ONE * hand_scale)
	var tips: Array[Vector3] = []
	for f in ["Thumb", "Index", "Mid", "Ring", "Pinky"]:
		var b3 := -1
		var b2 := -1
		for i in sk.get_bone_count():
			var nm := sk.get_bone_name(i)
			if ("_%s_%s3" % [side, f]) in nm:
				b3 = i
			if ("_%s_%s2" % [side, f]) in nm:
				b2 = i
		if b3 >= 0 and b2 >= 0:
			var p3: Vector3 = sk.global_transform * sk.get_bone_global_rest(b3).origin
			var p2: Vector3 = sk.global_transform * sk.get_bone_global_rest(b2).origin
			tips.append(p3 + (p3 - p2) * 0.8)
	if tips.is_empty():
		gh.queue_free()
		return await nap(warn)
	var miny := 1e9
	var mean := Vector3.ZERO
	for t in tips:
		miny = minf(miny, t.y)
		mean += t
	mean /= tips.size()
	var land := Vector3(target.x - mean.x, -miny, target.z - mean.z)
	var start := land + Vector3(0.0, 38.0, 0.0)
	gh.global_position = start
	for t in tips:
		boomer.uhohcircle(Vector3(land.x + t.x, 0.0, land.z + t.z), hand_tip_radius, warn)
	honker.toot(sfx_warn, -3.0)
	var el := 0.0
	while el < warn:
		await tick()
		el += get_physics_process_delta_time()
		var u := clampf(el / warn, 0.0, 1.0)
		gh.global_position = start.lerp(land, u * u * u)
		if pissman:
			gh.queue_free()
			return false
	gh.global_position = land
	honker.toot(sfx_crush)
	jiggly = maxf(jiggly, 0.7)
	var me: Vector3 = lilguy.global_position
	for t in tips:
		var tw := Vector3(land.x + t.x, 0.0, land.z + t.z)
		boomer.kaboom(tw, 0.7)
		if Vector2(me.x - tw.x, me.z - tw.z).length() < hand_tip_radius:
			ouch(tw)
	var ok := await nap(0.55)
	var up := create_tween()
	up.tween_property(gh, "global_position", land + Vector3(0.0, 38.0, 0.0), 0.5).set_ease(Tween.EASE_IN)
	up.tween_callback(gh.queue_free)
	return ok

func fingercrush() -> bool:
	boss.lookat = null
	boss.doit("crush", 0.1)
	boss.bark(cheesy_lines[randi() % cheesy_lines.size()], 3.4)
	honker.toot(sfx_howl, -4.0, 0.8)
	camok = false
	var eye: Vector3 = boss.global_position + Vector3(0.0, 8.5, 2.0)
	var ahead: Vector3 = gumbo.global_position - gumbo.global_basis.z * 10.0
	shot(gumbo.global_position, eye, ahead, lilguy.global_position, 0.9)
	await doze(1.0)
	pov = true
	povfrom = eye
	var ok := true
	for r in 4:
		if pissman:
			ok = false
			break
		var base: Vector3 = lilguy.global_position + lilguy.velocity * 0.4
		if not await hand_slam(base, r % 2 == 0, 1.25):
			ok = false
			break
		if not await nap(0.35):
			ok = false
			break
	pov = false
	camok = true
	boss.lookat = lilguy
	return ok

# ---- the ending
func endbit() -> void:
	ending = true
	cleanup()
	camok = false
	lilguy.wiggleok = false
	lilguy.jigglebox.play("idle", 0.2)
	hud.mehwant = false
	honker.unjam(1.0)
	boss.lookat = null
	boss.doit("lying", 0.1)
	var down := create_tween()
	down.tween_property(boss, "rotation:x", -PI * 0.5, 1.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	shot(gumbo.global_position, Vector3(5.0, 5.0, 6.0), -gumbo.global_basis.z * 10.0 + gumbo.global_position, boss.global_position, 1.6)
	jiggly = 0.9
	honker.toot(sfx_slam)
	await doze(2.2)
	await fade_white(1.0, 0.4)
	boss.rotation.x = 0.0
	boss.kind = "cheese"
	boss.anim_map = burj_anims
	boss.raise = 0.0
	boss.tubby = 2.6
	boss.set_model(burj_model, burj_height)
	boss.doit("lying", 0.1)
	boss.rotation.y = -PI * 0.5
	fade_white(0.0, 0.5)
	stocks.all_red()
	var flash := create_tween().set_loops(4)
	flash.tween_property(stocks, "modulate", Color(1.0, 0.5, 0.5), 0.15)
	flash.tween_property(stocks, "modulate", Color.WHITE, 0.15)
	boss.bark("...all red.", 2.0)
	await doze(2.4)
	var front: Vector3 = $mirror/Front.global_position
	boss.global_position = front
	boss.rotation.x = 0.0
	var mirrorpos: Vector3 = $mirror.global_position
	shot(front + Vector3(5.0, 4.0, 3.0), front + Vector3(4.2, 4.2, 2.4), mirrorpos + Vector3(0.0, 3.5, 0.0), mirrorpos + Vector3(0.0, 3.6, 0.0), 2.5)
	boss.doit("idle", 0.2)
	await say_lines(ending_lines, 1.8)
	await fade_white(1.0, 1.0)
	stocks.close()
	if next_scene != "":
		get_tree().set_meta("whereto", next_scene)
		get_tree().change_scene_to_file(load_screen)
