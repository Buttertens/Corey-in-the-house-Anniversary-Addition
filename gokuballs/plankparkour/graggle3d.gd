extends Node3D

## Drag your Graggle scene here, or leave empty to look for it in res://Graggle/
@export var model: PackedScene
## The standing animation (Stand.glb). Optional.
@export var stand_model: PackedScene
@export var run_anim := ""
@export var idle_anim := ""
@export var model_scale := 1.0
@export var search_paths: PackedStringArray = [
	"res://Graggle/graggle_strech.tscn", "res://Graggle/GraggleAnim/graggle_strech.tscn",
	"res://graggle_strech.tscn", "res://graggle/graggle_strech.tscn", "res://Graggle/graggle.tscn",
]
@export var glb_paths: PackedStringArray = ["res://Graggle/GraggleAnim/GraggleStrech.glb", "res://graggle/GraggleAnim/GraggleStrech.glb"]
@export var stand_paths: PackedStringArray = ["res://Graggle/GraggleAnim/Stand.glb", "res://graggle/GraggleAnim/Stand.glb"]

var player: AnimationPlayer
var running := false

func find_scene(paths: PackedStringArray) -> PackedScene:
	for p in paths:
		if ResourceLoader.exists(p):
			return load(p)
	return null

func _ready() -> void:
	var scene := model if model else find_scene(search_paths)
	var inst: Node3D
	if scene:
		inst = scene.instantiate()
	else:
		var glb := find_scene(glb_paths)
		if glb:
			inst = glb.instantiate()
			inst.scale = Vector3.ONE * 350.0
		else:
			inst = MeshInstance3D.new()
			inst.mesh = CapsuleMesh.new()
			inst.position.y = 1.0
	inst.scale *= model_scale
	add_child(inst)
	var players := inst.find_children("*", "AnimationPlayer", true, false)
	if players.size() > 0:
		player = players[0]
		var stand := stand_model if stand_model else find_scene(stand_paths)
		if stand:
			add_stand(stand)
		var names: Array = []
		for n in player.get_animation_list():
			if n != "RESET":
				names.append(n)
		if run_anim == "" and names.size() > 0:
			run_anim = names[0]
		if idle_anim == "":
			idle_anim = "stand" if player.has_animation("stand") else ""
		for n in [run_anim, idle_anim]:
			if n != "" and player.has_animation(n):
				player.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	idle()

func add_stand(scene: PackedScene) -> void:
	var sinst := scene.instantiate()
	var sp := sinst.find_children("*", "AnimationPlayer", true, false)
	if sp.size() > 0:
		for n in sp[0].get_animation_list():
			if n != "RESET":
				var lib: AnimationLibrary
				if player.has_animation_library(""):
					lib = player.get_animation_library("")
				else:
					lib = AnimationLibrary.new()
					player.add_animation_library("", lib)
				if not lib.has_animation("stand"):
					lib.add_animation("stand", sp[0].get_animation(n).duplicate())
				break
	sinst.free()

func face(dir: Vector2) -> void:
	if dir.length() > 0.01:
		rotation.y = atan2(dir.x, dir.y)

func run() -> void:
	if running:
		return
	running = true
	if player and run_anim != "" and player.has_animation(run_anim):
		player.play(run_anim, 0.15)

func idle() -> void:
	running = false
	if not player:
		return
	if idle_anim != "" and player.has_animation(idle_anim):
		player.play(idle_anim, 0.2)
	else:
		player.pause()
