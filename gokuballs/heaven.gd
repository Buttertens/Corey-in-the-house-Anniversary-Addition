extends Node3D

var yapper := "Corey you and only you... will be in the house"
var blorbo := 25
var ouchie := Vector3.ZERO
var wigwam := Vector3.ZERO
var kerplunk := Vector3.ZERO
var fizzbin := Vector3.ZERO
var jiggly := 0.0
var skrunkly := false
var glorp: Tween
var santafnfmod := 0.0
var angelz: AudioStreamPlayer

@onready var gumbo: Camera3D = $cam
@onready var dingus: CharacterBody3D = $cory
@onready var fizzlord: Node3D = $pepsiman
@onready var bingus: AnimationPlayer = $pepsiman/AnimationPlayer
@onready var bleachy: ColorRect = $ui/whiteout
@onready var yapbox: Control = $ui/talkbox
@onready var wordsalad: Label = $ui/talkbox/words
@onready var butterlamp: OmniLight3D = $throneglow

func _ready() -> void:
	dingus.wiggleok = false
	dingus.layinstant()
	bingus.get_animation("sit").loop_mode = Animation.LOOP_LINEAR
	bingus.play("sit")
	chromeify()
	addhalo()
	get_node("cloudz")
	yapbox.visible = false
	wordsalad.text = yapper
	wordsalad.visible_characters = 0
	bleachy.modulate.a = 1.0
	angelz = AudioStreamPlayer.new()
	angelz.stream = honker.loopy("heavenloop")
	add_child(angelz)
	angelz.play()
	honker.toot("heavenopen")
	run()

func _process(delta: float) -> void:
	santafnfmod += delta
	butterlamp.light_energy = 6.0 + sin(santafnfmod * 2.0) * 1.5
	gumbo.h_offset = randf_range(-1.0, 1.0) * jiggly
	gumbo.v_offset = randf_range(-1.0, 1.0) * jiggly
	jiggly = move_toward(jiggly, 0.0, delta * 0.6)
	if not skrunkly:
		honker.mumble(wordsalad, "yappepsi", honker.grumbly)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_SPACE or event.physical_keycode == KEY_ENTER):
		get_viewport().set_input_as_handled()
		leave()

func chromeify() -> void:
	var drippy := StandardMaterial3D.new()
	drippy.albedo_texture = load("res://heaven/pepsitex.png")
	drippy.metallic = 1.0
	drippy.metallic_texture = load("res://heaven/pepsishiny.png")
	drippy.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	drippy.roughness = 0.16
	drippy.metallic_specular = 0.7
	drippy.rim_enabled = true
	drippy.rim = 0.35
	drippy.clearcoat_enabled = true
	drippy.clearcoat = 0.8
	drippy.clearcoat_roughness = 0.1
	for blobule in fizzlord.find_children("*", "MeshInstance3D", true, false):
		(blobule as MeshInstance3D).material_override = drippy

func addhalo() -> void:
	var bonezone := fizzlord.find_child("Skeleton3D", true, false) as Skeleton3D
	if bonezone == null:
		return
	var noggin := BoneAttachment3D.new()
	noggin.bone_name = "head"
	bonezone.add_child(noggin)
	var donut := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.1
	ring.outer_radius = 0.13
	donut.mesh = ring
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.85, 0.35)
	gold.emission_enabled = true
	gold.emission = Color(1.0, 0.8, 0.3)
	gold.emission_energy_multiplier = 6.0
	donut.material_override = gold
	donut.position = Vector3(0.0, 0.34, 0.0)
	noggin.add_child(donut)

func nap(mississippis: float) -> void:
	await get_tree().create_timer(mississippis, false).timeout

func shot(hereish: Vector3, thereish: Vector3, peepa: Vector3, peepb: Vector3, mississippis: float) -> void:
	ouchie = hereish
	wigwam = thereish
	kerplunk = peepa
	fizzbin = peepb
	if glorp:
		glorp.kill()
	glorp = create_tween()
	glorp.tween_method(camzoop, 0.0, 1.0, mississippis).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	camzoop(0.0)

func camzoop(t: float) -> void:
	var zorp := ouchie.lerp(wigwam, t)
	var squint := kerplunk.lerp(fizzbin, t)
	gumbo.global_transform = Transform3D(Basis(), zorp).looking_at(squint)

func yap(lettera: int, letterb: int, mississippis: float) -> void:
	var clacky := create_tween()
	clacky.tween_property(wordsalad, "visible_characters", letterb, mississippis).from(lettera)
	await clacky.finished

func run() -> void:
	shot(Vector3(-60.0, -16.0, 12.0), Vector3(-96.0, -22.0, 10.0), Vector3(-175.0, -16.0, 0.0), Vector3(-150.0, -24.0, 0.0), 4.6)
	create_tween().tween_property(bleachy, "modulate:a", 0.0, 2.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await nap(4.4)
	if skrunkly:
		return
	shot(Vector3(-120.5, -32.4, 5.8), Vector3(-121.5, -32.0, 4.2), Vector3(-125.0, -33.4, 0.0), Vector3(-126.5, -31.2, 0.0), 3.8)
	await nap(0.9)
	dingus.getup()
	await nap(2.9)
	if skrunkly:
		return
	shot(Vector3(-121.0, -30.6, 6.5), Vector3(-123.5, -31.0, 4.5), Vector3(-174.0, -14.0, -4.0), Vector3(-174.0, -11.0, -3.0), 3.2)
	honker.toot("reveal")
	await nap(3.0)
	if skrunkly:
		return
	shot(Vector3(-150.0, -28.0, -9.0), Vector3(-156.0, -25.5, -6.5), Vector3(-173.0, -10.0, 0.0), Vector3(-173.0, -9.0, 0.0), 4.2)
	bingus.play("point", 0.4)
	honker.toot("point")
	yapbox.visible = true
	await nap(0.5)
	await yap(0, blorbo, 1.7)
	await nap(0.9)
	if skrunkly:
		return
	shot(Vector3(-168.0, -5.0, 7.0), Vector3(-164.0, -8.0, 4.5), Vector3(-128.0, -33.0, 0.0), Vector3(-128.0, -32.0, 0.0), 3.0)
	await yap(blorbo, yapper.length(), 1.3)
	jiggly = 0.35
	if not skrunkly:
		honker.toot("boom")
	await nap(1.8)
	leave()

func leave() -> void:
	if skrunkly:
		return
	skrunkly = true
	honker.shush(0.6)
	honker.toot("whiteout")
	create_tween().tween_property(angelz, "volume_db", -50.0, 0.9).set_ease(Tween.EASE_IN)
	var kablooey := create_tween()
	kablooey.tween_property(bleachy, "modulate:a", 1.0, 0.9).set_ease(Tween.EASE_IN)
	kablooey.tween_callback(func() -> void: get_tree().change_scene_to_file("res://bedroom.tscn"))
