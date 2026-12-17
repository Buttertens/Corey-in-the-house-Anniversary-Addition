extends CharacterBody3D

@export var move_speed := 5.5
@export var sprint_speed := 8.2
@export var mouse_sens := 0.0024
@export var gravity := 14.0

@onready var head: Node3D = $head
@onready var cam: Camera3D = $head/camera
@onready var flashlight: SpotLight3D = $head/camera/flashlight
@onready var ray: RayCast3D = $head/camera/interact_ray

var controls_enabled := true
var bob_time := 0.0
var stamina := 100.0
var hovered_door: Node3D = null

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func set_controls_enabled(enabled: bool) -> void:
	controls_enabled = enabled
	if not enabled:
		velocity = Vector3.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sens)
		head.rotate_x(-event.relative.y * mouse_sens)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-78), deg_to_rad(78))
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			else:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		elif event.physical_keycode == KEY_F and flashlight:
			flashlight.visible = not flashlight.visible
			_safe_toot("whoosh")
		elif event.physical_keycode == KEY_E and hovered_door != null:
			var root := get_tree().current_scene
			if root and root.has_method("open_lockpick"):
				root.open_lockpick(hovered_door)

func _physics_process(delta: float) -> void:
	if not controls_enabled:
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		input_dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		input_dir.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		input_dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		input_dir.x += 1.0
	input_dir = input_dir.normalized()

	var wants_sprint := Input.is_physical_key_pressed(KEY_SHIFT) and input_dir.length() > 0.1 and stamina > 4.0
	var spd := move_speed
	if wants_sprint:
		spd = sprint_speed
		stamina = maxf(0.0, stamina - 30.0 * delta)
	else:
		stamina = minf(100.0, stamina + 22.0 * delta)

	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * spd
		velocity.z = direction.z * spd
		bob_time += delta * spd * 1.4
		cam.position.y = sin(bob_time) * 0.06
	else:
		velocity.x = move_toward(velocity.x, 0, spd * 6.0 * delta)
		velocity.z = move_toward(velocity.z, 0, spd * 6.0 * delta)
		cam.position.y = lerpf(cam.position.y, 0.0, 8.0 * delta)

	move_and_slide()
	_check_interact_ray()

func _check_interact_ray() -> void:
	var root := get_tree().current_scene
	hovered_door = null
	if ray and ray.is_colliding():
		var col := ray.get_collider()
		if col and col.is_in_group("locked_door") and not col.get("unlocked"):
			hovered_door = col
			if root and root.has_method("set_prompt"):
				var diff: int = col.get("lock_difficulty") if col.get("lock_difficulty") != null else 1
				var dname: String = col.get("door_name") if col.get("door_name") != null else "Lock"
				root.set_prompt("[E] Pick %s (Lv.%d)" % [dname, diff])
			return
	if root and root.has_method("set_prompt"):
		root.set_prompt("")

func _safe_toot(snd: String) -> void:
	if has_node("/root/honker"):
		var h = get_node("/root/honker")
		if h.has_method("toot"):
			h.toot(snd)
