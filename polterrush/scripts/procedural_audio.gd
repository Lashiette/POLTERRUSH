extends Node

const MIX_RATE: int = 22050
const REAL_ACTION_MUSIC_PATH: String = "res://assets/music/cyberpunk_action.mp3"

var _music_bus_idx: int = -1
var _lowpass_effect: AudioEffectLowPassFilter = null

var _music_action_player: AudioStreamPlayer
var _elevator_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0

var _sfx_bank: Dictionary = {}
var _target_cutoff: float = 20000.0
var _current_cutoff: float = 20000.0
var _target_pitch: float = 1.0
var _elevator_mode: bool = false
var _music_volume_linear: float = 0.8
var _sfx_volume_linear: float = 0.9


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_audio_bus()
	_generate_sfx_bank()
	_setup_players()


func _exit_tree() -> void:
	for p in [_music_action_player, _elevator_player]:
		if p != null:
			p.stop()
			p.stream = null
	for p in _sfx_players:
		if p != null:
			p.stop()
			p.stream = null
	_sfx_bank.clear()


func _process(delta: float) -> void:
	var unscaled_delta := delta / maxf(Engine.time_scale, 0.05)
	if _lowpass_effect != null:
		_current_cutoff = lerpf(_current_cutoff, _target_cutoff, clampf(unscaled_delta * 12.0, 0.0, 1.0))
		_lowpass_effect.cutoff_hz = _current_cutoff

	var music_offset := linear_to_db(maxf(_music_volume_linear, 0.001))
	if _music_action_player != null:
		if _music_action_player.stream != null and not _music_action_player.playing:
			_music_action_player.play()
		var action_target := -60.0 if _elevator_mode else (-2.5 + music_offset)
		_music_action_player.volume_db = lerpf(_music_action_player.volume_db, action_target, clampf(unscaled_delta * 6.0, 0.0, 1.0))
		_music_action_player.pitch_scale = lerpf(_music_action_player.pitch_scale, _target_pitch, clampf(unscaled_delta * 10.0, 0.0, 1.0))
	if _elevator_player != null:
		var elev_target := (-7.0 + music_offset) if _elevator_mode else -60.0
		_elevator_player.volume_db = lerpf(_elevator_player.volume_db, elev_target, clampf(unscaled_delta * 6.0, 0.0, 1.0))


func _setup_audio_bus() -> void:
	_music_bus_idx = AudioServer.get_bus_index("Music")
	if _music_bus_idx == -1:
		AudioServer.add_bus()
		_music_bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_music_bus_idx, "Music")
	# CRITICAL in Godot 4.7: newly added buses default to send="" (silent) unless routed to Master!
	AudioServer.set_bus_send(_music_bus_idx, &"Master")
	AudioServer.set_bus_volume_db(_music_bus_idx, 0.0)
	AudioServer.set_bus_mute(_music_bus_idx, false)
	if AudioServer.get_bus_effect_count(_music_bus_idx) == 0:
		_lowpass_effect = AudioEffectLowPassFilter.new()
		_lowpass_effect.cutoff_hz = 20000.0
		_lowpass_effect.resonance = 0.72
		AudioServer.add_bus_effect(_music_bus_idx, _lowpass_effect)
	else:
		_lowpass_effect = AudioServer.get_bus_effect(_music_bus_idx, 0) as AudioEffectLowPassFilter


func _setup_players() -> void:
	_music_action_player = AudioStreamPlayer.new()
	_music_action_player.bus = "Music"
	if ResourceLoader.exists(REAL_ACTION_MUSIC_PATH):
		var mp3 := load(REAL_ACTION_MUSIC_PATH)
		if mp3 is AudioStreamMP3:
			mp3.loop = true
		_music_action_player.stream = mp3
	else:
		_music_action_player.stream = _build_elevator_loop()
	_music_action_player.volume_db = -3.0
	add_child(_music_action_player)

	_elevator_player = AudioStreamPlayer.new()
	_elevator_player.stream = _build_elevator_loop()
	_elevator_player.volume_db = -60.0
	add_child(_elevator_player)

	for i in range(14):
		var p := AudioStreamPlayer.new()
		p.volume_db = -4.0
		add_child(p)
		_sfx_players.append(p)

	_music_action_player.play()
	_elevator_player.play()


func set_slowmo_intensity(amount: float) -> void:
	var a := clampf(amount, 0.0, 1.0)
	_target_cutoff = lerpf(20000.0, 520.0, a * a)
	_target_pitch = lerpf(1.0, 0.85, a)


func set_hype_level(level: float) -> void:
	var l := clampf(level, 0.0, 1.0)
	if _target_cutoff > 10000.0:
		_target_pitch = lerpf(1.0, 1.06, l)


func set_elevator_mode(enabled: bool) -> void:
	_elevator_mode = enabled
	if enabled:
		_target_cutoff = 20000.0
		_target_pitch = 1.0


func set_music_volume(linear_val: float) -> void:
	_music_volume_linear = clampf(linear_val, 0.0, 1.0)


func set_sfx_volume(linear_val: float) -> void:
	_sfx_volume_linear = clampf(linear_val, 0.0, 1.0)


func play_sfx(sfx_name: String, pitch_jitter: float = 0.08, volume_offset_db: float = 0.0) -> void:
	if not _sfx_bank.has(sfx_name) or _sfx_volume_linear <= 0.01:
		return
	var p := _sfx_players[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_players.size()
	p.stream = _sfx_bank[sfx_name]
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.volume_db = -3.0 + volume_offset_db + linear_to_db(_sfx_volume_linear)
	p.play()


func _generate_sfx_bank() -> void:
	_sfx_bank["ding"] = _make_ding_wav()
	_sfx_bank["bonk"] = _make_bonk_wav()
	_sfx_bank["glass"] = _make_glass_wav()
	_sfx_bank["zap"] = _make_zap_wav()
	_sfx_bank["explosion"] = _make_explosion_wav()
	_sfx_bank["snap"] = _make_snap_wav()
	_sfx_bank["whoosh"] = _make_whoosh_wav()
	_sfx_bank["hiss"] = _make_hiss_wav()
	_sfx_bank["death"] = _make_death_wav()
	_sfx_bank["combo"] = _make_combo_chord_wav()
	_sfx_bank["shield"] = _make_shield_wav()
	_sfx_bank["elevator_ding"] = _make_elevator_ding_wav()


func _samples_to_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		bytes[i * 2] = v & 0xFF
		bytes[i * 2 + 1] = (v >> 8) & 0xFF
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav


func _make_ding_wav() -> AudioStreamWAV:
	var n := int(0.85 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 5.8)
		buf[i] = (sin(TAU * 2093.0 * t) * 0.55 + sin(TAU * 4186.0 * t) * 0.28 + sin(TAU * 6290.0 * t) * 0.14) * env
	return _samples_to_wav(buf)


func _make_elevator_ding_wav() -> AudioStreamWAV:
	var n := int(1.1 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var s := sin(TAU * 1046.5 * t) * exp(-t * 4.2) * 0.48
		if t > 0.22:
			var t2 := t - 0.22
			s += sin(TAU * 1318.5 * t2) * exp(-t2 * 3.8) * 0.52
		buf[i] = clampf(s, -1.0, 1.0)
	return _samples_to_wav(buf)


func _make_shield_wav() -> AudioStreamWAV:
	var n := int(0.28 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 14.0)
		buf[i] = (sin(TAU * 880.0 * t) * 0.4 + sin(TAU * 1320.0 * t) * 0.35 + sin(TAU * 310.0 * t) * 0.25) * env
	return _samples_to_wav(buf)


func _make_bonk_wav() -> AudioStreamWAV:
	var n := int(0.24 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var freq := lerpf(420.0, 95.0, minf(t / 0.14, 1.0))
		phase += TAU * freq / float(MIX_RATE)
		buf[i] = clampf((sin(phase) * 0.78 + sin(phase * 2.4) * 0.22) * exp(-t * 16.0) * 1.4, -1.0, 1.0)
	return _samples_to_wav(buf)


func _make_glass_wav() -> AudioStreamWAV:
	var n := int(0.42 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 9.5)
		var noise := rng.randf_range(-1.0, 1.0) * 0.55
		var shimmer := (sin(TAU * 3650.0 * t) + sin(TAU * 5420.0 * t) + sin(TAU * 7110.0 * t)) * 0.18
		buf[i] = (noise + shimmer) * env
	return _samples_to_wav(buf)


func _make_zap_wav() -> AudioStreamWAV:
	var n := int(0.45 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 7.0)
		var buzz := signf(sin(TAU * (180.0 + sin(t * 95.0) * 110.0) * t)) * 0.4
		buf[i] = (buzz + rng.randf_range(-1.0, 1.0) * 0.45) * env
	return _samples_to_wav(buf)


func _make_explosion_wav() -> AudioStreamWAV:
	var n := int(0.65 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9001
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 5.2)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.14)
		var sub := sin(TAU * lerpf(110.0, 32.0, minf(t / 0.4, 1.0)) * t) * 0.65
		buf[i] = clampf((lp * 0.85 + sub) * env * 1.4, -1.0, 1.0)
	return _samples_to_wav(buf)


func _make_snap_wav() -> AudioStreamWAV:
	var n := int(0.14 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		buf[i] = sin(TAU * lerpf(620.0, 1680.0, minf(t / 0.06, 1.0)) * t) * exp(-t * 28.0) * 0.8
	return _samples_to_wav(buf)


func _make_whoosh_wav() -> AudioStreamWAV:
	var dur := 0.25
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := sin(PI * (t / dur))
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), lerpf(0.08, 0.45, env))
		buf[i] = (lp * 0.65 + sin(TAU * lerpf(240.0, 760.0, t / dur) * t) * 0.25) * env
	return _samples_to_wav(buf)


func _make_hiss_wav() -> AudioStreamWAV:
	var dur := 0.22
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 505
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		buf[i] = rng.randf_range(-0.55, 0.55) * sin(PI * (t / dur))
	return _samples_to_wav(buf)


func _make_death_wav() -> AudioStreamWAV:
	var dur := 0.32
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		buf[i] = signf(sin(TAU * lerpf(440.0, 65.0, t / dur) * t)) * 0.55 * exp(-t * 8.0)
	return _samples_to_wav(buf)


func _make_combo_chord_wav() -> AudioStreamWAV:
	var n := int(0.42 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 6.5)
		buf[i] = (sin(TAU * 523.25 * t) * 0.35 + sin(TAU * 659.25 * t) * 0.3 + sin(TAU * 783.99 * t) * 0.25 + sin(TAU * 1046.5 * t) * 0.2) * env
	return _samples_to_wav(buf)


func _build_elevator_loop() -> AudioStreamWAV:
	# Warm polite Rhodes jazz elevator chords (hilarious contrast to 165 BPM Cyberpunk!)
	var dur := 4.8
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var chords := [
		[220.0, 261.63, 329.63, 392.0, 493.88],  # Am9
		[174.61, 220.0, 261.63, 329.63, 392.0],  # Fmaj9
		[196.0, 246.94, 293.66, 349.23, 440.0],  # G9
		[164.81, 196.0, 246.94, 293.66, 392.0],  # Em7
	]
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var bar := int(t / 1.2) % chords.size()
		var local_t := fmod(t, 1.2)
		var env := minf(local_t / 0.04, 1.0) * exp(-local_t * 2.1)
		var chord: Array = chords[bar]
		var s := 0.0
		for freq in chord:
			var f := float(freq)
			s += (sin(TAU * f * t) * 0.11 + sin(TAU * f * 2.0 * t) * 0.025 * exp(-local_t * 5.0))
		buf[i] = clampf(s * env, -0.9, 0.9)
	return _samples_to_wav(buf, true)
