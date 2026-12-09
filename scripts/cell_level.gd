class_name CellLevel
extends Level
## Fase 3: a cela.
##  1. leia a carta embaixo do travesseiro;
##  2. junte CABO (cama de ferro), ARAME (balde) e PANO (cobertor) e monte um gancho;
##  3. quando o guarda chegar e virar de costas, segure E na grade para pescar a chave do cinto dele
##     (se ele virar enquanto você pesca, leva um tiro);
##  4. abra a cela, pegue o guarda pelas costas e fique com o revólver, a faca e a chave da saída.

const POST := Vector2i(10, 4)           # onde o guarda fica, do lado de fora da grade
const CELL_DOOR := Vector2i(9, 4)
const GUARD_HOME := Vector2i(12, 13)
const AWAY_TIME := 4.5                  # tempo que ele fica de costas
const WATCH_TIME := 1.8                 # tempo que ele olha pra cela
const FISH_TIME := 1.6                  # tempo para pescar a chave

var letter_read := false
var parts := {"cabo": false, "arame": false, "pano": false}
var hook_ready := false
var got_cell_key := false
var cell_open := false
var guard
var g_state := "idle"
var g_t := 0.0
var fishing := false
var fish_t := 0.0

func _extra_ready() -> void:
	Game.has_gun = false
	Game.has_knife = false
	player.has_gun = false
	player.has_knife = false
	guard = monsters[0]
	guard.scripted = true
	guard.pos = cell_center(GUARD_HOME)
	guard.position = guard.pos.round()
	guard.face_target = PI

func objective() -> String:
	if not letter_read:
		return "PROCURE ALGO NA CELA"
	if not hook_ready:
		var n := 0
		for k in parts:
			if parts[k]:
				n += 1
		return "ACHE AS PEÇAS DO GANCHO (%d/3)" % n
	if not got_cell_key:
		return "PESQUE A CHAVE DO GUARDA"
	if not cell_open:
		return "ABRA A CELA"
	if not has_key:
		return "PEGUE O GUARDA PELAS COSTAS"
	return "ABRA A PORTA DA SAÍDA"

# ------------------------------------------------------------- interações
func _at_bars() -> bool:
	return player.pos.x > 6.0 * 16.0 and player.pos.x < 9.0 * 16.0 \
		and absf(player.pos.y - guard.pos.y) < 22.0 and (g_state == "away" or g_state == "watch")

func _extra_interactions(press: bool) -> bool:
	if not cell_open and got_cell_key and player.pos.distance_to(cell_center(CELL_DOOR)) < 20.0:
		prompt = "E: ABRIR A CELA"
		if press:
			_open_cell()
		return true
	if hook_ready and not got_cell_key and _at_bars():
		if fishing or (g_state == "away" and g_t > FISH_TIME):
			prompt = "SEGURE E: PESCAR A CHAVE"
		else:
			prompt = "ESPERE ELE VIRAR DE COSTAS..."
		return true
	var best = null
	var bd := 9.0
	for f in furniture:
		if f.kind == "cot" or ((f.kind == "ironbed" or f.kind == "bucket" or f.kind == "blanket") and not f.used):
			var d := rect_dist(f.rect, player.pos)
			if d < bd:
				bd = d
				best = f
	if best == null:
		return false
	match best.kind:
		"cot":
			prompt = "E: LER A CARTA" if letter_read else "E: OLHAR O TRAVESSEIRO"
			if press:
				_read_letter()
		"ironbed":
			prompt = "E: DESMONTAR A CAMA" if letter_read else "E: OLHAR"
			if press:
				if letter_read:
					_give_part("cabo", best, "PEGOU UM CABO: A PERNA DE FERRO DA CAMA!")
				else:
					say("UMA CAMA DE FERRO VELHA E ENFERRUJADA.")
		"bucket":
			prompt = "E: REVIRAR O BALDE" if letter_read else "E: OLHAR"
			if press:
				if letter_read:
					_give_part("arame", best, "ACHOU UM ARAME ESCONDIDO NO BALDE!")
				else:
					say("UM BALDE FEDORENTO.")
		"blanket":
			prompt = "E: RASGAR O COBERTOR" if letter_read else "E: OLHAR"
			if press:
				if letter_read:
					_give_part("pano", best, "RASGOU UMA TIRA DE PANO DO COBERTOR!")
				else:
					say("UM COBERTOR FINO E PUÍDO.")
	return true

func _read_letter() -> void:
	letter_read = true
	open_text([
		"SE TÁ LENDO ISSO, TAMBÉM TÁ PRESO NESTA CELA.\nEU TENTEI FUGIR E NÃO DEU CERTO...\nO GUARDA PASSA TODA NOITE E A CHAVE\nFICA PENDURADA NO CINTO DELE.",
		"MONTE UM GANCHO PRA PESCAR A CHAVE:\n- UM CABO: DESMONTE A CAMA DE FERRO.\n- UM ARAME: ESCONDI NO BALDE.\n- UMA TIRA DE PANO: DO COBERTOR.",
		"ESPERE ELE VIRAR DE COSTAS PRA PESCAR.\nSE ELE TE VIR, LEVA BALA. É CABRA RUIM:\nTEM REVÓLVER, FACA DE COZINHA E\nUM GIBÃO GROSSO QUE SEGURA ATÉ BALA.\nQUE DEUS TE ACOMPANHE. - UM AMIGO",
	])

func _give_part(part: String, f, text: String) -> void:
	parts[part] = true
	f.used = true
	f.queue_redraw()
	Game.sfx("key")
	say(text, 3.0)
	if parts["cabo"] and parts["arame"] and parts["pano"]:
		hook_ready = true
		say("MONTOU UM GANCHO!\nAGORA É ESPERAR O GUARDA...", 4.0)

func _open_cell() -> void:
	cell_open = true
	_open_tile(CELL_DOOR)
	Game.sfx("door")
	say("CELA ABERTA! AGORA PEGUE O GUARDA PELAS COSTAS.", 4.0)

# --------------------------------------------------------- guarda e pescaria
func _extra_tick(delta: float) -> void:
	_guard_ai(delta)
	if not hook_ready or got_cell_key:
		return
	var holding := Input.is_action_pressed("interact") and _at_bars() and not player.hiding
	if holding:
		if g_state == "watch":
			if fishing:
				_fish_fail()
		elif fishing or g_t > FISH_TIME:
			fishing = true
			player.frozen = true
			fish_t += delta
			if fish_t >= FISH_TIME:
				_fish_success()
	elif fishing:
		fishing = false
		fish_t = 0.0
		player.frozen = false

func _fish_success() -> void:
	fishing = false
	fish_t = 0.0
	player.frozen = false
	got_cell_key = true
	Game.sfx("key")
	say("PESCOU A CHAVE DA CELA! SEM FAZER BARULHO...", 3.5)
	g_state = "leaving"
	guard.path = find_path(guard.pos, cell_center(GUARD_HOME))
	guard.path_idx = 0

func _fish_fail() -> void:
	fishing = false
	fish_t = 0.0
	player.frozen = false
	guard.awareness = 1.0
	say("ÔXE! O GUARDA TE VIU E ATIROU!", 2.5)
	Game.sfx("shot")
	hurt_player(1.0)
	g_state = "retreat"
	guard.path = find_path(guard.pos, cell_center(GUARD_HOME))
	guard.path_idx = 0

func _guard_go_post() -> void:
	g_state = "arriving"
	guard.path = find_path(guard.pos, cell_center(POST))
	guard.path_idx = 0
	Game.sfx("blip")

func _guard_free() -> void:
	g_state = "free"
	guard.scripted = false
	var r: Array[Vector2] = []
	for c in [Vector2i(12, 13), Vector2i(16, 12), Vector2i(14, 9), Vector2i(5, 9), Vector2i(14, 9), Vector2i(22, 9)]:
		r.append(cell_center(nearest_free(c)))
	guard.route = r
	guard.route_idx = 1
	guard.wait = 1.0
	guard.state = Monster.S.PATROL
	guard.path.clear()
	guard.path_idx = 0

func _guard_ai(delta: float) -> void:
	match g_state:
		"idle":
			guard.face_target = PI
			if hook_ready:
				g_state = "wait_arrive"
				g_t = 4.0
		"wait_arrive":
			g_t -= delta
			if g_t <= 0.0:
				say("PASSOS... O GUARDA TÁ CHEGANDO!", 3.0)
				_guard_go_post()
		"arriving":
			if guard.path_idx >= guard.path.size():
				g_state = "away"
				g_t = AWAY_TIME
		"away":
			guard.face_target = -PI * 0.5
			guard.awareness = 0.7 if g_t < 0.7 else 0.0      # "?" avisa que ele vai virar
			g_t -= delta
			if g_t <= 0.0:
				g_state = "watch"
				g_t = WATCH_TIME
				guard.awareness = 0.0
		"watch":
			guard.face_target = PI
			g_t -= delta
			if g_t <= 0.0:
				g_state = "away"
				g_t = AWAY_TIME
		"leaving":
			if guard.path_idx >= guard.path.size():
				_guard_free()
		"retreat":
			if guard.path_idx >= guard.path.size():
				g_state = "gone"
				g_t = 9.0
		"gone":
			g_t -= delta
			if g_t <= 0.0:
				_guard_go_post()

func on_monster_killed(m) -> void:
	if m == guard:
		var kind := "arsenal" if Game.WEAPONS_ENABLED else "guardkey"
		_add_pickup(kind, m.pos)
		say("O GUARDA CAIU! PEGUE A CHAVE DA SAÍDA.", 3.5)
