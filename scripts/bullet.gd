class_name Bullet
extends Area2D
## Projétil (Area2D na camada 5 "projeteis").
##  - tiro de capanga: colide com paredes (camada 1) e com o jogador (camada 2);
##  - tiro do jogador (desativado por enquanto): paredes e inimigos (camada 3).
## `pos` fica no chão; o desenho sobe 7px para parecer que voa na altura do peito.

var level
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var from_player := false
var life := 1.6

func _ready() -> void:
	collision_layer = Game.L_BULLET
	collision_mask = Game.L_WALL | (Game.L_ENEMY if from_player else Game.L_PLAYER)
	var cs := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 2.5
	cs.shape = sh
	add_child(cs)
	body_entered.connect(func(_body): _die())       # bateu na parede
	area_entered.connect(_on_area)
	position = pos

func _physics_process(delta: float) -> void:
	pos += vel * delta
	position = pos
	life -= delta
	if life <= 0.0:
		_die()

func _on_area(area: Area2D) -> void:
	if from_player:
		var m = area.get_parent()
		if m is Monster and not m.scripted:
			m.take_hit()
			_die()
	elif level != null:
		var p = level.player
		if area == p.hurtbox and not p.hiding and not p.falling and p.invuln <= 0.0:
			level.hurt_player(1.0)
			_die()

func _die() -> void:
	if is_queued_for_deletion():
		return
	if level != null:
		level.bullets.erase(self)
	queue_free()

func _draw() -> void:
	var c := Color("ffe58a") if from_player else Color("ff6a4a")
	draw_rect(Rect2(-1, -8, 3, 3), c)
	var tail := -vel.normalized() * 4.0
	draw_rect(Rect2(tail.x, tail.y - 7, 2, 2), Color(c.r, c.g, c.b, 0.5))
