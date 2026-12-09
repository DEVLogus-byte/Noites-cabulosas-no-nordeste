class_name Runner
extends Node2D
## Fase 5: a corrida pela floresta (estilo "runner"). Você corre para a direita atrás do Lampião.
##  - W/S ou setas: troca de faixa (3 faixas)   - E/Espaço/Z: pula
##  - Desvie de troncos e cactos (pule), de pedras (troque de faixa) e dos tiros que o Lampião dá para trás.
##  - Tropeçar o atrasa e aproxima os capangas que sobraram (se algum estiver vivo).
## O cenário usa ParallaxBackground com 5 camadas (céu, colinas, árvores longe/perto e chão).

signal finished        # alcançou o Lampião (ele tropeça e perde a arma)
signal defeated        # morreu de tiros ou foi alcançado pelos capangas

const LANES := [100.0, 120.0, 140.0]
const PLAYER_X := 64.0
const START_GAP := 190.0
const FINISH_GAP := 24.0
const CLOSE_RATE := 11.0
const JUMP_TIME := 0.6

var anim_step := 0              # animado pelo AnimationPlayer ("run")
var world_x := 0.0
var speed := 110.0
var time := 0.0
var lane := 1
var py := 120.0
var air_t := -1.0
var hp := 3.0
var invuln := 0.0
var stun_t := 0.0
var lamp_gap := START_GAP
var lamp_lane := 1
var lamp_y := 120.0
var lamp_lane_t := 2.0
var chasers := 0
var chase_gap := 48.0
var shoot_t := 2.0
var warn_t := 0.0
var warn_lane := 0
var obstacles: Array = []       # {"x", "lane", "type", "hit"}
var shots: Array = []           # {"x" (tela), "lane"}
var next_spawn := 150.0
var phase := "run"              # "run", "trip", "done", "lost"
var phase_t := 0.0
var card_t := 3.0
var flash_t := 0.0
var msg := ""
var msg_t := 0.0
var gun_pos := Vector2.ZERO
var gun_vel := Vector2.ZERO
var rng := RandomNumberGenerator.new()
var bg: ParallaxBackground
var hud: RunnerHud
var _sent := false
var _anim: AnimationPlayer

func _ready() -> void:
	rng.seed = 424242
	chasers = clampi(Game.guards_alive, 0, 6)
	# --- cenário em camadas (parallax): quanto menor o motion_scale, mais "longe" a camada
	bg = ParallaxBackground.new()
	bg.name = "Parallax"
	add_child(bg)
	_add_layer("Ceu", "sky", 0.0, 0)
	_add_layer("Colinas", "hills", 0.08, 240)
	_add_layer("ArvoresLonge", "trees_far", 0.25, 240)
	_add_layer("ArvoresPerto", "trees_near", 0.55, 240)
	_add_layer("Chao", "ground", 1.0, 240)
	# --- animação das pernas (AnimationPlayer "run")
	_anim = AnimUtil.step_player(self)
	_anim.play("run")
	# --- HUD
	var hl := CanvasLayer.new()
	hl.layer = 2
	add_child(hl)
	hud = RunnerHud.new()
	hud.runner = self
	hl.add_child(hud)
	py = LANES[lane]
	lamp_y = LANES[lamp_lane]
	_spawn_until(world_x + 300.0)

func _add_layer(layer_name: String, kind: String, scale_x: float, mirror: int) -> void:
	var pl := ParallaxLayer.new()
	pl.name = layer_name
	pl.motion_scale = Vector2(scale_x, 1.0)
	pl.motion_mirroring = Vector2(mirror, 0)
	var fl := ForestLayer.new()
	fl.kind = kind
	fl.period = 240
	pl.add_child(fl)
	bg.add_child(pl)

func say(text: String, seconds: float = 2.5) -> void:
	msg = text
	msg_t = seconds

func air() -> float:
	if air_t < 0.0:
		return 0.0
	return sin(air_t / JUMP_TIME * PI) * 24.0

# ================================================================== loop
func _physics_process(delta: float) -> void:
	time += delta
	card_t -= delta
	msg_t = maxf(0.0, msg_t - delta)
	flash_t = maxf(0.0, flash_t - delta)
	invuln = maxf(0.0, invuln - delta)
	stun_t = maxf(0.0, stun_t - delta)
	match phase:
		"run":
			_run(delta)
		"trip":
			_trip(delta)
		"lost":
			phase_t += delta
			if phase_t > 1.0 and not _sent:
				_sent = true
				defeated.emit()
	bg.scroll_offset = Vector2(-roundf(world_x), 0.0)
	queue_redraw()

func _run(delta: float) -> void:
	if card_t < 0.0 and time > 0.0 and msg == "" and time < 6.0:
		say("W/S: TROCAR DE FAIXA   E/ESPAÇO: PULAR", 3.5)
	if Input.is_action_just_pressed("move_up"):
		lane = maxi(0, lane - 1)
	if Input.is_action_just_pressed("move_down"):
		lane = mini(2, lane + 1)
	if (Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("confirm")) and air_t < 0.0:
		air_t = 0.0
		Game.sfx("jump")
	py = lerpf(py, LANES[lane], clampf(14.0 * delta, 0.0, 1.0))
	if air_t >= 0.0:
		air_t += delta
		if air_t >= JUMP_TIME:
			air_t = -1.0
	var slow := 0.5 if stun_t > 0.0 else 1.0
	world_x += speed * slow * delta
	lamp_gap -= CLOSE_RATE * (0.4 if stun_t > 0.0 else 1.0) * delta
	# o Lampião muda de faixa de vez em quando
	lamp_lane_t -= delta
	if lamp_lane_t <= 0.0:
		lamp_lane = rng.randi_range(0, 2)
		lamp_lane_t = rng.randf_range(1.5, 3.0)
	lamp_y = lerpf(lamp_y, LANES[lamp_lane], clampf(8.0 * delta, 0.0, 1.0))
	# capangas atrás de você
	if chasers > 0:
		chase_gap = minf(52.0, chase_gap + 3.5 * delta)
		if chase_gap <= 8.0:
			_lose()
	# obstáculos
	_spawn_until(world_x + 300.0)
	obstacles = obstacles.filter(func(o): return o["x"] > world_x - 40.0)
	for o in obstacles:
		if o["hit"] or stun_t > 0.0:
			continue
		var sx: float = PLAYER_X + o["x"] - world_x
		if absf(sx - PLAYER_X) < 9.0 and o["lane"] == lane:
			var jumpable: bool = o["type"] != "pedra"
			if jumpable and air() > 9.0:
				continue
			o["hit"] = true
			_stumble()
	# tiros do Lampião (para trás)
	if lamp_gap < 172.0:
		if warn_t > 0.0:
			warn_t -= delta
			if warn_t <= 0.0:
				shots.append({"x": PLAYER_X + lamp_gap, "lane": warn_lane})
				Game.sfx("shot")
		else:
			shoot_t -= delta
			if shoot_t <= 0.0:
				warn_t = 0.7
				warn_lane = lane
				shoot_t = rng.randf_range(2.2, 3.0)
	for s in shots:
		s["x"] -= 170.0 * delta
		if s["lane"] == lane and absf(s["x"] - PLAYER_X) < 6.0 and air() <= 9.0 and invuln <= 0.0:
			s["x"] = -100.0
			_hurt()
	shots = shots.filter(func(s): return s["x"] > -20.0)
	# alcançou o Lampião: ele tropeça
	if lamp_gap <= FINISH_GAP and phase == "run":
		phase = "trip"
		phase_t = 0.0
		gun_pos = Vector2(PLAYER_X + lamp_gap + 6.0, lamp_y - 14.0)
		gun_vel = Vector2(70.0, -110.0)
		Game.sfx("thud")
		say("O LAMPIÃO TROPEÇOU!", 3.0)

func _trip(delta: float) -> void:
	phase_t += delta
	world_x += speed * 0.4 * maxf(0.0, 1.0 - phase_t) * delta
	gun_vel.y += 420.0 * delta
	gun_pos += gun_vel * delta
	if gun_pos.y > lamp_y:
		gun_pos.y = lamp_y
		gun_vel = Vector2.ZERO
	if phase_t > 1.8 and phase == "trip":
		phase = "done"
		finished.emit()

func _spawn_until(limit: float) -> void:
	while next_spawn < limit:
		var n := 1 if rng.randf() < 0.6 else 2
		var first := rng.randi_range(0, 2)
		var types := ["tronco", "pedra", "cacto"]
		obstacles.append({"x": next_spawn, "lane": first, "type": types[rng.randi_range(0, 2)], "hit": false})
		if n == 2:
			obstacles.append({"x": next_spawn, "lane": (first + 1 + rng.randi_range(0, 1)) % 3,
				"type": types[rng.randi_range(0, 2)], "hit": false})
		next_spawn += rng.randf_range(85.0, 130.0)

func _stumble() -> void:
	stun_t = 0.8
	lamp_gap += 22.0
	if chasers > 0:
		chase_gap -= 18.0
	flash_t = 0.2
	Game.sfx("thud")
	say("TROPEÇOU!", 1.0)

func _hurt() -> void:
	hp = maxf(0.0, hp - 1.0)
	invuln = 1.0
	flash_t = 0.3
	Game.sfx("hurt")
	if hp <= 0.0:
		_lose()

func _lose() -> void:
	if phase != "run":
		return
	phase = "lost"
	phase_t = 0.0
	flash_t = 0.5
	Game.sfx("catch")

# ================================================================== desenho
func _draw() -> void:
	for li in range(3):
		for o in obstacles:
			if o["lane"] == li:
				_draw_obstacle(o)
		for i in range(mini(chasers, 6)):
			if i % 3 == li:
				_draw_chaser(i)
		if lamp_lane == li:
			_draw_lamp()
		if lane == li:
			_draw_player()
	if phase == "done" or phase == "trip":
		draw_set_transform(gun_pos.round(), 0.0, Vector2(2, 2))
		Art.gun_item(self)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# aviso do tiro: laser vermelho na faixa onde ele vai atirar
	if warn_t > 0.0 and phase == "run":
		var y: float = LANES[warn_lane] - 12.0
		draw_line(Vector2(PLAYER_X + lamp_gap, y), Vector2(PLAYER_X, y), Color(1, 0.2, 0.2, 0.35 + 0.25 * sin(time * 40.0)), 1.0)
		PixelFont.draw(self, "!", Vector2(PLAYER_X + lamp_gap - 4, lamp_y - 66), Color("ff3b3b"), 3)
	for s in shots:
		var y2: float = LANES[s["lane"]] - 12.0
		draw_rect(Rect2(s["x"] - 3, y2 - 1, 7, 3), Color("ff6a4a"))
		draw_rect(Rect2(s["x"] + 4, y2, 6, 1), Color(1, 0.5, 0.3, 0.5))

func _draw_player() -> void:
	draw_rect(Rect2(PLAYER_X - 9, py - 1, 18, 3), Color(0, 0, 0, 0.35))
	var a := air()
	draw_set_transform(Vector2(PLAYER_X, py - a).round(), 0.0, Vector2(2, 2))
	if not (invuln > 0.0 and int(time * 20.0) % 2 == 0):      # pisca quando leva tiro
		Art.player(self, 3, true, anim_step, false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_lamp() -> void:
	var sx := PLAYER_X + lamp_gap
	if sx > 270.0:
		return
	var rot := 0.0
	var step := anim_step
	var moving := true
	if phase == "trip" or phase == "done":
		rot = lerpf(0.0, 1.45, minf(phase_t / 0.35, 1.0))
		moving = false
		step = 0
	draw_set_transform((Vector2(sx, lamp_y) + Vector2(0, -2.0 * rot)).round(), rot, Vector2(2, 2))
	Art.lampiao(self, 3, moving, step, false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_chaser(i: int) -> void:
	var row := int(i / 3.0)
	var x := PLAYER_X - chase_gap - row * 16.0
	var y: float = LANES[i % 3]
	draw_set_transform(Vector2(x, y).round(), 0.0, Vector2(2, 2))
	Art.cangaceiro(self, 3, true, (anim_step + i) % 2, Color("ff3b3b"), true, 0, true, true, false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_obstacle(o: Dictionary) -> void:
	var sx: float = PLAYER_X + o["x"] - world_x
	if sx < -30.0 or sx > 270.0:
		return
	var y: float = LANES[o["lane"]]
	draw_set_transform(Vector2(sx, y).round(), 0.0, Vector2(2, 2))
	draw_rect(Rect2(-8, -1, 16, 2), Color(0, 0, 0, 0.35))
	match o["type"]:
		"tronco":
			draw_rect(Rect2(-7, -6, 14, 6), Color("5a3a1e"))
			draw_rect(Rect2(-7, -6, 14, 1), Color("7a5230"))
			draw_rect(Rect2(-8, -5, 2, 4), Color("c9a46a"))
			draw_rect(Rect2(6, -5, 2, 4), Color("c9a46a"))
		"pedra":
			draw_rect(Rect2(-6, -8, 12, 8), Color("4a4f5a"))
			draw_rect(Rect2(-4, -10, 8, 3), Color("5a606c"))
			draw_rect(Rect2(-6, -3, 12, 3), Color("3a3f4a"))
		"cacto":
			draw_rect(Rect2(-2, -11, 4, 11), Color("2f7d3c"))
			draw_rect(Rect2(-6, -8, 4, 2), Color("2f7d3c"))
			draw_rect(Rect2(-6, -10, 2, 3), Color("2f7d3c"))
			draw_rect(Rect2(2, -6, 4, 2), Color("2f7d3c"))
			draw_rect(Rect2(4, -8, 2, 3), Color("2f7d3c"))
			draw_rect(Rect2(-1, -11, 1, 11), Color("58b660"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
