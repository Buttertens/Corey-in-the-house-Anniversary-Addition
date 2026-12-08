extends Node

var hall: Node3D
var lilguy: CharacterBody3D
var hud: Control
var whip: Node3D
var hp := 6
var ouchwait := 0.0
var fightin := false
var cooked := false
var pooky := 0.0
var lasthp := 0

func _ready() -> void:
	lilguy = hall.lilguy
	var glassy := CanvasLayer.new()
	glassy.layer = 8
	add_child(glassy)
	hud = Control.new()
	hud.set_script(load("res://fighthud.gd"))
	glassy.add_child(hud)

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	menu.hpstick.chunkies = 3
	menu.hpstick.hpgoo = 3

func startfight() -> void:
	lilguy.strapmedal(false)
	whip = lilguy.whippy
	whip.clearguy = sweeper
	fightin = true
	lasthp = hall.bigguy.hp
	hud.mehwant = true
	hud.bossbar(hall.boss_title, float(hall.bigguy.max_hp))
	hud.bosshp = float(lasthp)
	honker.toot("medalget")

# the medal calls this to knock away bullets; Lincoln has none of those
func sweeper(_where: Vector3, _reachy: float, _yaw: float, _wide: float, _everything: bool) -> void:
	pass

func bosschanged(now: int) -> void:
	if not fightin:
		return
	hud.bosshp = float(now)
	if now < lasthp:
		whip.valory = minf(1.0, whip.valory + 0.045)
	lasthp = now

func ouch(fromwhere: Vector3) -> void:
	if not fightin or cooked or ouchwait > 0.0 or whip.slippery():
		return
	hp -= 1
	ouchwait = 1.5
	hud.flinchy = 1.0
	honker.toot("owie")
	var away := lilguy.global_position - fromwhere
	away.y = 0.0
	lilguy.shovey = away.normalized() * 13.0
	if hp <= 0:
		getcooked()

func getcooked() -> void:
	cooked = true
	fightin = false
	lilguy.wiggleok = false
	whip.hopeless = true
	whip.whipclock = -1.0
	whip.rollclock = -1.0
	whip.straighten()
	lilguy.jigglebox.play("liedown", 0.1)
	hall.bigguy.fight_started = false
	hall._stop_phase_music()
	hud.mehwant = false
	honker.toot("cooked")

func win() -> void:
	fightin = false
	hud.bosswant = false
	hud.mehwant = false

func mash(keyo: int) -> void:
	if cooked and pooky > 0.9 and keyo in [KEY_7, KEY_SPACE, KEY_ENTER]:
		pooky = -999.0
		honker.toot("clicky")
		get_tree().set_meta("lincolnretry", true)
		get_tree().reload_current_scene()

func _process(delta: float) -> void:
	if cooked:
		pooky += delta
		hud.cookedness = clampf(pooky * 1.4, 0.0, 1.0)

func _physics_process(delta: float) -> void:
	ouchwait -= delta
	if not whip:
		return
	hud.guts = whip.valory
	hud.hpstick.hpgoo = maxi(hp, 0)
	menu.hpstick.chunkies = 6
	menu.hpstick.hpgoo = maxi(hp, 0)
	lilguy.meatsack.visible = ouchwait <= 0.0 or cooked or int(ouchwait * 14.0) % 2 == 0
