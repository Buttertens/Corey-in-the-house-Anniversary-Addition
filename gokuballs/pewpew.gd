extends MultiMeshInstance3D

var howmany := 0
var maxy := 900
var tummyheight := 1.6
var fatness := 0.2
var spots := PackedVector2Array()
var zooms := PackedVector2Array()
var oldness := PackedFloat32Array()
var expiry := PackedFloat32Array()
var curly := PackedFloat32Array()
var speedy := PackedFloat32Array()
var tally := PackedFloat32Array()
var chonk := PackedFloat32Array()
var paints := PackedColorArray()
var grazed := PackedByteArray()
var spinny := 0.0
var squonk := 0.0
var goop := PackedFloat32Array()
var fence := Rect2(-14.2, -8.0, 28.4, 21.2)

static func bulletshape(fatty: float, longy: float) -> ArrayMesh:
	var wiggles: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(0.84, 0.0), Vector2(0.84, 0.012), Vector2(1.0, 0.05), Vector2(1.0, 0.385), Vector2(0.93, 0.4), Vector2(0.93, 0.43), Vector2(1.0, 0.445), Vector2(1.0, 0.5)]
	for i in range(1, 13):
		var u := float(i) / 12.0
		wiggles.append(Vector2(sqrt(maxf(0.0, 1.0 - pow(u, 2.2))), 0.5 + 0.5 * u))
	var clay := SurfaceTool.new()
	clay.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rounds := 20
	for i in wiggles.size() - 1:
		var lo := wiggles[i]
		var hi := wiggles[i + 1]
		for k in rounds:
			for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)]:
				var w := hi if c.y == 1 else lo
				var ang := TAU * float(k + c.x) / float(rounds)
				var tilt := Vector2((hi.y - lo.y) * longy, (lo.x - hi.x) * fatty).normalized()
				if i >= 8:
					var u := (w.y - 0.5) * 2.0
					tilt = Vector2(w.x / fatty, 2.0 * pow(maxf(u, 0.001), 1.2) / longy).normalized()
				clay.set_normal(Vector3(cos(ang) * tilt.x, tilt.y, sin(ang) * tilt.x))
				clay.set_uv(Vector2(float(k + c.x) / float(rounds), w.y))
				clay.add_vertex(Vector3(cos(ang) * w.x * fatty, (w.y - 0.5) * longy, sin(ang) * w.x * fatty))
	return clay.commit()

static func discshape(wide: float) -> ArrayMesh:
	var clay := SurfaceTool.new()
	clay.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rounds := 28
	var tippy := Basis(Vector3.RIGHT, 0.2)
	for k in rounds:
		for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)]:
			var ang := TAU * float(k + c.x) / float(rounds)
			var r := 1.0 if c.y == 1 else 0.13
			clay.set_normal(tippy * Vector3(0.0, 0.0, -1.0))
			clay.set_uv(Vector2(r, float(k + c.x) / float(rounds)))
			clay.add_vertex(tippy * Vector3(cos(ang) * r * wide, sin(ang) * r * wide, 0.0))
	return clay.commit()

func makereal(whatpaint := "coppery") -> void:
	var shiny := ShaderMaterial.new()
	shiny.shader = load("res://" + whatpaint + ".gdshader")
	material_override = shiny
	layers = 3

func cook(shapey: Mesh, pilly: bool, fatty: float, wobble: float) -> void:
	fatness = fatty
	spinny = wobble
	spots.resize(maxy)
	zooms.resize(maxy)
	oldness.resize(maxy)
	expiry.resize(maxy)
	curly.resize(maxy)
	speedy.resize(maxy)
	tally.resize(maxy)
	chonk.resize(maxy)
	paints.resize(maxy)
	grazed.resize(maxy)
	goop.resize(maxy * 16)
	var paintjob := ShaderMaterial.new()
	paintjob.shader = load("res://pewpew.gdshader")
	paintjob.set_shader_parameter("pilly", 1.0 if pilly else 0.0)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = shapey
	multimesh.instance_count = maxy
	multimesh.visible_instance_count = 0
	multimesh.custom_aabb = AABB(Vector3(-40.0, -5.0, -40.0), Vector3(80.0, 20.0, 80.0))
	material_override = paintjob
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED

func spit(fromhere: Vector3, aimy: float, zippy: float, crayon: Color, bendy := 0.0, revup := 0.0, longevity := 9.0, size := 1.0) -> void:
	if howmany >= maxy:
		return
	var i := howmany
	howmany += 1
	spots[i] = Vector2(fromhere.x, fromhere.z)
	zooms[i] = Vector2(sin(aimy), cos(aimy)) * zippy
	oldness[i] = 0.0
	expiry[i] = longevity
	curly[i] = bendy
	speedy[i] = revup
	tally[i] = fromhere.y
	chonk[i] = size
	paints[i] = crayon
	grazed[i] = 0

func yoink(i: int) -> void:
	howmany -= 1
	var j := howmany
	if i == j:
		return
	spots[i] = spots[j]
	zooms[i] = zooms[j]
	oldness[i] = oldness[j]
	expiry[i] = expiry[j]
	curly[i] = curly[j]
	speedy[i] = speedy[j]
	tally[i] = tally[j]
	chonk[i] = chonk[j]
	paints[i] = paints[j]
	grazed[i] = grazed[j]

func _physics_process(delta: float) -> void:
	squonk += delta
	var sinky := 1.0 - exp(-7.0 * delta)
	var i := 0
	while i < howmany:
		var v := zooms[i]
		if curly[i] != 0.0:
			v = v.rotated(curly[i] * delta)
		if speedy[i] != 0.0:
			v += v.normalized() * speedy[i] * delta
		zooms[i] = v
		var p := spots[i] + v * delta
		spots[i] = p
		oldness[i] += delta
		tally[i] += (tummyheight - tally[i]) * sinky
		if oldness[i] > expiry[i] or not fence.has_point(p):
			yoink(i)
		else:
			i += 1
	smear()

func smear() -> void:
	for i in howmany:
		var v := zooms[i].normalized()
		var big := chonk[i] * minf(1.0, 0.35 + oldness[i] * 7.0) * minf(1.0, (expiry[i] - oldness[i]) * 5.0 + 0.05)
		var k := i * 16
		var paint := paints[i]
		var fwd := v
		if spinny != 0.0:
			fwd = v.rotated(squonk * spinny + float(i))
		goop[k] = fwd.y * big
		goop[k + 1] = fwd.x * big
		goop[k + 2] = 0.0
		goop[k + 3] = spots[i].x
		goop[k + 4] = 0.0
		goop[k + 5] = 0.0
		goop[k + 6] = -big
		goop[k + 7] = tally[i]
		goop[k + 8] = -fwd.x * big
		goop[k + 9] = fwd.y * big
		goop[k + 10] = 0.0
		goop[k + 11] = spots[i].y
		goop[k + 12] = paint.r
		goop[k + 13] = paint.g
		goop[k + 14] = paint.b
		goop[k + 15] = 1.0
	multimesh.buffer = goop
	multimesh.visible_instance_count = howmany

func poked(who: Vector3, tubby: float) -> int:
	var here := Vector2(who.x, who.z)
	for i in howmany:
		var r := tubby + fatness * chonk[i]
		if oldness[i] > 0.08 and here.distance_squared_to(spots[i]) < r * r:
			return i
	return -1

func closeshaves(who: Vector3, tubby: float) -> int:
	var here := Vector2(who.x, who.z)
	var lucky := 0
	for i in howmany:
		if grazed[i] == 0 and here.distance_squared_to(spots[i]) < tubby * tubby:
			grazed[i] = 1
			lucky += 1
	return lucky

func sweep(who: Vector3, reachy: float, yaw: float, halfsies: float) -> PackedVector3Array:
	var here := Vector2(who.x, who.z)
	var gone := PackedVector3Array()
	var i := 0
	while i < howmany:
		var d := spots[i] - here
		if d.length_squared() < reachy * reachy and absf(angle_difference(atan2(d.x, d.y), yaw)) < halfsies:
			gone.append(Vector3(spots[i].x, tally[i], spots[i].y))
			yoink(i)
		else:
			i += 1
	return gone

func poofall() -> PackedVector3Array:
	var gone := PackedVector3Array()
	for i in howmany:
		gone.append(Vector3(spots[i].x, tally[i], spots[i].y))
	howmany = 0
	return gone