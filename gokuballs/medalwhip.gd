extends Node3D

signal smacky(where: Vector3, strong: bool)

var bigguy: CharacterBody3D
var armwiggle: SkeletonModifier3D
var rattly: Skeleton3D
var palmy: BoneAttachment3D
var footsie: BoneAttachment3D
var shinny: BoneAttachment3D
var casual := false
var noodle: Array[Vector3] = []
var noodlewas: Array[Vector3] = []
var beads := 7
var linky := 0.06
var strapwidth := 0.075
var teeny := 0.17
var strappy: MeshInstance3D
var strapmesh := ImmediateMesh.new()
var swoosh: MeshInstance3D
var swooshmesh := ImmediateMesh.new()
var smears: Array[Array] = []
var shinything: Node3D

var whipclock := -1.0
var fancy := false
var whiplong := 0.32
var medalwait := 0.0
var wantmore := -1
var lungey := Vector3.ZERO
var yawwas := 0.0
var alreadybonked := {}
var kickreach := 1.7
var medalreach := 2.1
var sweepreach := 3.0
var clearguy: Callable

var rollclock := -1.0
var rolldir := Vector3.BACK
var rollwait := 0.0
var rollong := 0.46
var hopeless := false
var valory := 0.0
var bigspin := -1.0
var limpy := 0.0

var kicky := [
	[0.0, {"hips": Vector3(0, 0, 0), "spine": Vector3(6, 0, 0), "chest": Vector3(4, 0, -10), "thigh.R": Vector3(-30, 0, 0), "shin.R": Vector3(80, 0, 0), "thigh.L": Vector3(-8, 0, 0), "shin.L": Vector3(16, 0, 0), "upperarm.L": Vector3(-40, -30, 0), "upperarm.R": Vector3(20, 40, 0), "forearm.L": Vector3(-70, 0, 0), "forearm.R": Vector3(-70, 0, 0)}],
	[0.26, {"hips": Vector3(0, 0, 0), "spine": Vector3(10, 0, 0), "chest": Vector3(8, 0, -16), "thigh.R": Vector3(-104, 0, 0), "shin.R": Vector3(118, 0, 0), "thigh.L": Vector3(-10, 0, 0), "shin.L": Vector3(20, 0, 0), "upperarm.L": Vector3(-60, -30, 0), "upperarm.R": Vector3(30, 46, 0), "forearm.L": Vector3(-80, 0, 0), "forearm.R": Vector3(-80, 0, 0)}],
	[0.46, {"hips": Vector3(-14, 0, 0), "spine": Vector3(-14, 0, 0), "chest": Vector3(-6, 0, 18), "thigh.R": Vector3(-88, 0, 0), "shin.R": Vector3(2, 0, 0), "thigh.L": Vector3(16, 0, 0), "shin.L": Vector3(4, 0, 0), "upperarm.L": Vector3(34, -66, 0), "upperarm.R": Vector3(-30, 70, 0), "forearm.L": Vector3(-30, 0, 0), "forearm.R": Vector3(-40, 0, 0)}],
	[0.68, {"hips": Vector3(-12, 0, 0), "spine": Vector3(-12, 0, 0), "chest": Vector3(-4, 0, 16), "thigh.R": Vector3(-86, 0, 0), "shin.R": Vector3(6, 0, 0), "thigh.L": Vector3(14, 0, 0), "shin.L": Vector3(4, 0, 0), "upperarm.L": Vector3(30, -60, 0), "upperarm.R": Vector3(-26, 66, 0), "forearm.L": Vector3(-30, 0, 0), "forearm.R": Vector3(-40, 0, 0)}],
	[1.0, {"hips": Vector3(0, 0, 0), "spine": Vector3(4, 0, 0), "chest": Vector3(0, 0, 0), "thigh.R": Vector3(-36, 0, 0), "shin.R": Vector3(60, 0, 0), "thigh.L": Vector3(0, 0, 0), "shin.L": Vector3(6, 0, 0), "upperarm.L": Vector3(0, -20, 0), "upperarm.R": Vector3(0, 20, 0), "forearm.L": Vector3(-40, 0, 0), "forearm.R": Vector3(-40, 0, 0)}],
]
var helicopter := {"spine": Vector3(6, 0, -6), "chest": Vector3(4, 0, -10), "upperarm.R": Vector3(-50, 84, 0), "forearm.R": Vector3(-4, 0, 0), "hand.R": Vector3(0, 0, 0), "upperarm.L": Vector3(-10, -88, 0), "forearm.L": Vector3(-10, 0, 0), "head": Vector3(0, 0, 0)}
var tucky := {"hips": Vector3(30, 0, 0), "spine": Vector3(44, 0, 0), "chest": Vector3(30, 0, 0), "neck": Vector3(20, 0, 0), "head": Vector3(30, 0, 0), "upperarm.L": Vector3(-70, -10, 0), "upperarm.R": Vector3(-70, 10, 0), "forearm.L": Vector3(-100, 0, 0), "forearm.R": Vector3(-100, 0, 0), "thigh.L": Vector3(-112, -6, 0), "thigh.R": Vector3(-112, 6, 0), "shin.L": Vector3(124, 0, 0), "shin.R": Vector3(124, 0, 0)}

func strapon(who: CharacterBody3D) -> void:
	bigguy = who
	rattly = who.rattly
	palmy = clampon("hand.R")
	footsie = clampon("foot.R")
	shinny = clampon("shin.R")
	armwiggle = SkeletonModifier3D.new()
	armwiggle.set_script(load("res://armwiggle.gd"))
	rattly.add_child(armwiggle)
	top_level = true
	global_transform = Transform3D.IDENTITY
	strappy = MeshInstance3D.new()
	strappy.mesh = strapmesh
	var silky := ShaderMaterial.new()
	silky.shader = load("res://ribbon.gdshader")
	strappy.material_override = silky
	add_child(strappy)
	swoosh = MeshInstance3D.new()
	swoosh.mesh = swooshmesh
	var windy := ShaderMaterial.new()
	windy.shader = load("res://swooshy.gdshader")
	swoosh.material_override = windy
	swoosh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(swoosh)
	shinything = load("res://medal.glb").instantiate()
	shinything.scale = Vector3.ONE * teeny
	add_child(shinything)
	var palm := palmspot()
	for i in beads:
		noodle.append(palm - Vector3(0.0, float(i) * linky, 0.0))
		noodlewas.append(noodle[i])
	who.whippy = self

func clampon(boney: String) -> BoneAttachment3D:
	var pinny := BoneAttachment3D.new()
	pinny.bone_name = boney
	rattly.add_child(pinny)
	return pinny

func twirlin() -> bool:
	return whipclock >= 0.0 and fancy

func palmspot() -> Vector3:
	var palm := palmy.global_transform * Vector3(0.0, 0.16, 0.0)
	if twirlin():
		return palm.lerp(footsie.global_position, smoothstep(0.0, 0.07, whipclock) * (1.0 - smoothstep(whiplong - 0.08, whiplong, whipclock)))
	return palm

func facing() -> float:
	return bigguy.meatsack.rotation.y

func slippery() -> bool:
	return rollclock >= 0.0 and rollclock < rollong * 0.86 or bigspin >= 0.0

func rolling() -> bool:
	return rollclock >= 0.0

func slowness() -> float:
	if whipclock >= 0.0:
		return 0.75 if fancy else 0.5
	return 1.0

func steer() -> Variant:
	if rollclock >= 0.0:
		var u := rollclock / rollong
		return rolldir * lerpf(19.0, 7.0, u * u)
	if whipclock >= 0.0 and whipclock < 0.16 and lungey != Vector3.ZERO:
		return lungey
	return null

func mash(event: InputEvent) -> bool:
	if hopeless:
		return false
	if event.physical_keycode == KEY_G:
		whip(false)
		return true
	if event.physical_keycode == KEY_H:
		whip(true)
		return true
	if casual:
		return false
	if event.physical_keycode == KEY_SPACE or event.physical_keycode == KEY_SHIFT:
		roll()
		return true
	if event.physical_keycode == KEY_R:
		superspin()
		return true
	return false

func wherepoint() -> Vector3:
	var go := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		go.z -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		go.z += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		go.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		go.x += 1.0
	return go.normalized()

func whip(medalkick: bool) -> void:
	if rollclock >= 0.0 or bigspin >= 0.0:
		return
	if whipclock >= 0.0:
		if whipclock > whiplong * 0.35:
			wantmore = 1 if medalkick else 0
		return
	if medalkick and medalwait > 0.0:
		return
	fancy = medalkick
	whipclock = 0.0
	whiplong = 0.5 if fancy else 0.32
	wantmore = -1
	alreadybonked.clear()
	smears.clear()
	nudgeaim()
	yawwas = facing()
	swoosh.material_override.set_shader_parameter("cold", Color(1.0, 0.45, 0.05) if fancy else Color(0.45, 0.5, 0.6))
	swoosh.material_override.set_shader_parameter("hot", Color(1.0, 0.85, 0.4) if fancy else Color(0.8, 0.85, 0.95))
	swoosh.material_override.set_shader_parameter("oomph", 0.45 if fancy else 0.25)
	honker.grabbag("kickswing", 3)
	if fancy:
		medalwait = 0.68
		bigguy.jigglebox.play("kick", 0.04, 1.6)
		bigguy.jigglebox.seek(0.26)
		honker.grabbag("whipcrack", 3, -1.0)

func nudgeaim() -> void:
	var best := 8.5
	var go := wherepoint()
	lungey = Vector3.ZERO
	for goober in get_tree().get_nodes_in_group("evildude"):
		var d: Vector3 = goober.global_position - bigguy.global_position
		d.y = 0.0
		if d.length() < best and (go == Vector3.ZERO or go.dot(d.normalized()) > 0.1):
			best = d.length()
			bigguy.meatsack.rotation.y = atan2(d.x, d.z)
			var gap: float = d.length() - 1.3 - (goober.tubby if "tubby" in goober else 0.6)
			lungey = d.normalized() * minf(gap / 0.16, 11.0) if gap > 0.1 and d.length() < 3.2 else Vector3.ZERO

func roll() -> void:
	if rollclock >= 0.0 or rollwait > 0.0 or bigspin >= 0.0:
		return
	rolldir = wherepoint()
	if rolldir == Vector3.ZERO:
		rolldir = Vector3(sin(facing()), 0.0, cos(facing()))
	whipclock = -1.0
	smears.clear()
	rollclock = 0.0
	bigguy.meatsack.rotation.y = atan2(rolldir.x, rolldir.z)
	honker.toot("rollio", 0.0, randf_range(0.95, 1.08))

func superspin() -> void:
	if valory < 1.0 or bigspin >= 0.0:
		return
	valory = 0.0
	whipclock = -1.0
	rollclock = -1.0
	straighten()
	bigspin = 0.0
	alreadybonked.clear()
	smears.clear()
	yawwas = facing()
	swoosh.material_override.set_shader_parameter("cold", Color(0.2, 0.5, 1.0))
	swoosh.material_override.set_shader_parameter("hot", Color(1.0, 0.85, 0.4))
	swoosh.material_override.set_shader_parameter("oomph", 1.0)
	honker.toot("valor")

func straighten() -> void:
	var yaw: float = facing()
	bigguy.meatsack.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO)

func bookpose(page: Array, u: float) -> Dictionary:
	for i in page.size() - 1:
		if u <= page[i + 1][0]:
			var t := smoothstep(page[i][0], page[i + 1][0], u)
			var out := {}
			for b in page[i][1]:
				out[b] = page[i][1][b].lerp(page[i + 1][1][b], t)
			return out
	return page[-1][1]

func _physics_process(delta: float) -> void:
	medalwait -= delta
	rollwait -= delta
	if rollclock >= 0.0:
		rollclock += delta
		var u := clampf(rollclock / rollong, 0.0, 1.0)
		var tumble := Basis(Vector3.UP, atan2(rolldir.x, rolldir.z)) * Basis(Vector3.RIGHT, TAU * smoothstep(0.0, 1.0, u))
		var belly := Vector3(0.0, 1.15, 0.0)
		bigguy.meatsack.transform = Transform3D(tumble, belly - tumble * Vector3(0.0, 1.9, 0.0) + Vector3(0.0, 0.75 * (1.0 - sin(u * PI)) + sin(u * PI) * 0.25, 0.0))
		armwiggle.posey = tucky
		armwiggle.oomph = smoothstep(0.0, 0.16, u) * (1.0 - smoothstep(0.8, 1.0, u))
		if rollclock >= rollong:
			rollclock = -1.0
			rollwait = 0.12
			bigguy.meatsack.transform = Transform3D(Basis(Vector3.UP, atan2(rolldir.x, rolldir.z)), Vector3.ZERO)
	elif bigspin >= 0.0:
		bigspin += delta
		armwiggle.posey = helicopter
		armwiggle.oomph = smoothstep(0.0, 0.1, bigspin) * (1.0 - smoothstep(1.3, 1.5, bigspin))
		bigguy.meatsack.rotation.y = yawwas + bigspin * 24.0
		if clearguy.is_valid():
			clearguy.call(bigguy.global_position, 1.5 + bigspin * 12.0, 0.0, PI, true)
		if fmod(bigspin, 0.3) < delta:
			alreadybonked.clear()
		bonkcheck(3.6, 0.0, PI, true)
		if bigspin > 1.5:
			bigspin = -1.0
			smears.clear()
	elif whipclock >= 0.0:
		whipclock += delta
		var u := whipclock / whiplong
		if fancy:
			armwiggle.oomph = move_toward(armwiggle.oomph, 0.0, delta * 12.0)
			if u > 0.16 and u < 0.84:
				if clearguy.is_valid():
					clearguy.call(bigguy.global_position, sweepreach, yawwas, PI, false)
				bonkcheck(medalreach, yawwas, PI, true)
		else:
			armwiggle.posey = bookpose(kicky, u)
			armwiggle.oomph = smoothstep(0.0, 0.14, u) * (1.0 - smoothstep(0.8, 1.0, u))
			if u > 0.36 and u < 0.74:
				bonkcheck(kickreach, yawwas, 0.9, false)
		if u >= 1.0:
			whipclock = -1.0
			if wantmore >= 0:
				whip(wantmore == 1)
	else:
		armwiggle.oomph = move_toward(armwiggle.oomph, 0.0, delta * 8.0)

func bonkcheck(far: float, yaw: float, wide: float, strong: bool) -> void:
	for goober in get_tree().get_nodes_in_group("evildude"):
		if alreadybonked.has(goober):
			continue
		var d: Vector3 = goober.global_position - bigguy.global_position
		d.y = 0.0
		var tubby: float = goober.tubby if "tubby" in goober else 0.6
		if d.length() < far + tubby and (d.length() < 1.4 or absf(angle_difference(atan2(d.x, d.z), yaw)) < wide + 0.2):
			alreadybonked[goober] = true
			goober.takehit(22 if twirlin() else 17 if strong else 10, bigguy.global_position)
			smacky.emit(goober.global_position + Vector3(0.0, 2.0, 0.0) - d.normalized() * tubby, strong)

func _process(delta: float) -> void:
	if noodle.is_empty() or delta <= 0.0:
		return
	var palm := palmspot()
	var chest := bigguy.global_position + Vector3(0.0, 1.9, 0.0)
	var showoff := not casual or twirlin()
	strappy.visible = showoff
	shinything.visible = showoff
	if bigspin >= 0.0 or twirlin():
		var tip := Vector3.ZERO
		var mid := Vector3.ZERO
		var inner := Vector3.ZERO
		if bigspin >= 0.0:
			var ang := yawwas + bigspin * 24.0 - 0.9
			var far := minf(3.2, 1.6 + bigspin * 8.0) * (1.0 - smoothstep(1.3, 1.5, bigspin) * 0.5)
			var hi := sin(bigspin * 9.0) * 0.5
			tip = chest + Vector3(sin(ang) * far, hi, cos(ang) * far)
			mid = chest + Vector3(sin(ang - 0.42) * far * 0.62, hi + 0.25, cos(ang - 0.42) * far * 0.62)
			inner = chest.lerp(tip, 0.5)
		else:
			var out := footsie.global_position - bigguy.global_position
			out.y = 0.0
			out = out.normalized() if out.length() > 0.3 else Vector3(sin(yawwas), 0.0, cos(yawwas))
			tip = palm + out * 0.5
			mid = palm + out * 0.25
			inner = shinny.global_position.lerp(palm, 0.5)
		for i in beads:
			var t := float(i) / float(beads - 1)
			var want := palm.lerp(mid, t).lerp(mid.lerp(tip, t), t)
			noodlewas[i] = noodle[i]
			noodle[i] = noodle[i].lerp(want, 1.0 - exp(-60.0 * delta))
		smears.push_front([inner, noodle[beads - 1]])
		if smears.size() > 12:
			smears.pop_back()
	else:
		if whipclock >= 0.0 and whipclock / whiplong > 0.2 and whipclock / whiplong < 0.6:
			smears.push_front([shinny.global_position, footsie.global_position])
		elif smears.size() > 0:
			smears.pop_back()
		var dt := minf(delta, 0.033)
		for i in range(1, beads):
			var v := (noodle[i] - noodlewas[i]).limit_length(0.12) * 0.94
			noodlewas[i] = noodle[i]
			noodle[i] += v + Vector3(0.0, -30.0, 0.0) * dt * dt
		for k in 8:
			noodle[0] = palm
			for i in range(1, beads):
				var d := noodle[i] - noodle[i - 1]
				var l := maxf(d.length(), 0.0001)
				var fix := d * ((l - linky) / l)
				if i == 1:
					noodle[i] -= fix
				else:
					noodle[i] -= fix * 0.5
					noodle[i - 1] += fix * 0.5
				noodle[i].y = maxf(noodle[i].y, bigguy.global_position.y + 0.08)
	noodle[0] = palm
	drawstrap()
	drawswoosh()

func drawstrap() -> void:
	strapmesh.clear_surfaces()
	strapmesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var eye := get_viewport().get_camera_3d()
	var look := eye.global_position if eye else Vector3(0.0, 10.0, 10.0)
	for i in beads:
		var a := noodle[maxi(i - 1, 0)]
		var b := noodle[mini(i + 1, beads - 1)]
		var along := (b - a).normalized()
		var side := along.cross(look - noodle[i]).normalized() * strapwidth * 0.5
		var up := side.cross(along).normalized()
		strapmesh.surface_set_normal(up)
		strapmesh.surface_set_uv(Vector2(0.0, float(i) / float(beads - 1)))
		strapmesh.surface_add_vertex(noodle[i] - side)
		strapmesh.surface_set_normal(up)
		strapmesh.surface_set_uv(Vector2(1.0, float(i) / float(beads - 1)))
		strapmesh.surface_add_vertex(noodle[i] + side)
	strapmesh.surface_end()
	var tail := noodle[beads - 1]
	var down := (tail - noodle[beads - 3]).normalized()
	var toeye := (look - tail).normalized()
	var x := down.cross(toeye).normalized()
	if x.length_squared() < 0.1:
		x = Vector3.RIGHT
	var z := x.cross(-down).normalized()
	var swingin := twirlin() or bigspin >= 0.0
	var big := lerpf(shinything.scale.x, teeny * 1.35 if swingin else teeny, 0.3)
	shinything.global_transform = Transform3D(Basis(x * big, -down * big, z * big), tail)

func drawswoosh() -> void:
	swooshmesh.clear_surfaces()
	if smears.size() < 3:
		return
	swooshmesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in smears.size():
		var t := float(i) / float(smears.size() - 1)
		swooshmesh.surface_set_uv(Vector2(0.0, t))
		swooshmesh.surface_add_vertex(smears[i][0])
		swooshmesh.surface_set_uv(Vector2(1.0, t))
		swooshmesh.surface_add_vertex(smears[i][1] + (smears[i][1] - smears[i][0]).normalized() * 0.25)
	swooshmesh.surface_end()
