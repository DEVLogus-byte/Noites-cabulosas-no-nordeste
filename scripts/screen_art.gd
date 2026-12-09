class_name ScreenArt
extends RefCounted
## Arte de fundo das telas de menu (título, vitória, derrota), desenhada por código.

static func make_stars() -> Array[Vector3]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var out: Array[Vector3] = []
	for i in range(40):
		out.append(Vector3(rng.randf_range(0.0, 240.0), rng.randf_range(0.0, 90.0), rng.randf_range(0.0, TAU)))
	return out

static func title_bg(ci: CanvasItem, t: float, stars: Array[Vector3], moon_glow: float) -> void:
	ci.draw_rect(Rect2(0, 0, 240, 160), Color("0b0716"))
	for s in stars:
		var a := 0.35 + 0.35 * sin(t * 2.0 + s.z)
		ci.draw_rect(Rect2(floorf(s.x), floorf(s.y), 1, 1), Color(1, 1, 0.9, a))
	ci.draw_circle(Vector2(210, 46), 22.0 + moon_glow * 3.0, Color(0.9, 0.9, 0.7, 0.05 + 0.05 * moon_glow))
	ci.draw_circle(Vector2(210, 46), 15.0, Color("e9e5c6"))
	ci.draw_circle(Vector2(205, 42), 3.0, Color("cdc7a4"))
	ci.draw_circle(Vector2(215, 51), 2.0, Color("cdc7a4"))
	var c := Color("120d1c")
	var c2 := Color("1a1429")
	ci.draw_rect(Rect2(52, 84, 136, 54), c)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(46, 84), Vector2(120, 56), Vector2(194, 84)]), c)
	ci.draw_rect(Rect2(36, 72, 22, 66), c2)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(32, 72), Vector2(47, 48), Vector2(62, 72)]), c2)
	ci.draw_rect(Rect2(182, 72, 22, 66), c2)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(178, 72), Vector2(193, 48), Vector2(208, 72)]), c2)
	var wins := [Vector2(43, 80), Vector2(189, 80), Vector2(66, 96), Vector2(86, 96), Vector2(144, 96),
		Vector2(164, 96), Vector2(66, 118), Vector2(164, 118), Vector2(116, 70)]
	for i in range(wins.size()):
		var on := sin(t * 1.3 + i * 2.1) > -0.55
		var col := Color("f2b84b") if on else Color("3a2a20")
		var w: Vector2 = wins[i]
		ci.draw_rect(Rect2(w.x, w.y, 8, 10), col)
		ci.draw_rect(Rect2(w.x + 3, w.y, 1, 10), c)
	ci.draw_rect(Rect2(112, 112, 16, 26), Color("2a180e"))
	ci.draw_rect(Rect2(114, 114, 12, 24), Color("e8a33d") if sin(t * 3.0) > -0.9 else Color("a0702a"))
	ci.draw_rect(Rect2(0, 136, 240, 24), Color("08050e"))
	for x in range(0, 240, 8):
		ci.draw_rect(Rect2(x, 128, 1, 10), Color("0d0916"))
	ci.draw_rect(Rect2(0, 130, 240, 1), Color("0d0916"))
	ci.draw_rect(Rect2(fposmod(t * 8.0, 300.0) - 60.0, 124, 80, 6), Color(0.6, 0.6, 0.75, 0.07))
	ci.draw_rect(Rect2(fposmod(t * 5.0 + 150.0, 300.0) - 60.0, 118, 60, 5), Color(0.6, 0.6, 0.75, 0.06))

## Fundo escuro com olhos vermelhos piscando (vitória e derrota).
static func eyes_bg(ci: CanvasItem, t: float, base: Color, eye: Color) -> void:
	ci.draw_rect(Rect2(0, 0, 240, 160), base)
	var eyes := [Vector2(30, 30), Vector2(200, 50), Vector2(60, 120), Vector2(170, 125),
		Vector2(28, 144), Vector2(215, 100), Vector2(20, 80)]
	for i in range(eyes.size()):
		if sin(t * 0.8 + i * 1.7) > -0.2:
			var p: Vector2 = eyes[i]
			ci.draw_rect(Rect2(p.x, p.y, 3, 2), eye)
			ci.draw_rect(Rect2(p.x + 6, p.y, 3, 2), eye)

static func panel(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("e8e0c8"))
	ci.draw_rect(r.grow(-1), Color("17112e"))
	ci.draw_rect(r.grow(-2), Color("3a2f6e"))
	ci.draw_rect(r.grow(-3), Color("17112e"))
