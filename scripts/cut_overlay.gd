class_name CutOverlay
extends Node2D
## Camada de cima da cutscene (texto, fade, flash, sirenes). Fica acima dos AnimatedSprite2D dos personagens.

var cs

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if cs != null:
		cs._draw_overlay(self)
