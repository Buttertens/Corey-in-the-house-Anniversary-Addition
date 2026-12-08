extends CharacterBody3D

var zoomzoom := 8.0
var plopforce := 20.0
var bonkzone := 2.6
var ouchie := 10
var wompwomp := 0.63
var wiggleok := true
var yeetin := false
var flopped := false
var unflopping := false
var bailout := false
var kickticket := 0
var stompy := 0.3
var lifty := 0.42
var snoozy := 0.9
var stepwait := 0.0
var splatready := false
var tootsies: Array[int] = []
var airborne: Array[bool] = [false, false]
var tushy := -1
var rattly: Skeleton3D
var whippy: Node3D
var pewy: Node3D
var shovey := Vector3.ZERO
var medally := true

@export var clompy := "hardstep"

@onready var meatsack: Node3D = $model
@onready var jigglebox: AnimationPlayer = $model/AnimationPlayer

func _ready() -> void:
	for loopy in ["idle", "walk", "sitting"]:
		jigglebox.get_animation(loopy).loop_mode = Animation.LOOP_LINEAR
	jigglebox.animation_finished.connect(finished)
	jigglebox.play("idle")
	rattly = meatsack.find_child("Skeleton3D", true, false)
	tushy = rattly.find_bone("hips")
	tootsies = [rattly.find_bone("foot.L"), rattly.find_bone("foot.R")]
	if menu.gotuzi:
		strapuzi()

# Lincoln's stomps and orbs call this. buckus handles health.
func takehit(_damage: int, from: Vector3) -> void:
	var b := get_parent().get_node_or_null("buckus")
	if b:
		b.ouch(from)
	else:
		push_warning("Cory was hit but there is no buckus node beside him")

func strapuzi() -> void:
	var pewstick := Node3D.new()
	pewstick.set_script(load("res://pewstick.gd"))
	add_child(pewstick)
	pewstick.strapon(self)

func strapmedal(chill: bool) -> void:
	if not whippy:
		var medalwhip := Node3D.new()
		medalwhip.set_script(load("res://medalwhip.gd"))
		add_child(medalwhip)
		medalwhip.strapon(self)
	whippy.casual = chill

func howhigh(boney: int) -> float:
	return (rattly.global_transform * rattly.get_bone_global_pose(boney)).origin.y - global_position.y

func _process(delta: float) -> void:
	stepwait -= delta
	if splatready and howhigh(tushy) < 0.5:
		splatready = false
		honker.toot("flop", 0.0, 0.7 if clompy == "bigstep" else 1.0)
	var quietly := jigglebox.current_animation in ["", "idle", "sitdown", "sitting", "liedown", "lying"] or (jigglebox.current_animation == "getup" and jigglebox.current_animation_position < snoozy)
	for i in 2:
		var uppy := howhigh(tootsies[i])
		if uppy > lifty:
			airborne[i] = true
		elif uppy < stompy and airborne[i]:
			airborne[i] = false
			if not quietly and stepwait <= 0.0 and meatsack.visible:
				stepwait = 0.09
				honker.grabbag(clompy, 4)

func busy() -> bool:
	return yeetin or flopped or unflopping

func held(a: Key, b: Key) -> bool:
	return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)

func whichway() -> Vector3:
	var way := Vector3.ZERO
	if held(KEY_W, KEY_UP):
		way.z -= 1.0
	if held(KEY_S, KEY_DOWN):
		way.z += 1.0
	if held(KEY_A, KEY_LEFT):
		way.x -= 1.0
	if held(KEY_D, KEY_RIGHT):
		way.x += 1.0
	return way.normalized()

func _physics_process(delta: float) -> void:
	if not wiggleok:
		return
	var skedaddle := whichway()
	if yeetin and bailout and skedaddle != Vector3.ZERO:
		yeetin = false
		bailout = false
	if busy():
		skedaddle = Vector3.ZERO
	var zippy := zoomzoom
	if whippy:
		zippy *= whippy.slowness()
	velocity.x = skedaddle.x * zippy + shovey.x
	velocity.z = skedaddle.z * zippy + shovey.z
	shovey = shovey.move_toward(Vector3.ZERO, 60.0 * delta)
	if whippy:
		var steery = whippy.steer()
		if steery != null:
			velocity.x = steery.x
			velocity.z = steery.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= plopforce * delta
	move_and_slide()
	if busy():
		return
	if skedaddle != Vector3.ZERO:
		if not (pewy and pewy.shootin()) and (not whippy or (whippy.whipclock < 0.0 and whippy.rollclock < 0.0 and whippy.bigspin < 0.0)):
			meatsack.rotation.y = lerp_angle(meatsack.rotation.y, atan2(skedaddle.x, skedaddle.z), 12.0 * delta)
		if jigglebox.current_animation != "walk" and not (whippy and whippy.twirlin()):
			jigglebox.play("walk", 0.15)
	elif whippy and whippy.twirlin():
		return
	elif jigglebox.current_animation != "idle":
		jigglebox.play("idle", 0.2)

func _unhandled_input(event: InputEvent) -> void:
	if not wiggleok or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if medally and not whippy and not busy() and event.physical_keycode in [KEY_G, KEY_H]:
		strapmedal(true)
	if whippy and not busy() and whippy.mash(event):
		get_viewport().set_input_as_handled()
		return
	if whippy and not whippy.casual:
		return
	if not whippy and event.physical_keycode == KEY_G and (not busy() or (yeetin and bailout)):
		kick()
	elif event.physical_keycode == KEY_L:
		if flopped and not unflopping:
			getup()
		elif not busy():
			liedown()

func kick() -> void:
	yeetin = true
	bailout = false
	kickticket += 1
	var myticket := kickticket
	jigglebox.stop()
	jigglebox.play("kick", 0.08)
	create_tween().tween_callback(swishy.bind(myticket)).set_delay(wompwomp - 0.1)
	await get_tree().create_timer(wompwomp, false).timeout
	if myticket != kickticket or not yeetin:
		return
	for goober in get_tree().get_nodes_in_group("evildude"):
		if global_position.distance_to(goober.global_position) <= bonkzone:
			goober.takehit(ouchie, global_position)
			bailout = true

func swishy(myticket: int) -> void:
	if myticket == kickticket and yeetin:
		honker.grabbag("kickswing", 3)

func liedown() -> void:
	flopped = true
	splatready = true
	jigglebox.play("liedown", 0.15)

func layinstant() -> void:
	flopped = true
	jigglebox.play("liedown")
	jigglebox.seek(jigglebox.current_animation_length, true)

func getup() -> void:
	unflopping = true
	splatready = false
	honker.toot("rustle")
	jigglebox.play("getup", 0.1)

func finished(whatsit: StringName) -> void:
	if whatsit == "kick":
		yeetin = false
		bailout = false
		jigglebox.play("idle", 0.25)
	elif whatsit == "getup":
		unflopping = false
		flopped = false
		jigglebox.play("idle", 0.2)
