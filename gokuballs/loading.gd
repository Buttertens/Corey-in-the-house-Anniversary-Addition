extends Control

var whereto := "res://arena.tscn"
var gloopy := 0.0
var tickytock := 0.0
var donezo := false
var lazyness := 2.8
var hiccup := 0.0
var hopcount := 0
var ladder: Array[int] = [-6, -5, 0, 1, 6, 7, 12, 13, 18, 19, 24]

@onready var spinboi: Node3D = $spinbox/tinycory
@onready var boogie: AnimationPlayer = $spinbox/tinycory/AnimationPlayer
@onready var peephole: TextureRect = $frame/art/dot/peephole
@onready var gooey: ShaderMaterial = $frame/art.material
@onready var spinbox: SubViewport = $spinbox

func _ready() -> void:
	whereto = get_tree().get_meta("whereto", whereto)
	lazyness = get_tree().get_meta("lazyness", lazyness)
	for crumb in ["whereto", "lazyness"]:
		if get_tree().has_meta(crumb):
			get_tree().remove_meta(crumb)
	ResourceLoader.load_threaded_request(whereto)
	peephole.texture = spinbox.get_texture()
	boogie.get_animation("walk").loop_mode = Animation.LOOP_LINEAR
	boogie.play("walk")
	gooey.set_shader_parameter("fillo", 0.0)
	honker.toot("loadstart")

func _exit_tree() -> void:
	if ResourceLoader.load_threaded_get_status(whereto) in [ResourceLoader.THREAD_LOAD_IN_PROGRESS, ResourceLoader.THREAD_LOAD_LOADED]:
		ResourceLoader.load_threaded_get(whereto)

func _process(delta: float) -> void:
	tickytock += delta
	spinboi.rotation.y += delta * 9.0
	spinboi.position.y = absf(sin(tickytock * 9.0)) * 0.25
	var hopped := int(tickytock * 9.0 / PI)
	if hopped != hopcount and not donezo:
		hopcount = hopped
		honker.toot("tinyhop", 0.0, 1.0 if hopped % 2 == 0 else 1.12)
	var howfar := []
	var statusy := ResourceLoader.load_threaded_get_status(whereto, howfar)
	if statusy == ResourceLoader.THREAD_LOAD_FAILED or statusy == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		if not donezo:
			donezo = true
			get_tree().change_scene_to_file.call_deferred(whereto)
		return
	var realdeal := 1.0 if statusy == ResourceLoader.THREAD_LOAD_LOADED else (float(howfar[0]) if howfar.size() > 0 else 0.0)
	var aimfor := minf(realdeal, tickytock / lazyness)
	hiccup -= delta
	if hiccup <= 0.0:
		hiccup = randf_range(0.08, 0.35) * (lazyness / 2.8 if tickytock < lazyness * 0.88 else 1.0)
		var oldgloop := gloopy
		gloopy = move_toward(gloopy, aimfor, randf_range(0.03, 0.2))
		if gloopy > oldgloop and gloopy < 1.0:
			honker.toot("loadblip", 0.0, honker.doot(ladder[int(gloopy * 10.0)]))
	gooey.set_shader_parameter("fillo", gloopy)
	if gloopy >= 1.0 and statusy == ResourceLoader.THREAD_LOAD_LOADED and not donezo:
		donezo = true
		honker.toot("loaddone")
		await get_tree().create_timer(0.45).timeout
		get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(whereto))
