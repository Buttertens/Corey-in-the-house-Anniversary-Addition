extends Node

var earwax := {}
var gabcount := 0
var scrammin := false
var doremi: Array[int] = [0, 1, 6, 7, -1, -5]
var grumbly: Array[int] = [0, 1, -5, 1, 6]
var oalgo: AudioStreamPlayer
var jamname := ""
var jamspeeds := {"fightloop": 150.0, "ragebeat": 150.0, "missrage": 154.0}
var bandwagon := 18
var gremlins: Array[AudioStreamPlayer] = []
var bandbus: Array[int] = []
var bandlow: Array[float] = []
var bandhigh: Array[float] = []
var bandloud: Array[float] = []
var bandsong: Array[float] = []
var robotic := false
var wubby := 0.0
var muffly := 0.0
var burpy := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	plumbing()
	AudioServer.set_bus_mute(AudioServer.get_bus_index("wubbus"), true)
	for noodle in ResourceLoader.list_directory("res://sounds/"):
		if noodle.ends_with(".ogg"):
			earwax[noodle.get_basename()] = load("res://sounds/" + noodle)

func _notification(whatnow: int) -> void:
	if whatnow == NOTIFICATION_WM_CLOSE_REQUEST and not scrammin:
		scrammin = true
		scram()

func scram() -> void:
	await get_tree().process_frame
	get_tree().unload_current_scene()
	for kazoo in get_children():
		kazoo.queue_free()
	var bedtime := Time.get_ticks_msec() + 200
	var sheep := 0
	while sheep < 8 or Time.get_ticks_msec() < bedtime:
		sheep += 1
		await get_tree().process_frame
	get_tree().quit()

func toot(noisey: String, loudy := 0.0, squeaky := 1.0, evenpaused := false) -> void:
	if scrammin:
		return
	if not earwax.has(noisey):
		push_warning("no noise called " + noisey)
		return
	var kazoo := AudioStreamPlayer.new()
	kazoo.bus = &"squeaks"
	kazoo.stream = earwax[noisey]
	kazoo.volume_db = loudy
	kazoo.pitch_scale = squeaky
	kazoo.process_mode = Node.PROCESS_MODE_ALWAYS if evenpaused else Node.PROCESS_MODE_PAUSABLE
	kazoo.finished.connect(kazoo.queue_free)
	if not evenpaused:
		kazoo.add_to_group("hushable")
	add_child(kazoo)
	kazoo.play()

func grabbag(noisey: String, howmany: int, loudy := 0.0) -> void:
	toot(noisey + str(randi_range(1, howmany)), loudy + randf_range(-1.5, 1.0), randf_range(0.94, 1.06))

func doot(steppy: int) -> float:
	return pow(2.0, float(steppy) / 12.0)

func loopy(noisey: String) -> AudioStream:
	var donut: AudioStreamOggVorbis = earwax[noisey].duplicate()
	donut.loop = true
	return donut

func shush(mississippis: float) -> void:
	for kazoo in get_tree().get_nodes_in_group("hushable"):
		kazoo.remove_from_group("hushable")
		var sleepy: Tween = kazoo.create_tween()
		sleepy.tween_property(kazoo, "volume_db", -60.0, mississippis).set_ease(Tween.EASE_IN)
		sleepy.tween_callback(kazoo.queue_free)

func mumble(wordy: Label, voicey: String, tuney: Array[int]) -> void:
	var howmany := wordy.visible_characters
	if howmany < gabcount or not wordy.is_visible_in_tree():
		gabcount = maxi(howmany, 0)
		return
	if howmany < gabcount + 3 or howmany > wordy.text.length():
		return
	var letterz := wordy.text.unicode_at(howmany - 1)
	if letterz == 32 or letterz == 46:
		return
	gabcount = howmany
	toot(voicey, randf_range(-2.0, 0.0), doot(tuney[letterz % tuney.size()]))

func plumbing() -> void:
	for pipe in ["squeaks", "tunes"]:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, pipe)
		AudioServer.set_bus_send(i, &"Master")
		var snoop := AudioEffectSpectrumAnalyzer.new()
		snoop.buffer_length = 0.2
		snoop.fft_size = AudioEffectSpectrumAnalyzer.FFT_SIZE_1024
		AudioServer.add_bus_effect(i, snoop)
	var sock := AudioEffectLowPassFilter.new()
	sock.cutoff_hz = 20500.0
	sock.resonance = 0.4
	AudioServer.add_bus_effect(AudioServer.get_bus_index("tunes"), sock)

func ragefile() -> String:
	for ending in [".mp3", ".ogg", ".wav"]:
		if ResourceLoader.exists("res://sounds/missrage" + ending):
			return "res://sounds/missrage" + ending
	return ""

func foreverize(donut: AudioStream) -> AudioStream:
	donut = donut.duplicate()
	if donut is AudioStreamWAV:
		donut.loop_mode = AudioStreamWAV.LOOP_FORWARD
		donut.loop_end = int(donut.get_length() * donut.mix_rate)
	else:
		donut.loop = true
	return donut

func jam(whichone: String, loudy := -7.0) -> void:
	if jamname == whichone and oalgo and oalgo.playing:
		return
	unjam(0.25)
	jamname = whichone
	var donut: AudioStream
	if whichone == "missrage":
		donut = load(ragefile())
	else:
		donut = earwax[whichone]
	oalgo = AudioStreamPlayer.new()
	oalgo.bus = &"tunes"
	oalgo.stream = foreverize(donut)
	oalgo.volume_db = loudy
	burpy = 0.0
	add_child(oalgo)
	oalgo.play()

func unjam(mississippis := 1.0) -> void:
	robotify(false)
	jamname = ""
	if not oalgo:
		return
	var oldie := oalgo
	oalgo = null
	var sleepy := oldie.create_tween()
	sleepy.tween_property(oldie, "volume_db", -60.0, mississippis).set_ease(Tween.EASE_IN)
	sleepy.tween_callback(oldie.queue_free)

func beatlong() -> float:
	return 60.0 / jamspeeds.get(jamname, 150.0)

func beatpos() -> float:
	if not oalgo or not oalgo.playing:
		return Time.get_ticks_msec() * 0.001 / beatlong()
	var now := oalgo.get_playback_position() + AudioServer.get_time_since_last_mix()
	if now > burpy or burpy - now > 1.0:
		burpy = now
	return burpy / beatlong()

func robotify(yes: bool) -> void:
	if yes == robotic or (yes and not oalgo):
		return
	robotic = yes
	var mouthy := AudioServer.get_bus_index("squeaks")
	AudioServer.set_bus_volume_db(mouthy, -26.0 if yes else 0.0)
	if not yes:
		for g in gremlins:
			if is_instance_valid(g):
				g.queue_free()
		gremlins.clear()
		for i in range(AudioServer.bus_count - 1, 0, -1):
			if AudioServer.get_bus_name(i).begins_with("robot"):
				AudioServer.remove_bus(i)
		bandbus.clear()
		return
	bandlow.clear()
	bandhigh.clear()
	bandloud.clear()
	bandsong.clear()
	var here := oalgo.get_playback_position()
	for i in bandwagon:
		var lo := 110.0 * pow(11000.0 / 110.0, float(i) / float(bandwagon))
		var hi := 110.0 * pow(11000.0 / 110.0, float(i + 1) / float(bandwagon))
		AudioServer.add_bus()
		var b := AudioServer.bus_count - 1
		AudioServer.set_bus_name(b, "robot%d" % i)
		AudioServer.set_bus_send(b, &"Master")
		AudioServer.set_bus_volume_db(b, -80.0)
		for k in 2:
			var sieve := AudioEffectBandPassFilter.new()
			sieve.cutoff_hz = sqrt(lo * hi)
			sieve.resonance = 0.74
			sieve.db = AudioEffectFilter.FILTER_12DB
			AudioServer.add_bus_effect(b, sieve)
		bandbus.append(b)
		bandlow.append(lo)
		bandhigh.append(hi)
		bandloud.append(0.0)
		bandsong.append(0.02)
		var g := AudioStreamPlayer.new()
		g.bus = AudioServer.get_bus_name(b)
		g.stream = oalgo.stream
		add_child(g)
		gremlins.append(g)
	AudioServer.lock()
	for g in gremlins:
		g.play(here)
	AudioServer.unlock()

func _process(delta: float) -> void:
	var tuney := AudioServer.get_bus_index("tunes")
	var snoop: AudioEffectSpectrumAnalyzerInstance = AudioServer.get_bus_effect_instance(tuney, 0)
	if snoop:
		var thump := snoop.get_magnitude_for_frequency_range(30.0, 130.0).length() * 9.0
		wubby = maxf(clampf(thump, 0.0, 1.0), wubby - delta * 4.5)
	var sock: AudioEffectLowPassFilter = AudioServer.get_bus_effect(tuney, 1)
	var want := 620.0 if get_tree().paused else lerpf(20500.0, 260.0, muffly)
	sock.cutoff_hz = lerpf(sock.cutoff_hz, want, 1.0 - exp(-9.0 * delta))
	if not robotic:
		return
	var ear: AudioEffectSpectrumAnalyzerInstance = AudioServer.get_bus_effect_instance(AudioServer.get_bus_index("squeaks"), 0)
	for i in bandbus.size():
		var m := ear.get_magnitude_for_frequency_range(bandlow[i], bandhigh[i], AudioEffectSpectrumAnalyzerInstance.MAGNITUDE_MAX).length()
		bandloud[i] = maxf(m, bandloud[i] * exp(-13.0 * delta))
		var songy := snoop.get_magnitude_for_frequency_range(bandlow[i], bandhigh[i], AudioEffectSpectrumAnalyzerInstance.MAGNITUDE_MAX).length()
		bandsong[i] = maxf(songy, bandsong[i] * exp(-5.0 * delta))
		AudioServer.set_bus_volume_db(bandbus[i], clampf(linear_to_db(0.38 * bandloud[i] / maxf(bandsong[i], 0.0004) + 0.00001), -80.0, 10.0))
