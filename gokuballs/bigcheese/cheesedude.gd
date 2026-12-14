extends Node3D

## A fighter that copes with missing models and missing animations, so the fight runs before your art is done.
var whoami := ""
var meatsack: Node3D
var jigglebox: AnimationPlayer
var skinny: ShaderMaterial
var fleshy: Array[MeshInstance3D] = []
var tubby := 1.2
var pooped := false
var whitey := 0.0
var lookat: Node3D
var lookspot := Vector3.INF
var boingy := 0.0
var bigness := 1.0
var bossguy: Node3D
var barky: Label3D
var barkclock := 0.0
var stepclock := 0.0
var zoomin := false
var kind := "cheese"
var hp := 60.0
var anim_map := {}
var raise := 0.0
var flipx := 1.0
var stars: Label3D
var target_height := 0.0
var height := 4.0
var fit := 1.0
var footoff := 0.0
var auranode: Node3D
var aura_parts: CPUParticles3D
var aura_light: OmniLight3D
var aura_on := false
var rimmat: ShaderMaterial
var aura_moves: PackedStringArray = ["chocolate", "howl", "aura", "yell"]

func hatch(who: String, scene: PackedScene, size: float, what: String, anims := {}, theight := 0.0) -> void:
	whoami = who
	kind = what
	bigness = size
	anim_map = anims
	tubby = (1.3 if what != "kitten" else 0.7) * size
	if what == "kitten":
		aura_moves = PackedStringArray()
	target_height = theight
	set_model(scene)
	barky = Label3D.new()
	barky.font = load("res://chickenscratch.ttf") if ResourceLoader.exists("res://chickenscratch.ttf") else null
	barky.font_size = 110
	barky.outline_size = 0
	barky.pixel_size = 0.0068
	barky.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	barky.no_depth_test = true
	barky.render_priority = 5
	barky.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	barky.width = 900.0
	barky.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	barky.visible = false
	add_child(barky)
	stars = Label3D.new()
	stars.text = "* * *"
	stars.font_size = 90
	stars.pixel_size = 0.01
	stars.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	stars.no_depth_test = true
	stars.modulate = Color(1.0, 0.9, 0.2)
	stars.visible = false
	add_child(stars)
	doit("idle", 0.0)

func set_model(scene: PackedScene, theight := -1.0) -> void:
	if theight > 0.0:
		target_height = theight
	if meatsack:
		meatsack.queue_free()
	fleshy.clear()
	jigglebox = null
	if scene:
		meatsack = scene.instantiate()
	else:
		meatsack = placeholder()
	add_child(meatsack)
	measure()
	jigglebox = meatsack.find_child("AnimationPlayer", true, false)
	for path in ["res://bigcheese/%smoves.res" % kind, "res://%smoves.res" % kind]:
		if ResourceLoader.exists(path) and jigglebox:
			jigglebox.add_animation_library("x", load(path))
			break
	if jigglebox:
		jigglebox.deterministic = true
		for n in ["idle", "walk", "strut", "perform", "wave", "sitting", "lying", "run"]:
			if jigglebox.has_animation(n):
				jigglebox.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	for blob in meatsack.find_children("*", "MeshInstance3D", true, false):
		fleshy.append(blob)
	if ResourceLoader.exists("res://bigcheese/shaders/rim.gdshader"):
		rimmat = ShaderMaterial.new()
		rimmat.shader = load("res://bigcheese/shaders/rim.gdshader")
		var rc := Color(1.0, 0.85, 0.4)
		if kind == "wolf":
			rc = Color(0.55, 0.7, 1.0)
		elif kind == "kitten":
			rc = Color(1.0, 0.7, 0.5)
		rimmat.set_shader_parameter("rim_col", rc)
		for blob in fleshy:
			var sm: Material = blob.mesh.surface_get_material(0) if blob.mesh else null
			if sm is BaseMaterial3D and sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			blob.material_overlay = rimmat
	elif ResourceLoader.exists("res://evilskin.gdshader"):
		skinny = ShaderMaterial.new()
		skinny.shader = load("res://evilskin.gdshader")

## Works out how big the model really is so any model can be fitted to target_height
func measure() -> void:
	meatsack.scale = Vector3.ONE
	var lo := Vector3(1e9, 1e9, 1e9)
	var hi := Vector3(-1e9, -1e9, -1e9)
	var inv := meatsack.global_transform.affine_inverse()
	for mi in meatsack.find_children("*", "MeshInstance3D", true, false):
		var bb: AABB = inv * mi.global_transform * mi.get_aabb() if mi.is_inside_tree() else mi.get_aabb()
		lo = lo.min(bb.position)
		hi = hi.max(bb.end)
	var h := hi.y - lo.y
	fit = 1.0
	footoff = 0.0
	if target_height > 0.0 and h > 0.001:
		fit = target_height / h
		footoff = -lo.y * fit
	height = target_height if target_height > 0.0 else maxf(h, 1.0) * bigness

func set_aura(on: bool) -> void:
	if on == aura_on:
		return
	aura_on = on
	if not auranode:
		auranode = Node3D.new()
		add_child(auranode)
		aura_parts = CPUParticles3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.55, 0.55)
		var qm := StandardMaterial3D.new()
		qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		qm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		qm.vertex_color_use_as_albedo = true
		qm.albedo_color = Color.WHITE
		var soft := GradientTexture2D.new()
		soft.fill = GradientTexture2D.FILL_RADIAL
		soft.fill_from = Vector2(0.5, 0.5)
		soft.fill_to = Vector2(1.0, 0.5)
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		soft.gradient = g
		soft.width = 64
		soft.height = 64
		qm.albedo_texture = soft
		quad.material = qm
		aura_parts.mesh = quad
		aura_parts.amount = 50
		aura_parts.lifetime = 1.0
		aura_parts.direction = Vector3.UP
		aura_parts.spread = 12.0
		aura_parts.initial_velocity_min = 2.0
		aura_parts.initial_velocity_max = 4.5
		aura_parts.gravity = Vector3.ZERO
		aura_parts.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
		aura_parts.emission_sphere_radius = 1.0
		var ramp := Gradient.new()
		var c := Color(1.0, 0.82, 0.25) if kind != "wolf" else Color(0.55, 0.7, 1.0)
		ramp.set_color(0, Color(c.r, c.g, c.b, 0.9))
		ramp.set_color(1, Color(c.r, c.g, c.b, 0.0))
		aura_parts.color_ramp = ramp
		auranode.add_child(aura_parts)
		aura_light = OmniLight3D.new()
		aura_light.light_color = c
		aura_light.omni_range = 9.0
		aura_light.light_energy = 0.0
		auranode.add_child(aura_light)
	aura_parts.emission_sphere_radius = maxf(0.6, height * 0.16)
	aura_parts.emitting = on
	auranode.position = Vector3(0.0, raise + height * 0.45, 0.0)

func mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m

func placeholder() -> Node3D:
	var root := Node3D.new()
	var add := func(mesh: Mesh, c: Color, at: Vector3) -> void:
		var mi := MeshInstance3D.new()
		mesh.material = mat(c)
		mi.mesh = mesh
		mi.position = at
		root.add_child(mi)
	match kind:
		"kitten":
			add.call(SphereMesh.new(), Color(0.95, 0.75, 0.45), Vector3(0, 0.6, 0))
			var ear := CylinderMesh.new()
			ear.top_radius = 0.0
			ear.bottom_radius = 0.18
			ear.height = 0.35
			add.call(ear, Color(0.95, 0.6, 0.35), Vector3(-0.28, 1.2, 0))
			add.call(ear.duplicate(), Color(0.95, 0.6, 0.35), Vector3(0.28, 1.2, 0))
		"wolf":
			var body := CapsuleMesh.new()
			body.radius = 0.9
			body.height = 3.6
			add.call(body, Color(0.25, 0.25, 0.32), Vector3(0, 1.9, 0))
			var ear := CylinderMesh.new()
			ear.top_radius = 0.0
			ear.bottom_radius = 0.3
			ear.height = 0.9
			add.call(ear, Color(0.2, 0.2, 0.26), Vector3(-0.5, 4.1, 0))
			add.call(ear.duplicate(), Color(0.2, 0.2, 0.26), Vector3(0.5, 4.1, 0))
		_:
			var heights := [2.2, 1.8, 1.4, 1.0]
			var y := 0.0
			for i in 4:
				var c := CylinderMesh.new()
				c.bottom_radius = 0.9 - i * 0.18
				c.top_radius = 0.72 - i * 0.18
				c.height = heights[i]
				add.call(c, Color(0.78, 0.82, 0.88), Vector3(0, y + heights[i] * 0.5, 0))
				y += heights[i]
			var spire := CylinderMesh.new()
			spire.top_radius = 0.0
			spire.bottom_radius = 0.12
			spire.height = 1.4
			add.call(spire, Color(0.9, 0.9, 0.95), Vector3(0, y + 0.7, 0))
	return root

func real(n: String) -> String:
	var want: String = anim_map.get(n, n)
	if not jigglebox:
		return ""
	for cand in [want, "x/" + want, n, "x/" + n]:
		if jigglebox.has_animation(cand):
			return cand
	return ""

func doit(moveo: String, blendy := 0.15, speedo := 1.0) -> void:
	set_aura(moveo in aura_moves)
	var n := real(moveo)
	if n != "":
		jigglebox.play(n, blendy, speedo)
	elif moveo == "dead":
		create_tween().tween_property(meatsack, "rotation:z", PI * 0.5, 0.3)

func bark(sayso: String, howlong := 1.8) -> void:
	barky.text = sayso
	barky.visible = true
	barky.scale = Vector3.ONE * 0.3
	barkclock = howlong
	create_tween().tween_property(barky, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func takehit(owwie: int, yeeter: Vector3) -> void:
	if bossguy:
		if kind == "kitten":
			bossguy.kittenhit(self, owwie, yeeter)
		else:
			bossguy.bossowie(self, owwie, yeeter)

func blinkwhite(howmuch := 1.0) -> void:
	whitey = howmuch
	boingy = 1.0

func seestars(yes: bool) -> void:
	pooped = yes
	stars.visible = yes

func boneat(boney: String) -> Vector3:
	var skel: Skeleton3D = meatsack.find_child("Skeleton3D", true, false)
	if skel and skel.find_bone(boney) >= 0:
		return (skel.global_transform * skel.get_bone_global_pose(skel.find_bone(boney))).origin
	return global_position + Vector3(0.0, 2.0 * bigness, 0.0)

func _process(delta: float) -> void:
	if whitey > 0.0:
		whitey = maxf(0.0, whitey - delta * 7.0)
		if rimmat:
			rimmat.set_shader_parameter("flash", whitey)
		if skinny:
			skinny.set_shader_parameter("whiteout", whitey)
			for blob in fleshy:
				blob.material_overlay = skinny if whitey > 0.01 else null
	boingy = maxf(0.0, boingy - delta * 5.0)
	var squish := sin(boingy * PI * 2.0) * boingy * 0.14
	meatsack.scale = Vector3(1.0 + squish, 1.0 - squish, 1.0 + squish) * fit * bigness * Vector3(flipx, 1.0, 1.0)
	meatsack.position.y = raise + footoff * bigness
	if aura_on and aura_light:
		aura_light.light_energy = 2.5 + sin(Time.get_ticks_msec() * 0.012) * 1.2
	if lookspot != Vector3.INF:
		turnto(lookspot, delta)
	elif lookat:
		turnto(lookat.global_position, delta)
	if barkclock > 0.0:
		barkclock -= delta
		barky.global_position = global_position + Vector3(0.0, height + 0.8 + raise, 0.0)
		barky.visible = barkclock > 0.0
	stars.global_position = global_position + Vector3(0.0, height + 0.3 + raise, 0.0)
	if zoomin:
		stepclock -= delta
		if stepclock <= 0.0:
			stepclock = 0.3
			honker.grabbag("bigstep" if height > 5.0 else "softstep", 4, -4.0 if height > 5.0 else 2.0)

func turnto(where: Vector3, delta: float) -> void:
	var d := where - global_position
	if Vector2(d.x, d.z).length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-10.0 * delta))
