extends SceneTree
## Ferramenta de desenvolvimento: gera as SPRITESHEETS (PNG) dos personagens a partir do desenho
## por código (scripts/art.gd). Rode uma vez (ou quando mudar o visual dos personagens):
##
##   godot --headless --path . -s tools/bake_sprites.gd
##
## Saída: assets/sprites/player.png, capanga.png e lampiao.png
## Layout: células de 32x40 px, com os pés em (16, 34).
##   Colunas: para cada variante, 4 quadros (idle usa 1, walk usa 4, run usa 2).
##   Linhas: 12 = 4 direções (baixo, cima, esquerda, direita) x 3 animações (idle, walk, run).

const CELL_W := 32
const CELL_H := 40
const FEET := Vector2i(16, 34)
# [moving, step] de cada quadro, por animação: idle, walk, run
const FRAMES := [
	[[false, 0]],
	[[true, 0], [false, 0], [true, 1], [false, 0]],
	[[true, 0], [true, 1]],
]

## "Tela" que desenha retângulos dentro de uma Image (imita o draw_rect do CanvasItem).
class ImageCanvas:
	var img: Image
	var org := Vector2i.ZERO

	func draw_rect(r: Rect2, c: Color, _filled: bool = true) -> void:
		var x0 := org.x + roundi(r.position.x)
		var y0 := org.y + roundi(r.position.y)
		for yy in range(y0, y0 + roundi(r.size.y)):
			for xx in range(x0, x0 + roundi(r.size.x)):
				if xx < 0 or yy < 0 or xx >= img.get_width() or yy >= img.get_height():
					continue
				if c.a >= 0.999:
					img.set_pixel(xx, yy, c)
				else:
					var o := img.get_pixel(xx, yy)
					var a := c.a + o.a * (1.0 - c.a)
					var col := Color(
						(c.r * c.a + o.r * o.a * (1.0 - c.a)) / maxf(a, 0.0001),
						(c.g * c.a + o.g * o.a * (1.0 - c.a)) / maxf(a, 0.0001),
						(c.b * c.a + o.b * o.a * (1.0 - c.a)) / maxf(a, 0.0001), a)
					img.set_pixel(xx, yy, col)

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/sprites"))
	var lens_n := Color("1b1020")
	var lens_a := Color("ff9f43")
	var lens_c := Color("ff3b3b")
	# --- protagonista: sem arma / com arma
	_bake("player", [
		func(cv, d, m, s): Art.player(cv, d, m, s, false),
		func(cv, d, m, s): Art.player(cv, d, m, s, true),
	])
	# --- capanga: estilo A (rifle, roupa leve) e B (revólver, gibão grosso) x estados + risada
	_bake("capanga", [
		func(cv, d, m, s): Art.cangaceiro(cv, d, m, s, lens_n, false, 0, false, false, false),
		func(cv, d, m, s): Art.cangaceiro(cv, d, m, s, lens_a, false, 0, false, false, false),
		func(cv, d, m, s): Art.cangaceiro(cv, d, m, s, lens_c, true, 1 if (m and s == 0) else 0, false, false, false),
		func(cv, d, m, s): Art.cangaceiro(cv, d, m, s, lens_n, false, 0, true, true, false),
		func(cv, d, m, s): Art.cangaceiro(cv, d, m, s, lens_a, false, 0, true, true, false),
		func(cv, d, m, s): Art.cangaceiro(cv, d, m, s, lens_c, true, 1 if (m and s == 0) else 0, true, true, false),
		func(cv, d, m, s): Art.cangaceiro(cv, d, m, s, lens_n, false, 0, false, false, true),
	])
	# --- Lampião: normal / rindo
	_bake("lampiao", [
		func(cv, d, m, s): Art.lampiao(cv, d, m, s, false),
		func(cv, d, m, s): Art.lampiao(cv, d, m, s, true),
	])
	print("spritesheets geradas em res://assets/sprites/")
	quit()

func _bake(kind: String, variants: Array) -> void:
	var img := Image.create(variants.size() * 4 * CELL_W, 12 * CELL_H, false, Image.FORMAT_RGBA8)
	var cv := ImageCanvas.new()
	cv.img = img
	for v in range(variants.size()):
		for d in range(4):
			for a in range(3):
				var seq: Array = FRAMES[a]
				for f in range(seq.size()):
					cv.org = Vector2i((v * 4 + f) * CELL_W + FEET.x, (d * 3 + a) * CELL_H + FEET.y)
					variants[v].call(cv, d, seq[f][0], seq[f][1])
	var path := "res://assets/sprites/%s.png" % kind
	img.save_png(path)
	print("  %s: %dx%d (%d variantes)" % [path, img.get_width(), img.get_height(), variants.size()])
