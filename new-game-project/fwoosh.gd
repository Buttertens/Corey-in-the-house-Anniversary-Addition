extends Node3D

var sparkies: Array[GPUParticles3D] = []
var fireys: Array[GPUParticles3D] = []
var smokeys: Array[GPUParticles3D] = []
var blinkers: Array[OmniLight3D] = []
var sparknext := 0
var firenext := 0
var smokenext := 0
var blinknext := 0
var ringy: Array[Dictionary] = []
var circley: Array[Dictionary] = []
var laney: Array[Dictionary] = []

func _ready() -> void:
	var soft := GradientTexture2D.new()
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	soft.gradient = Gradient.new()
	soft.gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	soft.gradient.colors = PackedColorArray([Color.WHITE, Color(1.0, 1.0, 1.0, 0.65), Color(1.0, 1.0, 1.0, 0.0)])
	for i in 14:
		sparkies.append(puffer(26, 0.55, soft, true, Vector2(0.1, 0.62), Vector2(6.0, 15.0), Vector3(0.0, -16.0, 0.0), [Color(1, 1, 1, 1), Color(1, 1, 1, 0)], [1.0, 0.0], true))
	for i in 12:
		fireys.append(puffer(22, 0.7, soft, true, Vector2(2.4, 2.4), Vector2(2.0, 7.0), Vector3(0.0, 3.0, 0.0), [Color(1.0, 0.95, 0.6, 1.0), Color(1.0, 0.45, 0.08, 0.9), Color(0.5, 0.05, 0.0, 0.0)], [0.5, 1.4], false))
	for i in 12:
		smokeys.append(puffer(16, 1.5, soft, false, Vector2(2.8, 2.8), Vector2(1.0, 4.5), Vector3(0.0, 1.2, 0.0), [Color(0.5, 0.46, 0.42, 0.0), Color(0.42, 0.38, 0.35, 0.5), Color(0.3, 0.28, 0.27, 0.0)], [0.6, 1.8], false))
	for i in 8:
		var l := OmniLight3D.new()
		l.omni_range = 9.0
		l.light_energy = 0.0
		l.visible = false
		add_child(l)
		blinkers.append(l)

func puffer(count: int, longevity: float, pic: Texture2D, addy: bool, size: Vector2, zippy: Vector2, pull: Vector3, paints: Array, growy: Array, stretchy: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = count
	p.lifetime = longevity
	p.visibility_aabb = AABB(Vector3(-12.0, -6.0, -12.0), Vector3(24.0, 18.0, 24.0))
	var brain := ParticleProcessMaterial.new()
	brain.direction = Vector3.UP
	brain.spread = 180.0
	brain.initial_velocity_min = zippy.x
	brain.initial_velocity_max = zippy.y
	brain.gravity = pull
	brain.damping_min = 2.0
	brain.damping_max = 5.0
	brain.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	brain.emission_sphere_radius = 0.25
	brain.scale_min = 0.6
	brain.scale_max = 1.2
	brain.particle_flag_align_y = stretchy
	if not stretchy:
		brain.angle_min = -180.0
		brain.angle_max = 180.0
	var fade := Gradient.new()
	var offs := PackedFloat32Array()
	for i in paints.size():
		offs.append(float(i) / float(paints.size() - 1))
	fade.offsets = offs
	fade.colors = PackedColorArray(paints)
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	brain.color_ramp = ramp
	var bendy := Curve.new()
	bendy.add_point(Vector2(0.0, growy[0] / 2.0))
	bendy.add_point(Vector2(1.0, growy[1] / 2.0))
	var bendtex := CurveTexture.new()
	bendtex.curve = bendy
	brain.scale_curve = bendtex
	p.process_material = brain
	var quad := QuadMesh.new()
	quad.size = size * 1.6
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if addy else BaseMaterial3D.BLEND_MODE_MIX
	paint.vertex_color_use_as_albedo = true
	paint.albedo_texture = pic
	paint.disable_fog = true
	if stretchy:
		paint.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
		p.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
		paint.albedo_color = Color(2.6, 2.6, 2.6)
	else:
		paint.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		paint.billboard_keep_scale = true
		paint.albedo_color = Color(1.5, 1.5, 1.5) if addy else Color.WHITE
	quad.material = paint
	p.draw_pass_1 = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p

func sparks(where: Vector3, crayon: Color, big := 1.0) -> void:
	var p := sparkies[sparknext]
	sparknext = (sparknext + 1) % sparkies.size()
	p.global_position = where
	p.scale = Vector3.ONE * big
	(p.process_material as ParticleProcessMaterial).color = crayon
	p.restart()

func smoke(where: Vector3, big := 1.0) -> void:
	var p := smokeys[smokenext]
	smokenext = (smokenext + 1) % smokeys.size()
	p.global_position = where
	p.scale = Vector3.ONE * big
	p.restart()

func kaboom(where: Vector3, big := 1.0, crayon := Color.WHITE) -> void:
	var p := fireys[firenext]
	firenext = (firenext + 1) % fireys.size()
	p.global_position = where
	p.scale = Vector3.ONE * big
	(p.process_material as ParticleProcessMaterial).color = crayon
	p.restart()
	smoke(where + Vector3(0.0, 0.5, 0.0), big)
	blink(where + Vector3(0.0, 1.5, 0.0), Color(1.0, 0.6, 0.25) * crayon, 7.0 * big, 0.3)

func blink(where: Vector3, crayon: Color, bright: float, howlong: float) -> void:
	var l := blinkers[blinknext]
	blinknext = (blinknext + 1) % blinkers.size()
	l.global_position = where
	l.light_color = crayon
	l.light_energy = bright
	l.visible = true
	var dim := l.create_tween()
	dim.tween_property(l, "light_energy", 0.0, howlong)
	dim.tween_callback(l.hide)

func floorpic(shady: String, wide: Vector2, where: Vector3, lifty: float) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = wide
	n.mesh = q
	var paint := ShaderMaterial.new()
	paint.shader = load("res://" + shady + ".gdshader")
	n.material_override = paint
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	n.global_position = Vector3(where.x, lifty, where.z)
	return n

func shocky(where: Vector3, zippy: float, farout: float, hurts := true) -> void:
	var n := floorpic("shockring", Vector2.ONE * (farout + 2.0) * 2.0, where, 0.35)
	n.material_override.set_shader_parameter("halfy", farout + 2.0)
	ringy.append({"pic": n, "spot": where, "r": 0.6, "zip": zippy, "far": farout, "hurts": hurts, "got": false})

func uhohcircle(where: Vector3, big: float, howlong: float) -> void:
	var n := floorpic("uhoh", Vector2.ONE * big * 2.0, where, 0.12)
	n.material_override.set_shader_parameter("chonk", Vector2.ONE * big * 2.0)
	circley.append({"pic": n, "t": 0.0, "long": howlong})

func uhohlane(where: Vector3, yaw: float, wide: float, longy: float, warny: float, blasty: float) -> void:
	var n := floorpic("uhoh", Vector2(wide, longy), where, 0.14)
	n.rotation.y = yaw
	n.material_override.set_shader_parameter("boxy", 1.0)
	n.material_override.set_shader_parameter("chonk", Vector2(wide, longy))
	laney.append({"pic": n, "spot": where, "yaw": yaw, "wide": wide, "longy": longy, "t": 0.0, "warn": warny, "blast": blasty, "got": false})

func _physics_process(delta: float) -> void:
	for i in range(ringy.size() - 1, -1, -1):
		var o := ringy[i]
		o.r += o.zip * delta
		o.pic.material_override.set_shader_parameter("howbig", o.r)
		o.pic.material_override.set_shader_parameter("oomph", 1.0 - smoothstep(0.75, 1.0, o.r / o.far))
		if o.r > o.far:
			o.pic.queue_free()
			ringy.remove_at(i)
	for i in range(circley.size() - 1, -1, -1):
		var o := circley[i]
		o.t += delta
		o.pic.material_override.set_shader_parameter("filly", o.t / o.long * 0.9)
		if o.t >= o.long:
			o.pic.queue_free()
			circley.remove_at(i)
	for i in range(laney.size() - 1, -1, -1):
		var o := laney[i]
		o.t += delta
		o.pic.material_override.set_shader_parameter("filly", minf(1.0, o.t / o.warn))
		if o.t >= o.warn:
			var u: float = (o.t - o.warn) / o.blast
			o.pic.material_override.set_shader_parameter("smack", 1.0 - u)
			o.pic.material_override.set_shader_parameter("paint", Color(0.93, 0.91, 0.86, 1.0 - u * u))
			if u >= 1.0:
				o.pic.queue_free()
				laney.remove_at(i)

func zapped(who: Vector3) -> bool:
	for o in ringy:
		if o.hurts and not o.got and absf(Vector2(who.x - o.spot.x, who.z - o.spot.z).length() - o.r) < 0.45:
			o.got = true
			return true
	for o in laney:
		if o.t >= o.warn and not o.got and o.t - o.warn < o.blast * 0.6:
			var d: Vector3 = (who - o.spot).rotated(Vector3.UP, -o.yaw)
			if absf(d.x) < o.wide * 0.43 and absf(d.z) < o.longy * 0.5:
				o.got = true
				return true
	return false

func hushup() -> void:
	for o in ringy + circley + laney:
		o.pic.queue_free()
	ringy.clear()
	circley.clear()
	laney.clear()