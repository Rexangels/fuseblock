class_name SoundFX
extends Node

# Studio-grade layered procedural audio engine:
# Normalized to full dynamic loudness (0 dB peak, rich wooden marimba + crystal overtones,
# shattering glass ice, deep sub-bass Nova boom, and urgent hazard tick-tock).

const MIX_RATE: int = 22050
var muted: bool = false
var music_enabled: bool = true
var haptics_enabled: bool = true
var _pool: Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
var _bgm_player: AudioStreamPlayer
var _bgm_stream: AudioStream
var _bgm_target_db: float = -13.5
var _bgm_target_pitch: float = 1.0

var _s_pickup: AudioStreamWAV
var _s_drop: AudioStreamWAV
var _s_invalid: AudioStreamWAV
var _s_zap: AudioStreamWAV
var _s_hammer: AudioStreamWAV
var _s_gameover: AudioStreamWAV
var _s_nova: AudioStreamWAV
var _s_fever: AudioStreamWAV
var _s_stage_clear: AudioStreamWAV
var _s_defuse: AudioStreamWAV
var _s_stone: AudioStreamWAV
var _s_coin: AudioStreamWAV
var _s_btn: AudioStreamWAV
var _s_ice: AudioStreamWAV
var _s_chest: AudioStreamWAV
var _s_tick: AudioStreamWAV
var _s_fuse_tiers: Array[AudioStreamWAV] = []
var _s_clear_notes: Array[AudioStreamWAV] = []

func _ready() -> void:
	for i in range(14):
		var p := AudioStreamPlayer.new()
		p.volume_db = 0.0
		add_child(p)
		_pool.append(p)
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -13.5
	add_child(_bgm_player)
	_build_sounds()
	_load_bgm()
	if _bgm_stream != null:
		_bgm_player.stream = _bgm_stream
		if music_enabled:
			_bgm_player.play()

func _load_bgm() -> void:
	var path: String = "res://assets/audio/bgm_velvet_midnight.ogg"
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is AudioStreamOggVorbis:
			res.loop = true
			_bgm_stream = res
		elif res is AudioStreamWAV:
			res.loop_mode = AudioStreamWAV.LOOP_FORWARD
			res.loop_begin = 0
			res.loop_end = int(res.get_length() * float(res.mix_rate))
			_bgm_stream = res
		elif res is AudioStream:
			_bgm_stream = res

func _process(delta: float) -> void:
	if _bgm_player == null:
		return
	if not music_enabled:
		if _bgm_player.playing:
			_bgm_player.stop()
		return
	if not _bgm_player.playing and _bgm_stream != null:
		_bgm_player.play()
	_bgm_player.volume_db = lerpf(_bgm_player.volume_db, _bgm_target_db, minf(1.0, delta * 4.0))
	_bgm_player.pitch_scale = lerpf(_bgm_player.pitch_scale, _bgm_target_pitch, minf(1.0, delta * 3.0))

func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	if _bgm_player == null:
		return
	if music_enabled:
		if not _bgm_player.playing and _bgm_stream != null:
			_bgm_player.volume_db = -24.0
			_bgm_player.play()
	else:
		_bgm_player.stop()

func set_music_mood(in_gameplay: bool, fever: bool) -> void:
	if fever and in_gameplay:
		_bgm_target_db = -11.0
		_bgm_target_pitch = 1.03
	elif in_gameplay:
		_bgm_target_db = -13.5
		_bgm_target_pitch = 1.0
	else:
		_bgm_target_db = -18.5
		_bgm_target_pitch = 0.99

func _build_sounds() -> void:
	# Harmonically tuned to Bb Major / G Minor pentatonic so every chime sings in key with Velvet Midnight Path!
	_s_pickup = _make_marimba_pop(466.16, 698.46, 0.09)
	_s_btn = _make_marimba_pop(587.33, 783.99, 0.07)
	_s_drop = _make_wood_thock(233.08, 0.11)
	_s_invalid = _make_two_tone(174.61, 130.81, 0.17)
	_s_zap = _make_zap(0.30)
	_s_hammer = _make_hammer(0.24)
	_s_gameover = _make_arpeggio([349.23, 311.13, 293.66, 233.08], 0.14)
	_s_nova = _make_nova_boom()
	_s_fever = _make_arpeggio([349.23, 466.16, 587.33, 698.46, 932.33, 1174.66], 0.055)
	_s_stage_clear = _make_arpeggio([466.16, 587.33, 698.46, 932.33, 880.0, 1174.66], 0.068)
	_s_defuse = _make_crystal_chord([587.33, 880.0, 1174.66], 0.28)
	_s_stone = _make_stone_crumble(0.28)
	_s_coin = _make_arpeggio([932.33, 1396.91], 0.055)
	_s_ice = _make_ice_shatter(0.24)
	_s_chest = _make_arpeggio([466.16, 587.33, 698.46, 932.33, 1174.66, 1396.91], 0.058)
	_s_tick = _make_tick(0.06)

	_s_fuse_tiers.append(_make_crystal_chord([392.0, 466.16, 587.33], 0.28))
	_s_fuse_tiers.append(_make_crystal_chord([466.16, 587.33, 698.46, 932.33], 0.36))
	_s_fuse_tiers.append(_make_arpeggio([587.33, 698.46, 880.0, 1174.66, 1396.91], 0.055))

	var pentatonic: Array[float] = [233.08, 261.63, 293.66, 349.23, 392.0, 466.16, 523.25, 587.33, 698.46]
	for f in pentatonic:
		_s_clear_notes.append(_make_crystal_chord([f, f * 1.5, f * 2.0], 0.30))

func vibrate(duration_ms: int = 18) -> void:
	if not haptics_enabled:
		return
	if OS.has_feature("android") or OS.has_feature("ios"):
		Input.vibrate_handheld(duration_ms)

func _play(stream: AudioStreamWAV, pitch: float = 1.0, vol_db: float = 0.0) -> void:
	if muted or stream == null or _pool.is_empty():
		return
	var p: AudioStreamPlayer = _pool[_pool_idx]
	_pool_idx = (_pool_idx + 1) % _pool.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.volume_db = vol_db
	p.play()

func pickup() -> void:
	_play(_s_pickup, 1.0 + randf_range(-0.04, 0.04), -2.5)
	vibrate(10)

func button() -> void:
	_play(_s_btn, 1.0, -3.0)
	vibrate(8)

func drop() -> void:
	_play(_s_drop, 1.0 + randf_range(-0.05, 0.05), -1.0)
	vibrate(14)

func invalid() -> void:
	_play(_s_invalid, 1.0, -2.0)

func line_clear(combo: int) -> void:
	if _s_clear_notes.is_empty():
		return
	var idx: int = clampi(combo - 1, 0, _s_clear_notes.size() - 1)
	_play(_s_clear_notes[idx], 1.0, 0.0)
	vibrate(25)

func fuse(new_tier: int) -> void:
	if _s_fuse_tiers.is_empty():
		return
	var idx: int = clampi(new_tier - 2, 0, _s_fuse_tiers.size() - 1)
	_play(_s_fuse_tiers[idx], 1.0, 0.5)
	vibrate(22 + new_tier * 8)

func zap() -> void:
	_play(_s_zap, 1.0, 0.5)
	vibrate(32)

func nova() -> void:
	_play(_s_nova, 1.0, 1.5)
	vibrate(55)

func fever() -> void:
	_play(_s_fever, 1.0, 1.0)
	vibrate(45)

func stage_clear() -> void:
	_play(_s_stage_clear, 1.0, 1.0)
	vibrate(40)

func defuse() -> void:
	_play(_s_defuse, 1.0, 0.0)
	vibrate(20)

func stone_lock() -> void:
	_play(_s_stone, 1.0, 0.5)
	vibrate(30)

func coin() -> void:
	_play(_s_coin, 1.0 + randf_range(-0.03, 0.03), -1.0)
	vibrate(12)

func ice_crack() -> void:
	_play(_s_ice, 1.0 + randf_range(-0.06, 0.06), 0.5)
	vibrate(20)

func chest_open() -> void:
	_play(_s_chest, 1.0, 1.0)
	vibrate(45)

func tick() -> void:
	_play(_s_tick, 1.0 + randf_range(-0.03, 0.03), -2.5)

func hammer() -> void:
	_play(_s_hammer, 1.0, 0.5)
	vibrate(28)

func game_over() -> void:
	_play(_s_gameover, 1.0, 0.0)

func _normalize_and_wav(samples: PackedFloat32Array, target_peak: float = 0.88) -> AudioStreamWAV:
	var peak: float = 0.0001
	for i in range(samples.size()):
		var a: float = absf(samples[i])
		if a > peak:
			peak = a
	var gain: float = target_peak / peak
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v: int = clampi(int(samples[i] * gain * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav

func _make_marimba_pop(f0: float, f1: float, dur: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var f: float = lerpf(f0, f1, pow(t, 0.6))
		ph += TAU * f / MIX_RATE
		var env: float = minf(1.0, t * 45.0) * pow(1.0 - t, 2.0)
		# Marimba fundamental + bright 4th overtone transient
		var val: float = sin(ph) * 0.78 + sin(ph * 3.98) * 0.22 * pow(1.0 - t, 4.0)
		s[i] = val * env
	return _normalize_and_wav(s, 0.82)

func _make_wood_thock(base_f: float, dur: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var f: float = lerpf(base_f * 1.4, base_f * 0.68, pow(t, 0.45))
		ph += TAU * f / MIX_RATE
		var env: float = minf(1.0, t * 80.0) * pow(1.0 - t, 2.4)
		var click: float = (randf() * 2.0 - 1.0) * pow(1.0 - t, 14.0) * 0.55
		s[i] = (sin(ph) * 0.82 + sin(ph * 2.75) * 0.25 * pow(1.0 - t, 5.0) + click) * env
	return _normalize_and_wav(s, 0.90)

func _make_two_tone(f0: float, f1: float, dur: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var f: float = f0 if t < 0.45 else f1
		ph += TAU * f / MIX_RATE
		var env: float = minf(1.0, t * 40.0) * pow(1.0 - t, 1.4)
		s[i] = (sin(ph) * 0.8 + sin(ph * 2.0) * 0.2) * env
	return _normalize_and_wav(s, 0.82)

func _make_crystal_chord(freqs: Array, dur: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(n)
		var env: float = minf(1.0, t * 65.0) * pow(1.0 - t, 1.75)
		var chime_env: float = pow(1.0 - t, 4.5)
		var val: float = 0.0
		for f in freqs:
			var ff: float = float(f)
			var w: float = TAU * ff * float(i) / MIX_RATE
			# Rich detuned crystal shimmer + bell harmonic
			val += sin(w) * 0.55 + sin(w * 1.004) * 0.25 + sin(w * 2.0) * 0.20 * chime_env
		s[i] = val * env
	return _normalize_and_wav(s, 0.90)

func _make_arpeggio(freqs: Array, step_dur: float) -> AudioStreamWAV:
	var total_dur: float = step_dur * float(freqs.size()) + 0.30
	var n: int = int(total_dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for idx in range(freqs.size()):
		var f: float = float(freqs[idx])
		var start_i: int = int(idx * step_dur * MIX_RATE)
		var note_len: int = int(0.34 * MIX_RATE)
		for j in range(note_len):
			var pos: int = start_i + j
			if pos >= n:
				break
			var t: float = float(j) / float(note_len)
			var env: float = minf(1.0, t * 60.0) * pow(1.0 - t, 1.85)
			var w: float = TAU * f * float(j) / MIX_RATE
			s[pos] += (sin(w) * 0.68 + sin(w * 2.0) * 0.22 * pow(1.0 - t, 3.0) + sin(w * 3.0) * 0.10 * pow(1.0 - t, 5.0)) * env
	return _normalize_and_wav(s, 0.92)

func _make_nova_boom() -> AudioStreamWAV:
	# Deep cinematic sub-bass drop + sparkling upward crystal arpeggio!
	var dur: float = 0.62
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var sub_ph: float = 0.0
	var notes: Array[float] = [466.16, 587.33, 698.46, 932.33, 1174.66, 1396.91]
	for i in range(n):
		var t: float = float(i) / float(n)
		var sub_f: float = lerpf(135.0, 42.0, pow(t, 0.5))
		sub_ph += TAU * sub_f / MIX_RATE
		var sub_env: float = minf(1.0, t * 50.0) * pow(1.0 - t, 1.6)
		var punch: float = (randf() * 2.0 - 1.0) * pow(1.0 - t, 9.0) * 0.45
		s[i] = sin(sub_ph) * sub_env * 0.85 + punch
	for idx in range(notes.size()):
		var f: float = notes[idx]
		var start_i: int = int(idx * 0.052 * MIX_RATE)
		var nl: int = int(0.32 * MIX_RATE)
		for j in range(nl):
			var pos: int = start_i + j
			if pos >= n:
				break
			var t2: float = float(j) / float(nl)
			var env2: float = minf(1.0, t2 * 55.0) * pow(1.0 - t2, 1.9)
			var w: float = TAU * f * float(j) / MIX_RATE
			s[pos] += (sin(w) * 0.55 + sin(w * 2.0) * 0.20 * pow(1.0 - t2, 3.5)) * env2 * 0.65
	return _normalize_and_wav(s, 0.96)

func _make_zap(dur: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph: float = 0.0
	var sub_ph: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(960.0, 180.0, pow(t, 0.5)) / MIX_RATE
		sub_ph += TAU * lerpf(120.0, 50.0, t) / MIX_RATE
		var env: float = minf(1.0, t * 65.0) * pow(1.0 - t, 1.6)
		var crackle: float = (randf() * 2.0 - 1.0) * pow(1.0 - t, 3.5) * 0.45
		s[i] = (sin(ph) * 0.50 + sin(sub_ph) * 0.55 + crackle) * env
	return _normalize_and_wav(s, 0.92)

func _make_hammer(dur: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(210.0, 48.0, pow(t, 0.65)) / MIX_RATE
		var env: float = minf(1.0, t * 90.0) * pow(1.0 - t, 2.0)
		var crack: float = (randf() * 2.0 - 1.0) * pow(1.0 - t, 5.5) * 0.85
		s[i] = (sin(ph) * 0.78 + crack) * env
	return _normalize_and_wav(s, 0.94)

func _make_stone_crumble(dur: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(130.0, 45.0, t) / MIX_RATE
		var env: float = minf(1.0, t * 60.0) * pow(1.0 - t, 1.7)
		var grit: float = (randf() * 2.0 - 1.0) * (0.45 + 0.4 * sin(t * 90.0)) * pow(1.0 - t, 2.2)
		s[i] = (sin(ph) * 0.65 + grit * 0.55) * env
	return _normalize_and_wav(s, 0.90)

func _make_ice_shatter(dur: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	# Layered crystalline glass tinks + sharp frost snap!
	var glass_freqs: Array[float] = [2180.0, 2940.0, 3620.0, 4410.0]
	for i in range(n):
		var t: float = float(i) / float(n)
		var snap: float = (randf() * 2.0 - 1.0) * pow(1.0 - t, 9.0) * 0.9
		var val: float = snap
		for idx in range(glass_freqs.size()):
			var delay: float = float(idx) * 0.018
			if t >= delay:
				var lt: float = (t - delay) / maxf(0.01, 1.0 - delay)
				var env: float = minf(1.0, lt * 80.0) * pow(1.0 - lt, 2.8)
				val += sin(TAU * glass_freqs[idx] * float(i) / MIX_RATE) * env * 0.42
		s[i] = val
	return _normalize_and_wav(s, 0.92)

func _make_tick(dur: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(n)
		var env: float = minf(1.0, t * 120.0) * pow(1.0 - t, 5.0)
		s[i] = (sin(TAU * 1350.0 * float(i) / MIX_RATE) * 0.7 + (randf() * 2.0 - 1.0) * 0.35) * env
	return _normalize_and_wav(s, 0.80)
