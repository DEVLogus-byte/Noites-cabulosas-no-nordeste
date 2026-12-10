@tool
class_name ForestLayer
extends Node2D
## Camada de floresta noturna desenhada por código. É usada nas camadas do
## ParallaxBackground da corrida e como cenário estático da cutscene da captura.
## kind: "sky", "hills", "trees_far", "trees_near" ou "ground"

@export var kind := "sky":
	set(v):
		kind = v
		queue_redraw()
@export var period := 240:
	set(v):
		period = v
		queue_redraw()

func _draw() -> void:
	match kind:
		"sky":
			sky(self)
		"hills":
			hills(self, period)
		"trees_far":
			trees(self, period, 7, 3, 0.8, Color("0d1a1e"), Color("11242a"))
		"trees_near":
			trees(self, period, 4, 11, 1.25, Color("08120f"), Color("0c1c18"))
		"ground":
			ground(self, period)

static func sky(ci: CanvasItem) -> void:
	for i in range(8):
		ci.draw_rect(Rect2(0, i * 12, 240, 12), Color("070a16").lerp(Color("141c34"), i / 7.0))
	ci.draw_circle(Vector2(190, 26), 11.0, Color("e6e2c4"))
	ci.draw_circle(Vector2(186, 23), 2.5, Color("c9c4a2"))
	ci.draw_circle(Vector2(190, 26), 19.0, Color(0.9, 0.9, 0.7, 0.06))
	for i in range(26):
		var sx := (i * 97) % 240
		var sy := (i * 53) % 70
		ci.draw_rect(Rect2(sx, sy, 1, 1), Color(1, 1, 0.9, 0.5))

static func hills(ci: CanvasItem, period: int) -> void:
	for x in range(0, period, 4):
		var h := 16.0 + 8.0 * sin(float(x) / float(period) * TAU * 2.0) + 4.0 * sin(float(x) / float(period) * TAU * 5.0)
		ci.draw_rect(Rect2(x, 92.0 - h, 4, h + 2.0), Color("0b1220"))

## Árvores: tronco + copa feita de retângulos. `count` árvores por período.
static func trees(ci: CanvasItem, period: int, count: int, seed_v: int, sc: float, trunk: Color, leaf: Color) -> void:
	for i in range(count):
		var x := float((i * (period / count) + (seed_v * 17 + i * 31) % 23))
		var h := (28.0 + float((seed_v * 7 + i * 13) % 14)) * sc
		var base := 94.0
		ci.draw_rect(Rect2(x, base - h, 3.0 * sc, h), trunk)
		var cw := 16.0 * sc
		ci.draw_rect(Rect2(x - cw / 2.0 + 1.0, base - h - 8.0 * sc, cw, 9.0 * sc), leaf)
		ci.draw_rect(Rect2(x - cw / 3.0, base - h - 13.0 * sc, cw * 0.66, 7.0 * sc), leaf)
		ci.draw_rect(Rect2(x - cw / 2.0 + 3.0, base - h - 3.0 * sc, cw - 6.0, 4.0 * sc), trunk.lerp(leaf, 0.5))

static func ground(ci: CanvasItem, period: int) -> void:
	ci.draw_rect(Rect2(0, 90, period, 70), Color("2a1c14"))
	ci.draw_rect(Rect2(0, 90, period, 3), Color("1a1410"))
	for lane_y in [110, 130]:
		for x in range(0, period, 16):
			ci.draw_rect(Rect2(x, lane_y, 8, 1), Color("3a281c"))
	for i in range(14):
		var gx := (i * 37 + 11) % period
		var gy := 96 + (i * 23) % 50
		ci.draw_rect(Rect2(gx, gy, 2, 1), Color("4a3a24"))
		ci.draw_rect(Rect2(gx + 1, gy - 1, 1, 1), Color("3a5a2a"))
