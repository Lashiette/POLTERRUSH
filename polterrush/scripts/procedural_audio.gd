extends Node

const MIX_RATE: int = 44100
const REAL_ACTION_MUSIC_PATH: String = "res://assets/music/cyberpunk_action.mp3"

var _music_bus_idx: int = -1
var _sfx_bus_idx: int = -1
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
var _sfx_volume_linear: float = 0.92


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_audio_buses()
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
		var action_target := -60.0 if _elevator_mode else (-3.0 + music_offset)
		_music_action_player.volume_db = lerpf(_music_action_player.volume_db, action_target, clampf(unscaled_delta * 6.0, 0.0, 1.0))
		_music_action_player.pitch_scale = lerpf(_music_action_player.pitch_scale, _target_pitch, clampf(unscaled_delta * 10.0, 0.0, 1.0))
	if _elevator_player != null:
		var elev_target := (-7.0 + music_offset) if _elevator_mode else -60.0
		_elevator_player.volume_db = lerpf(_elevator_player.volume_db, elev_target, clampf(unscaled_delta * 6.0, 0.0, 1.0))


func _setup_audio_buses() -> void:
	# 1) Music Bus -> Master (with Slow-Mo dynamic Low-Pass Filter)
	_music_bus_idx = AudioServer.get_bus_index("Music")
	if _music_bus_idx == -1:
		AudioServer.add_bus()
		_music_bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_music_bus_idx, "Music")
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

	# 2) SFX Bus -> Master (with subtle Skyscraper Atrium Reverb + Hard Limiter for punchy non-clipping blasts!)
	_sfx_bus_idx = AudioServer.get_bus_index("SFX")
	if _sfx_bus_idx == -1:
		AudioServer.add_bus()
		_sfx_bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_sfx_bus_idx, "SFX")
	AudioServer.set_bus_send(_sfx_bus_idx, &"Master")
	AudioServer.set_bus_volume_db(_sfx_bus_idx, 0.0)
	AudioServer.set_bus_mute(_sfx_bus_idx, false)
	if AudioServer.get_bus_effect_count(_sfx_bus_idx) == 0:
		var rev := AudioEffectReverb.new()
		rev.room_size = 0.36
		rev.damping = 0.45
		rev.spread = 0.75
		rev.wet = 0.14
		rev.dry = 0.94
		AudioServer.add_bus_effect(_sfx_bus_idx, rev)
		var lim := AudioEffectLimiter.new()
		lim.ceiling_db = -0.8
		lim.threshold_db = -3.0
		AudioServer.add_bus_effect(_sfx_bus_idx, lim)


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
	_music_action_player.volume_db = -3.5
	add_child(_music_action_player)

	_elevator_player = AudioStreamPlayer.new()
	_elevator_player.bus = "Master"
	_elevator_player.stream = _build_elevator_loop()
	_elevator_player.volume_db = -60.0
	add_child(_elevator_player)

	for i in range(18):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		p.volume_db = -2.0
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
		_target_pitch = lerpf(1.0, 1.05, l)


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
	p.volume_db = -1.5 + volume_offset_db + linear_to_db(_sfx_volume_linear)
	p.play()


func _soft_clip(x: float) -> float:
	# Warm analog-style saturation (prevents harsh digital clipping while adding punch!)
	return x / (1.0 + absf(x))


func _generate_sfx_bank() -> void:
	_sfx_bank["ding"] = _make_ding_wav()
	_sfx_bank["bonk"] = _make_bonk_wav()
	_sfx_bank["glass"] = _make_glass_wav()
	_sfx_bank["zap"] = _make_zap_wav()
	_sfx_bank["explosion"] = _make_explosion_wav()
	_sfx_bank["robot_explode"] = _make_robot_explode_wav()
	_sfx_bank["boss_explode"] = _make_boss_explode_wav()
	_sfx_bank["plasma_shot"] = _make_plasma_shot_wav()
	_sfx_bank["hijack_in"] = _make_hijack_in_wav()
	_sfx_bank["hijack_beep"] = _make_hijack_beep_wav()
	_sfx_bank["robot_step"] = _make_robot_step_wav()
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


func _make_plasma_shot_wav() -> AudioStreamWAV:
	# Heavy Cyberpunk Rail-Plasma Rifle: crisp rail transient + descending laser + sub punch + metallic bolt!
	var n := int(0.30 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4041
	var phase_hi := 0.0
	var phase_sub := 0.0
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var f_hi := lerpf(2100.0, 165.0, pow(minf(t / 0.16, 1.0), 0.55))
		var f_sub := lerpf(155.0, 44.0, minf(t / 0.18, 1.0))
		phase_hi += TAU * f_hi / float(MIX_RATE)
		phase_sub += TAU * f_sub / float(MIX_RATE)
		var laser := (sin(phase_hi) * 0.55 + signf(sin(phase_hi * 1.5)) * 0.22) * exp(-t * 16.0)
		var punch := sin(phase_sub) * exp(-t * 13.5) * 0.95
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.32)
		var crack := lp * exp(-t * 48.0) * 0.85
		var bolt := sin(TAU * 1340.0 * t) * exp(-absf(t - 0.075) * 95.0) * 0.28
		buf[i] = _soft_clip((laser + punch + crack + bolt) * 1.85)
	return _samples_to_wav(buf)


func _make_robot_explode_wav() -> AudioStreamWAV:
	# Layered Cyberpunk Droid Detonation: metallic crunch + sub shockwave + fiery roar + electric sparks!
	var n := int(0.95 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8821
	var lp_roar := 0.0
	var lp_mid := 0.0
	var sub_phase := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var f_sub := lerpf(118.0, 26.0, pow(minf(t / 0.55, 1.0), 0.5))
		sub_phase += TAU * f_sub / float(MIX_RATE)
		var sub := sin(sub_phase) * exp(-t * 4.2) * 1.15
		var white := rng.randf_range(-1.0, 1.0)
		lp_roar = lerpf(lp_roar, white, 0.08)
		lp_mid = lerpf(lp_mid, white, 0.26)
		var crunch := lp_mid * exp(-t * 24.0) * 1.35
		var roar := lp_roar * exp(-t * 3.8) * 1.25
		# Metallic shrapnel clang & electric arc crackle
		var clang := (sin(TAU * 480.0 * t) + sin(TAU * 835.0 * t) * 0.6) * exp(-t * 11.0) * 0.35
		var spark_gate := 1.0 if (t > 0.14 and fmod(t * 27.0, 1.0) < 0.22) else 0.0
		var spark := white * spark_gate * exp(-t * 3.5) * 0.35
		buf[i] = _soft_clip((sub + crunch + roar + clang + spark) * 1.65)
	return _samples_to_wav(buf)


func _make_boss_explode_wav() -> AudioStreamWAV:
	# Colossal Multi-Stage Mech Boss Meltdown: 3 staggered explosions + earth-shaking 22Hz drop + powerdown whine!
	var n := int(1.45 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9999
	var lp := 0.0
	var sub_phase := 0.0
	var whine_phase := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var f_sub := lerpf(135.0, 22.0, pow(minf(t / 0.95, 1.0), 0.45))
		sub_phase += TAU * f_sub / float(MIX_RATE)
		var f_whine := lerpf(920.0, 95.0, minf(t / 1.1, 1.0))
		whine_phase += TAU * f_whine / float(MIX_RATE)

		var white := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.065)

		# Three staggered blast peaks (0.0s, 0.14s, 0.28s)
		var env1 := exp(-t * 3.1)
		var env2 := exp(-maxf(t - 0.14, 0.0) * 4.5) if t >= 0.14 else 0.0
		var env3 := exp(-maxf(t - 0.28, 0.0) * 2.6) if t >= 0.28 else 0.0
		var blast := (lp * 1.4 + white * 0.35 * exp(-t * 14.0)) * (env1 * 0.75 + env2 * 0.65 + env3 * 1.05)
		var sub := sin(sub_phase) * (env1 * 0.7 + env3 * 1.1)
		var whine := sin(whine_phase) * exp(-t * 2.4) * 0.24
		buf[i] = _soft_clip((blast + sub + whine) * 1.75)
	return _samples_to_wav(buf)


func _make_hijack_in_wav() -> AudioStreamWAV:
	# Neural Breach Glitch + Servo Power-Up Lock-In!
	var n := int(0.48 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 31337
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var step_freq: float = 320.0 + floorf(t * 24.0) * 135.0
		phase += TAU * step_freq / float(MIX_RATE)
		var digital := (sin(phase) * 0.45 + signf(sin(phase * 0.5)) * 0.20) * exp(-t * 4.8)
		var lock_thump := sin(TAU * lerpf(160.0, 52.0, minf(t / 0.14, 1.0)) * t) * exp(-t * 12.0) * 0.85
		var glitch := rng.randf_range(-0.35, 0.35) * (1.0 if fmod(t * 40.0, 1.0) < 0.3 else 0.0) * exp(-t * 7.0)
		var chime := sin(TAU * 1320.0 * t) * exp(-maxf(t - 0.18, 0.0) * 14.0) * (0.45 if t >= 0.18 else 0.0)
		buf[i] = _soft_clip((digital + lock_thump + glitch + chime) * 1.65)
	return _samples_to_wav(buf)


func _make_hijack_beep_wav() -> AudioStreamWAV:
	# Crisp tactical overload warning chirp
	var n := int(0.11 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := minf(t / 0.005, 1.0) * exp(-t * 28.0)
		var s := (sin(TAU * 1840.0 * t) * 0.65 + sin(TAU * 2760.0 * t) * 0.30) * env
		buf[i] = _soft_clip(s * 1.4)
	return _samples_to_wav(buf)


func _make_robot_step_wav() -> AudioStreamWAV:
	# Heavy armored droid footstep
	var n := int(0.14 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2077
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.12)
		var thud := sin(TAU * lerpf(110.0, 38.0, minf(t / 0.09, 1.0)) * t) * exp(-t * 24.0) * 0.85
		var servo := sin(TAU * 520.0 * t) * exp(-t * 36.0) * 0.16
		buf[i] = _soft_clip((thud + lp * exp(-t * 28.0) * 0.45 + servo) * 1.4)
	return _samples_to_wav(buf)


func _make_ding_wav() -> AudioStreamWAV:
	var n := int(0.95 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := minf(t / 0.003, 1.0) * exp(-t * 4.8)
		var s := (
			sin(TAU * 2093.0 * t) * 0.55 +
			sin(TAU * 4186.0 * t) * 0.28 * exp(-t * 2.5) +
			sin(TAU * 6290.0 * t) * 0.16 * exp(-t * 5.0) +
			sin(TAU * 1046.5 * t) * 0.20 * exp(-t * 3.0)
		) * env
		buf[i] = _soft_clip(s * 1.55)
	return _samples_to_wav(buf)


func _make_elevator_ding_wav() -> AudioStreamWAV:
	var n := int(1.25 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var s := (sin(TAU * 1046.5 * t) * 0.48 + sin(TAU * 2093.0 * t) * 0.16) * exp(-t * 3.8)
		if t > 0.24:
			var t2 := t - 0.24
			s += (sin(TAU * 1318.5 * t2) * 0.54 + sin(TAU * 2637.0 * t2) * 0.18) * exp(-t2 * 3.4)
		buf[i] = _soft_clip(s * 1.4)
	return _samples_to_wav(buf)


func _make_shield_wav() -> AudioStreamWAV:
	var n := int(0.32 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 12.0)
		var s := (sin(TAU * 880.0 * t) * 0.42 + sin(TAU * 1320.0 * t) * 0.35 + sin(TAU * 290.0 * t) * 0.35) * env
		buf[i] = _soft_clip(s * 1.5)
	return _samples_to_wav(buf)


func _make_bonk_wav() -> AudioStreamWAV:
	# Punchy solid impact: sub thump + woody/metallic body + crack transient!
	var n := int(0.28 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 771
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var freq := lerpf(360.0, 72.0, pow(minf(t / 0.12, 1.0), 0.6))
		phase += TAU * freq / float(MIX_RATE)
		var body := (sin(phase) * 0.85 + sin(phase * 2.35) * 0.32) * exp(-t * 14.5)
		var crack := rng.randf_range(-1.0, 1.0) * exp(-t * 65.0) * 0.65
		buf[i] = _soft_clip((body + crack) * 1.85)
	return _samples_to_wav(buf)


func _make_glass_wav() -> AudioStreamWAV:
	# Ultra-crisp 44.1kHz shattered skyscraper window: bass thump + bright crystalline shards!
	var n := int(0.62 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var freqs := [3480.0, 4720.0, 6190.0, 7850.0, 9640.0, 11400.0]
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var thump := sin(TAU * lerpf(160.0, 55.0, minf(t / 0.08, 1.0)) * t) * exp(-t * 28.0) * 0.65
		var noise := rng.randf_range(-1.0, 1.0) * exp(-t * 12.5) * 0.72
		var shimmer := 0.0
		for k in range(freqs.size()):
			var delay := float(k) * 0.022
			if t >= delay:
				var dt := t - delay
				shimmer += sin(TAU * float(freqs[k]) * dt) * exp(-dt * (9.0 + float(k) * 1.4)) * 0.16
		buf[i] = _soft_clip((thump + noise + shimmer) * 1.7)
	return _samples_to_wav(buf)


func _make_zap_wav() -> AudioStreamWAV:
	var n := int(0.52 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 6.2)
		var arc := signf(sin(TAU * (190.0 + sin(t * 120.0) * 140.0) * t)) * 0.45
		var crackle := rng.randf_range(-1.0, 1.0) * (1.0 if fmod(t * 55.0, 1.0) < 0.55 else 0.25) * 0.55
		var sub := sin(TAU * 68.0 * t) * exp(-t * 9.0) * 0.55
		buf[i] = _soft_clip((arc + crackle + sub) * env * 1.75)
	return _samples_to_wav(buf)


func _make_explosion_wav() -> AudioStreamWAV:
	var n := int(0.85 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9001
	var lp := 0.0
	var sub_phase := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var f_sub := lerpf(125.0, 28.0, pow(minf(t / 0.45, 1.0), 0.5))
		sub_phase += TAU * f_sub / float(MIX_RATE)
		var white := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.075)
		var sub := sin(sub_phase) * exp(-t * 4.5) * 1.05
		var roar := lp * exp(-t * 4.2) * 1.25
		var crack := white * exp(-t * 36.0) * 0.90
		buf[i] = _soft_clip((sub + roar + crack) * 1.75)
	return _samples_to_wav(buf)


func _make_snap_wav() -> AudioStreamWAV:
	var n := int(0.18 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var f := lerpf(580.0, 1920.0, minf(t / 0.06, 1.0))
		var s := (sin(TAU * f * t) * 0.72 + sin(TAU * f * 2.0 * t) * 0.25) * exp(-t * 22.0)
		buf[i] = _soft_clip(s * 1.55)
	return _samples_to_wav(buf)


func _make_whoosh_wav() -> AudioStreamWAV:
	var dur := 0.28
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := sin(PI * (t / dur))
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), lerpf(0.05, 0.35, env))
		var tone := sin(TAU * lerpf(210.0, 820.0, t / dur) * t) * 0.26
		buf[i] = _soft_clip((lp * 0.85 + tone) * env * 1.45)
	return _samples_to_wav(buf)


func _make_hiss_wav() -> AudioStreamWAV:
	var dur := 0.24
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 505
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var white := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.35)
		buf[i] = _soft_clip((white * 0.45 + lp * 0.45) * sin(PI * (t / dur)) * 1.3)
	return _samples_to_wav(buf)


func _make_death_wav() -> AudioStreamWAV:
	var dur := 0.42
	var n := int(dur * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		phase += TAU * lerpf(380.0, 48.0, t / dur) / float(MIX_RATE)
		var s := (signf(sin(phase)) * 0.45 + sin(phase * 0.5) * 0.55) * exp(-t * 6.5)
		buf[i] = _soft_clip(s * 1.6)
	return _samples_to_wav(buf)


func _make_combo_chord_wav() -> AudioStreamWAV:
	# Lush Cyberpunk Synth Power Chord!
	var n := int(0.55 * MIX_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / float(MIX_RATE)
		var env := minf(t / 0.01, 1.0) * exp(-t * 5.2)
		var s := (
			sin(TAU * 261.63 * t) * 0.35 +
			sin(TAU * 523.25 * t) * 0.35 +
			sin(TAU * 659.25 * t) * 0.30 +
			sin(TAU * 783.99 * t) * 0.25 +
			sin(TAU * 1046.5 * t) * 0.22 +
			signf(sin(TAU * 523.25 * t)) * 0.08
		) * env
		buf[i] = _soft_clip(s * 1.5)
	return _samples_to_wav(buf)


func _build_elevator_loop() -> AudioStreamWAV:
	# Warm Rhodes jazz elevator chords (sampled at 22050 for instant startup)
	var sr := 22050
	var dur := 4.8
	var n := int(dur * sr)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var chords := [
		[220.0, 261.63, 329.63, 392.0, 493.88],
		[174.61, 220.0, 261.63, 329.63, 392.0],
		[196.0, 246.94, 293.66, 349.23, 440.0],
		[164.81, 196.0, 246.94, 293.66, 392.0],
	]
	for i in range(n):
		var t := float(i) / float(sr)
		var bar := int(t / 1.2) % chords.size()
		var local_t := fmod(t, 1.2)
		var env := minf(local_t / 0.04, 1.0) * exp(-local_t * 2.1)
		var chord: Array = chords[bar]
		var s := 0.0
		for freq in chord:
			var f := float(freq)
			s += (sin(TAU * f * t) * 0.11 + sin(TAU * f * 2.0 * t) * 0.025 * exp(-local_t * 5.0))
		buf[i] = clampf(s * env, -0.9, 0.9)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sr
	wav.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in range(buf.size()):
		var v := int(clampf(buf[i], -1.0, 1.0) * 32767.0)
		bytes[i * 2] = v & 0xFF
		bytes[i * 2 + 1] = (v >> 8) & 0xFF
	wav.data = bytes
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = buf.size()
	return wav
