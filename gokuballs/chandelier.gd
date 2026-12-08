extends Node3D

var santafnfmod := 0.0
var glowjuice := 1.8
var hotboys: Array[Node3D] = []

@onready var shimmy: OmniLight3D = $light

func _ready() -> void:
	for noodle in $arms.get_children():
		hotboys.append(noodle.get_node("flame"))

func _process(delta: float) -> void:
	santafnfmod += delta
	shimmy.light_energy = glowjuice + sin(santafnfmod * 11.0) * 0.08 + sin(santafnfmod * 23.0) * 0.05
	for i in hotboys.size():
		var wibble := sin(santafnfmod * 9.0 + i * 1.7) * 0.08 + sin(santafnfmod * 17.0 + i) * 0.05
		hotboys[i].scale = Vector3(1.0 - wibble * 0.5, 2.2 + wibble * 2.0, 0.6)
