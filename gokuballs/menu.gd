extends CanvasLayer

@onready var bloop: Control = $screen
@onready var doodoo: Control = $screen/frame/art
@onready var ticktock: Control = $screen/frame/art/clock
@onready var hpstick: Control = $screen/frame/art/healthbar
@onready var whatsits: Control = $screen/frame/art/gizmos
@onready var moneybag: TextureRect = $screen/frame/art/dollar
@onready var shinything: TextureRect = $screen/frame/art/medal
@onready var gunny: TextureRect = $screen/frame/art/uzi

var gotuzi := false
var ajar := false
var frazzled := false
var dingdong := 0.0

func _ready() -> void:
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F11:
		get_viewport().set_input_as_handled()
		honker.toot("clicky", 0.0, 1.0, true)
		var wholescreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED if wholescreen else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_BACKSLASH:
		get_viewport().set_input_as_handled()
		if frazzled:
			return
		if ajar:
			close()
		else:
			open()

func open() -> void:
	ajar = true
	frazzled = true
	bloop.modulate.a = 0.0
	visible = true
	get_tree().paused = true
	ticktock.bonghour = randi_range(1, 12)
	ticktock.tickymin = randi_range(0, 59)
	ticktock.spinup()
	honker.toot("menuopen", 0.0, 1.0, true)
	whatsits.shuffle()
	await get_tree().process_frame
	doodoo.pivot_offset = doodoo.size * 0.5
	doodoo.scale = Vector2(0.2, 0.2)
	doodoo.rotation = -0.6
	gunny.visible = gotuzi
	var poppers: Array[Control] = [ticktock, hpstick, moneybag, shinything]
	if gotuzi:
		poppers.append(gunny)
	for thingamabob in poppers:
		thingamabob.pivot_offset = thingamabob.size * 0.5
		thingamabob.rotation = 0.0
		thingamabob.scale = Vector2.ZERO
	var twerp := create_tween().set_parallel()
	twerp.tween_property(bloop, "modulate:a", 1.0, 0.2)
	twerp.tween_property(doodoo, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	twerp.tween_property(doodoo, "rotation", 0.0, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	for i in poppers.size():
		twerp.tween_property(poppers[i], "scale", Vector2.ONE, 0.45).set_delay(0.3 + float(i) * 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		twerp.tween_callback(plinky.bind(i)).set_delay(0.33 + float(i) * 0.09)
	twerp.chain().tween_callback(finishopen)

func plinky(whichy: int) -> void:
	if whichy == 2:
		honker.toot("coin", 0.0, 1.0, true)
	else:
		honker.toot("pop", 0.0, honker.doot(whichy * 4), true)

func finishopen() -> void:
	frazzled = false

func close() -> void:
	frazzled = true
	honker.toot("menuclose", 0.0, 1.0, true)
	var twerp := create_tween().set_parallel()
	twerp.tween_property(doodoo, "scale", Vector2(0.05, 0.05), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	twerp.tween_property(doodoo, "rotation", 4.0, 0.35).set_ease(Tween.EASE_IN)
	twerp.tween_property(bloop, "modulate:a", 0.0, 0.35)
	twerp.chain().tween_callback(finishclose)

func finishclose() -> void:
	visible = false
	ajar = false
	frazzled = false
	get_tree().paused = false

func _process(delta: float) -> void:
	if not ajar or frazzled:
		return
	dingdong += delta
	doodoo.rotation = sin(dingdong * 1.7) * 0.012
	moneybag.scale = Vector2(cos(dingdong * 3.0), 1.0)
	shinything.pivot_offset = shinything.size * Vector2(0.5, 0.05)
	shinything.rotation = sin(dingdong * 2.3) * 0.12
	gunny.rotation = sin(dingdong * 3.1) * 0.08
