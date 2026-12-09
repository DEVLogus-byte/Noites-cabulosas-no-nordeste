class_name Corpse
extends Node2D
## Corpo de um capanga. Se outro capanga enxergar, ele dispara o alarme geral.

var pos := Vector2.ZERO
var found := false
var flip := false

func _draw() -> void:
	if flip:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))
	Art.corpse(self)
