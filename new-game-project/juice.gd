extends "res://cory.gd"

var vibin := false
var loopydoops := ["strut", "lying", "perform"]

func _ready() -> void:
	super()
	medally = false
	stompy = 0.29
	lifty = 0.33
	snoozy = 0.0
	for bop in loopydoops:
		jigglebox.get_animation(bop).loop_mode = Animation.LOOP_LINEAR

func busy() -> bool:
	return vibin or super()

func _physics_process(delta: float) -> void:
	if vibin:
		for mashy in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
			if Input.is_physical_key_pressed(mashy):
				vibin = false
	super(delta)

func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if not wiggleok or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if super.busy():
		return
	if event.physical_keycode == KEY_1:
		vibe("wave")
	elif event.physical_keycode == KEY_2:
		vibe("perform")
	elif event.physical_keycode == KEY_3:
		vibe("strut")

func vibe(whichone: StringName) -> void:
	vibin = true
	if whichone != "strut":
		honker.toot("showoff")
	jigglebox.play(whichone, 0.25)

func finished(whatsit: StringName) -> void:
	super(whatsit)
	if whatsit == "wave":
		vibin = false
	elif whatsit == "liedown":
		jigglebox.play("lying", 0.2)
