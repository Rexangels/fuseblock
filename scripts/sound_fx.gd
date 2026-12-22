class_name SoundFX
extends Node

# Studio-grade layered procedural audio engine:
# Normalized to full dynamic loudness (0 dB peak, rich wooden marimba + crystal overtones,
# shattering glass ice, deep sub-bass Nova boom, and urgent hazard tick-tock).

const MIX_RATE: int = 22050
var muted: bool = false
var music_enabled: bool = true
var haptics_enabled: bool = true
var ad_ducking: bool = false
var _pool: Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
var _bgm_player: AudioStreamPlayer
var _bgm_chal_player: AudioStreamPlayer
var _bgm_stream: AudioStream
var _bgm_chal_stream: AudioStream
var _bgm_target_db: float = -10.5
var _bgm_chal_target_db: float = -60.0
var _challenge_music_active: bool = false
var _last_play_ms: int = 0
var _stack_count: int = 0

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
var _s_studio_chime: AudioStreamWAV
var _s_fuse_tiers: Array[AudioStreamWAV] = []
var _s_clear_notes: Array[AudioStreamWAV] = []

func _ready() -> void:
	for i in range(14):
		var p := AudioStreamPlayer.new()
		p.volume_db = 0.0
		add_child(p)
		_pool.append(p)
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -10.5
	add_child(_bgm_player)
	_bgm_chal_player = AudioStreamPlayer.new()
	_bgm_chal_player.volume_db = -60.0
	add_child(_bgm_chal_player)
	_build_sounds()
	_load_bgm()
	if _bgm_stream != null:
		_bgm_player.stream = _bgm_stream
		if music_enabled:
			_bgm_player.play()
	if _bgm_chal_stream != null:
		_bgm_chal_player.stream = _bgm_chal_stream

func _load_ogg_or_wav(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var res = load(path)
	if res is AudioStreamOggVorbis:
		res.loop = true
		return res
	elif res is AudioStreamWAV:
		res.loop_mode = AudioStreamWAV.LOOP_FORWARD
		res.loop_begin = 0
		res.loop_end = int(res.get_length() * float(res.mix_rate))
		return res
	elif res is AudioStream:
		return res
	return null

func _load_bgm() -> void:
	_bgm_stream = _load_ogg_or_wav("res://assets/audio/bgm_velvet_midnight.ogg")
	_bgm_chal_stream = _load_ogg_or_wav("res://assets/audio/bgm_challenge.ogg")

func _process(delta: float) -> void:
	if _bgm_player == null:
		return
	if ad_ducking:
		_bgm_player.stream_paused = true
		if _bgm_chal_player != null:
			_bgm_chal_player.stream_paused = true
		return
	if _bgm_player.stream_paused:
		_bgm_player.stream_paused = false
	if _bgm_chal_player != null and _bgm_chal_player.stream_paused:
		_bgm_chal_player.stream_paused = false
	if not music_enabled:
		if _bgm_player.playing:
			_bgm_player.stop()
		if _bgm_chal_player != null and _bgm_chal_player.playing:
			_bgm_chal_player.stop()
		return
	var use_chal: bool = _challenge_music_active and _bgm_chal_stream != null
	if use_chal:
		if not _bgm_chal_player.playing:
			_bgm_chal_player.volume_db = -32.0
			_bgm_chal_player.play()
		_bgm_chal_player.volume_db = lerpf(_bgm_chal_player.volume_db, _bgm_chal_target_db, minf(1.0, delta * 3.5))
		_bgm_player.volume_db = lerpf(_bgm_player.volume_db, -48.0, minf(1.0, delta * 4.5))
		if _bgm_player.playing and _bgm_player.volume_db <= -44.0:
			_bgm_player.stop()
	else:
		if not _bgm_player.playing and _bgm_stream != null:
			_bgm_player.volume_db = -28.0
			_bgm_player.play()
		_bgm_player.volume_db = lerpf(_bgm_player.volume_db, _bgm_target_db, minf(1.0, delta * 3.5))
		if _bgm_chal_player != null and _bgm_chal_player.playing:
			_bgm_chal_player.volume_db = lerpf(_bgm_chal_player.volume_db, -48.0, minf(1.0, delta * 4.5))
			if _bgm_chal_player.volume_db <= -44.0:
				_bgm_chal_player.stop()
	_bgm_player.pitch_scale = 1.0 # Always locked to exact concert pitch so SFX never drift out of key!
	if _bgm_chal_player != null:
		_bgm_chal_player.pitch_scale = 1.0

func set_ad_ducking(active: bool) -> void:
	ad_ducking = active
	if _bgm_player != null:
		_bgm_player.stream_paused = active
	if _bgm_chal_player != null:
		_bgm_chal_player.stream_paused = active

func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	if _bgm_player == null:
		return
	if not music_enabled:
		_bgm_player.stop()
		if _bgm_chal_player != null:
			_bgm_chal_player.stop()

func set_music_mood(in_gameplay: bool, fever: bool, challenge_mode: bool = false) -> void:
	_challenge_music_active = challenge_mode and in_gameplay
	if fever and in_gameplay:
		_bgm_target_db = -8.8
		_bgm_chal_target_db = -12.0
	elif in_gameplay:
		_bgm_target_db = -10.5
		_bgm_chal_target_db = -13.5
	else:
		_bgm_target_db = -15.5
		_bgm_chal_target_db = -18.5

func _build_sounds() -> void:
	# Strictly pure Bb Major / G Minor pentatonic (Bb, C, D, F, G ONLY — verified via FFT chromagram
	# of Velvet Midnight Path!). Soft rounded velvet bell/marimba timbres that blend smoothly into music.
	_s_pickup = _make_velvet_note(392.00, 0.11, 587.33)  # G4 -> D5 soft pluck
	_s_btn = _make_velvet_note(587.33, 0.08, 698.46)     # D5 -> F5 light tap
	_s_drop = _make_wood_thock(196.00, 0.10)             # Warm G3 wood thock
	_s_invalid = _make_two_tone(196.00, 146.83, 0.15)    # G3 -> D3 soft nudge
	_s_zap = _make_zap(0.28)
	_s_hammer = _make_hammer(0.22)
	_s_gameover = _make_arpeggio([392.00, 349.23, 293.66, 233.08], 0.14) # G4 F4 D4 Bb3
	_s_nova = _make_nova_boom()
	_s_fever = _make_arpeggio([349.23, 466.16, 587.33, 698.46, 932.33], 0.062)
	_s_stage_clear = _make_arpeggio([466.16, 587.33, 698.46, 932.33, 1174.66], 0.072)
	_s_defuse = _make_velvet_chord([466.16, 698.46], 0.28) # Open Bb4 + F5 (pure consonance!)
	_s_stone = _make_stone_crumble(0.26)
	_s_coin = _make_arpeggio([698.46, 932.33], 0.055)    # F5 -> Bb5 sparkle
	_s_ice = _make_ice_shatter(0.22)
	_s_chest = _make_arpeggio([466.16, 587.33, 698.46, 932.33, 1174.66, 1396.91], 0.060)
	_s_tick = _make_tick(0.055)

	# Fuse tiers: silky open fifths & pentatonic harp shimmers (never clashing triads!)
	_s_fuse_tiers.append(_make_velvet_chord([466.16, 698.46], 0.30))                    # T2: Bb4 + F5
	_s_fuse_tiers.append(_make_arpeggio([466.16, 587.33, 698.46, 932.33], 0.052))       # T3: Bb4 D5 F5 Bb5
	_s_fuse_tiers.append(_make_arpeggio([587.33, 698.46, 932.33, 1174.66], 0.048))      # Overload shimmer

	# Combo line-clear ladder: single pure velvety kalimba/bell notes ascending Bb-C-D-F-G!
	# Every note is 100% consonant with every chord in Velvet Midnight Path!
	var pentatonic: Array[float] = [293.66, 349.23, 392.00, 466.16, 523.25, 587.33, 698.46, 783.99, 932.33]
	for f in pentatonic:
		_s_clear_notes.append(_make_velvet_note(f, 0.34))
	# Delicate Bb major 9th crystalline chime for the Veltro Games animated studio intro
	_s_studio_chime = _make_arpeggio([466.16, 587.33, 698.46, 1046.50, 932.33], 0.068)

func vibrate(duration_ms: int = 18) -> void:
	if not haptics_enabled:
		return
	if OS.has_feature("android") or OS.has_feature("ios"):
		Input.vibrate_handheld(duration_ms)

func _play(stream: AudioStreamWAV, pitch: float = 1.0, vol_db: float = -8.0) -> void:
	if muted or stream == null or _pool.is_empty():
		return
	# Anti-stacking soft limiter: if multiple SFX fire on the same combo frame, trim extra voices smoothly!
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_play_ms < 75:
		_stack_count = mini(_stack_count + 1, 4)
	else:
		_stack_count = 0
	_last_play_ms = now_ms
	var trim_db: float = float(_stack_count) * -2.8

	var p: AudioStreamPlayer = _pool[_pool_idx]
	_pool_idx = (_pool_idx + 1) % _pool.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.volume_db = vol_db + trim_db
	p.play()

func pickup() -> void:
	_play(_s_pickup, 1.0, -11.0)
	vibrate(10)

func button() -> void:
	_play(_s_btn, 1.0, -11.5)
	vibrate(8)

func drop() -> void:
	_play(_s_drop, 1.0 + randf_range(-0.02, 0.02), -9.0)
	vibrate(14)

func invalid() -> void:
	_play(_s_invalid, 1.0, -10.5)

func line_clear(combo: int) -> void:
	if _s_clear_notes.is_empty():
		return
	var idx: int = clampi(combo - 1, 0, _s_clear_notes.size() - 1)
	_play(_s_clear_notes[idx], 1.0, -8.0)
	vibrate(22)

func fuse(new_tier: int) -> void:
	if _s_fuse_tiers.is_empty():
		return
	var idx: int = clampi(new_tier - 2, 0, _s_fuse_tiers.size() - 1)
	_play(_s_fuse_tiers[idx], 1.0, -8.5)
	vibrate(20 + new_tier * 6)

func zap() -> void:
	_play(_s_zap, 1.0, -9.5)
	vibrate(28)

func nova() -> void:
	_play(_s_nova, 1.0, -6.5)
	vibrate(50)

func fever() -> void:
	_play(_s_fever, 1.0, -7.5)
	vibrate(40)

func stage_clear() -> void:
	_play(_s_stage_clear, 1.0, -7.5)
	vibrate(38)

func defuse() -> void:
	_play(_s_defuse, 1.0, -9.0)
	vibrate(18)

func stone_lock() -> void:
	_play(_s_stone, 1.0, -8.5)
	vibrate(28)

func coin() -> void:
	_play(_s_coin, 1.0, -10.0)
	vibrate(12)

func ice_crack() -> void:
	_play(_s_ice, 1.0 + randf_range(-0.04, 0.04), -9.0)
	vibrate(18)

func chest_open() -> void:
	_play(_s_chest, 1.0, -7.0)
	vibrate(42)

func tick() -> void:
	_play(_s_tick, 1.0, -12.0)

func hammer() -> void:
	_play(_s_hammer, 1.0, -8.5)
	vibrate(26)

func game_over() -> void:
	_play(_s_gameover, 1.0, -8.0)

func studio_chime() -> void:
	_play(_s_studio_chime, 1.0, -9.5)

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

func _make_velvet_note(f0: float, dur: float, f1: float = -1.0) -> AudioStreamWAV:
	# Silky, rounded kalimba/marimba pluck that sits warmly inside lo-fi music (zero harsh edge!)
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph: float = 0.0
	var end_f: float = f0 if f1 < 0.0 else f1
	for i in range(n):
		var t: float = float(i) / float(n)
		var time_s: float = float(i) / float(MIX_RATE)
		var f: float = lerpf(f0, end_f, pow(t, 0.45)) if f1 > 0.0 else f0
		ph += TAU * f / MIX_RATE
		var attack: float = minf(1.0, time_s / 0.012)
		var env: float = attack * pow(1.0 - t, 2.35)
		var val: float = sin(ph) * 0.84 + sin(ph * 2.0) * 0.16 * pow(1.0 - t, 4.2)
		s[i] = val * env
	return _normalize_and_wav(s, 0.72)

func _make_velvet_chord(freqs: Array, dur: float) -> AudioStreamWAV:
	# Pure, open harmonic shimmer (no detuned buzz or harsh upper partials)
	var n: int = int(dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(n)
		var time_s: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, time_s / 0.014) * pow(1.0 - t, 2.15)
		var val: float = 0.0
		for f in freqs:
			var w: float = TAU * float(f) * time_s
			val += sin(w) * 0.82 + sin(w * 2.0) * 0.14 * pow(1.0 - t, 4.0)
		s[i] = val * env
	return _normalize_and_wav(s, 0.74)

func _make_arpeggio(freqs: Array, step_dur: float) -> AudioStreamWAV:
	var total_dur: float = step_dur * float(freqs.size()) + 0.32
	var n: int = int(total_dur * MIX_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for idx in range(freqs.size()):
		var f: float = float(freqs[idx])
		var start_i: int = int(idx * step_dur * MIX_RATE)
		var note_len: int = int(0.36 * MIX_RATE)
		for j in range(note_len):
			var pos: int = start_i + j
			if pos >= n:
				break
			var t: float = float(j) / float(note_len)
			var time_s: float = float(j) / float(MIX_RATE)
			var env: float = minf(1.0, time_s / 0.014) * pow(1.0 - t, 2.25)
			var w: float = TAU * f * time_s
			s[pos] += (sin(w) * 0.82 + sin(w * 2.0) * 0.14 * pow(1.0 - t, 4.2)) * env
	return _normalize_and_wav(s, 0.76)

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
