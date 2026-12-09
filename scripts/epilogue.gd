class_name Epilogue
extends Node2D
## Final do jogo: imagem do casarão ao fundo, no escuro, com a polícia em volta, enquanto
## um texto conta o que acontece com o protagonista. Há 3 finais, conforme o Lampião
## (vivo se sobrou capanga; morto se o jogador matou todos) e a sua escolha na cena do casal:
##   "free"     - Lampião vivo: você sai livre (e recebe carta de quem poupou, se poupou alguém)
##   "bail"     - Lampião morto + poupou alguém: poucos meses preso, fiança paga + carta
##   "sentence" - Lampião morto + não poupou ninguém: cumpre a pena inteira, sem carta

signal finished

var t := 0.0
var pages: Array = []        # {"kind": "narr" | "letter", "text": String}
var idx := 0
var shown := 0.0
var page_t := 0.0
var fade := 1.0
var _sent := false
var auto_advance := false    # usado nos testes

## Identificador do final (também usado na tela de "obrigado por jogar").
static func ending_id() -> String:
	if Game.guards_alive > 0:
		return "free"
	if Game.choice == "boy" or Game.choice == "girl":
		return "bail"
	return "sentence"

static func ending_title() -> String:
	match ending_id():
		"free":
			return "FINAL: LIVRE"
		"bail":
			return "FINAL: A FIANÇA"
	return "FINAL: A PENA"

func _ready() -> void:
	_build_pages()
	var tw := create_tween()
	tw.tween_property(self, "fade", 0.0, 1.2)

func _n(text: String) -> void:
	pages.append({"kind": "narr", "text": text})

func _l(text: String) -> void:
	pages.append({"kind": "letter", "text": text})

func _build_pages() -> void:
	var ch := Game.choice
	var spared := "O RAPAZ" if ch == "boy" else "A MOÇA"
	if ending_id() == "free":
		_n("A POLÍCIA CHEGOU AO CASARÃO NA MADRUGADA. O LAMPIÃO FOI ALGEMADO, E OS CAPANGAS QUE SOBRARAM TAMBÉM FORAM PRESOS.")
		_n("VOCÊ CONTOU TUDO O QUE ACONTECEU NAQUELA NOITE. OS POLICIAIS ENTENDERAM QUE VOCÊ ERA UMA VÍTIMA, E NÃO O CULPADO.")
		_n("VOCÊ FOI LIBERTADO E SAIU LIVRE, SEM NENHUMA ACUSAÇÃO.")
		if ch == "boy":
			_n("ALGUNS DIAS DEPOIS, UMA CARTA CHEGOU ATÉ VOCÊ...")
			_l("QUERIDO AMIGO,\nEU QUERIA MUITO QUE ELA TIVESSE SIDO SALVA NO MEU LUGAR. NÃO PASSA UM DIA SEM QUE EU PENSE NELA.")
			_l("MAS EU TENHO QUE AGRADECER: VOCÊ EVITOU QUE MAIS PESSOAS COMO A MINHA NAMORADA TIVESSEM O MESMO FIM. QUE DEUS TE ACOMPANHE.\n- O RAPAZ QUE VOCÊ POUPOU")
		elif ch == "girl":
			_n("ALGUNS DIAS DEPOIS, UMA CARTA CHEGOU ATÉ VOCÊ...")
			_l("QUERIDO AMIGO,\nEU QUERIA MUITO QUE ELE TIVESSE SIDO SALVO NO MEU LUGAR. NÃO PASSA UM DIA SEM QUE EU PENSE NELE.")
			_l("MAS EU TENHO QUE AGRADECER: VOCÊ EVITOU QUE MAIS PESSOAS COMO O MEU NAMORADO TIVESSEM O MESMO FIM. QUE DEUS TE ACOMPANHE.\n- A MOÇA QUE VOCÊ POUPOU")
	else:
		_n("A POLÍCIA CHEGOU E ENCONTROU O LAMPIÃO MORTO. NO LOCAL SÓ HAVIA VOCÊ, COM A ARMA NA MÃO.")
		_n("APESAR DE TUDO, VOCÊ FOI PRESO.")
		if ch == "boy":
			_n("%s QUE VOCÊ POUPOU ERA DE FAMÍLIA RICA. ELE PAGOU A SUA FIANÇA, E VOCÊ FICOU PRESO SÓ ALGUNS MESES." % spared)
			_n("UMA CARTA VEIO JUNTO COM A SUA LIBERTAÇÃO...")
			_l("QUERIDO AMIGO,\nEU QUERIA MUITO QUE ELA TIVESSE SIDO SALVA NO MEU LUGAR. NÃO PASSA UM DIA SEM QUE EU PENSE NELA.")
			_l("A MINHA FAMÍLIA TEM DINHEIRO, ENTÃO PAGUEI A SUA FIANÇA. É O MÍNIMO. VOCÊ ACABOU COM O LAMPIÃO E EVITOU QUE MAIS PESSOAS COMO A MINHA NAMORADA TIVESSEM O MESMO FIM.\n- O RAPAZ QUE VOCÊ POUPOU")
		elif ch == "girl":
			_n("A MOÇA QUE VOCÊ POUPOU CONVENCEU OS PAIS DO RAPAZ A PAGAREM A SUA FIANÇA, EM GRATIDÃO POR VOCÊ TER ACABADO COM O LAMPIÃO. VOCÊ FICOU PRESO SÓ ALGUNS MESES.")
			_n("UMA CARTA VEIO JUNTO COM A SUA LIBERTAÇÃO...")
			_l("QUERIDO AMIGO,\nEU QUERIA MUITO QUE ELE TIVESSE SIDO SALVO NO MEU LUGAR. NÃO PASSA UM DIA SEM QUE EU PENSE NELE.")
			_l("CONVENCI OS PAIS DELE A PAGAREM A SUA FIANÇA, EM GRATIDÃO POR VOCÊ TER ACABADO COM O LAMPIÃO. VOCÊ EVITOU QUE MAIS PESSOAS COMO O MEU NAMORADO TIVESSEM O MESMO FIM.\n- A MOÇA QUE VOCÊ POUPOU")
		else:
			_n("NINGUÉM PAGOU A SUA FIANÇA, E NENHUMA CARTA CHEGOU. VOCÊ CUMPRIU A PENA INTEIRA, SOZINHO.")
	_n("ASSIM TERMINARAM AS NOITES CABULOSAS DO CASARÃO.")

func _wrap(text: String, maxc: int) -> String:
	var out := ""
	for para in text.split("\n"):
		var line := ""
		for w in para.split(" "):
			if line.length() + w.length() + (1 if line != "" else 0) > maxc:
				out += line + "\n"
				line = w
			else:
				line = w if line == "" else line + " " + w
		out += line + "\n"
	return out.strip_edges(false, true)

func _process(delta: float) -> void:
	t += delta
	page_t += delta
	shown += delta * 40.0
	queue_redraw()
	if idx >= pages.size() or _sent:
		return
	var text: String = _wrap(pages[idx]["text"], 46 if pages[idx]["kind"] == "letter" else 50)
	var go := auto_advance or Input.is_action_just_pressed("confirm")
	if go and page_t > 0.25:
		if shown < float(text.length()) and not auto_advance:
			shown = float(text.length())
			page_t = 0.0
		else:
			idx += 1
			shown = 0.0
			page_t = 0.0
			Game.sfx("blip")
			if idx >= pages.size():
				_sent = true
				finished.emit()

# ------------------------------------------------------------------ desenho
func _panel(r: Rect2) -> void:
	draw_rect(r, Color("e8e0c8"))
	draw_rect(r.grow(-1), Color("17112e"))
	draw_rect(r.grow(-2), Color("3a2f6e"))
	draw_rect(r.grow(-3), Color("17112e"))

func _scene() -> void:
	draw_rect(Rect2(0, 0, 240, 160), Color("04060c"))
	for i in range(30):
		draw_rect(Rect2((i * 71) % 240, (i * 37) % 70, 1, 1), Color(1, 1, 0.9, 0.35 + 0.2 * sin(t + i)))
	draw_circle(Vector2(206, 22), 9.0, Color("cfcbb0"))
	# o casarão ao fundo (silhueta escura); a cena inteira sobe 30 px para a polícia ficar acima da caixa de texto
	draw_set_transform(Vector2(0, -30), 0.0, Vector2.ONE)
	var c := Color("15102a")
	draw_rect(Rect2(70, 70, 100, 40), c)
	draw_colored_polygon(PackedVector2Array([Vector2(64, 70), Vector2(120, 48), Vector2(176, 70)]), c)
	draw_rect(Rect2(58, 60, 18, 50), Color("1a1430"))
	draw_colored_polygon(PackedVector2Array([Vector2(54, 60), Vector2(67, 42), Vector2(80, 60)]), Color("1a1430"))
	draw_rect(Rect2(164, 60, 18, 50), Color("1a1430"))
	draw_colored_polygon(PackedVector2Array([Vector2(160, 60), Vector2(173, 42), Vector2(186, 60)]), Color("1a1430"))
	for w in [Vector2(80, 80), Vector2(100, 80), Vector2(136, 80), Vector2(152, 80), Vector2(116, 64)]:
		var lit := int(w.x) == 100 and sin(t * 2.0) > -0.3
		draw_rect(Rect2(w.x, w.y, 7, 9), Color("c08a30") if lit else Color("2a2040"))
	draw_rect(Rect2(0, 108, 240, 100), Color("0c0916"))
	# luzes da polícia piscando (vermelho e azul)
	var red_on := int(t * 4.0) % 2 == 0
	var cars := [Vector2(34, 120), Vector2(200, 122), Vector2(118, 134)]
	for i in range(cars.size()):
		var p: Vector2 = cars[i]
		draw_rect(Rect2(p.x - 15, p.y - 8, 30, 8), Color("151a2e"))
		draw_rect(Rect2(p.x - 9, p.y - 13, 18, 6), Color("1c2340"))
		draw_rect(Rect2(p.x - 15, p.y - 1, 30, 2), Color(0, 0, 0, 0.5))
		draw_circle(Vector2(p.x - 9, p.y + 1), 3.0, Color("0a0a10"))
		draw_circle(Vector2(p.x + 9, p.y + 1), 3.0, Color("0a0a10"))
		var on_red := red_on if i % 2 == 0 else not red_on
		draw_rect(Rect2(p.x - 6, p.y - 15, 6, 2), Color("ff3030") if on_red else Color("501010"))
		draw_rect(Rect2(p.x, p.y - 15, 6, 2), Color("3070ff") if not on_red else Color("102050"))
		draw_circle(Vector2(p.x - 3, p.y - 14), 14.0, Color(1.0, 0.15, 0.15, 0.12) if on_red else Color(0.15, 0.3, 1.0, 0.12))
	# policiais em volta, com lanternas
	var cops := [Vector2(60, 126), Vector2(86, 120), Vector2(150, 122), Vector2(176, 128), Vector2(18, 134), Vector2(220, 134)]
	for i in range(cops.size()):
		var q: Vector2 = cops[i]
		draw_colored_polygon(PackedVector2Array([q + Vector2(2, -9), q + Vector2(46 if i % 2 == 0 else -46, -22), q + Vector2(46 if i % 2 == 0 else -46, -2)]), Color(1, 1, 0.8, 0.07))
		draw_set_transform(q + Vector2(0, -30), 0.0, Vector2.ONE)
		Art.policial(self, 3 if i % 2 == 0 else 2, false, 0)
		draw_set_transform(Vector2(0, -30), 0.0, Vector2.ONE)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# escuro por cima (a cena é noturna); as luzes da sirene já foram desenhadas antes
	draw_rect(Rect2(0, 0, 240, 160), Color(0, 0, 0, 0.18))
	draw_rect(Rect2(0, 0, 240, 160), Color(1.0, 0.1, 0.1, 0.06) if red_on else Color(0.1, 0.3, 1.0, 0.06))

func _draw() -> void:
	_scene()
	if idx < pages.size():
		var pg: Dictionary = pages[idx]
		if pg["kind"] == "letter":
			draw_rect(Rect2(0, 0, 240, 160), Color(0, 0, 0, 0.55))
			draw_rect(Rect2(14, 12, 212, 112), Color("8a6a3a"))
			draw_rect(Rect2(16, 14, 208, 108), Color("e6d8b4"))
			draw_rect(Rect2(16, 14, 208, 2), Color("f2e8cc"))
			PixelFont.draw(self, "CARTA", Vector2(24, 19), Color("6a4a2a"), 1, false)
			var text := _wrap(pg["text"], 46).substr(0, int(shown))
			var lines := text.split("\n")
			for i in range(lines.size()):
				PixelFont.draw(self, lines[i], Vector2(24, 32 + i * 9), Color("2a1a10"), 1, false)
		else:
			_panel(Rect2(6, 108, 228, 46))
			var txt := _wrap(pg["text"], 50).substr(0, int(shown))
			var ls := txt.split("\n")
			for i in range(ls.size()):
				PixelFont.draw(self, ls[i], Vector2(12, 115 + i * 9), Color("f0e8d0"), 1, false)
		if shown >= float(pg["text"].length()) and int(t * 3.0) % 2 == 0:
			PixelFont.draw(self, "ENTER >", Vector2(190, 144 if pg["kind"] == "narr" else 112), Color("f6d35a"), 1, false)
	if fade > 0.0:
		draw_rect(Rect2(0, 0, 240, 160), Color(0, 0, 0, fade))
