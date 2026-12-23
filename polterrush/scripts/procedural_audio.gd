extends Node

const MIX_RATE: int = 22050

var _music_bus_idx: int = -1
var _lowpass_effect: AudioEffectLowPassFilter = null

var _music_base_player: AudioStreamPlayer
var _music_hype_player: AudioStreamPlayer
var _elevator_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0

var _sfx_bank: Dictionary = {}
var _target_cutoff: float = 20000.0
var _current_cutoff: float = 20000.0
var _target_hype_db: float = -40.0
var _elevator_mode: bool = false
var _music_volume_linear: float = 0.8
var _sfx_volume_linear: float = 0.9


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_audio_bus()
	_generate_sfx_bank()
	_setup_players()


func _exit_tree() -> void:
	for p in [_music_base_player, _music_hype_player, _elevator_player]:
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
	if _music_hype_player != null:
		var target := -60.0 if _elevator_mode else (_target_hype_db + music_offset)
		_music_hype_player.volume_db = lerpf(_music_hype_player.volume_db, target, clampf(unscaled_delta * 5.0, 0.0, 1.0))
	if _music_base_player != null:
		var base_target := -60.0 if _elevator_mode else (-10.0 + music_offset)
		_music_base_player.volume_db = lerpf(_music_base_player.volume_db, base_target, clampf(unscaled_delta * 6.0, 0.0, 1.0))
	if _elevator_player != null:
		var elev_target := (-11.0 + music_offset) if _elevator_mode else -60.0
		_elevator_player.volume_db = lerpf(_elevator_player.volume_db, elev_target, clampf(unscaled_delta * 6.0, 0.0, 1.0))


func _setup_audio_bus() -> void:
	_music_bus_idx = AudioServer.get_bus_index("Music")
	if _music_bus_idx == -1:
		AudioServer.add_bus()
		_music_bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_music_bus_idx, "Music")
	_lowpass_effect = AudioEffectLowPassFilter.new()
	_lowpass_effect.cutoff_hz = 20000.0
	_lowpass_effect.resonance = 0.65
	AudioServer.add_bus_effect(_music_bus_idx, _lowpass_effect)


func _setup_players() -> void:
	_music_base_player = AudioStreamPlayer.new()
	_music_base_player.bus = "Music"
	_music_base_player.stream = _build_synthwave_loop(false)
	_music_base_player.volume_db = -10.0
	add_child(_music_base_player)

	_music_hype_player = AudioStreamPlayer.new()
	_music_hype_player.bus = "Music"
	_music_hype_player.stream = _build_synthwave_loop(true)
	_music_hype_player.volume_db = -48.0
	add_child(_music_hype_player)

	_elevator_player = AudioStreamPlayer.new()
	_elevator_player.stream = _build_elevator_loop()
	_elevator_player.volume_db = -60.0
	add_child(_elevator_player)

	for i in range(12):
		var p := AudioStreamPlayer.new()
		p.volume_db = -5.0
		add_child(p)
		_sfx_players.append(p)

	_music_base_player.play()
	_music_hype_player.play()
	_elevator_player.play()


func set_slowmo_intensity(amount: float) -> void:
	var a := clampf(amount, 0.0, 1.0)
	_target_cutoff = lerpf(20000.0, 420.0, a)
	if _music_base_player != null:
		_music_base_player.pitch_scale = lerpf(1.0, 0.86, a)
	if _music_hype_player != null:
		_music_hype_player.pitch_scale = lerpf(1.0, 0.86, a)


func set_hype_level(level: float) -> void:
	var l := clampf(level, 0.0, 1.0)
	_target_hype_db = lerpf(-42.0, -9.0, l)


func set_elevator_mode(enabled: bool) -> void:
	_elevator_mode = enabled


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
	p.volume_db = -4.0 + volume_offset_db + linear_to_db(_sfx_volume_linear)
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
	var dur := 0.85
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 5.8)
		var s := sin(TAU * 2093.0 * t) * 0.55 + sin(TAU * 4186.0 * t) * 0.28 + sin(TAU * 6290.0 * t) * 0.14
		buf[i] = s * env
	return _samples_to_wav(buf)


func _make_bonk_wav() -> AudioStreamWAV:
	var dur := 0.24
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var freq := lerpf(420.0, 95.0, minf(t / 0.14, 1.0))
		phase += TAU * freq / float(MIX_RATE)
		var env := exp(-t * 16.0)
		var punch := sin(phase) * 0.78 + sin(phase * 2.4) * 0.22
		buf[i] = clampf(punch * env * 1.4, -1.0, 1.0)
	return _samples_to_wav(buf)


func _make_glass_wav() -> AudioStreamWAV:
	var dur := 0.42
	var n := int(dur * MIX_RATE)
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
	var dur := 0.45
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 7.0)
		var buzz := signf(sin(TAU * (180.0 + sin(t * 95.0) * 110.0) * t)) * 0.4
		var crackle := rng.randf_range(-1.0, 1.0) * 0.45
		buf[i] = (buzz + crackle) * env
	return _samples_to_wav(buf)


func _make_explosion_wav() -> AudioStreamWAV:
	var dur := 0.65
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9001
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 5.2)
		var raw := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.14)
		var sub := sin(TAU * lerpf(110.0, 32.0, minf(t / 0.4, 1.0)) * t) * 0.65
		buf[i] = clampf((lp * 0.85 + sub) * env * 1.4, -1.0, 1.0)
	return _samples_to_wav(buf)


func _make_snap_wav() -> AudioStreamWAV:
	var dur := 0.14
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 28.0)
		var f := lerpf(620.0, 1680.0, minf(t / 0.06, 1.0))
		buf[i] = sin(TAU * f * t) * env * 0.8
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
		var tone := sin(TAU * lerpf(240.0, 760.0, t / dur) * t) * 0.25
		buf[i] = (lp * 0.65 + tone) * env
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
		var env := sin(PI * (t / dur))
		buf[i] = rng.randf_range(-0.55, 0.55) * env
	return _samples_to_wav(buf)


func _make_death_wav() -> AudioStreamWAV:
	var dur := 0.32
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 8.0)
		var f := lerpf(440.0, 65.0, t / dur)
		buf[i] = signf(sin(TAU * f * t)) * 0.55 * env
	return _samples_to_wav(buf)


func _make_combo_chord_wav() -> AudioStreamWAV:
	var dur := 0.42
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 6.5)
		var s := sin(TAU * 523.25 * t) * 0.35 + sin(TAU * 659.25 * t) * 0.3 + sin(TAU * 783.99 * t) * 0.25 + sin(TAU * 1046.5 * t) * 0.2
		buf[i] = s * env
	return _samples_to_wav(buf)


func _build_synthwave_loop(hype_layer: bool) -> AudioStreamWAV:
	var bpm := 142.0
	var beat_sec := 60.0 / bpm
	var total_steps := 32
	var step_sec := beat_sec / 4.0
	var total_dur := step_sec * float(total_steps)
	var n := int(total_dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)

	var bass_notes := [55.0, 55.0, 55.0, 65.41, 73.42, 73.42, 65.41, 49.0]
	var lead_notes := [440.0, 0.0, 523.25, 587.33, 659.25, 0.0, 587.33, 523.25]
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026 if not hype_layer else 9999

	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var step_f := t / step_sec
		var step := int(step_f) % total_steps
		var in_step := fmod(t, step_sec)
		var s := 0.0

		if not hype_layer:
			# Driving kick on 0, 4, 8, 12...
			if step % 4 == 0:
				var k_env := exp(-in_step * 24.0)
				var k_freq := lerpf(135.0, 42.0, minf(in_step / 0.08, 1.0))
				s += sin(TAU * k_freq * in_step) * k_env * 0.52
			# Snare on 4, 12, 20, 28
			if step % 8 == 4:
				var sn_env := exp(-in_step * 22.0)
				s += rng.randf_range(-0.35, 0.35) * sn_env
			# Rolling 16th synthwave bass
			var note_hz: float = bass_notes[(step / 4) % bass_notes.size()]
			var b_env := exp(-in_step * 9.5)
			var saw := fmod(t * note_hz, 1.0) * 2.0 - 1.0
			s += (saw * 0.24 + sin(TAU * note_hz * t) * 0.22) * b_env
		else:
			# Hype DnB/Breakcore rapid hi-hats & aggressive lead arp
			var hh_env := exp(-in_step * 42.0)
			if step % 2 == 1 or step % 4 == 2:
				s += rng.randf_range(-0.22, 0.22) * hh_env
			# Syncopated break snare
			if step == 6 or step == 14 or step == 22 or step == 30:
				s += rng.randf_range(-0.35, 0.35) * exp(-in_step * 20.0)
			var lead_hz: float = lead_notes[step % lead_notes.size()]
			if lead_hz > 0.0:
				var l_env := exp(-in_step * 12.0)
				var sq := signf(sin(TAU * lead_hz * t))
				s += sq * 0.16 * l_env

		buf[i] = clampf(s, -0.95, 0.95)

	return _samples_to_wav(buf, true)


func _build_elevator_loop() -> AudioStreamWAV:
	# Intentionally polite, hilariously calm elevator bossa-nova chime loop
	var dur := 3.2
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var chords := [
		[261.63, 329.63, 392.0, 493.88],
		[293.66, 349.23, 440.0, 523.25],
		[246.94, 293.66, 392.0, 493.88],
		[261.63, 329.63, 392.0, 440.0],
	]
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var bar := int(t / 0.8) % chords.size()
		var local_t := fmod(t, 0.8)
		var env := exp(-local_t * 3.8)
		var chord: Array = chords[bar]
		var s := 0.0
		for freq in chord:
			s += sin(TAU * float(freq) * t) * 0.13
		buf[i] = s * env
	return _samples_to_wav(buf, true)
