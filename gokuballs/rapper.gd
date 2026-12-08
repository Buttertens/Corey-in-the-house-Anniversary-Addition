extends Node3D

var whoami := ""
var meatsack: Node3D
var jigglebox: AnimationPlayer
var rattly: Skeleton3D
var skinny: ShaderMaterial
var fleshy: Array[MeshInstance3D] = []
var tubby := 0.8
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
var shadowy: Node3D

func hatch(who: String, whatglb: String, size := 1.0) -> void:
	whoami = who
	bigness = size
	meatsack = load("res://" + whatglb + ".glb").instantiate()
	add_child(meatsack)
	meatsack.scale = Vector3.ONE * size
	jigglebox = meatsack.find_child("AnimationPlayer", true, false)
	rattly = meatsack.find_child("Skeleton3D", true, false)
	jigglebox.add_animation_library("x", load("res://" + whatglb + "moves.res"))
	for bop in ["idle", "walk", "strut", "perform", "sitting", "lying"]:
		jigglebox.get_animation(bop).loop_mode = Animation.LOOP_LINEAR
	skinny = ShaderMaterial.new()
	skinny.shader = load("res://evilskin.gdshader")
	for blob in meatsack.find_children("*", "MeshInstance3D", true, false):
		fleshy.append(blob)
	tubby = 0.8 * size
	barky = Label3D.new()
	barky.font = load("res://chickenscratch.ttf")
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
	doit("idle", 0.0)

func doit(moveo: String, blendy := 0.15, speedo := 1.0) -> void:
	var full := "x/" + moveo if jigglebox.has_animation("x/" + moveo) else moveo
	if jigglebox.current_animation == full and jigglebox.get_animation(full).loop_mode != Animation.LOOP_NONE:
		jigglebox.speed_scale = 1.0
		return
	if jigglebox.current_animation == full:
		jigglebox.stop(true)
	jigglebox.play(full, blendy, speedo)

func holdthis(whatglb: String, size: float, scooch: Vector3, leftie := false) -> Node3D:
	var pinny := BoneAttachment3D.new()
	pinny.bone_name = "hand.L" if leftie else "hand.R"
	rattly.add_child(pinny)
	var thingy: Node3D = load("res://" + whatglb + ".glb").instantiate()
	pinny.add_child(thingy)
	thingy.transform = Transform3D(Basis(Vector3.RIGHT, Vector3(0.0, 0.0, -1.0), Vector3(0.0, 1.0, 0.0)).scaled_local(Vector3.ONE * size), scooch)
	return thingy

func boneat(boney: String) -> Vector3:
	return (rattly.global_transform * rattly.get_bone_global_pose(rattly.find_bone(boney))).origin

func bark(sayso: String, howlong := 1.8) -> void:
	barky.text = sayso
	barky.visible = true
	barky.scale = Vector3.ONE * 0.3
	barkclock = howlong
	create_tween().tween_property(barky, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func takehit(owwie: int, yeeter: Vector3) -> void:
	if bossguy:
		bossguy.bossowie(self, owwie, yeeter)

func blinkwhite(howmuch := 1.0) -> void:
	whitey = howmuch
	boingy = 1.0

func nastiness(howmuch: float) -> void:
	skinny.set_shader_parameter("nasty", howmuch)
	overlayup()

func overlayup() -> void:
	var need: bool = whitey > 0.01 or skinny.get_shader_parameter("nasty") != null and skinny.get_shader_parameter("nasty") > 0.0 or skinny.get_shader_parameter("blackout") != null and skinny.get_shader_parameter("blackout") > 0.0
	for blob in fleshy:
		blob.material_overlay = skinny if need else null

func seestars(yes: bool) -> void:
	pooped = yes

func _process(delta: float) -> void:
	if whitey > 0.0:
		whitey = maxf(0.0, whitey - delta * 7.0)
		skinny.set_shader_parameter("whiteout", whitey)
		overlayup()
	boingy = maxf(0.0, boingy - delta * 5.0)
	var squish := sin(boingy * PI * 2.0) * boingy * 0.14
	meatsack.scale = Vector3(1.0 + squish, 1.0 - squish, 1.0 + squish) * bigness
	if lookspot != Vector3.INF:
		turnto(lookspot, delta)
	elif lookat:
		turnto(lookat.global_position, delta)
	if barkclock > 0.0:
		barkclock -= delta
		barky.global_position = global_position + Vector3(0.0, 4.6 * bigness + meatsack.position.y, 0.0)
		barky.visible = barkclock > 0.0
	if zoomin:
		stepclock -= delta
		if stepclock <= 0.0:
			stepclock = 0.24
			honker.grabbag("bigstep" if bigness > 1.2 else "softstep", 4, -4.0 if bigness > 1.2 else 2.0)

func turnto(where: Vector3, delta: float) -> void:
	var d := where - global_position
	if Vector2(d.x, d.z).length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-10.0 * delta))