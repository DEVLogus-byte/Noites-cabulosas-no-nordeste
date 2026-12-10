class_name Player
extends Node2D
## O jogador: anda, corre (faz barulho), se esconde, leva tiros e atira.
## `pos` é o ponto dos pés, em pixels do mundo.

const WALK := 46.0
const RUN := 76.0

var level
var pos := Vector2.ZERO
var facing := 0            # 0 baixo, 1 cima, 2 esquerda, 3 direita
var aim := Vector2.DOWN
var moving := false
var running := false
var hiding := false
var hide_obj = null
var pre_pos := Vector2.ZERO
var frozen := false
var falling := false
var fall_t := 0.0
var drop := 0.0            # animação de aterrissagem (altura em px)
var anim := 0.0
# combate
var max_hp := 3.0
var hp := 3.0
var invuln := 0.0
var has_gun := false
var has_knife := false
var shoot_cd := 0.0
var flash_t := 0.0
# física e animação
var hurtbox: Area2D          # camada 2 "jogador" (detecta itens; é alvo dos tiros)
var sprite: CharSprite       # AnimatedSprite2D com a spritesheet assets/sprites/player.png

func _ready() -> void:
	position = pos.round()
	hurtbox = preload("res://scenes/fisica/hurtbox_jogador.tscn").instantiate()      # Area2D camada 2 "jogador"
	hurtbox.name = "Hurtbox"
	add_child(hurtbox)
	sprite = CharSprite.new()
	sprite.name = "Sprite"
	sprite.setup("player")
	add_child(sprite)

func hitbox(p: Vector2) -> Rect2:
	return Rect2(p.x - 4.0, p.y - 3.0, 8.0, 6.0)

func is_noisy() -> bool:
	return running and moving and not hiding

func tick(delta: float) -> void:
	anim += delta
	invuln = maxf(0.0, invuln - delta)
	shoot_cd = maxf(0.0, shoot_cd - delta)
	flash_t = maxf(0.0, flash_t - delta)
	modulate.a = 0.35 if (invuln > 0.0 and int(anim * 20.0) % 2 == 0) else 1.0
	if falling:
		fall_t += delta
	elif drop > 0.0:
		drop = maxf(0.0, drop - 240.0 * delta)
		if drop == 0.0:
			level.on_landed()
	elif not frozen and not hiding:
		_move(delta)
	else:
		moving = false
		running = false
	var want := "idle"
	if moving:
		want = "run" if running else "walk"
	sprite.play_anim(1 if has_gun else 0, want, facing)
	sprite.visible = not hiding
	var sc := 1.0
	var yo := -drop
	if falling:
		sc = maxf(0.05, 1.0 - fall_t / 0.9)
		yo += fall_t * 12.0
	sprite.scale = Vector2(sc, sc)
	sprite.position = Vector2(0, yo)
	position = pos.round()
	queue_redraw()

func _move(delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	moving = dir.length() > 0.1
	running = moving and Input.is_action_pressed("run")
	if not moving:
		return
	aim = dir.normalized()
	var spd := RUN if running else WALK
	var v := dir * spd * delta
	var np := pos + Vector2(v.x, 0.0)
	if not level.rect_blocked(hitbox(np)):
		pos = np
	np = pos + Vector2(0.0, v.y)
	if not level.rect_blocked(hitbox(np)):
		pos = np
	if absf(dir.x) > absf(dir.y):
		facing = 3 if dir.x > 0.0 else 2
	else:
		facing = 0 if dir.y > 0.0 else 1

func start_fall() -> void:
	falling = true
	fall_t = 0.0

func hide_in(f) -> void:
	hiding = true
	hide_obj = f
	pre_pos = pos
	pos = f.rect.get_center()
	f.occupied = true
	f.queue_redraw()
	moving = false
	running = false
	position = pos.round()

func leave_hide() -> void:
	var f = hide_obj
	var r: Rect2 = f.rect
	var cands: Array[Vector2] = [
		Vector2(clampf(pre_pos.x, r.position.x + 3.0, r.end.x - 3.0), r.end.y + 6.0),
		Vector2(clampf(pre_pos.x, r.position.x + 3.0, r.end.x - 3.0), r.position.y - 6.0),
		Vector2(r.position.x - 6.0, clampf(pre_pos.y, r.position.y + 3.0, r.end.y - 3.0)),
		Vector2(r.end.x + 6.0, clampf(pre_pos.y, r.position.y + 3.0, r.end.y - 3.0)),
	]
	var best := pre_pos
	var bd := INF
	for p in cands:
		if not level.rect_blocked(hitbox(p)):
			var d := p.distance_to(pre_pos)
			if d < bd:
				bd = d
				best = p
	pos = best
	hiding = false
	hide_obj = null
	f.occupied = false
	f.queue_redraw()
	position = pos.round()

func _draw() -> void:
	if hiding:
		return
	draw_rect(Rect2(-4, -1, 8, 3), Color(0, 0, 0, 0.35))      # sombra no chão (o corpo é o AnimatedSprite2D)
	if flash_t > 0.0:
		var f := aim * 9.0
		draw_rect(Rect2(f.x - 1, f.y - 10 - drop, 3, 3), Color("fff2a0"))
