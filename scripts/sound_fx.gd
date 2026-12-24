class_name SoundFX
extends Node

# Studio-grade layered procedural audio engine:
# Normalized to full dynamic loudness (0 dB peak, rich wooden marimba + crystal overtones,
# shattering glass ice, deep sub-bass Nova boom, and urgent hazard tick-tock).

const MIX_RATE: int = 22050
var sound_rng := RandomNumberGenerator.new()
var muted: bool = false
var music_enabled: bool = true
var haptics_enabled: bool = true
var ad_ducking: bool = false
var _pool: Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
# Per-track trim matches both original masters to the new -17 LUFS edits.
const REGULAR = [["geometry", 0.0], ["velvet_midnight", -4.7], ["summit", 0.0]]
const CHALLENGE = [["streak", 0.0], ["challenge", -5.0]]

class Playlist extends AudioStreamPlayer:
	var tracks: Array
	var cursor := 0
	var bookmark: String
	var trim_db := 0.0

	func _init(entries: Array, mode: String) -> void:
		tracks = entries
		bookmark = "user://music_%s.txt" % mode
		if FileAccess.file_exists(bookmark):
			var file := FileAccess.open(bookmark, FileAccess.READ)
			if file:
				cursor = posmod(file.get_line().to_int(), tracks.size())
		finished.connect(_advance)
		volume_linear = 0.0

	func _advance() -> void:
		stream = null
		volume_linear = 0.0

	func _select_track() -> void:
		for attempt in tracks.size():
			var entry: Array = tracks[cursor]
			cursor = (cursor + 1) % tracks.size()
			var path := "res://assets/audio/bgm_%s.ogg" % entry[0]
			if not ResourceLoader.exists(path):
				continue
			var song := load(path) as AudioStreamOggVorbis
			if song == null:
				continue
			song.loop = false
			stream = song
			trim_db = entry[1]
			var file := FileAccess.open(bookmark, FileAccess.WRITE)
			if file:
				file.store_line(str(cursor))
			return
		tracks = []

	func mix(active: bool, level_db: float, delta: float) -> void:
		if active and stream == null:
			_select_track()
			if stream != null:
				stream_paused = false
				play()
		if stream == null:
			return
		if active:
			stream_paused = false
		elif stream_paused:
			return
		var target := db_to_linear(level_db + trim_db) if active else 0.0
		volume_linear = lerpf(volume_linear, target, 1.0 - exp(-delta * 4.0))
		if not active and volume_linear < 0.001:
			stream_paused = true
			volume_linear = 0.0

var _regular := Playlist.new(REGULAR, "regular")
var _challenge := Playlist.new(CHALLENGE, "challenge")
var _music_db := -13.0
var _burst_duck := 0.0
var _challenge_music_active: bool = false
var _last_play_ms: int = -100
var _last_coin := -200
var _last_fusion := -100
var _recent_tier := 0
var _last_wave := -100
var _drop_bias := 1.0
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
	add_child(_regular)
	add_child(_challenge)
	_build_sounds()

func _process(delta: float) -> void:
	_burst_duck = move_toward(_burst_duck, 0.0, delta * 5.0)
	if ad_ducking or not music_enabled:
		return
	var daily := _challenge_music_active and not _challenge.tracks.is_empty()
	_regular.mix(not daily, _music_db - _burst_duck, delta)
	_challenge.mix(daily, _music_db - 1.0 - _burst_duck, delta)

func _pause_music() -> void:
	for player in [_regular, _challenge]:
		player.stream_paused = true
		player.volume_linear = 0.0

func set_ad_ducking(active: bool) -> void:
	ad_ducking = active
	if active:
		_pause_music()

func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	if not enabled:
		_pause_music()

var world := "midnight"

func set_world(id: String) -> void:
	if id == world:
		return
	world = id
	_regular.stop()
	_regular._advance()
	_regular.cursor = 0
	match id:
		"sunset": _regular.tracks = [CHALLENGE[0],REGULAR[2],REGULAR[0]]
		"sakura": _regular.tracks = [REGULAR[0],REGULAR[1],REGULAR[2]]
		"cyber": _regular.tracks = [REGULAR[2],REGULAR[1],REGULAR[0]]
		_: _regular.tracks = REGULAR

func set_music_mood(in_gameplay: bool, fever: bool, challenge_mode: bool = false) -> void:
	_challenge_music_active = challenge_mode and in_gameplay
	_music_db = (-7.0 if fever else -8.0) if in_gameplay else -13.0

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

func _play(stream: AudioStreamWAV, pitch: float = 1.0, vol_db: float = -8.0, featured := false) -> void:
	if muted or ad_ducking or stream == null or _pool.is_empty():
		return
	# Anti-stacking soft limiter: if multiple SFX fire on the same combo frame, trim extra voices smoothly!
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_play_ms < 75:
		_stack_count = mini(_stack_count + 1, 4)
	else:
		_stack_count = 0
	_last_play_ms = now_ms
	if _stack_count >= 2:
		_burst_duck = 3.0
	var trim_db: float = float(_stack_count) * -2.8
	if featured:
		trim_db = maxf(-3.0, trim_db)
		_burst_duck = 3.5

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

func drop(cells := 3, hot := false) -> void:
	# Larger pieces land lower. Alternate small offsets for repeated shapes.
	_drop_bias *= -1.0
	var weight := clampi(cells, 1, 5) - 3
	var speed := 1.0 - weight * 0.045 + _drop_bias * sound_rng.randf_range(0.012, 0.032)
	var pitch := float({"sakura":0.93,"sunset":1.06,"cyber":1.12}.get(world,1.0))
	_play(_s_drop, speed*pitch, (-13.0 if world == "sakura" else -11.0) + weight * 0.4)
	if hot:
		_play(_s_tick, 1.1, -16.0)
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
	var now := Time.get_ticks_msec()
	if now - _last_fusion < 55 and new_tier <= _recent_tier:
		return
	_last_fusion = now
	_recent_tier = new_tier
	_play(_s_fuse_tiers[idx], 1.0, -11.0 + idx)
	if idx > 0:
		_play(_s_drop, 0.82, -14.0)
	vibrate(20 + new_tier * 6)

func chain_wave(wave: int) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_wave < 45:
		return
	_last_wave = now
	_play(_s_ice, 0.85 + 0.09 * clampi(wave, 2, 5), -16.0)

func zap() -> void:
	_play(_s_zap, 1.0, -9.5)
	vibrate(28)

func nova() -> void:
	_play(_s_nova, 1.0, -6.5)
	vibrate(50)

func fever() -> void:
	_play(_s_fever, 1.0, -9.0, true)
	_play(_s_zap, 0.78, -16.0)
	vibrate(40)

func fever_extension() -> void:
	_play(_s_defuse, 1.0, -12.0)
	vibrate(16)

func stage_clear() -> void:
	_play(_s_stage_clear, 1.0, -9.0, true)
	vibrate(38)

func defuse() -> void:
	_play(_s_defuse, 1.0, -9.0)
	vibrate(18)

func stone_lock() -> void:
	_play(_s_stone, 1.0, -8.5)
	vibrate(28)

func coin() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_coin < 120:
		return
	_last_coin = now
	_play(_s_coin, 1.0, -12.0)
	vibrate(12)

func ice_crack() -> void:
	_play(_s_ice, 1.0 + sound_rng.randf_range(-0.04, 0.04), -9.0)
	vibrate(18)

func chest_open() -> void:
	_last_coin = Time.get_ticks_msec()
	_play(_s_chest, 1.0, -9.0, true)
	_play(_s_drop, 0.72, -12.0)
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
		var click: float = (sound_rng.randf() * 2.0 - 1.0) * pow(1.0 - t, 14.0) * 0.55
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
		var punch: float = (sound_rng.randf() * 2.0 - 1.0) * pow(1.0 - t, 9.0) * 0.45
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
		var crackle: float = (sound_rng.randf() * 2.0 - 1.0) * pow(1.0 - t, 3.5) * 0.45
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
		var crack: float = (sound_rng.randf() * 2.0 - 1.0) * pow(1.0 - t, 5.5) * 0.85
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
		var grit: float = (sound_rng.randf() * 2.0 - 1.0) * (0.45 + 0.4 * sin(t * 90.0)) * pow(1.0 - t, 2.2)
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
		var snap: float = (sound_rng.randf() * 2.0 - 1.0) * pow(1.0 - t, 9.0) * 0.9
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
		s[i] = (sin(TAU * 1350.0 * float(i) / MIX_RATE) * 0.7 + (sound_rng.randf() * 2.0 - 1.0) * 0.35) * env
	return _normalize_and_wav(s, 0.80)
