extends Node2D

@export_group("Next scene")
## Master Roshi's island
@export_file("*.tscn") var next_scene := "res://plankparkour/plankparkour.tscn"
@export var load_screen := "res://loading.tscn"

@export_group("Dialogue")
@export var intro_lines: PackedStringArray = [
	"Saac|Ehh. Eughhhhhh?",
	"Corey|Isaac Moraiah? What the hell are you doing here buddy?",
	"Saac|Oughhhhhh.",
	"Corey|Ahh, I get you man. I'm trying to find Goku, do you have any clue how I could get to him?",
	"Saac|*Thumbs up*",
	"Corey|You’re gonna come with me too? Awesome! Lets go Isaac!",
]
@export var point_on_line := 4
@export var boss_lines: PackedStringArray = [
	"Corey|So you have the key to getting to goku eh? Get ready to get CORYED!",
]
@export var thanks_lines: PackedStringArray = [
	"Corey|Thank you so much for the help Saac… Good luck on your journey through these dangerous caverns…",
	"Isaac|Eh! *Thumbs up*",
]
@export var mom_lines: PackedStringArray = [
	"Mom|ISAAC!",
	"Saac|EHHHH!",
]
@export var after_lines: PackedStringArray = [
	"Corey|Looks like we can finally go see Goku",
	"Graggle|[graggle noises]",
]
@export var voices := {"Corey": "yapcorey", "Saac": "yapjuice", "Isaac": "yapjuice", "Mom": "yapex", "Graggle": "yapjuice"}
@export var tails := {"Corey": 0.2, "Saac": 0.7, "Isaac": 0.7, "Mom": 0.5, "Graggle": 0.7}
@export var line_hold := 1.5

@export_group("Corey")
@export var corey_speed := 260.0
@export var corey_hp := 3
@export var invuln_time := 1.0
@export var corey_radius := 24.0
@export var kick_range := 150.0
@export var kick_damage := 10
@export var kick_delay := 0.63
@export var kick_cooldown := 0.8
@export var kick_knockback := 220.0
@export var flower_damage := 4
@export var flower_speed := 520.0
@export var flower_every := 0.28
@export var flower_color := Color(1.0, 0.55, 0.75)

@export_group("Arena")
@export var arena := Rect2(200, 170, 752, 330)
@export var door_reach := 55.0

@export_group("Corey look (3D model drawn in 2D)")
@export var view_size := 5.0
@export var view_target_y := 1.5
@export var view_pitch := 40.0
@export var view_scale := 0.9
@export var view_offset := Vector2(0, -50)
@export var graggle_view_size := 6.0
@export var graggle_target_y := 1.7
@export var graggle_view_scale := 0.9

var state := "busy"
var room_i := 0
var room: Node2D
var corey_pos := Vector2(576, 400)
var corey_facing := Vector2.DOWN
var invuln := 0.0
var kick_cd := 0.0
var flower_cd := 0.0
var hp := 3
var door_open := false
var shaky := 0.0
var skipnow := false
var clackity: Tween
var templates := {}
var after_spawn := ""
var corey3d
@onready var view: Sprite2D = $Corey/View
@onready var cam: Camera2D = $Cam
@onready var bubble: Control = $UI/talkbox
@onready var speaker: Label = $UI/talkbox/namelabel
@onready var words: Label = $UI/talkbox/words
@onready var curtain: ColorRect = $UI/curtain
@onready var hud: Control = $UI/hud
@onready var bosshud: Control = $UI/bosshud
@onready var isaac: Node2D = $Isaac
@onready var gview: Sprite2D = $Rooms/Room2/Graggle/View
@onready var g3d = $GraggleViewport/Graggle3D
@export var door_closed_tex: Texture2D
@export var door_open_tex: Texture2D

func _enter_tree() -> void:
	add_to_group("sacdirector")

func _ready() -> void:
	corey3d = $CoreyViewport/Corey3D
	corey3d.wiggleok = false
	var focus := Vector3(0, view_target_y, 0)
	var p := deg_to_rad(view_pitch)
	var cam3: Camera3D = $CoreyViewport/Camera3D
	cam3.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam3.size = view_size
	cam3.transform = Transform3D(Basis(), focus + Vector3(0, sin(p), cos(p)) * 12.0).looking_at(focus)
	view.texture = $CoreyViewport.get_texture()
	var gcam: Camera3D = $GraggleViewport/Camera3D
	gcam.projection = Camera3D.PROJECTION_ORTHOGONAL
	gcam.size = graggle_view_size
	var gfocus := Vector3(0, graggle_target_y, 0)
	gcam.transform = Transform3D(Basis(), gfocus + Vector3(0, sin(p), cos(p)) * 12.0).looking_at(gfocus)
	gview.texture = $GraggleViewport.get_texture()
	gview.scale = Vector2.ONE * graggle_view_scale
	gview.offset = view_offset
	view.scale = Vector2.ONE * view_scale
	view.offset = view_offset
	for i in $Rooms.get_child_count():
		var en = $Rooms.get_child(i).get_node_or_null("Enemies")
		if en:
			templates[i] = en.duplicate()
		$Rooms.get_child(i).hide()
		$Rooms.get_child(i).process_mode = Node.PROCESS_MODE_DISABLED
	bubble.hide()
	hud.hide()
	bosshud.hide()
	curtain.color = Color.BLACK
	hp = corey_hp
	hud.cells = corey_hp
	hud.value = hp
	await begin_room(0, true)

func tick() -> void:
	await get_tree().physics_frame
	while get_tree().paused:
		await get_tree().physics_frame

func saywhat(who: String, whatsay: String) -> void:
	if clackity:
		clackity.kill()
	speaker.text = who
	bubble.tailside = tails.get(who, 0.5)
	words.text = whatsay
	words.visible_characters = 0
	bubble.show()
	bubble.pivot_offset = bubble.size * 0.5
	bubble.scale = Vector2(0.3, 0.3)
	honker.toot("bubble")
	create_tween().tween_property(bubble, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	clackity = create_tween()
	clackity.tween_property(words, "visible_characters", whatsay.length(), maxf(0.4, whatsay.length() * 0.045))
	await clackity.finished
	skipnow = false
	var t := 0.0
	while t < line_hold and not skipnow:
		await tick()
		t += get_physics_process_delta_time()

func hush() -> void:
	bubble.hide()
	honker.toot("bubblebye")

func say_lines(lines: PackedStringArray, on_line := Callable()) -> void:
	for i in lines.size():
		if on_line.is_valid():
			on_line.call(i)
		var bits := lines[i].split("|")
		isaac.thumbs(bits[0] in ["Saac", "Isaac"] and "thumbs up" in bits[-1].to_lower())
		await saywhat(bits[0], bits[-1])
	isaac.thumbs(false)
	hush()

func targets() -> Array:
	var out: Array = []
	var en := room.get_node_or_null("Enemies")
	if en:
		for e in en.get_children():
			if e.alive and e.vulnerable and e.behavior != "block":
				out.append(e)
	var mom := room.get_node_or_null("Mom")
	if mom and mom.vulnerable:
		out.append(mom)
	return out

func blockers() -> Array:
	var out: Array = []
	var en := room.get_node_or_null("Enemies")
	if en:
		for e in en.get_children():
			if e.alive and e.behavior == "block":
				out.append(e)
	return out

func alive_count() -> int:
	var n := 0
	var en := room.get_node_or_null("Enemies")
	if en:
		for e in en.get_children():
			if e.alive and e.behavior != "block" and not e.is_queued_for_deletion():
				n += 1
	return n

func spawn_tear(at: Vector2, vel: Vector2, dmg: int, friendly: bool, color: Color, flower := false, life := 1.8, size := 9.0) -> void:
	var tear := Node2D.new()
	tear.set_script(load("res://sac/sactear.gd"))
	tear.position = at
	tear.vel = vel
	tear.damage = dmg
	tear.friendly = friendly
	tear.color = color
	tear.flower = flower
	tear.life = life
	tear.radius = 13.0 if flower else size
	$Tears.add_child(tear)
	if size > 7.0:
		honker.toot("bubble", -14.0, 1.6 if not flower else 1.2)

func shake(amount: float) -> void:
	shaky = maxf(shaky, amount)

func fade(to: float, time := 0.35) -> void:
	var t := create_tween()
	t.tween_property(curtain, "color:a", to, time)
	await t.finished

func set_door(open: bool) -> void:
	door_open = open
	var door: Sprite2D = room.get_node_or_null("Door")
	if door:
		door.texture = door_open_tex if open else door_closed_tex
	if open:
		honker.toot("dooropen")

func begin_room(i: int, fall: bool) -> void:
	state = "busy"
	room_i = i
	for r in $Rooms.get_children():
		r.visible = false
		r.process_mode = Node.PROCESS_MODE_DISABLED
	room = $Rooms.get_child(i)
	room.show()
	room.process_mode = Node.PROCESS_MODE_INHERIT
	for t in $Tears.get_children():
		t.queue_free()
	hp = corey_hp
	hud.value = hp
	hud.visible = room.kind != "calm"
	bosshud.hide()
	set_door(false)
	var entry: Vector2 = room.get_node("Entry").position
	corey_pos = entry + Vector2(0, -280 if fall else 0)
	isaac.position = room.get_node("IsaacSpot").position if room.has_node("IsaacSpot") else entry + Vector2(-80, 20)
	isaac.follow_enabled = i > 0
	if fall:
		await fade(0.0, 0.5)
		honker.toot("flop")
		var drop := create_tween()
		drop.tween_property(self, "corey_pos", entry, 0.45).set_ease(Tween.EASE_IN)
		await drop.finished
		shake(0.3)
	else:
		await fade(0.0, 0.3)
	match room.kind:
		"calm":
			await run_intro()
		"boss":
			await run_boss_intro()
		_:
			state = "fight"

func next_room() -> void:
	state = "busy"
	await fade(1.0, 0.3)
	await begin_room(room_i + 1, false)

func run_intro() -> void:
	state = "busy"
	await get_tree().create_timer(0.6, false).timeout
	await say_lines(intro_lines)
	isaac.follow_enabled = true
	state = "free"
	set_door(true)

func run_boss_intro() -> void:
	state = "busy"
	await get_tree().create_timer(0.5, false).timeout
	await say_lines(boss_lines)
	bosshud.show()
	state = "boss"

func monstro() -> Node2D:
	for e in room.get_node("Enemies").get_children():
		if e.behavior == "monstro":
			return e
	return null

func boss_won() -> void:
	state = "busy"
	bosshud.hide()
	for t in $Tears.get_children():
		t.queue_free()
	var key: Sprite2D = room.get_node("Key")
	key.position = Vector2(576, 150)
	key.show()
	honker.toot("reveal")
	var drop := create_tween()
	drop.tween_property(key, "position:y", 330.0, 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await drop.finished
	await get_tree().create_timer(0.6, false).timeout
	await say_lines(thanks_lines)
	await say_lines(mom_lines)
	isaac.follow_enabled = false
	await room.get_node("Mom").crush(isaac.position)
	isaac.squash()
	await get_tree().create_timer(0.8, false).timeout
	var g: Node2D = room.get_node("Graggle")
	await say_lines(after_lines.slice(0, 1))
	g.position = room.get_node("Door").position
	g.show()
	honker.toot("dooropen")
	await say_lines(after_lines.slice(1))
	await penis(key.position + Vector2(0, -30), 0.9)
	var hole: Node2D = room.get_node("Hole")
	hole.scale = Vector2.ZERO
	hole.show()
	honker.toot("boom", -4.0)
	shake(0.4)
	var open := create_tween()
	open.tween_property(hole, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK)
	await open.finished
	var carry := create_tween()
	carry.tween_property(key, "position", hole.position + Vector2(-140, -20), 0.8)
	await penis(hole.position + Vector2(-140, 0), 0.8)
	var plop := create_tween()
	plop.tween_property(key, "position", hole.position, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	plop.parallel().tween_property(key, "scale", Vector2.ZERO, 0.45)
	await plop.finished
	honker.toot("flop")
	var boards: Node2D = room.get_node("Boards")
	boards.show()
	for plank in boards.get_children():
		if plank is Marker2D:
			continue
		plank.modulate.a = 0.0
		honker.toot("rustle")
		await create_tween().tween_property(plank, "modulate:a", 1.0, 0.15).finished
	state = "exit"
	penis(boards.get_node("End").position, 1.2)

func penis(to: Vector2, time: float) -> void:
	var g: Node2D = room.get_node("Graggle")
	g3d.face(to - g.position)
	g3d.run()
	var go := create_tween()
	go.tween_property(g, "position", to, time)
	await go.finished
	g3d.idle()

func finish() -> void:
	state = "busy"
	await fade(1.0, 0.8)
	if next_scene != "":
		get_tree().set_meta("whereto", next_scene)
		get_tree().change_scene_to_file(load_screen)
	else:
		await saywhat("Corey", "To be continued...")

func hurt_corey(dmg: int) -> void:
	if invuln > 0.0 or state not in ["fight", "boss"]:
		return
	hp -= dmg
	invuln = invuln_time
	hud.value = hp
	honker.toot("flop")
	shake(0.35)
	if hp <= 0:
		die()

func die() -> void:
	var was := state
	if was == "boss":
		pass
	state = "busy"
	await fade(1.0, 0.5)
	var old := room.get_node_or_null("Enemies")
	if old and templates.has(room_i):
		var fresh = templates[room_i].duplicate()
		old.name = "Old"
		old.queue_free()
		room.add_child(fresh)
		fresh.name = "Enemies"
	for t in $Tears.get_children():
		t.queue_free()
	hp = corey_hp
	hud.value = hp
	corey_pos = room.get_node("Entry").position
	invuln = 1.0
	await fade(0.0, 0.5)
	state = "boss" if was == "boss" else "fight"

func shoot_flower(dir: Vector2) -> void:
	flower_cd = flower_every
	corey_facing = dir
	spawn_tear(corey_pos + Vector2(0, -30) + dir * 20.0, dir * flower_speed, flower_damage, true, flower_color, true)

func do_kick() -> void:
	kick_cd = kick_cooldown
	corey3d.kick()
	await get_tree().create_timer(kick_delay, false).timeout
	if state not in ["fight", "boss", "free"]:
		return
	for t in targets():
		var off: Vector2 = t.position - corey_pos
		if off.length() <= kick_range + t.hit_radius and off.normalized().dot(corey_facing) > 0.1:
			t.takehit(kick_damage, corey_pos)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key: int = event.physical_keycode
	if state == "busy" and bubble.visible and key in [KEY_7, KEY_SPACE, KEY_ENTER]:
		if clackity and clackity.is_running():
			clackity.custom_step(100.0)
		else:
			skipnow = true
	elif key == KEY_G and kick_cd <= 0.0 and state in ["fight", "boss", "free", "key", "exit"]:
		do_kick()

func _physics_process(delta: float) -> void:
	kick_cd -= delta
	flower_cd -= delta
	invuln -= delta
	if state in ["fight", "boss", "free", "key", "exit"]:
		var dir := Vector2.ZERO
		if Input.is_physical_key_pressed(KEY_W):
			dir.y -= 1.0
		if Input.is_physical_key_pressed(KEY_S):
			dir.y += 1.0
		if Input.is_physical_key_pressed(KEY_A):
			dir.x -= 1.0
		if Input.is_physical_key_pressed(KEY_D):
			dir.x += 1.0
		dir = dir.normalized()
		var aim := Vector2.ZERO
		if Input.is_physical_key_pressed(KEY_UP):
			aim.y -= 1.0
		if Input.is_physical_key_pressed(KEY_DOWN):
			aim.y += 1.0
		if Input.is_physical_key_pressed(KEY_LEFT):
			aim.x -= 1.0
		if Input.is_physical_key_pressed(KEY_RIGHT):
			aim.x += 1.0
		if aim != Vector2.ZERO and flower_cd <= 0.0 and state in ["fight", "boss"]:
			shoot_flower(aim.normalized())
		corey_pos = (corey_pos + dir * corey_speed * delta).clamp(arena.position, arena.end)
		for b in blockers():
			var off: Vector2 = corey_pos - b.position
			var reach: float = b.hit_radius + corey_radius * 0.6
			if off.length() < reach:
				corey_pos = b.position + off.normalized() * reach
		if dir != Vector2.ZERO and not corey3d.yeetin:
			if flower_cd < flower_every - 0.25:
				corey_facing = dir
			if corey3d.jigglebox.current_animation != "walk":
				corey3d.jigglebox.play("walk", 0.15)
		elif dir == Vector2.ZERO and not corey3d.yeetin and corey3d.jigglebox.current_animation != "idle":
			corey3d.jigglebox.play("idle", 0.2)
	corey3d.meatsack.rotation.y = lerp_angle(corey3d.meatsack.rotation.y, atan2(corey_facing.x, corey_facing.y), 12.0 * delta)

func _process(delta: float) -> void:
	$Corey.position = corey_pos
	view.material.set_shader_parameter("fade", 0.45 if invuln > 0.0 and fmod(invuln, 0.2) > 0.1 else 1.0)
	shaky = move_toward(shaky, 0.0, delta * 1.2)
	cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shaky * 24.0
	if state == "boss":
		var m := monstro()
		if m:
			bosshud.value = float(maxi(m.hp, 0)) / float(m.max_hp) * bosshud.cells
	if voices.has(speaker.text) and bubble.visible:
		var deep: bool = speaker.text in ["Mom"]
		honker.mumble(words, voices[speaker.text], honker.grumbly if deep else honker.doremi)
	if state == "fight" and alive_count() == 0:
		state = "free"
		for b in blockers():
			b.shatter()
		set_door(true)
	elif state == "free" and door_open and room_i + 1 < $Rooms.get_child_count():
		var door: Node2D = room.get_node("Door")
		if (Vector2(door.position.x, arena.position.y) - corey_pos).length() < door_reach:
			next_room()
	elif state == "boss" and alive_count() == 0:
		boss_won()
	elif state == "exit":
		if (room.get_node("Boards/End").position - corey_pos).length() < 70.0:
			finish()
