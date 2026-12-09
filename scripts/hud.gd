class_name Hud
extends Node2D
## Interface: objetivo, vida, dicas, mensagens, cartão da fase, leitura de cartas e tela de "pego".

var level

func _process(_delta: float) -> void:
	queue_redraw()

func _panel(r: Rect2) -> void:
	draw_rect(r, Color("e8e0c8"))
	draw_rect(r.grow(-1), Color("17112e"))
	draw_rect(r.grow(-2), Color("3a2f6e"))
	draw_rect(r.grow(-3), Color("17112e"))

func _draw() -> void:
	if level == null:
		return
	var L = level
	var combat: bool = L.data.combat

	# borda vermelha pulsante quando algum capanga te persegue
	if L.chasers > 0 and L.is_playing():
		var a := 0.16 + 0.12 * sin(L.time * 12.0)
		draw_rect(Rect2(2, 2, 236, 156), Color(1.0, 0.1, 0.1, a), false, 4.0)
	if L.flash_t > 0.0:
		draw_rect(Rect2(0, 0, 240, 160), Color(1.0, 0.0, 0.0, 0.4 * L.flash_t / 0.3))

	# barra de objetivo
	draw_rect(Rect2(0, 0, 240, 11), Color(0, 0, 0, 0.62))
	PixelFont.draw(self, L.objective(), Vector2(4, 3), Color("e8e0c8"))
	if L.has_key and L.data.key.x >= 0:
		Overlay.draw_key(self, Vector2(226, 9))
	if L.player.hiding:
		PixelFont.draw(self, "ESCONDIDO", Vector2(150, 3), Color("7fd1ff"))
	elif L.alarm_t > 0.0 and int(L.time * 4.0) % 2 == 0:
		PixelFont.draw(self, "ALERTA!", Vector2(190, 3), Color("ff4a4a"))

	# barra de vida: 3 segmentos (um tiro = 1 segmento; comida = meio segmento)
	if combat:
		PixelFont.draw(self, "VIDA", Vector2(4, 149), Color("e8e0c8"))
		for i in range(3):
			var x := 24 + i * 15
			draw_rect(Rect2(x, 147, 13, 8), Color("e8e0c8"))
			draw_rect(Rect2(x + 1, 148, 11, 6), Color("2a1018"))
			var fill := clampf(L.player.hp - i, 0.0, 1.0)
			if fill > 0.0:
				var col := Color("d83a4a")
				if L.player.hp <= 1.0 and int(L.time * 6.0) % 2 == 0:
					col = Color("ff9a9a")
				draw_rect(Rect2(x + 1, 148, 11.0 * fill, 6), col)
		if L.player.has_gun:
			PixelFont.draw(self, "J: ATIRAR", Vector2(198, 149), Color("f6d35a"))

	# estrangulando: barra de progresso
	if L.strangle_target != null:
		var sw := 84.0
		_panel(Rect2(120 - sw / 2.0 - 5, 116, sw + 10, 24))
		PixelFont.center(self, "ESTRANGULANDO... SEGURE E", 120, 121, Color("f0e8d0"), 1, false)
		draw_rect(Rect2(120 - sw / 2.0, 130, sw, 6), Color("2a1018"))
		draw_rect(Rect2(120 - sw / 2.0, 130, sw * clampf(L.strangle_t / L.strangle_time, 0.0, 1.0), 6), Color("d83a4a"))

	# dica de interação
	if L.prompt != "" and L.is_playing():
		var w := PixelFont.width(L.prompt) + 10
		var py := 134 if combat else 147
		_panel(Rect2(120 - w / 2.0, py, w, 11))
		PixelFont.center(self, L.prompt, 120, py + 3, Color("f0e8d0"), 1, false)

	# caixa de mensagem
	if L.msg_t > 0.0 and L.msg != "" and not L.is_reading():
		var lines: PackedStringArray = L.msg.split("\n")
		var width := 0
		for ln in lines:
			width = maxi(width, PixelFont.width(ln))
		var rr := Rect2(120 - (width + 12) / 2.0, 15, width + 12, lines.size() * 8 + 6)
		_panel(rr)
		for i in range(lines.size()):
			PixelFont.center(self, lines[i], 120, 19 + i * 8, Color("f0e8d0"), 1, false)

	# cartão de início de fase
	if L.card_t > 0.0:
		var fa := clampf(L.card_t / 0.7, 0.0, 1.0)
		draw_rect(Rect2(0, 56, 240, 44), Color(0, 0, 0, 0.78 * fa))
		PixelFont.center(self, L.data.card_title, 120, 62, Color(0.9, 0.3, 0.35, fa), 3)
		PixelFont.center(self, L.data.card_sub, 120, 84, Color(0.9, 0.85, 0.72, fa), 2)

	# leitura (carta do prisioneiro)
	if L.is_reading():
		var page: String = L.read_pages[L.read_idx]
		var ls := page.split("\n")
		var h := ls.size() * 8 + 22
		var r := Rect2(14, 80 - h / 2.0, 212, h)
		_panel(r)
		for i in range(ls.size()):
			PixelFont.draw(self, ls[i], Vector2(20, r.position.y + 7 + i * 8), Color("f0e8d0"), 1, false)
		PixelFont.draw(self, "%d/%d" % [L.read_idx + 1, L.read_pages.size()], Vector2(20, r.end.y - 10), Color("8c84a8"), 1, false)
		if int(L.time * 3.0) % 2 == 0:
			PixelFont.draw(self, "ENTER >", Vector2(r.end.x - 38, r.end.y - 10), Color("f6d35a"), 1, false)

	# pego!
	if L.is_caught() and L.caught_t > 0.6:
		var ca := clampf((L.caught_t - 0.6) / 0.6, 0.0, 1.0)
		draw_rect(Rect2(0, 0, 240, 160), Color(0.25, 0, 0, 0.55 * ca))
		PixelFont.center(self, "LASCOU-SE!", 120, 58, Color(1.0, 0.3, 0.3, ca), 3)
		var sub := "OS CABRAS DO LAMPIÃO TE PEGARAM!"
		if combat:
			sub = "VOCÊ NÃO AGUENTOU OS TIROS!"
		PixelFont.center(self, sub, 120, 80, Color(0.95, 0.85, 0.7, ca), 1)
		if L.caught_t > 1.3 and int(L.caught_t * 2.0) % 2 == 0:
			PixelFont.center(self, "ENTER: CONTINUAR", 120, 100, Color("f0e8d0"), 1)
