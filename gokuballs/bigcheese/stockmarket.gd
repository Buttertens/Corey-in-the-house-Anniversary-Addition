extends Control

## The portfolio the Big Cheese opens for Corey. Keys 1/2/3 flip a stock between LONG and CASH, 4 cashes out.
signal toggled(index: int, now_long: bool)

@export var names: PackedStringArray = ["TOYM", "CHSE", "KITN"]
@export var start_prices: PackedFloat32Array = [100.0, 60.0, 25.0]
@export var volatility: PackedFloat32Array = [0.6, 1.0, 1.7]
@export var tick_time := 0.45
@export var leverage := 3.0
@export var start_networth := 1000.0
## Even when broke you can gamble with this much borrowed money to climb out of debt
@export var margin_floor := 300.0
@export var min_mult := 0.2
@export var max_mult := 2.5
## While in debt every hit heals him by this fraction of the damage
@export var debt_heal_mult := 0.8
@export var regime_min := 3.0
@export var regime_max := 7.0
@export var bull_drift := 0.9
@export var bear_drift := -1.2
@export var crash_drop := 22.0
@export var history_len := 36
@export var font_size := 28
@export var paper := Color(0.96, 0.95, 0.9, 0.94)
@export var ink := Color(0.05, 0.04, 0.06)
@export var up_color := Color(0.1, 0.55, 0.2)
@export var down_color := Color(0.8, 0.1, 0.1)
@export var headlines_up: PackedStringArray = ["TOYMAKER ANNOUNCES NEW BOND", "KITTENS LOVE SPREADSHEETS", "CHEESE FUTURES SOAR"]
@export var headlines_down: PackedStringArray = ["MARKET WOBBLES", "REGULATORS SNIFFING AROUND", "DUBAI CHOCOLATE SHORTAGE"]

var prices: Array[float] = []
var held: Array[bool] = []
var trend: Array[float] = []
var regime_clock: Array[float] = []
var history: Array[PackedFloat32Array] = []
var last_ret: Array[float] = []
var net := 0.0
var tick_clock := 0.0
var active := false
var shown := 0.0
var news := ""
var scratch: Font

func _ready() -> void:
	scratch = load("res://chickenscratch.ttf") if ResourceLoader.exists("res://chickenscratch.ttf") else ThemeDB.fallback_font
	reset()
	visible = false

func reset() -> void:
	net = start_networth
	prices.clear()
	held.clear()
	trend.clear()
	regime_clock.clear()
	history.clear()
	last_ret.clear()
	for i in names.size():
		prices.append(start_prices[i])
		held.append(false)
		trend.append(0.0)
		regime_clock.append(randf_range(regime_min, regime_max))
		history.append(PackedFloat32Array([start_prices[i]]))
		last_ret.append(0.0)
	news = "MARKETS OPEN"

func open() -> void:
	reset()
	active = true
	visible = true
	create_tween().tween_property(self, "shown", 1.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func close() -> void:
	active = false
	var t := create_tween()
	t.tween_property(self, "shown", 0.0, 0.4)
	t.tween_callback(hide)

func in_debt() -> bool:
	return net < 0.0

## Damage multiplier. Negative means a hit heals him instead.
func mult() -> float:
	if net < 0.0:
		return -debt_heal_mult
	return clampf(net / start_networth, min_mult, max_mult)

func commission(amount: float) -> void:
	net += amount

func penalty(amount: float) -> void:
	net -= amount

func toggle(i: int) -> void:
	if i < 0 or i >= names.size():
		return
	held[i] = not held[i]
	toggled.emit(i, held[i])

func cash_out() -> void:
	for i in held.size():
		held[i] = false

## Market crash: held stocks lose crash_drop percent in one go
func crash(extra := 0.0) -> void:
	news = "MARGIN CALL!!"
	for i in names.size():
		trend[i] = bear_drift * 1.5
		regime_clock[i] = randf_range(regime_min, regime_max)
		var drop := crash_drop + extra
		prices[i] = maxf(1.0, prices[i] * (1.0 - drop / 100.0))
		if held[i]:
			net += maxf(net, margin_floor) / maxi(held.count(true), 1) * leverage * (-drop / 100.0)

func all_red() -> void:
	news = "EVERYTHING IS RED"
	for i in names.size():
		held[i] = false
		trend[i] = -2.5
		regime_clock[i] = 999.0
		volatility[i] = 0.2
	net = -absf(net) - 400.0

func step() -> void:
	var holds := held.count(true)
	for i in names.size():
		regime_clock[i] -= tick_time
		if regime_clock[i] <= 0.0:
			var r := randf()
			trend[i] = bull_drift if r < 0.4 else (bear_drift if r < 0.75 else 0.0)
			regime_clock[i] = randf_range(regime_min, regime_max)
			if trend[i] > 0.0 and headlines_up.size() > 0:
				news = "%s: %s" % [names[i], headlines_up[randi() % headlines_up.size()]]
			elif trend[i] < 0.0 and headlines_down.size() > 0:
				news = "%s: %s" % [names[i], headlines_down[randi() % headlines_down.size()]]
		var ret: float = trend[i] + randfn(0.0, volatility[i])
		last_ret[i] = ret
		prices[i] = maxf(1.0, prices[i] * (1.0 + ret / 100.0))
		history[i].append(prices[i])
		if history[i].size() > history_len:
			history[i].remove_at(0)
		if held[i]:
			net += maxf(net, margin_floor) / maxi(holds, 1) * leverage * ret / 100.0

func _process(delta: float) -> void:
	if not active:
		return
	tick_clock += delta
	while tick_clock >= tick_time:
		tick_clock -= tick_time
		step()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not active or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_1: toggle(0)
		KEY_2: toggle(1)
		KEY_3: toggle(2)
		KEY_4: cash_out()

func _draw() -> void:
	if shown <= 0.0:
		return
	var s := size
	var u := s.y
	draw_set_transform(Vector2((1.0 - shown) * s.x * 1.2, 0.0))
	draw_rect(Rect2(Vector2.ZERO, s), paper)
	draw_rect(Rect2(Vector2.ZERO, s), ink, false, maxf(3.0, u * 0.012))
	var fs_title := int(u * 0.075)
	var fs_row := int(u * 0.052)
	var fs_small := int(u * 0.04)
	var pad := s.x * 0.05
	draw_string(scratch, Vector2(pad, u * 0.085), "PORTFOLIO", HORIZONTAL_ALIGNMENT_LEFT, -1, fs_title, ink)
	var row_h := u * 0.165
	for i in names.size():
		var y := u * 0.12 + row_h * i
		var up: bool = history[i][-1] >= history[i][0]
		var col := up_color if up else down_color
		draw_string(scratch, Vector2(pad, y + row_h * 0.45), "[%d] %s" % [i + 1, names[i]], HORIZONTAL_ALIGNMENT_LEFT, -1, fs_row, ink)
		draw_string(scratch, Vector2(pad, y + row_h * 0.85), "$%.1f" % prices[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs_small, col)
		var chart := Rect2(s.x * 0.42, y + row_h * 0.1, s.x * 0.32, row_h * 0.75)
		var pts := PackedVector2Array()
		var lo: float = history[i][0]
		var hi: float = history[i][0]
		for v in history[i]:
			lo = minf(lo, v)
			hi = maxf(hi, v)
		for k in history[i].size():
			var t := float(k) / maxf(history_len - 1, 1)
			var h := (history[i][k] - lo) / maxf(hi - lo, 0.001)
			pts.append(Vector2(chart.position.x + chart.size.x * t, chart.end.y - chart.size.y * h))
		if pts.size() > 1:
			draw_polyline(pts, col, maxf(2.0, u * 0.009))
		var tag := Rect2(s.x * 0.77, y + row_h * 0.18, s.x * 0.2, row_h * 0.5)
		draw_rect(tag, up_color if held[i] else Color(0.72, 0.72, 0.72), true)
		draw_rect(tag, ink, false, 2.0)
		draw_string(scratch, Vector2(tag.position.x + tag.size.x * 0.1, tag.position.y + tag.size.y * 0.72), "LONG" if held[i] else "CASH", HORIZONTAL_ALIGNMENT_LEFT, tag.size.x, fs_small, Color.WHITE if held[i] else ink)
	var nc := up_color if net >= 0.0 else down_color
	draw_string(scratch, Vector2(pad, u * 0.70), "NET $%d" % int(net), HORIZONTAL_ALIGNMENT_LEFT, s.x - pad * 2.0, int(u * 0.07), nc)
	var m := mult()
	var line := "DAMAGE x%.1f" % m if m >= 0.0 else "DEBT: YOU HEAL HIM!"
	draw_string(scratch, Vector2(pad, u * 0.80), line, HORIZONTAL_ALIGNMENT_LEFT, s.x - pad * 2.0, int(u * 0.05), nc)
	draw_string(scratch, Vector2(pad, u * 0.90), news, HORIZONTAL_ALIGNMENT_LEFT, s.x - pad * 2.0, int(u * 0.036), ink)
	draw_string(scratch, Vector2(pad, u * 0.97), "1 2 3 flip   4 cash out", HORIZONTAL_ALIGNMENT_LEFT, s.x - pad * 2.0, int(u * 0.032), Color(0.3, 0.3, 0.35))
