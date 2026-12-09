extends Node
## Autoload "Game":
##  - navegação entre as 7 cenas (com fade) e estado global do jogo;
##  - mapeamento de teclas;
##  - ÁUDIO com 3 canais (barramentos): Master (geral), Music (trilha sonora) e SFX (efeitos + ambiente);
##  - configurações salvas em user://settings.cfg.

const SCREEN := Vector2(240, 160)

## Por enquanto o jogador NÃO usa armas (revólver/faca). Os capangas continuam atirando.
## Mude para true para devolver o revólver (J = atirar) ao jogador.
const WEAPONS_ENABLED := false

# Camadas de colisão 2D (bitmask). Os nomes estão em Project Settings > Layer Names > 2D Physics.
const L_WALL := 1       # camada 1: paredes (e móveis altos)
const L_PLAYER := 2     # camada 2: jogador
const L_ENEMY := 4      # camada 3: inimigos
const L_ITEM := 8       # camada 4: itens
const L_BULLET := 16    # camada 5: projéteis

# As 7 cenas do jogo
const TITLE := "res://scenes/title.tscn"        # 1: tela inicial
const GAME := "res://scenes/game.tscn"          # 2: o jogo
const CREDITS := "res://scenes/credits.tscn"    # 3: créditos
const CONTROLS := "res://scenes/controls.tscn"  # 4: mapa de comandos
const SETTINGS := "res://scenes/settings.tscn"  # 5: configurações
const LEVELS := "res://scenes/level_select.tscn"  # seletor de fases (CONTINUAR)
const VICTORY := "res://scenes/victory.tscn"    # 6: fim de jogo - vitória
const DEFEAT := "res://scenes/defeat.tscn"      # 7: fim de jogo - derrota

const SETTINGS_PATH := "user://settings.cfg"

var start_mode := "new"         # "new", "continue" (último checkpoint) ou "level" (fase escolhida)
var start_level := 0            # fase escolhida no seletor (modo "level")
var no_scene_change := false    # usado nos testes automáticos
var last_scene_request := ""

# volumes (0.0 a 1.0) de cada canal
var vol_master := 1.0
var vol_music := 0.7
var vol_sfx := 1.0

# progresso entre as fases
var has_gun := false
var has_knife := false
var choice := ""        # "boy", "girl" ou "none" (quem foi poupado na cena da cela)
var guards_alive := 0   # capangas vivos ao fim da fase 4 (define o final)

var _players: Array[AudioStreamPlayer] = []
var _streams := {}
var _next := 0
var _fade: ColorRect
var _scene_busy := false

func reset_progress() -> void:
	has_gun = false
	has_knife = false
	choice = ""
	guards_alive = 0

func _ready() -> void:
	_setup_fade()
	_setup_input()
	_load_settings()
	_setup_audio()
	fade_to(0.0, 0.6)

# ================================================================ cenas / fade
func _setup_fade() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.size = SCREEN
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)

func fade_to(alpha: float, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", alpha, seconds)
	await tw.finished

func change_scene(path: String) -> void:
	if _scene_busy:
		return
	last_scene_request = path
	if no_scene_change:
		return
	_scene_busy = true
	await fade_to(1.0, 0.35)
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await fade_to(0.0, 0.35)
	_scene_busy = false

# ================================================================ configurações
func _load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(SETTINGS_PATH) == OK:
		vol_master = clampf(float(cf.get_value("audio", "master", 1.0)), 0.0, 1.0)
		vol_music = clampf(float(cf.get_value("audio", "music", 0.7)), 0.0, 1.0)
		vol_sfx = clampf(float(cf.get_value("audio", "sfx", 1.0)), 0.0, 1.0)

func save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "master", vol_master)
	cf.set_value("audio", "music", vol_music)
	cf.set_value("audio", "sfx", vol_sfx)
	cf.save(SETTINGS_PATH)

## which: "master", "music" ou "sfx"; v de 0.0 a 1.0
func set_volume(which: String, v: float) -> void:
	v = clampf(v, 0.0, 1.0)
	match which:
		"master":
			vol_master = v
		"music":
			vol_music = v
		"sfx":
			vol_sfx = v
	_apply_volumes()

func _apply_bus(bus_name: String, v: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(idx, v <= 0.001)

func _apply_volumes() -> void:
	_apply_bus("Master", vol_master)
	_apply_bus("Music", vol_music)
	_apply_bus("SFX", vol_sfx)

func _ensure_bus(bus_name: String) -> void:
	# normalmente já vêm de default_bus_layout.tres; isto é só uma garantia
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")

# ---------------------------------------------------------------- entrada
func _key(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.3)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

func _pad(action: String, button) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)

func _axis(action: String, axis, value: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	InputMap.action_add_event(action, ev)

func _setup_input() -> void:
	_key("move_left", [KEY_A, KEY_LEFT])
	_key("move_right", [KEY_D, KEY_RIGHT])
	_key("move_up", [KEY_W, KEY_UP])
	_key("move_down", [KEY_S, KEY_DOWN])
	_key("run", [KEY_SHIFT, KEY_X])
	_key("interact", [KEY_E, KEY_Z, KEY_SPACE])
	_key("confirm", [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_Z, KEY_E])
	_key("fire", [KEY_J, KEY_C, KEY_K])
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("fire", mb)
	_pad("fire", JOY_BUTTON_X)
	_pad("move_left", JOY_BUTTON_DPAD_LEFT)
	_pad("move_right", JOY_BUTTON_DPAD_RIGHT)
	_pad("move_up", JOY_BUTTON_DPAD_UP)
	_pad("move_down", JOY_BUTTON_DPAD_DOWN)
	_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
	_pad("run", JOY_BUTTON_B)
	_pad("interact", JOY_BUTTON_A)
	_pad("confirm", JOY_BUTTON_A)
	_pad("confirm", JOY_BUTTON_START)

# ------------------------------------------------------------------ áudio
func _setup_audio() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")
	_apply_volumes()
	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		p.bus = &"SFX"
		add_child(p)
		_players.append(p)
	_streams["blip"] = _wave(880.0, 0.06, 0.0, 0.35)
	_streams["alert"] = _wave(260.0, 0.35, 700.0, 0.45)
	_streams["key"] = _wave(660.0, 0.30, 700.0, 0.35)
	_streams["hide"] = _wave(220.0, 0.12, -90.0, 0.35)
	_streams["deny"] = _wave(140.0, 0.15, 0.0, 0.35)
	_streams["fall"] = _wave(700.0, 0.9, -640.0, 0.4)
	_streams["door"] = _noise(0.35, 0.4, 14)
	_streams["thud"] = _noise(0.25, 0.6, 90)
	_streams["catch"] = _noise(0.6, 0.55, 30)
	_streams["rumble"] = _noise(2.2, 0.5, 60)
	_streams["shot"] = _noise(0.14, 0.75, 5)
	_streams["hurt"] = _wave(200.0, 0.25, -140.0, 0.45)
	_streams["stab"] = _noise(0.16, 0.5, 22)
	_streams["heal"] = _wave(520.0, 0.28, 420.0, 0.35)
	_streams["alarm"] = _seq([760.0, 520.0, 760.0, 520.0, 760.0], 0.11, 0.02, 0.45)
	_streams["click"] = _noise(0.07, 0.6, 3)
	_streams["jump"] = _wave(300.0, 0.14, 380.0, 0.3)
	_streams["siren"] = _seq([620.0, 820.0, 620.0, 820.0, 620.0, 820.0], 0.28, 0.0, 0.4)
	_streams["laugh"] = _seq([210.0, 190.0, 210.0, 180.0, 210.0, 170.0, 200.0], 0.09, 0.05, 0.4)
	# ambiente (canal SFX)
	var amb := AudioStreamPlayer.new()
	amb.stream = _drone()
	amb.volume_db = -16.0
	amb.bus = &"SFX"
	add_child(amb)
	amb.play()
	# trilha sonora (canal Music)
	var mus := AudioStreamPlayer.new()
	mus.stream = _music()
	mus.volume_db = -9.0
	mus.bus = &"Music"
	add_child(mus)
	mus.play()

func sfx(id: String) -> void:
	if not _streams.has(id):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[id]
	p.play()

func _to_wav(data: PackedByteArray, rate: int) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_8_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w

func _wave(freq: float, dur: float, slide: float, vol: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		phase += (freq + slide * t) / float(rate)
		var s := 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
		data[i] = int(s * vol * (1.0 - t) * 120.0) & 0xFF
	return _to_wav(data, rate)

func _seq(freqs: Array, dur: float, gap: float, vol: float) -> AudioStreamWAV:
	var rate := 22050
	var data := PackedByteArray()
	for f in freqs:
		var n := int(rate * dur)
		var phase := 0.0
		for i in range(n):
			var t := float(i) / float(n)
			phase += float(f) / float(rate)
			var sv := 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
			data.append(int(sv * vol * (1.0 - t * 0.6) * 120.0) & 0xFF)
		for i in range(int(rate * gap)):
			data.append(0)
	return _to_wav(data, rate)

func _noise(dur: float, vol: float, hold: int) -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n)
	var held := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		if i % hold == 0:
			held = randf() * 2.0 - 1.0
		data[i] = int(held * vol * (1.0 - t) * 120.0) & 0xFF
	return _to_wav(data, rate)

func _drone() -> AudioStreamWAV:
	var rate := 22050
	var n := rate * 2
	var data := PackedByteArray()
	data.resize(n)
	for i in range(n):
		var t := float(i) / float(rate)
		var s := sin(TAU * 82.0 * t) * 0.5 + sin(TAU * 86.0 * t) * 0.4 + sin(TAU * 164.0 * t) * 0.06
		data[i] = int(s * 80.0) & 0xFF
	var w := _to_wav(data, rate)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w

## Trilha: frase curta em lá menor (baixo triangular + melodia quadrada), 16 passos em loop.
func _music() -> AudioStreamWAV:
	var rate := 22050
	var step := 0.25
	var lead := [329.63, 0.0, 293.66, 261.63, 246.94, 0.0, 220.0, 0.0,
		246.94, 261.63, 293.66, 0.0, 261.63, 246.94, 220.0, 0.0]
	var bass := [110.0, 0.0, 110.0, 0.0, 98.0, 0.0, 98.0, 0.0,
		110.0, 0.0, 110.0, 0.0, 82.41, 0.0, 82.41, 0.0]
	var data := PackedByteArray()
	var lp := 0.0
	var bp := 0.0
	for i in range(lead.size()):
		var n := int(rate * step)
		for k in range(n):
			var t := float(k) / float(n)
			var s := 0.0
			if lead[i] > 0.0:
				lp += float(lead[i]) / float(rate)
				s += (1.0 if fmod(lp, 1.0) < 0.5 else -1.0) * 0.16 * (1.0 - t)
			if bass[i] > 0.0:
				bp += float(bass[i]) / float(rate)
				var tri := absf(fmod(bp, 1.0) * 2.0 - 1.0) * 2.0 - 1.0
				s += tri * 0.3 * (1.0 - t)
			data.append(int(s * 100.0) & 0xFF)
	var w := _to_wav(data, rate)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = data.size()
	return w
