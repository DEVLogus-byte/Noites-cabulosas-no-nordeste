class_name Cutscene
extends Node2D
## Cutscenes em pixel art (personagens ampliados 2x).
##   "trap": Lampião e dois capangas emboscam o jogador atrás do portão do porão.
##   "cell": o jogador acorda numa cela; Lampião faz o "jogo" do casal e a escolha.
## Termina emitindo `finished`. A escolha fica em Game.choice ("boy", "girl" ou "none").
## (As mortes acontecem fora da tela: só som, tela preta e texto.)

signal finished

var kind := "trap"
var auto_confirm := false       # usado nos testes automáticos
var auto_choice := -1
var t := 0.0
var dark := 1.0
var flash := 0.0
var shake := 0.0
var caption := ""
var bg := "alcove"
var actors := {}
var floaters: Array = []
var box_who := ""
var box_text := ""
var box_shown := 0.0
var box_vis := false
var box_t := 0.0
var menu: Array = []
var menu_idx := 0
var menu_vis := false
var _confirm := false
var _up := false
var _down := false
var lights := false                             # luzes de sirene (vermelho/azul)
var _flames: Array[AnimatedSprite2D] = []     # AnimatedSprite2D das tochas

func _ready() -> void:
	var ov := CutOverlay.new()
	ov.cs = self
	ov.z_index = 4000
	add_child(ov)
	if kind == "trap" or kind == "cell":
		for x in ([40.0, 210.0] if kind == "trap" else [130.0, 232.0]):
			var fl := Art.make_flame()
			fl.position = Vector2(x, 40)
			add_child(fl)
			_flames.append(fl)
	match kind:
		"trap":
			await _run_trap()
		"cell":
			await _run_cell()
		"meet":
			await _run_meet()
		_:
			await _run_capture()
	finished.emit()

func _process(delta: float) -> void:
	t += delta
	box_t += delta
	flash = maxf(0.0, flash - delta * 2.5)
	shake = maxf(0.0, shake - delta * 4.0)
	_confirm = auto_confirm or Input.is_action_just_pressed("confirm")
	_up = Input.is_action_just_pressed("move_up")
	_down = Input.is_action_just_pressed("move_down")
	if box_vis:
		box_shown += delta * 45.0
	for id in actors:
		_move_actor(actors[id], delta)
	for f in floaters:
		f["t"] += delta
	floaters = floaters.filter(func(f): return f["t"] < 1.2)
	_sync_sprites()
	for fl in _flames:
		fl.modulate.a = 1.0 - dark
	queue_redraw()

# ------------------------------------------------------------------ atores
## Personagens com spritesheet (AnimatedSprite2D); os demais ainda são desenhados por código.
const SPRITE_KINDS := {"player": "player", "lampiao": "lampiao", "cap": "capanga"}

func add_actor(id: String, k: String, p: Vector2, d: int = 0, pose: String = "stand") -> void:
	actors[id] = {"k": k, "pos": p, "dir": d, "pose": pose, "vis": true, "moving": false,
		"target": p, "speed": 30.0, "anim": randf() * 5.0, "laugh": false}
	if SPRITE_KINDS.has(k):
		var s := CharSprite.new()
		s.setup(SPRITE_KINDS[k])
		s.scale = Vector2(2, 2)
		add_child(s)
		actors[id]["spr"] = s

## Atualiza posição, profundidade e animação (idle/walk) do sprite de cada ator.
func _sync_sprites() -> void:
	for id in actors:
		var a: Dictionary = actors[id]
		if not a.has("spr"):
			continue
		var s: CharSprite = a["spr"]
		var show: bool = a["vis"] and a["pose"] != "lie"
		s.visible = show
		if not show:
			continue
		var p: Vector2 = a["pos"]
		var fallen: bool = a["pose"] == "fallen"
		s.z_index = int(p.y)
		s.rotation = PI / 2.0 if fallen else 0.0
		s.position = p.round() + (Vector2(0, -2) if fallen else Vector2.ZERO)
		var variant := 0
		match a["k"]:
			"player":
				variant = 1 if a.get("gun", false) else 0
			"lampiao":
				variant = 1 if a["laugh"] else 0
			"cap":
				variant = 6 if a["laugh"] else 0
		s.play_anim(variant, "walk" if a["moving"] else "idle", a["dir"])

func _move_actor(a: Dictionary, delta: float) -> void:
	a["anim"] += delta
	if not a["moving"]:
		return
	var to: Vector2 = a["target"] - a["pos"]
	var step: float = a["speed"] * delta
	if to.length() <= step:
		a["pos"] = a["target"]
		a["moving"] = false
	else:
		a["pos"] += to.normalized() * step
		if absf(to.x) > 0.5:
			a["dir"] = 3 if to.x > 0.0 else 2

func walk(id: String, to: Vector2, speed: float = 34.0, wait_done: bool = true) -> void:
	var a: Dictionary = actors[id]
	a["target"] = to
	a["speed"] = speed
	a["moving"] = true
	if wait_done:
		while a["moving"]:
			await get_tree().process_frame

func wait_idle() -> void:
	while true:
		var any := false
		for id in actors:
			if actors[id]["moving"]:
				any = true
		if not any:
			return
		await get_tree().process_frame

func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func fade_to(v: float, sec: float) -> void:
	var tw := create_tween()
	tw.tween_property(self, "dark", v, sec)
	await tw.finished

# ---------------------------------------------------------------- diálogo
func _wrap(text: String, maxc: int) -> String:
	var out := ""
	var line := ""
	for w in text.split(" "):
		if line.length() + w.length() + (1 if line != "" else 0) > maxc:
			out += line + "\n"
			line = w
		else:
			line = w if line == "" else line + " " + w
	return out + line

func say(who: String, text: String) -> void:
	box_who = who
	box_text = _wrap(text, 50)
	box_shown = 0.0
	box_t = 0.0
	box_vis = true
	var total := float(box_text.length())
	while true:
		await get_tree().process_frame
		if _confirm and box_t > 0.2:
			if box_shown < total:
				box_shown = total
				box_t = 0.0
			else:
				break
	box_vis = false

func choose(opts: Array) -> int:
	menu = opts
	menu_idx = 0
	menu_vis = true
	box_t = 0.0
	var result := -1
	while result < 0:
		await get_tree().process_frame
		if auto_choice >= 0:
			result = auto_choice
		elif _up:
			menu_idx = (menu_idx + opts.size() - 1) % opts.size()
			Game.sfx("blip")
		elif _down:
			menu_idx = (menu_idx + 1) % opts.size()
			Game.sfx("blip")
		elif _confirm and box_t > 0.3:
			result = menu_idx
	menu_vis = false
	Game.sfx("blip")
	return result

func laugh_all(ids: Array, on: bool) -> void:
	for id in ids:
		if actors.has(id):
			actors[id]["laugh"] = on

func _floater_loop(ids: Array, seconds: float) -> void:
	var e := 0.0
	while e < seconds:
		for id in ids:
			if actors.has(id):
				floaters.append({"text": "HA HA HA!", "pos": actors[id]["pos"] + Vector2(randf_range(-12, 8), -62), "t": 0.0})
		await wait(0.55)
		e += 0.55

# ================================================================= roteiros
func _run_trap() -> void:
	bg = "alcove"
	dark = 1.0
	add_actor("p", "player", Vector2(-20, 92), 3)
	await fade_to(0.0, 0.6)
	await walk("p", Vector2(70, 92), 30.0)
	await wait(0.4)
	add_actor("l", "lampiao", Vector2(280, 92), 2)
	Game.sfx("alert")
	await walk("l", Vector2(172, 92), 28.0)
	await say("LAMPIÃO", "BOA NOITE, MEU CABRA... PENSOU QUE ERA ASSIM TÃO FÁCIL SAIR DO MEU CASARÃO?")
	await say("LAMPIÃO", "ESSA PORTA ERA SÓ ISCA. EU TÔ DE OLHO EM TU DESDE QUE PISOU NO MEU PORÃO.")
	await say("LAMPIÃO", "AGARREM ELE, RAPAZES!")
	add_actor("c1", "cap", Vector2(-20, 100), 3)
	add_actor("c2", "cap", Vector2(270, 104), 2)
	walk("c1", Vector2(46, 98), 75.0, false)
	walk("c2", Vector2(108, 100), 75.0, false)
	await wait_idle()
	Game.sfx("catch")
	flash = 1.0
	shake = 3.0
	await wait(0.6)
	await fade_to(1.0, 0.5)
	caption = "..."
	await wait(1.4)

func _run_cell() -> void:
	bg = "cell"
	dark = 1.0
	add_actor("p", "player", Vector2(50, 94), 3, "lie")
	add_actor("l", "lampiao", Vector2(192, 92), 2)
	add_actor("c1", "cap", Vector2(166, 104), 2)
	add_actor("c2", "cap", Vector2(218, 104), 2)
	caption = "VOCÊ ACORDA NUMA CELA..."
	await wait(1.8)
	caption = ""
	await fade_to(0.0, 1.0)
	await wait(0.6)
	actors["p"]["pose"] = "stand"
	actors["p"]["pos"] = Vector2(72, 96)
	actors["p"]["dir"] = 3
	Game.sfx("blip")
	await wait(0.5)
	await say("LAMPIÃO", "ACORDOU, CABRA? É ASSIM QUE EU GOSTO: DE OLHO ABERTO.")
	await say("LAMPIÃO", "TU TENTOU FUGIR, NÉ? CORREU PELO PORÃO FEITO RATO... E CAIU NA MINHA ARAPUCA.")
	await say("CAPANGA", "NINGUÉM ENGANA O CAPITÃO, NÃO, SENHOR!")
	await say("LAMPIÃO", "MAS HOJE EU TÔ DE BOM HUMOR. VAMOS BRINCAR UM POUCO...")
	await say("LAMPIÃO", "TRAGAM O CASAL!")
	add_actor("rapaz", "rapaz", Vector2(300, 100), 2, "kneel")
	add_actor("moca", "moca", Vector2(330, 100), 2, "kneel")
	walk("rapaz", Vector2(128, 100), 45.0, false)
	walk("moca", Vector2(148, 100), 45.0, false)
	await wait_idle()
	await say("LAMPIÃO", "ESSE AQUI É O RAPAZ. E ESSA É A MOÇA. UM CASAL BONITO, NÃO ACHA?")
	await say("LAMPIÃO", "SÓ UM DOS DOIS VAI SAIR VIVO DAQUI. E QUEM DECIDE É TU.")
	await say("LAMPIÃO", "SE TU POUPAR O RAPAZ, A MOÇA VAI PRO BREJO. SE POUPAR A MOÇA, É O RAPAZ QUE VAI.")
	laugh_all(["l"], true)
	await say("LAMPIÃO", "E SE TU NÃO ESCOLHER NINGUÉM... ENTÃO OS DOIS VÃO. HA HA HA!")
	laugh_all(["l"], false)
	var c := await choose(["POUPAR O RAPAZ", "POUPAR A MOÇA", "NÃO ESCOLHER NINGUÉM"])
	Game.choice = ["boy", "girl", "none"][c]
	match c:
		0:
			await say("LAMPIÃO", "O RAPAZ! BOA ESCOLHA... PRA ELE. PRA MOÇA, NEM TANTO.")
		1:
			await say("LAMPIÃO", "A MOÇA! O CORAÇÃO MANDA, NÉ? PRO RAPAZ, INFELIZMENTE, NÃO.")
		_:
			await say("LAMPIÃO", "COVARDE! NEM ESCOLHER TU QUIS. ENTÃO FOI TU QUEM DECIDIU: OS DOIS.")
	# a execução acontece fora da tela: só tela preta e som
	await fade_to(1.0, 0.35)
	Game.sfx("shot")
	if c == 2:
		await wait(0.55)
		Game.sfx("shot")
	await wait(1.2)
	if c == 0 or c == 2:
		actors["moca"]["vis"] = false
	if c == 1 or c == 2:
		actors["rapaz"]["vis"] = false
	await fade_to(0.0, 0.6)
	await wait(0.5)
	laugh_all(["l", "c1", "c2"], true)
	Game.sfx("laugh")
	await say("LAMPIÃO", "HA HA HA! DESCANSA AÍ, CABRA. AMANHÃ EU TENHO OUTRO JOGO PRA TU.")
	# saem rindo (o sobrevivente é levado junto)
	for id in ["rapaz", "moca"]:
		if actors[id]["vis"]:
			actors[id]["pose"] = "stand"
			walk(id, Vector2(320, 100), 30.0, false)
	walk("l", Vector2(330, 92), 30.0, false)
	walk("c1", Vector2(310, 104), 32.0, false)
	walk("c2", Vector2(350, 104), 32.0, false)
	_floater_loop(["l", "c1", "c2"], 3.0)
	await wait_idle()
	laugh_all(["l", "c1", "c2"], false)
	await wait(1.0)
	await say("VOCÊ", "EU PRECISO SAIR DESSA CELA...")
	await fade_to(1.0, 0.8)

# ==================================================================== desenho
func _torch(x: float, y: float) -> void:
	draw_rect(Rect2(x - 1, y, 3, 10), Color("4a3a2a"))
	draw_circle(Vector2(x, y - 2), 22.0, Color(1.0, 0.7, 0.3, 0.07))

func _bg() -> void:
	if bg == "outside":
		_bg_outside()
		return
	if bg == "forest":
		_bg_forest()
		return
	var stone := Color("3f485c")
	var stone_d := Color("2f3646")
	draw_rect(Rect2(0, 0, 240, 160), Color("12151b"))
	draw_rect(Rect2(0, 0, 240, 76), stone)
	for y in range(0, 76, 12):
		draw_rect(Rect2(0, y, 240, 1), stone_d)
		var off := 0 if int(y / 12.0) % 2 == 0 else 10
		for x in range(off, 240, 20):
			draw_rect(Rect2(x, y, 1, 12), stone_d)
	draw_rect(Rect2(0, 76, 240, 84), Color("434956"))
	for y in range(84, 160, 14):
		draw_rect(Rect2(0, y, 240, 1), Color("343945"))
	if bg == "alcove":
		_torch(40, 40)
		_torch(210, 40)
		draw_rect(Rect2(0, 20, 14, 56), Color("07070a"))
		draw_rect(Rect2(14, 20, 3, 56), Color("2a2f3a"))
	else:
		draw_rect(Rect2(0, 0, 100, 76), Color("2b3140"))
		draw_rect(Rect2(0, 76, 100, 84), Color("383d4a"))
		draw_rect(Rect2(8, 92, 78, 14), Color("3b2a1c"))        # catre
		draw_rect(Rect2(10, 88, 74, 8), Color("a89060"))
		draw_rect(Rect2(12, 86, 16, 6), Color("e8e0cc"))
		_torch(130, 40)
		_torch(232, 40)

func _bars_fg() -> void:
	# grade entre a cela e o corredor
	for x in range(96, 108, 4):
		draw_rect(Rect2(x, 18, 2, 100), Color("1d2028"))
		draw_rect(Rect2(x, 18, 1, 100), Color("4a5264"))
	for y in [18, 46, 74, 102]:
		draw_rect(Rect2(94, y, 16, 3), Color("2a2f3a"))

func _draw_actor(a: Dictionary) -> void:
	if not a["vis"] or (a.has("spr") and a["pose"] != "lie"):
		return      # estes são AnimatedSprite2D
	var p: Vector2 = a["pos"]
	var rot := PI / 2.0 if a["pose"] == "fallen" else 0.0
	draw_set_transform(p.round() + (Vector2(0, -2) if rot != 0.0 else Vector2.ZERO), rot, Vector2(2, 2))
	var moving: bool = a["moving"]
	var step := int(a["anim"] * 6.0) % 2
	var d: int = a["dir"]
	var lf: bool = a["laugh"]
	match a["k"]:
		"player":
			if a["pose"] == "lie":
				Art.player_lying(self)
			else:
				Art.player(self, d, moving, step, a.get("gun", false))
		"lampiao":
			Art.lampiao(self, d, moving, step if (moving or lf) else 0, lf)
		"cap":
			Art.cangaceiro(self, d, moving, step if (moving or lf) else 0, Color("1b1020"), false, 0, false, false, lf)
		"policial":
			Art.policial(self, d, moving, step if moving else 0)
		"sack":
			Art.sack(self)
		"gun":
			Art.gun_item(self)
		"rapaz":
			Art.captive(self, "rapaz", a["pose"] == "kneel")
		"moca":
			Art.captive(self, "moca", a["pose"] == "kneel")
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _panel(ci, r: Rect2) -> void:
	ci.draw_rect(r, Color("e8e0c8"))
	ci.draw_rect(r.grow(-1), Color("17112e"))
	ci.draw_rect(r.grow(-2), Color("3a2f6e"))
	ci.draw_rect(r.grow(-3), Color("17112e"))

func _draw() -> void:
	var off := Vector2.ZERO
	if shake > 0.05:
		off = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake * 2.0
	draw_set_transform(off.round(), 0.0, Vector2.ONE)
	_bg()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var ids := actors.keys()
	ids.sort_custom(func(a, b): return actors[a]["pos"].y < actors[b]["pos"].y)
	for id in ids:
		_draw_actor(actors[id])
	if bg == "cell":
		_bars_fg()

## Texto, fade, flash e sirenes: desenhados no CutOverlay, por cima dos sprites dos personagens.
func _draw_overlay(ci) -> void:
	for f in floaters:
		var fp: Vector2 = f["pos"]
		PixelFont.draw(ci, f["text"], Vector2(fp.x - 18, fp.y - f["t"] * 10.0), Color("f6d35a"), 1)
	if dark > 0.0:
		ci.draw_rect(Rect2(0, 0, 240, 160), Color(0, 0, 0, dark))
	if flash > 0.0:
		ci.draw_rect(Rect2(0, 0, 240, 160), Color(1, 1, 1, flash))
	if lights:
		ci.draw_rect(Rect2(0, 0, 240, 160), Color(1.0, 0.1, 0.1, 0.18) if int(t * 5.0) % 2 == 0 else Color(0.1, 0.3, 1.0, 0.18))
	if caption != "":
		PixelFont.center(ci, caption, 120, 76, Color("d8d0b8"), 1)
	if box_vis:
		_panel(ci, Rect2(6, 108, 228, 46))
		var tab := Color("c8364b") if box_who == "LAMPIÃO" else (Color("6b4a2a") if box_who == "CAPANGA" else Color("3a78ad"))
		var tw := PixelFont.width(box_who) + 8
		ci.draw_rect(Rect2(10, 102, tw, 10), tab)
		PixelFont.draw(ci, box_who, Vector2(14, 104), Color("ffffff"), 1)
		var lines := box_text.substr(0, int(box_shown)).split("\n")
		for i in range(lines.size()):
			PixelFont.draw(ci, lines[i], Vector2(12, 116 + i * 8), Color("f0e8d0"), 1, false)
		if box_shown >= box_text.length() and int(t * 3.0) % 2 == 0:
			PixelFont.draw(ci, ">", Vector2(224, 146), Color("f6d35a"), 1, false)
	if menu_vis:
		_panel(ci, Rect2(24, 100, 192, 54))
		PixelFont.center(ci, "QUEM VOCÊ QUER POUPAR?", 120, 106, Color("f6d35a"), 1, false)
		for i in range(menu.size()):
			var col := Color("ffffff") if i == menu_idx else Color("8c84a8")
			if i == menu_idx:
				PixelFont.draw(ci, ">", Vector2(36, 119 + i * 10), Color("f6d35a"), 1, false)
			PixelFont.draw(ci, menu[i], Vector2(46, 119 + i * 10), col, 1, false)

# ===================================================== final: encontro e captura
func _bg_outside() -> void:
	ForestLayer.sky(self)
	ForestLayer.hills(self, 240)
	draw_rect(Rect2(0, 48, 74, 50), Color("17101f"))
	draw_colored_polygon(PackedVector2Array([Vector2(-4, 48), Vector2(37, 28), Vector2(78, 48)]), Color("120c1a"))
	for w in [Vector2(10, 58), Vector2(30, 58), Vector2(50, 58), Vector2(20, 76)]:
		draw_rect(Rect2(w.x, w.y, 9, 11), Color("3a2a20") if int(w.x) % 20 == 0 else Color("e0a040"))
	draw_rect(Rect2(0, 84, 240, 76), Color("2a1c14"))
	draw_rect(Rect2(0, 84, 240, 2), Color("1a1410"))
	for x in range(82, 240, 10):
		draw_rect(Rect2(x, 76, 2, 12), Color("1a1410"))
	draw_rect(Rect2(82, 79, 158, 1), Color("1a1410"))
	# carroça de fuga
	draw_rect(Rect2(196, 78, 40, 12), Color("5a3a1e"))
	draw_rect(Rect2(196, 78, 40, 2), Color("7a5230"))
	draw_circle(Vector2(204, 92), 6.0, Color("3a2414"))
	draw_circle(Vector2(228, 92), 6.0, Color("3a2414"))
	draw_circle(Vector2(204, 92), 2.0, Color("7a5230"))
	draw_circle(Vector2(228, 92), 2.0, Color("7a5230"))

func _bg_forest() -> void:
	ForestLayer.sky(self)
	ForestLayer.hills(self, 240)
	ForestLayer.trees(self, 240, 7, 3, 0.8, Color("0d1a1e"), Color("11242a"))
	ForestLayer.trees(self, 240, 4, 11, 1.25, Color("08120f"), Color("0c1c18"))
	ForestLayer.ground(self, 240)
	# o tronco em que o Lampião tropeçou
	draw_rect(Rect2(98, 94, 26, 9), Color("5a3a1e"))
	draw_rect(Rect2(98, 94, 26, 2), Color("7a5230"))
	draw_rect(Rect2(96, 96, 3, 6), Color("c9a46a"))

func _spawn_guards(n: int, from_x: float, to_x: float) -> void:
	for i in range(mini(n, 4)):
		var id := "c%d" % i
		add_actor(id, "cap", Vector2(from_x - i * 26, 96 + (i % 3) * 6), 3)
		walk(id, Vector2(to_x - i * 24, 96 + (i % 3) * 6), 80.0, false)

func _run_meet() -> void:
	bg = "outside"
	dark = 1.0
	var n := Game.guards_alive
	add_actor("sack", "sack", Vector2(206, 100))
	add_actor("l", "lampiao", Vector2(176, 96), 3)
	add_actor("p", "player", Vector2(-20, 102), 3)
	caption = "NO PÁTIO DO CASARÃO..."
	await wait(1.4)
	caption = ""
	await fade_to(0.0, 0.8)
	await say("LAMPIÃO", "ANDEM LOGO COM ESSAS COISAS! A POLÍCIA TÁ A CAMINHO E NÃO PODE ACHAR NADA DISSO AQUI.")
	await say("LAMPIÃO", "O CABRA QUE EU PRENDI NA CELA VAI LEVAR A CULPA POR TUDO. O PLANO É PERFEITO!")
	await walk("p", Vector2(86, 102), 38.0)
	actors["l"]["dir"] = 2
	Game.sfx("alert")
	await wait(0.3)
	await say("LAMPIÃO", "TU?! COMO É QUE TU...? ENTÃO O PLANO DEU ERRADO!")
	if n > 0:
		await say("LAMPIÃO", "NÃO TENHO TEMPO A PERDER! CABRAS, ATRÁS DELE! NÃO DEIXEM ESSE MALDITO ESCAPAR!")
		_spawn_guards(n, -20.0, 66.0)
		await wait_idle()
	else:
		await say("LAMPIÃO", "TU MATOU TODOS OS MEUS CABRAS... MAS PODE ACABAR COM O SERTÃO INTEIRO QUE A MIM TU NÃO MATA!")
	actors["l"]["laugh"] = false
	walk("l", Vector2(310, 96), 100.0, false)
	await say("VOCÊ", "ELE NÃO VAI ESCAPAR!")
	for i in range(mini(n, 4)):
		walk("c%d" % i, Vector2(310, 98 + (i % 3) * 4), 85.0, false)
	walk("p", Vector2(310, 102), 90.0, false)
	await wait(1.2)
	await fade_to(1.0, 0.5)

func _run_capture() -> void:
	bg = "forest"
	dark = 1.0
	var n := Game.guards_alive
	add_actor("l", "lampiao", Vector2(124, 100), 3, "fallen")
	add_actor("gun", "gun", Vector2(204, 104))
	add_actor("p", "player", Vector2(-20, 102), 3)
	await fade_to(0.0, 0.8)
	Game.sfx("thud")
	await walk("p", Vector2(88, 102), 70.0)
	await say("LAMPIÃO", "ARGH! A MINHA ARMA... AQUELE TRONCO MALDITO!")
	await walk("p", Vector2(190, 104), 60.0)
	actors["gun"]["vis"] = false
	actors["p"]["gun"] = true
	Game.sfx("click")
	await wait(0.5)
	if n > 0:
		# refém: o protagonista levanta o Lampião e aponta a arma para ele
		actors["l"]["pose"] = "stand"
		actors["l"]["pos"] = Vector2(160, 102)
		actors["l"]["dir"] = 3
		actors["p"]["dir"] = 3
		await walk("p", Vector2(138, 102), 60.0)
		_spawn_guards(n, -20.0, 84.0)
		await wait_idle()
		await say("CAPANGA", "SOLTA O CAPITÃO, SEU DESGRAÇADO!")
		await say("VOCÊ", "UM PASSO E ELE MORRE. JOGUEM AS ARMAS!")
		await say("LAMPIÃO", "NÃO ATIREM, CABRAS! ESPEREM!")
		Game.sfx("click")
		await say("VOCÊ", "ACABOU, LAMPIÃO. ESSA NOITE TERMINA AGORA.")
		lights = true
		Game.sfx("siren")
		for i in range(3):
			add_actor("pol%d" % i, "policial", Vector2(290 + i * 24, 96 + i * 6), 2)
			walk("pol%d" % i, Vector2(226 - i * 24, 96 + i * 6), 70.0, false)
		await wait_idle()
		await say("POLICIAL", "POLÍCIA! SOLTE A ARMA E LEVANTE AS MÃOS!")
	else:
		actors["p"]["dir"] = 2
		await wait(0.3)
		await say("LAMPIÃO", "VAI ME MATAR, É? PODE ATIRAR... MAS TU VAI SAIR CULPADO POR TUDO ISSO!")
		await say("LAMPIÃO", "A NOITE INTEIRA, TODOS OS MORTOS... VAI TUDO FICAR NAS TUAS COSTAS! A LEI VAI TE PEGAR DE QUALQUER JEITO!")
		await say("VOCÊ", "PODE SER. MAS TU NÃO VAI MAIS FAZER MAL A NINGUÉM.")
		Game.sfx("click")
		await wait(0.4)
		await fade_to(1.0, 0.3)
		Game.sfx("shot")
		await wait(1.4)
	await fade_to(1.0, 0.6)
