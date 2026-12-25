class_name ProceduralAudio
extends Node

const TRACK_META: Dictionary = {
	"sunlit_breeze": {
		"id": "sunlit_breeze",
		"title": "晴日微风",
		"sub": "Sunlit Breeze",
		"path": "res://assets/audio/bgm_sunlit_breeze.ogg",
	},
	"sailing_horizon": {
		"id": "sailing_horizon",
		"title": "蔚蓝远航",
		"sub": "Sailing Horizon",
		"path": "res://assets/audio/bgm_sailing_horizon.ogg",
	},
	"star_tide_night": {
		"id": "star_tide_night",
		"title": "荧光星潮",
		"sub": "Star-Tide Nocturne",
		"path": "res://assets/audio/bgm_star_tide_night.ogg",
	},
	"reunion_ending": {
		"id": "reunion_ending",
		"title": "海风回响",
		"sub": "Echoes of Reunion",
		"path": "res://assets/audio/bgm_reunion_ending.ogg",
	},
}

const AMB_OCEAN_PATH: String = "res://assets/audio/amb_ocean_waves.ogg"
const AMB_RAIN_PATH: String = "res://assets/audio/amb_summer_rain.ogg"

var is_muted: bool = false
var bgm_volume: float = 0.72
var ambient_volume: float = 0.65
var sfx_volume: float = 0.80

var current_track_id: String = "sunlit_breeze"
var story_ducked: bool = false

var _players: Array[AudioStreamPlayer] = []
var _ambient_player: AudioStreamPlayer
var _rain_player: AudioStreamPlayer
var _bgm_a: AudioStreamPlayer
var _bgm_b: AudioStreamPlayer
var _bgm_active_idx: int = 0
var _bgm_streams: Dictionary = {}
var _xfade_t: float = 1.0
var _xfade_dur: float = 2.0
var _duck_mult: float = 1.0
var _rain_mix: float = 0.0
var _next_p: int = 0
var _streams: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	for _i in range(8):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

	_streams["pickup"] = _make_chord([523.0, 659.0, 784.0], 0.18, 0.28)
	_streams["chop"] = _make_percussive(150.0, 62.0, 0.11, 0.45, true)
	_streams["clink"] = _make_percussive(1180.0, 1680.0, 0.09, 0.30, false)
	_streams["splash"] = _make_noise_burst(0.20, 0.24, 0.24)
	_streams["roast"] = _make_noise_burst(0.24, 0.20, 0.58)
	_streams["build"] = _make_percussive(190.0, 95.0, 0.16, 0.44, true)
	_streams["hurt"] = _make_percussive(210.0, 110.0, 0.22, 0.40, true)
	_streams["warn"] = _make_tone(250.0, 195.0, 0.16)
	_streams["victory"] = _make_chord([392.0, 523.0, 659.0, 784.0, 1046.0], 0.72, 0.34)
	# Cozy healing audio suite: pentatonic wind chimes, resonant echo conch, cat purr, page turn
	_streams["chime"] = _make_chord([523.25, 587.33, 659.25, 783.99, 1046.5], 0.85, 0.28)
	_streams["echo"] = _make_echo_conch()
	_streams["purr"] = _make_cat_purr()
	_streams["page"] = _make_noise_burst(0.10, 0.18, 0.52)
	# v7 Tactile foley suite
	_streams["step_sand"] = _make_noise_burst(0.08, 0.12, 0.20)
	_streams["step_water"] = _make_noise_burst(0.14, 0.16, 0.40)
	_streams["oar"] = _make_noise_burst(0.28, 0.18, 0.18)
	_streams["ui_click"] = _make_percussive(680.0, 420.0, 0.045, 0.14, false)
	_streams["tea_clink"] = _make_tea_clink()
	_streams["discover"] = _make_chord([523.25, 659.25, 783.99, 987.77, 1174.66], 1.35, 0.30)
	_streams["wind_chime_soft"] = _make_wind_chime_soft()
	_streams["seagull"] = _make_seagull()
	_streams["coin"] = _make_chord([987.77, 1318.51], 0.24, 0.30)
	_streams["crit"] = _make_chord([587.33, 783.99, 987.77, 1174.66], 0.36, 0.34)
	_streams["net_cast"] = _make_noise_burst(0.32, 0.26, 0.42)

	# Preload looping stereo acoustic BGM tracks (OGG Vorbis)
	for tid in TRACK_META.keys():
		var path: String = String(TRACK_META[tid]["path"])
		var st: AudioStream = _load_looping_audio(path)
		if st != null:
			_bgm_streams[tid] = st

	_bgm_a = AudioStreamPlayer.new()
	_bgm_b = AudioStreamPlayer.new()
	_bgm_a.volume_db = -80.0
	_bgm_b.volume_db = -80.0
	add_child(_bgm_a)
	add_child(_bgm_b)

	# Looping ocean wave bed (prefers stereo OGG Vorbis, falls back to procedural mono bed)
	_ambient_player = AudioStreamPlayer.new()
	var ocean_st: AudioStream = _load_looping_audio(AMB_OCEAN_PATH)
	_ambient_player.stream = ocean_st if ocean_st != null else _make_ocean_bed()
	add_child(_ambient_player)

	# Looping soft summer rain bed
	_rain_player = AudioStreamPlayer.new()
	var rain_st: AudioStream = _load_looping_audio(AMB_RAIN_PATH)
	if rain_st != null:
		_rain_player.stream = rain_st
	add_child(_rain_player)

	request_track(current_track_id, true)
	_apply_gains()
	if not is_muted:
		_ambient_player.play()
		if _rain_player.stream != null:
			_rain_player.play()


func _load_looping_audio(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = ResourceLoader.load(path)
	if res is AudioStreamOggVorbis:
		var ogg: AudioStreamOggVorbis = res as AudioStreamOggVorbis
		ogg.loop = true
		return ogg
	if res is AudioStreamWAV:
		var wav: AudioStreamWAV = res as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var total_frames: int = int(round(wav.get_length() * float(wav.mix_rate)))
		if total_frames <= 0:
			var sample_bytes: int = 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
			var frame_bytes: int = maxi(1, sample_bytes * (2 if wav.stereo else 1))
			total_frames = int(wav.data.size() / frame_bytes)
		wav.loop_end = total_frames
		return wav
	if res is AudioStream:
		return res as AudioStream
	return null


func _lin_to_db_safe(val: float) -> float:
	if val <= 0.001:
		return -80.0
	return clampf(linear_to_db(val), -80.0, 6.0)


func _apply_gains() -> void:
	if _bgm_a == null or _bgm_b == null:
		return
	if is_muted:
		_bgm_a.volume_db = -80.0
		_bgm_b.volume_db = -80.0
		if _ambient_player != null:
			_ambient_player.volume_db = -80.0
		if _rain_player != null:
			_rain_player.volume_db = -80.0
		return

	var base_bgm: float = bgm_volume * _duck_mult * 0.62
	var in_w: float = sin(clampf(_xfade_t, 0.0, 1.0) * PI * 0.5)
	var out_w: float = cos(clampf(_xfade_t, 0.0, 1.0) * PI * 0.5)
	var active_p: AudioStreamPlayer = _bgm_a if _bgm_active_idx == 0 else _bgm_b
	var other_p: AudioStreamPlayer = _bgm_b if _bgm_active_idx == 0 else _bgm_a
	active_p.volume_db = _lin_to_db_safe(base_bgm * in_w)
	other_p.volume_db = _lin_to_db_safe(base_bgm * out_w)
	if _xfade_t >= 1.0 and other_p.playing:
		other_p.stop()

	if _ambient_player != null:
		var ocean_gain: float = ambient_volume * (0.28 + _rain_mix * 0.08)
		_ambient_player.volume_db = _lin_to_db_safe(ocean_gain)
	if _rain_player != null:
		var rain_gain: float = ambient_volume * _rain_mix * 0.34
		_rain_player.volume_db = _lin_to_db_safe(rain_gain)


func set_volumes(bgm: float, amb: float, sfx: float) -> void:
	bgm_volume = clampf(bgm, 0.0, 1.0)
	ambient_volume = clampf(amb, 0.0, 1.0)
	sfx_volume = clampf(sfx, 0.0, 1.0)
	_apply_gains()


func get_volumes() -> Dictionary:
	return {
		"bgm": bgm_volume,
		"ambient": ambient_volume,
		"sfx": sfx_volume,
		"muted": is_muted,
	}


func select_track_for_context(sim: IslandSimulation, is_title: bool = false) -> String:
	if sim == null or is_title:
		return "sunlit_breeze"
	if sim.end_state in ["EscapedVictory", "RaftVoyageVictory", "RadioRescueVictory", "HarborLordVictory"] or sim.end_state.begins_with("Ending"):
		return "reunion_ending"
	if sim.is_night() or sim.hour >= 18.0 or sim.hour < 5.5:
		return "star_tide_night"
	if sim.in_raft:
		return "sailing_horizon"
	return "sunlit_breeze"


func request_track(track_id: String, immediate: bool = false) -> void:
	var tid: String = track_id if TRACK_META.has(track_id) else "sunlit_breeze"
	if tid == current_track_id and not immediate:
		return
	current_track_id = tid
	if _bgm_a == null or _bgm_b == null:
		return
	var st: AudioStream = _bgm_streams.get(tid, null)
	if immediate:
		var active_p: AudioStreamPlayer = _bgm_a if _bgm_active_idx == 0 else _bgm_b
		var other_p: AudioStreamPlayer = _bgm_b if _bgm_active_idx == 0 else _bgm_a
		other_p.stop()
		active_p.stream = st
		_xfade_t = 1.0
		if st != null and not is_muted:
			active_p.play()
		_apply_gains()
		return

	_bgm_active_idx = 1 - _bgm_active_idx
	var next_p: AudioStreamPlayer = _bgm_a if _bgm_active_idx == 0 else _bgm_b
	next_p.stream = st
	_xfade_t = 0.0
	if st != null and not is_muted:
		next_p.play()
	_apply_gains()


func update_context(sim: IslandSimulation, is_title: bool, story_open: bool, delta: float) -> void:
	var target_tid: String = select_track_for_context(sim, is_title)
	if target_tid != current_track_id:
		request_track(target_tid, false)
	story_ducked = story_open
	var target_duck: float = 0.58 if story_ducked else 1.0
	_duck_mult = lerpf(_duck_mult, target_duck, clampf(delta * 4.5, 0.0, 1.0))
	if _xfade_t < 1.0:
		_xfade_t = minf(1.0, _xfade_t + delta / maxf(0.1, _xfade_dur))
	var target_rain: float = sim.rain_intensity if (sim != null and not is_title) else 0.0
	_rain_mix = lerpf(_rain_mix, target_rain, clampf(delta * 1.8, 0.0, 1.0))
	_apply_gains()


func get_current_track_meta() -> Dictionary:
	return TRACK_META.get(current_track_id, TRACK_META["sunlit_breeze"])


func get_current_track_label() -> String:
	var m: Dictionary = get_current_track_meta()
	return "♪ %s · %s" % [String(m.get("title", "晴日微风")), String(m.get("sub", "Sunlit Breeze"))]


func toggle_mute() -> bool:
	is_muted = not is_muted
	if is_muted:
		if _ambient_player != null:
			_ambient_player.stop()
		if _rain_player != null:
			_rain_player.stop()
		if _bgm_a != null:
			_bgm_a.stop()
		if _bgm_b != null:
			_bgm_b.stop()
	else:
		if _ambient_player != null and not _ambient_player.playing:
			_ambient_player.play()
		if _rain_player != null and _rain_player.stream != null and not _rain_player.playing:
			_rain_player.play()
		var active_p: AudioStreamPlayer = _bgm_a if _bgm_active_idx == 0 else _bgm_b
		if active_p != null and active_p.stream != null and not active_p.playing:
			active_p.play()
	_apply_gains()
	return is_muted


func ensure_playing() -> void:
	if is_muted:
		return
	if _ambient_player != null and _ambient_player.stream != null and not _ambient_player.playing:
		_ambient_player.play()
	if _rain_player != null and _rain_player.stream != null and not _rain_player.playing:
		_rain_player.play()
	if _bgm_a != null and _bgm_b != null:
		var active_p: AudioStreamPlayer = _bgm_a if _bgm_active_idx == 0 else _bgm_b
		if active_p != null and active_p.stream != null and not active_p.playing:
			active_p.play()
	_apply_gains()


func play_sfx(kind: String, pitch_mult: float = 1.0) -> void:
	if is_muted or _players.is_empty():
		return
	var st: AudioStreamWAV = _streams.get(kind, _streams.get("pickup"))
	if st == null:
		return
	var p: AudioStreamPlayer = _players[_next_p]
	_next_p = (_next_p + 1) % _players.size()
	p.stream = st
	if kind in ["step_sand", "step_water", "oar", "chop", "clink", "wind_chime_soft"]:
		p.pitch_scale = clampf(_rng.randf_range(0.94, 1.06) * pitch_mult, 0.75, 1.45)
	else:
		p.pitch_scale = clampf(pitch_mult, 0.75, 1.45)
	var base_db: float = -7.0 if kind in ["crit", "chime", "echo", "victory", "discover"] else -10.0
	if kind in ["step_sand", "step_water", "ui_click", "wind_chime_soft", "seagull"]:
		base_db = -14.5
	elif kind in ["oar", "tea_clink"]:
		base_db = -11.5
	p.volume_db = clampf(base_db + _lin_to_db_safe(sfx_volume), -80.0, 2.0)
	p.play()


func play_feedback(warn: bool = false) -> void:
	play_sfx("warn" if warn else "pickup")


func _make_tone(f0: float, f1: float, dur: float) -> AudioStreamWAV:
	var sr: int = 22050
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(count)
		phase += TAU * lerpf(f0, f1, t) / float(sr)
		var env: float = sin(t * PI) * (1.0 - t * 0.35)
		var s: int = int(clampf(sin(phase) * env * 0.35, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	return _pack_wav(data, sr)


func _make_chord(freqs: Array, dur: float, gain: float) -> AudioStreamWAV:
	var sr: int = 22050
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	for i in range(count):
		var t: float = float(i) / float(count)
		var env: float = pow(1.0 - t, 1.45) * minf(1.0, t * 28.0)
		var acc: float = 0.0
		for k in range(freqs.size()):
			var delay: float = float(k) * 0.075
			if t >= delay:
				var lt: float = (t - delay) / maxf(0.05, 1.0 - delay)
				var f: float = float(freqs[k])
				acc += (sin(TAU * f * float(i) / float(sr)) * 0.78 + sin(TAU * f * 2.0 * float(i) / float(sr)) * 0.22) * pow(1.0 - lt, 1.1)
		var s: int = int(clampf((acc / float(freqs.size())) * env * gain, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	return _pack_wav(data, sr)


func _make_tea_clink() -> AudioStreamWAV:
	var sr: int = 22050
	var dur: float = 0.42
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	for i in range(count):
		var sec: float = float(i) / float(sr)
		var env1: float = exp(-sec * 16.0) * minf(1.0, sec * 220.0)
		var env2: float = exp(-maxf(0.0, sec - 0.085) * 14.0) * (1.0 if sec >= 0.085 else 0.0)
		var v: float = (sin(TAU * 1660.0 * sec) * 0.55 + sin(TAU * 3140.0 * sec) * 0.28) * env1
		v += (sin(TAU * 1975.0 * sec) * 0.45 + sin(TAU * 3950.0 * sec) * 0.18) * env2
		var s: int = int(clampf(v * 0.28, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	return _pack_wav(data, sr)


func _make_wind_chime_soft() -> AudioStreamWAV:
	var sr: int = 22050
	var dur: float = 1.45
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var notes: Array = [1046.5, 1318.5, 1567.98]
	for i in range(count):
		var sec: float = float(i) / float(sr)
		var v: float = 0.0
		for k in range(notes.size()):
			var d: float = float(k) * 0.18
			if sec >= d:
				var lt: float = sec - d
				var f: float = float(notes[k])
				v += (sin(TAU * f * lt) * 0.72 + sin(TAU * f * 2.75 * lt) * 0.18) * exp(-lt * 2.8) * minf(1.0, lt * 120.0)
		var s: int = int(clampf(v * 0.16, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	return _pack_wav(data, sr)


func _make_seagull() -> AudioStreamWAV:
	var sr: int = 22050
	var dur: float = 0.72
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(count)
		var f: float = 1480.0 + sin(t * PI) * 520.0 - t * 340.0
		phase += TAU * f / float(sr)
		var env: float = sin(t * PI) * (0.45 + 0.55 * sin(t * PI * 2.0) * sin(t * PI * 2.0))
		var s: int = int(clampf((sin(phase) * 0.72 + sin(phase * 2.0) * 0.18) * env * 0.14, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	return _pack_wav(data, sr)


func _make_echo_conch() -> AudioStreamWAV:
	var sr: int = 22050
	var dur: float = 1.15
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	for i in range(count):
		var t: float = float(i) / float(count)
		var sec: float = float(i) / float(sr)
		var env: float = minf(1.0, t * 8.0) * pow(1.0 - t, 1.15)
		var vib: float = sin(TAU * 4.5 * sec) * 2.2
		var tone: float = (
			sin(TAU * (261.63 + vib) * sec) * 0.45
			+ sin(TAU * (392.0 + vib * 1.2) * sec) * 0.30
			+ sin(TAU * 523.25 * sec) * 0.16 * maxf(0.0, t - 0.15)
			+ sin(TAU * 659.25 * sec) * 0.10 * maxf(0.0, t - 0.32)
		)
		var s: int = int(clampf(tone * env * 0.42, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	return _pack_wav(data, sr)


func _make_cat_purr() -> AudioStreamWAV:
	var sr: int = 22050
	var dur: float = 0.65
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var seed_v: int = 99123
	var lp: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(count)
		var sec: float = float(i) / float(sr)
		seed_v = (seed_v * 1103515245 + 12345) & 0x7FFFFFFF
		var n: float = (float(seed_v % 2000) / 1000.0) - 1.0
		lp = lerpf(lp, n, 0.08)
		var mod_v: float = 0.45 + 0.55 * sin(TAU * 24.0 * sec)
		var env: float = sin(t * PI)
		var v: float = (sin(TAU * 52.0 * sec) * 0.35 + lp * 0.65) * mod_v * env * 0.42
		var s: int = int(clampf(v, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	return _pack_wav(data, sr)


func _make_ocean_bed() -> AudioStreamWAV:
	var sr: int = 11025
	var dur: float = 6.0
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var seed_v: int = 24681
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(count)
		seed_v = (seed_v * 1103515245 + 12345) & 0x7FFFFFFF
		var n: float = (float(seed_v % 2000) / 1000.0) - 1.0
		lp1 = lerpf(lp1, n, 0.045)
		lp2 = lerpf(lp2, lp1, 0.08)
		var swell: float = 0.38 + 0.62 * (0.5 - 0.5 * cos(TAU * t))
		var v: float = lp2 * swell * 0.55
		var s: int = int(clampf(v, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	var wav: AudioStreamWAV = _pack_wav(data, sr)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	return wav


func _make_percussive(f0: float, f1: float, dur: float, gain: float, add_noise: bool) -> AudioStreamWAV:
	var sr: int = 22050
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	var seed_v: int = 12345
	for i in range(count):
		var t: float = float(i) / float(count)
		phase += TAU * lerpf(f0, f1, pow(t, 0.5)) / float(sr)
		var env: float = pow(1.0 - t, 2.2)
		var v: float = sin(phase)
		if add_noise:
			seed_v = (seed_v * 1103515245 + 12345) & 0x7FFFFFFF
			var n: float = (float(seed_v % 2000) / 1000.0) - 1.0
			v = v * 0.65 + n * 0.35 * pow(1.0 - t, 3.0)
		var s: int = int(clampf(v * env * gain, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	return _pack_wav(data, sr)


func _make_noise_burst(dur: float, gain: float, bright: float) -> AudioStreamWAV:
	var sr: int = 22050
	var count: int = int(sr * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var seed_v: int = 67891
	var lp: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(count)
		seed_v = (seed_v * 1103515245 + 12345) & 0x7FFFFFFF
		var n: float = (float(seed_v % 2000) / 1000.0) - 1.0
		lp = lerpf(lp, n, bright)
		var env: float = sin(t * PI) * pow(1.0 - t, 0.7)
		var s: int = int(clampf(lp * env * gain, -1.0, 1.0) * 32767.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	return _pack_wav(data, sr)


func _pack_wav(data: PackedByteArray, sr: int) -> AudioStreamWAV:
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sr
	wav.stereo = false
	wav.data = data
	return wav


func _exit_tree() -> void:
	shutdown()


func shutdown() -> void:
	var all_players: Array = [_bgm_a, _bgm_b, _ambient_player, _rain_player]
	for p in _players:
		all_players.append(p)
	for p in all_players:
		if p is AudioStreamPlayer and is_instance_valid(p):
			p.stop()
			p.stream = null
	_bgm_streams.clear()
	_streams.clear()

