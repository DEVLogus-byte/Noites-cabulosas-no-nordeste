class_name RunnerHud
extends Node2D
## Interface da corrida: progresso até o Lampião, vida, capangas atrás de você e avisos.

var runner

func _process(_delta: float) -> void:
	queue_redraw()

func _panel(r: Rect2) -> void:
	draw_rect(r, Color("e8e0c8"))
	draw_rect(r.grow(-1), Color("17112e"))
	draw_rect(r.grow(-2), Color("3a2f6e"))
	draw_rect(r.grow(-3), Color("17112e"))

func _draw() -> void:
	if runner == null:
		return
	var R = runner
	if R.flash_t > 0.0:
		draw_rect(Rect2(0, 0, 240, 160), Color(1.0, 0.0, 0.0, 0.35 * R.flash_t / 0.3))
	# barra superior: objetivo e progresso
	draw_rect(Rect2(0, 0, 240, 11), Color(0, 0, 0, 0.62))
	PixelFont.draw(self, "ALCANCE O LAMPIÃO!", Vector2(4, 3), Color("e8e0c8"))
	var prog := clampf(1.0 - (R.lamp_gap - Runner.FINISH_GAP) / (Runner.START_GAP - Runner.FINISH_GAP), 0.0, 1.0)
	draw_rect(Rect2(122, 3, 64, 5), Color("2a1018"))
	draw_rect(Rect2(123, 4, 62.0 * prog, 3), Color("d8a43a"))
	PixelFont.draw(self, "VOCÊ", Vector2(98, 3), Color("7fd1ff"))
	PixelFont.draw(self, "LAMP.", Vector2(190, 3), Color("ff4a4a"))
	# vida
	PixelFont.draw(self, "VIDA", Vector2(4, 149), Color("e8e0c8"))
	for i in range(3):
		var x := 24 + i * 15
		draw_rect(Rect2(x, 147, 13, 8), Color("e8e0c8"))
		draw_rect(Rect2(x + 1, 148, 11, 6), Color("2a1018"))
		if R.hp - i > 0.0:
			draw_rect(Rect2(x + 1, 148, 11, 6), Color("d83a4a"))
	# capangas atrás
	if R.chasers > 0:
		PixelFont.draw(self, "CAPANGAS: %d" % R.chasers, Vector2(150, 138), Color("ff9f43"))
		var d := clampf((R.chase_gap - 8.0) / 44.0, 0.0, 1.0)
		draw_rect(Rect2(150, 147, 60, 6), Color("2a1018"))
		draw_rect(Rect2(151, 148, 58.0 * d, 4), Color("7fd1ff") if d > 0.3 else Color("ff4a4a"))
	if R.msg_t > 0.0 and R.msg != "":
		var w := PixelFont.width(R.msg) + 12
		_panel(Rect2(120 - w / 2.0, 15, w, 14))
		PixelFont.center(self, R.msg, 120, 20, Color("f0e8d0"), 1, false)
	if R.card_t > 0.0:
		var fa := clampf(R.card_t / 0.7, 0.0, 1.0)
		draw_rect(Rect2(0, 56, 240, 44), Color(0, 0, 0, 0.78 * fa))
		PixelFont.center(self, "ANDAR 5", 120, 62, Color(0.9, 0.3, 0.35, fa), 3)
		PixelFont.center(self, "A FLORESTA", 120, 84, Color(0.9, 0.85, 0.72, fa), 2)
	if R.phase == "lost" and R.phase_t > 0.4:
		var ca := clampf((R.phase_t - 0.4) / 0.5, 0.0, 1.0)
		draw_rect(Rect2(0, 0, 240, 160), Color(0.25, 0, 0, 0.55 * ca))
		PixelFont.center(self, "LASCOU-SE!", 120, 62, Color(1.0, 0.3, 0.3, ca), 3)
