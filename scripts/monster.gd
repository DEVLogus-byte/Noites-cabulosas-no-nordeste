class_name Monster
extends Node2D
## Capanga do Lampião (cangaceiro) com IA de patrulha, visão em cone, audição,
## perseguição, tiros, e reação a corpos (alarme geral).
##
## PATROL      -> segue a rota de pontos
## INVESTIGATE -> ouviu barulho (corrida/tiro): vai até lá e olha em volta
## CHASE       -> viu o jogador por tempo suficiente: persegue (e atira, se armado)
## SEARCH      -> perdeu o jogador de vista (ou ouviu o alarme): procura

enum S { PATROL, INVESTIGATE, CHASE, SEARCH }

const VISION := 82.0            # alcance da visão (px)
const HALF_FOV := 0.62          # metade do ângulo do cone (rad) ~ 35 graus
const CLOSE_RANGE := 13.0       # perto assim ele "sente" você (se estiver na frente ou correndo)
const NOISE_RADIUS := 62.0      # raio em que ouve o jogador correndo
const PATROL_SPEED := 24.0
const INVESTIGATE_SPEED := 38.0
const CHASE_SPEED := 58.0
const SHOOT_RANGE := 105.0

var level
var speed_mult := 1.0
var pos := Vector2.ZERO
var state: int = S.PATROL
var route: Array[Vector2] = []
var route_idx := 0
var path: Array[Vector2] = []
var path_idx := 0
var facing := 0.0
var base_face := 0.0
var wait := 1.0
var look_t := 0.0
var target := Vector2.ZERO
var repath_t := 0.0
var awareness := 0.0
var sees := false
var last_seen := Vector2.ZERO
var lose_t := 0.0
var search_t := 0.0
var anim := 0.0
var moving := false
# combate
var armed := false          # atira (e usa gibão grosso: 3 tiros para matar)
var thick := false
var hp := 3
var shoot_t := 1.0
var melee_cd := 0.0
var hit_flash := 0.0
var alarm_icon_t := 0.0
# controlado por script (o guarda da cela)
var held := false              # sendo estrangulado: não faz mais nada
var scripted := false
var face_target := 0.0
# física e animação
var body_area: Area2D        # camada 3 "inimigos" (contato corpo a corpo com o jogador)
var sprite: CharSprite       # AnimatedSprite2D com a spritesheet assets/sprites/capanga.png

func _ready() -> void:
	position = pos.round()
	anim = randf() * 10.0
	body_area = preload("res://scenes/fisica/corpo_inimigo.tscn").instantiate()      # Area2D camada 3 "inimigos"
	body_area.name = "Corpo"
	add_child(body_area)
	sprite = CharSprite.new()
	sprite.name = "Sprite"
	sprite.setup("capanga")
	add_child(sprite)

func vision() -> float:
	return VISION * level.vision_mult()

func tick(delta: float) -> void:
	anim += delta
	melee_cd = maxf(0.0, melee_cd - delta)
	alarm_icon_t = maxf(0.0, alarm_icon_t - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	modulate = Color(1.8, 0.5, 0.5) if hit_flash > 0.0 else Color.WHITE
	if held:
		sees = false
		moving = false
		_update_anim()
		position = pos.round()
		queue_redraw()
		return
	var before := pos
	if scripted:
		sees = false
		_tick_scripted(delta)
	else:
		_perceive(delta)
		if sees and state != S.CHASE:
			# desconfiado: para e encara o jogador enquanto a barra de atenção enche
			var to: Vector2 = level.player.pos - pos
			facing = lerp_angle(facing, to.angle(), clampf(10.0 * delta, 0.0, 1.0))
		else:
			match state:
				S.PATROL:
					_patrol(delta)
				S.INVESTIGATE:
					_investigate(delta)
				S.CHASE:
					_chase(delta)
				S.SEARCH:
					_search(delta)
	moving = pos.distance_to(before) > 0.02
	_update_anim()
	position = pos.round()
	queue_redraw()

## Escolhe a animação na spritesheet: variante = estilo (0 leve / 3 gibão grosso) + estado
## (0 normal, 1 alerta/procurando, 2 perseguindo); animação = idle, walk ou run; direção = 0 a 3.
func _update_anim() -> void:
	var want := "idle"
	if moving:
		want = "run" if state == S.CHASE else "walk"
	var st := 0
	if state == S.CHASE:
		st = 2
	elif state == S.INVESTIGATE or state == S.SEARCH:
		st = 1
	sprite.play_anim((3 if thick else 0) + st, want, _dir_index())

func _tick_scripted(delta: float) -> void:
	if path_idx < path.size():
		_follow(PATROL_SPEED * 1.1 * speed_mult, delta)
	else:
		facing = lerp_angle(facing, face_target, clampf(6.0 * delta, 0.0, 1.0))

# ---------------------------------------------------------------- dano / alarme
func take_hit() -> void:
	hp -= 1
	hit_flash = 0.15
	Game.sfx("hurt")
	if hp <= 0:
		level.kill_monster(self, false)
		return
	if state != S.CHASE:
		_start_chase()

func on_alarm(p: Vector2) -> void:
	if scripted or state == S.CHASE:
		return
	state = S.SEARCH
	last_seen = p
	search_t = 9.0
	awareness = 0.0
	alarm_icon_t = 2.0
	_set_path(p)

# ---------------------------------------------------------------- percepção
func _perceive(delta: float) -> void:
	var p = level.player
	sees = false
	var d := 9999.0
	var vis := vision()
	if not p.hiding and not p.falling:
		var to: Vector2 = p.pos - pos
		d = to.length()
		if d <= vis:
			var ang := absf(angle_difference(facing, to.angle()))
			var in_cone: bool = ang <= HALF_FOV or (d < CLOSE_RANGE and (ang <= 1.9 or p.running))
			if in_cone and level.line_of_sight(pos, p.pos):
				sees = true
		if p.is_noisy() and state != S.CHASE:
			var radius := NOISE_RADIUS if level.line_of_sight(pos, p.pos) else NOISE_RADIUS * 0.55
			if d < radius:
				if state != S.INVESTIGATE or target.distance_to(p.pos) > 12.0:
					state = S.INVESTIGATE
					target = p.pos
					wait = 0.0
					_set_path(target)
	# achou um corpo? dispara o alarme geral
	for c in level.corpses:
		if c.found:
			continue
		var dc := pos.distance_to(c.pos)
		if dc > vis:
			continue
		var angc := absf(angle_difference(facing, (c.pos - pos).angle()))
		if (angc <= HALF_FOV or dc < CLOSE_RANGE) and level.line_of_sight(pos, c.pos):
			c.found = true
			level.raise_alarm(c.pos, self)
			break
	if sees:
		last_seen = p.pos
		if state == S.CHASE:
			awareness = 1.0
			target = p.pos
			lose_t = 0.0
		else:
			var k := clampf(1.0 - d / vis, 0.0, 1.0)
			var rate := lerpf(0.9, 2.8, k)
			if p.running:
				rate *= 1.5
			if level.alarm_t > 0.0:
				rate *= 1.5
			awareness += rate * delta
			if awareness >= 1.0:
				_start_chase()
	elif state != S.CHASE:
		awareness = maxf(0.0, awareness - 0.4 * delta)

func _start_chase() -> void:
	state = S.CHASE
	awareness = 1.0
	target = level.player.pos
	lose_t = 0.0
	repath_t = 0.0
	shoot_t = 0.8
	Game.sfx("alert")

func _start_search() -> void:
	state = S.SEARCH
	search_t = 5.0
	awareness = 0.0
	_set_path(last_seen)

# ------------------------------------------------------------------ estados
func _set_path(to: Vector2) -> void:
	path = level.find_path(pos, to)
	path_idx = 0

func _follow(spd: float, delta: float) -> bool:
	if path_idx >= path.size():
		return true
	var tgt := path[path_idx]
	var to := tgt - pos
	var dist := to.length()
	var step := spd * delta
	if dist <= step:
		pos = tgt
		path_idx += 1
	else:
		var dir := to / dist
		pos += dir * step
		facing = lerp_angle(facing, dir.angle(), clampf(8.0 * delta, 0.0, 1.0))
	return path_idx >= path.size()

func _back_to_patrol() -> void:
	state = S.PATROL
	wait = 0.0
	path.clear()
	path_idx = 0

func _patrol(delta: float) -> void:
	if wait > 0.0:
		wait -= delta
		look_t += delta
		facing = base_face + sin(look_t * 2.0) * 0.9
		return
	if path_idx >= path.size():
		_set_path(route[route_idx])
	if _follow(PATROL_SPEED * speed_mult, delta):
		route_idx = (route_idx + 1) % route.size()
		wait = randf_range(0.7, 1.8)
		base_face = facing
		look_t = 0.0
		path.clear()
		path_idx = 0

func _investigate(delta: float) -> void:
	if wait > 0.0:
		wait -= delta
		look_t += delta
		facing = base_face + sin(look_t * 3.0) * 1.2
		if wait <= 0.0:
			_back_to_patrol()
		return
	if _follow(INVESTIGATE_SPEED * speed_mult, delta):
		wait = 2.2
		base_face = facing
		look_t = 0.0

func _chase(delta: float) -> void:
	var p = level.player
	if not sees:
		lose_t += delta
	repath_t -= delta
	var dist := pos.distance_to(p.pos)
	if armed and sees and dist < SHOOT_RANGE and level.line_of_sight(pos, p.pos):
		facing = lerp_angle(facing, (p.pos - pos).angle(), clampf(12.0 * delta, 0.0, 1.0))
		shoot_t -= delta
		if shoot_t <= 0.0:
			shoot_t = randf_range(1.2, 1.8)
			level.monster_shoot(self)
		if dist < 55.0:
			return      # para e atira
	var direct: bool = sees and dist < 26.0 and level.line_clear(pos, p.pos)
	if direct:
		var dir: Vector2 = (p.pos - pos).normalized()
		pos += dir * CHASE_SPEED * speed_mult * delta
		facing = lerp_angle(facing, dir.angle(), clampf(12.0 * delta, 0.0, 1.0))
		return
	if repath_t <= 0.0:
		repath_t = 0.22
		_set_path(target)
	var arrived := _follow(CHASE_SPEED * speed_mult, delta)
	if lose_t > 3.5 or (arrived and not sees):
		_start_search()

func _search(delta: float) -> void:
	if path_idx < path.size():
		_follow(INVESTIGATE_SPEED * speed_mult, delta)
		return
	search_t -= delta
	facing += delta * 2.2        # gira procurando
	if search_t <= 0.0:
		_back_to_patrol()

# ------------------------------------------------------------------ desenho
func _dir_index() -> int:
	var c := cos(facing)
	var sn := sin(facing)
	if absf(c) > absf(sn):
		return 3 if c > 0.0 else 2
	return 0 if sn > 0.0 else 1

func _draw() -> void:
	var chase := state == S.CHASE      # o corpo é o AnimatedSprite2D; aqui ficam mira e ícones

	# mira laser: aviso de que o tiro vem aí
	if armed and chase and sees and shoot_t < 0.45:
		var to: Vector2 = level.player.pos - pos
		var a := Vector2(0, -9)
		draw_line(a, a + to.normalized() * minf(to.length(), 70.0), Color(1, 0.25, 0.25, 0.55), 1.0)

	# ícones de estado (acima do chapéu)
	if chase:
		PixelFont.draw(self, "!", Vector2(-4, -41), Color("ff3b3b"), 3)
	elif alarm_icon_t > 0.0:
		PixelFont.draw(self, "!", Vector2(-4, -41), Color("ff9f43"), 3)
	elif awareness > 0.05:
		PixelFont.draw(self, "?", Vector2(-4, -41), Color("ffd23f"), 3)
		draw_rect(Rect2(-7, -26, 14, 2), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(-7, -26, 14.0 * awareness, 2), Color("ffd23f"))
	elif state == S.SEARCH or state == S.INVESTIGATE:
		PixelFont.draw(self, "?", Vector2(-2, -36), Color("ff9f43"), 2)
