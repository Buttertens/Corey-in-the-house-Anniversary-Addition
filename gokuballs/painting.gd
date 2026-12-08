@tool
extends Node3D

@export var width := 2.0:
	set(value):
		width = value
		rebuild()
@export var height := 1.3:
	set(value):
		height = value
		rebuild()
@export var framewidth := 0.2:
	set(value):
		framewidth = value
		rebuild()
@export_enum("landscape:0", "seascape:1", "engraving:3") var subject := 0:
	set(value):
		subject = value
		rebuild()
@export var glazed := false:
	set(value):
		glazed = value
		rebuild()
@export var lamp := true:
	set(value):
		lamp = value
		rebuild()
@export var railheight := 5.95:
	set(value):
		railheight = value
		rebuild()

var paintingshader := preload("res://painting.gdshader")
var gilt: StandardMaterial3D
var bole: StandardMaterial3D
var linen: StandardMaterial3D

func _ready() -> void:
	rebuild()

func rebuild() -> void:
	if not is_node_ready():
		return
	for child in get_children():
		remove_child(child)
		child.queue_free()
	gilt = makemetal(Color(0.95, 0.74, 0.33), 0.2)
	bole = makemetal(Color(0.5, 0.33, 0.14), 0.45)
	linen = StandardMaterial3D.new()
	linen.albedo_color = Color(0.8, 0.74, 0.6)
	linen.roughness = 0.9
	makecanvas()
	makeframe()
	makebeads()
	makeornaments()
	makecords()
	if lamp:
		makelamp()

func makemetal(color: Color, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 1.0
	mat.roughness = rough
	return mat

func makecanvas() -> void:
	var canvas := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	canvas.mesh = quad
	var mat := ShaderMaterial.new()
	mat.shader = paintingshader
	mat.set_shader_parameter("subject", subject)
	mat.set_shader_parameter("canvassize", Vector2(width, height))
	mat.set_shader_parameter("seed", float(subject) * 7.3 + width)
	canvas.material_override = mat
	add_child(canvas)
	if glazed:
		var glass := MeshInstance3D.new()
		var pane := QuadMesh.new()
		pane.size = Vector2(width, height)
		glass.mesh = pane
		glass.position.z = 0.012
		var glassmat := StandardMaterial3D.new()
		glassmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glassmat.albedo_color = Color(0.9, 0.95, 1.0, 0.07)
		glassmat.roughness = 0.18
		glassmat.metallic_specular = 0.35
		glass.material_override = glassmat
		glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(glass)

func makering(inset: float, band: float, zback: float, zfront: float, mat: Material) -> void:
	var outerw := width + framewidth * 2.0 - inset * 2.0
	var outerh := height + framewidth * 2.0 - inset * 2.0
	var combiner := CSGCombiner3D.new()
	var outer := CSGBox3D.new()
	outer.size = Vector3(outerw, outerh, zfront - zback)
	outer.position.z = (zfront + zback) * 0.5
	outer.material = mat
	combiner.add_child(outer)
	var hole := CSGBox3D.new()
	hole.operation = CSGShape3D.OPERATION_SUBTRACTION
	hole.size = Vector3(outerw - band * 2.0, outerh - band * 2.0, 1.0)
	combiner.add_child(hole)
	add_child(combiner)

func makeframe() -> void:
	var f := framewidth
	makering(0.0, f * 0.25, -0.05, 0.1, gilt)
	makering(f * 0.25, f * 0.45, -0.05, 0.035, bole)
	makering(f * 0.7, f * 0.15, -0.05, 0.08, gilt)
	makering(f * 0.85, f * 0.15, -0.05, 0.015, linen if subject != 3 else gilt)

func beadrow(inset: float, z: float, radius: float, spacing: float, stretch: float, mat: Material) -> void:
	var halfw := width * 0.5 + framewidth - inset
	var halfh := height * 0.5 + framewidth - inset
	var transforms: Array[Transform3D] = []
	var countx := int(halfw * 2.0 / spacing)
	var county := int(halfh * 2.0 / spacing)
	for i in countx + 1:
		var x := -halfw + halfw * 2.0 * float(i) / float(countx)
		for side in [-1.0, 1.0]:
			transforms.append(Transform3D(Basis.from_scale(Vector3(stretch, 1.0, 0.8)), Vector3(x, halfh * side, z)))
	for i in range(1, county):
		var y := -halfh + halfh * 2.0 * float(i) / float(county)
		for side in [-1.0, 1.0]:
			transforms.append(Transform3D(Basis.from_scale(Vector3(1.0, stretch, 0.8)), Vector3(halfw * side, y, z)))
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 10
	sphere.rings = 5
	sphere.material = mat
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = sphere
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i, transforms[i])
	var holder := MultiMeshInstance3D.new()
	holder.multimesh = multi
	add_child(holder)

func makebeads() -> void:
	var f := framewidth
	beadrow(f * 0.125, 0.1, f * 0.075, f * 0.26, 1.7, gilt)
	beadrow(f * 0.775, 0.08, f * 0.045, f * 0.13, 1.0, gilt)

func addsphere(pos: Vector3, radius: float, scale3: Vector3, mat: Material, tilt := 0.0) -> void:
	var ball := CSGSphere3D.new()
	ball.radius = radius
	ball.radial_segments = 16
	ball.rings = 8
	ball.material = mat
	ball.transform = Transform3D(Basis(Vector3.BACK, tilt).scaled(scale3), pos)
	add_child(ball)

func makeornaments() -> void:
	var f := framewidth
	var cx := width * 0.5 + f * 0.5
	var cy := height * 0.5 + f * 0.5
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var corner := Vector3(cx * sx, cy * sy, 0.1)
			addsphere(corner, f * 0.4, Vector3(1.0, 1.0, 0.45), gilt)
			addsphere(corner + Vector3(-sx * f * 0.55, 0.0, -0.01), f * 0.3, Vector3(1.6, 0.6, 0.4), gilt)
			addsphere(corner + Vector3(0.0, -sy * f * 0.55, -0.01), f * 0.3, Vector3(0.6, 1.6, 0.4), gilt)
			addsphere(corner + Vector3(0.0, 0.0, 0.05), f * 0.14, Vector3.ONE, bole)
	var top := height * 0.5 + f
	var crest := CSGCylinder3D.new()
	crest.radius = f * 0.95
	crest.height = 0.07
	crest.sides = 24
	crest.material = gilt
	crest.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, top - f * 0.15, 0.05))
	add_child(crest)
	for i in 7:
		var angle := lerpf(-1.25, 1.25, float(i) / 6.0)
		var rib := CSGBox3D.new()
		rib.size = Vector3(f * 0.08, f * 0.85, 0.04)
		rib.material = bole if i % 2 == 0 else gilt
		var ribbasis := Basis(Vector3.BACK, angle)
		rib.transform = Transform3D(ribbasis, Vector3(0.0, top - f * 0.15, 0.1) + ribbasis * Vector3(0.0, f * 0.42, 0.0))
		add_child(rib)
	addsphere(Vector3(0.0, top - f * 0.12, 0.12), f * 0.17, Vector3.ONE, gilt)
	for sx in [-1.0, 1.0]:
		addsphere(Vector3(sx * f * 1.05, top - f * 0.05, 0.08), f * 0.22, Vector3(1.0, 1.0, 0.6), gilt)
		addsphere(Vector3(sx * f * 1.45, top - f * 0.15, 0.07), f * 0.15, Vector3(1.4, 0.8, 0.5), gilt, sx * 0.4)
	addsphere(Vector3(0.0, -height * 0.5 - f * 0.5, 0.1), f * 0.32, Vector3(1.5, 0.9, 0.45), gilt)
	addsphere(Vector3(0.0, -height * 0.5 - f * 0.5, 0.14), f * 0.12, Vector3.ONE, bole)

func makecords() -> void:
	var railtop := railheight - global_position.y
	var hook := Vector3(0.0, railtop, -0.035)
	if railtop < height * 0.5 + framewidth * 2.0:
		return
	for sx in [-1.0, 1.0]:
		var start := Vector3(sx * width * 0.32, height * 0.5 + framewidth * 0.6, -0.035)
		var along := hook - start
		var cord := MeshInstance3D.new()
		var tube := CylinderMesh.new()
		tube.top_radius = 0.008
		tube.bottom_radius = 0.008
		tube.height = along.length()
		tube.radial_segments = 6
		tube.material = bole
		cord.mesh = tube
		var up := along.normalized()
		var side := up.cross(Vector3.BACK).normalized()
		var forward := side.cross(up)
		cord.transform = Transform3D(Basis(side, up, forward), start + along * 0.5)
		add_child(cord)
	addsphere(hook + Vector3(0.0, 0.0, 0.02), 0.045, Vector3(1.0, 1.0, 0.5), gilt)
	addsphere(hook + Vector3(0.0, 0.0, 0.05), 0.02, Vector3.ONE, bole)

func makelamp() -> void:
	var lampy := height * 0.5 + framewidth * 2.0 + 0.12
	var reach := 0.32
	var arm := CSGCylinder3D.new()
	arm.radius = 0.018
	arm.height = reach + 0.05
	arm.material = gilt
	arm.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, lampy, reach * 0.5 - 0.05))
	add_child(arm)
	var plate := CSGCylinder3D.new()
	plate.radius = 0.06
	plate.height = 0.03
	plate.material = gilt
	plate.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, lampy, -0.045))
	add_child(plate)
	var hood := CSGCylinder3D.new()
	hood.radius = 0.065
	hood.height = maxf(width * 0.45, 0.35)
	hood.sides = 20
	hood.material = gilt
	hood.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.0, lampy, reach))
	add_child(hood)
	for sx in [-1.0, 1.0]:
		addsphere(Vector3(sx * hood.height * 0.5, lampy, reach), 0.04, Vector3.ONE, gilt)
	var tube := CSGCylinder3D.new()
	tube.radius = 0.025
	tube.height = hood.height * 0.92
	var tubemat := StandardMaterial3D.new()
	tubemat.albedo_color = Color(1.0, 0.92, 0.7)
	tubemat.emission_enabled = true
	tubemat.emission = Color(1.0, 0.85, 0.55)
	tubemat.emission_energy_multiplier = 1.0
	tube.material = tubemat
	tube.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.0, lampy - 0.05, reach - 0.01))
	add_child(tube)
	var spot := SpotLight3D.new()
	var lightpos := Vector3(0.0, lampy - 0.06, reach)
	spot.transform = Transform3D(Basis(), lightpos).looking_at(Vector3(0.0, -height * 0.15, 0.0), Vector3.BACK)
	var reachdist := lightpos.length()
	spot.spot_range = reachdist * 2.2
	spot.spot_angle = clampf(rad_to_deg(atan2(height * 0.6 + framewidth, reachdist)) + 8.0, 20.0, 70.0)
	spot.light_color = Color(1.0, 0.86, 0.62)
	spot.light_energy = 0.8 if subject == 3 else 1.3
	spot.light_volumetric_fog_energy = 0.4
	add_child(spot)
