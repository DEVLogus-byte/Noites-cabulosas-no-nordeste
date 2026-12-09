class_name PhysUtil
extends RefCounted
## Atalhos para criar corpos/áreas de colisão com as camadas do jogo (ver Game.L_*).

static func area(layer: int, mask: int, radius: float) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = layer
	a.collision_mask = mask
	var cs := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = radius
	cs.shape = sh
	a.add_child(cs)
	return a

static func rect_shape(size: Vector2, center: Vector2) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = size
	cs.shape = sh
	cs.position = center
	return cs
