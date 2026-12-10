class_name Level
extends Node2D
## Uma fase completa: mapa, colisão, jogador, capangas, móveis, itens, combate, alarme,
## escuridão e HUD. As fases com mecânicas próprias (a cela) herdam desta classe.

signal fell_to_next        # o chão quebrou e o jogador caiu
signal reached_exit        # chegou à saída da fase
signal defeated            # o jogador foi pego / ficou sem vida (vai para a cena de derrota)

enum St { PLAY, COLLAPSE, CAUGHT, DONE, READ }

const T := 16
const ITEM_SCENE := preload("res://scenes/fisica/item.tscn")          # Area2D camada 4 "itens"
const PAREDES_SCENE := preload("res://scenes/fisica/paredes.tscn")    # StaticBody2D camada 1 "paredes"
const PORTA_SCENE := preload("res://scenes/fisica/porta.tscn")        # StaticBody2D camada 1 (some ao abrir)
const BALA_SCENE := preload("res://scenes/fisica/bala.tscn")          # Area2D camada 5 "projeteis"
const SCREEN := Vector2(240, 160)
const CRACK_TIME := 1.6

const HEAL := {"medkit": 1.0, "cuscuz": 0.5, "queijo": 0.5, "tapioca": 0.5,
	"rapadura": 0.5, "pacoca": 0.5, "carne": 0.5}
const NAMES := {"medkit": "KIT MÉDICO", "cuscuz": "CUSCUZ", "queijo": "QUEIJO COALHO",
	"tapioca": "TAPIOCA", "rapadura": "RAPADURA", "pacoca": "PAÇOCA", "carne": "CARNE DE SOL"}

const DARK_SHADER := """
shader_type canvas_item;
uniform vec2 center = vec2(120.0, 80.0);
uniform float radius = 86.0;
uniform float darkness = 0.86;
void fragment() {
	vec2 p = floor(UV * vec2(240.0, 160.0));
	float d = distance(p, floor(center));
	float t = clamp((d - radius * 0.28) / (radius * 0.72), 0.0, 1.0);
	float checker = mod(p.x + p.y, 2.0);
	float v = clamp(floor(t * 6.0 + checker * 0.5) / 6.0, 0.0, 1.0);
	COLOR = vec4(0.03, 0.0, 0.08, v * darkness);
}
"""

var data: LevelData
var landing := false

var cells := PackedStringArray()
var solid := PackedByteArray()
var opaque := PackedByteArray()
var astar := AStarGrid2D.new()

var tile_layer: TileLayer
var overlay: Overlay
var player: Player
var monsters: Array = []
var furniture: Array = []
var bullets: Array = []
var wall_body: StaticBody2D
var door_bodies := {}
var key_area: Area2D
var corpses: Array = []
var pickups: Array = []
var darkness_mat: ShaderMaterial
var hud: Hud

var state: int = St.PLAY
var time := 0.0
var has_key := false
var key_taken := false
var key_pos := Vector2.ZERO
var door_open := false
var prompt := ""
var msg := ""
var msg_t := 0.0
var card_t := 3.2
var hint_shown := false
var shake := 0.0
var chasers := 0
var alarm_t := 0.0
var flash_t := 0.0
var heal_msg_t := 0.0
var collapse_t := -1.0
var break_times := {}
var player_break := 0.0
var fall_sent := false
var caught_t := 0.0
var read_pages: Array = []
var read_idx := 0
var read_lock := 0.0
var strangle_time := 2.5        # segundos segurando E para estrangular
var strangle_target = null
var strangle_t := 0.0
var strangle_noise_t := 0.0

func setup(d: LevelData, land: bool = false) -> void:
	data = d
	landing = land

# ======================================================== ganchos p/ subclasses
func _extra_ready() -> void:
	pass

func _extra_tick(_delta: float) -> void:
	pass

## Devolve true se tratou a interação (e já definiu o `prompt`).
func _extra_interactions(_press: bool) -> bool:
	return false

func on_monster_killed(_m) -> void:
	pass

func objective() -> String:
	if not has_key:
		return data.obj_key
	if not door_open:
		return data.obj_door
	return data.obj_exit

# ============================================================== construção
func _ready() -> void:
	y_sort_enabled = true
	cells = data.cells.duplicate()
	_build_grids()
	_build_astar()

	tile_layer = TileLayer.new()
	tile_layer.level = self
	tile_layer.z_index = -10
	add_child(tile_layer)

	overlay = Overlay.new()
	overlay.level = self
	overlay.z_index = -5
	add_child(overlay)
	_build_physics()
	_spawn_torch_flames()

	for o in data.objects:
		var f := Furniture.new()
		f.kind = o["type"]
		f.tw = o["w"]
		f.th = o["h"]
		f.cell = Vector2i(o["x"], o["y"])
		f.hideable = f.kind == "table" or f.kind == "bed"
		f.position = Vector2(f.cell * T)
		f.rect = Rect2(f.position, Vector2(f.tw * T, f.th * T))
		add_child(f)
		furniture.append(f)

	player = Player.new()
	player.level = self
	player.pos = cell_center(data.start)
	add_child(player)

	for md in data.monsters:
		var m := Monster.new()
		m.level = self
		m.speed_mult = data.monster_speed
		m.armed = data.combat
		m.thick = data.combat
		var route: Array[Vector2] = []
		for c in md["route"]:
			route.append(cell_center(nearest_free(Vector2i(c[0], c[1]))))
		m.route = route
		m.route_idx = int(md["start"]) % route.size()
		m.pos = route[m.route_idx]
		m.wait = randf_range(0.3, 1.5)
		add_child(m)
		monsters.append(m)

	for pk in data.pickups:
		_add_pickup(pk["kind"], cell_center(Vector2i(pk["x"], pk["y"])))

	if data.key.x >= 0:
		key_pos = cell_center(data.key)
		key_area = ITEM_SCENE.instantiate()
		key_area.position = key_pos
		add_child(key_area)
	if data.combat:
		player.has_gun = Game.WEAPONS_ENABLED and Game.has_gun
		player.has_knife = Game.WEAPONS_ENABLED and Game.has_knife
	_build_screen_layers()
	if landing:
		player.drop = 90.0
	_extra_ready()
	_update_camera()
	_update_darkness()

func _build_screen_layers() -> void:
	var dl := CanvasLayer.new()
	dl.layer = 1
	add_child(dl)
	var rect := ColorRect.new()
	rect.size = SCREEN
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = DARK_SHADER
	darkness_mat = ShaderMaterial.new()
	darkness_mat.shader = sh
	rect.material = darkness_mat
	dl.add_child(rect)

	var hl := CanvasLayer.new()
	hl.layer = 2
	add_child(hl)
	hud = Hud.new()
	hud.level = self
	hl.add_child(hud)

# ================================================================ grade / mapa
func _build_grids() -> void:
	var n := data.w * data.h
	solid.resize(n)
	opaque.resize(n)
	for i in range(n):
		var c := cells[i]
		solid[i] = 1 if (c == "#" or c == "D" or c == "B" or c == "G") else 0
		opaque[i] = 1 if (c == "#" or c == "D") else 0      # grades não bloqueiam a visão
	for o in data.objects:
		var tall: bool = o["type"] == "shelf" or o["type"] == "wardrobe"
		for yy in range(o["y"], o["y"] + o["h"]):
			for xx in range(o["x"], o["x"] + o["w"]):
				solid[yy * data.w + xx] = 1
				if tall:
					opaque[yy * data.w + xx] = 1

func _build_astar() -> void:
	astar.region = Rect2i(0, 0, data.w, data.h)
	astar.cell_size = Vector2(T, T)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	for y in range(data.h):
		for x in range(data.w):
			if solid[y * data.w + x] == 1:
				astar.set_point_solid(Vector2i(x, y), true)

func cell_at(x: int, y: int) -> String:
	if x < 0 or y < 0 or x >= data.w or y >= data.h:
		return "#"
	return cells[y * data.w + x]

func cell_center(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * float(T)

func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / T), floori(p.y / T))

func is_solid_cell(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= data.w or y >= data.h:
		return true
	return solid[y * data.w + x] == 1

func is_opaque_at(p: Vector2) -> bool:
	var x := floori(p.x / T)
	var y := floori(p.y / T)
	if x < 0 or y < 0 or x >= data.w or y >= data.h:
		return true
	return opaque[y * data.w + x] == 1

func rect_blocked(r: Rect2) -> bool:
	var x0 := floori(r.position.x / T)
	var y0 := floori(r.position.y / T)
	var x1 := floori((r.end.x - 0.01) / T)
	var y1 := floori((r.end.y - 0.01) / T)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			if is_solid_cell(x, y):
				return true
	return false

## Linha de visão: só paredes, estantes, guarda-roupas e portas fechadas bloqueiam.
func line_of_sight(a: Vector2, b: Vector2) -> bool:
	var steps := int(a.distance_to(b) / 4.0)
	for i in range(1, steps + 1):
		if is_opaque_at(a.lerp(b, float(i) / float(steps))):
			return false
	return true

## Linha livre para andar em linha reta (móveis bloqueiam).
func line_clear(a: Vector2, b: Vector2) -> bool:
	var steps := int(a.distance_to(b) / 4.0)
	for i in range(1, steps + 1):
		var p := a.lerp(b, float(i) / float(steps))
		if is_solid_cell(floori(p.x / T), floori(p.y / T)):
			return false
	return true

func nearest_free(c: Vector2i) -> Vector2i:
	for r in range(0, 6):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var p := Vector2i(c.x + dx, c.y + dy)
				if not is_solid_cell(p.x, p.y):
					return p
	return c

func find_path(from: Vector2, to: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var a := nearest_free(world_to_cell(from))
	var b := nearest_free(world_to_cell(to))
	if not astar.is_in_boundsv(a) or not astar.is_in_boundsv(b):
		return out
	var ids := astar.get_id_path(a, b)
	for id in ids:
		out.append(cell_center(id))
	if out.size() > 1:
		out.remove_at(0)
	return out

func rect_dist(r: Rect2, p: Vector2) -> float:
	var dx := maxf(maxf(r.position.x - p.x, 0.0), p.x - r.end.x)
	var dy := maxf(maxf(r.position.y - p.y, 0.0), p.y - r.end.y)
	return sqrt(dx * dx + dy * dy)

func _dir_from(v: Vector2) -> int:
	if absf(v.x) > absf(v.y):
		return 3 if v.x > 0.0 else 2
	return 0 if v.y > 0.0 else 1

# ======================================================================== util
func is_playing() -> bool:
	return state == St.PLAY

func is_caught() -> bool:
	return state == St.CAUGHT

func is_reading() -> bool:
	return state == St.READ

func vision_mult() -> float:
	return 1.25 if alarm_t > 0.0 else 1.0

func say(text: String, seconds: float = 3.0) -> void:
	msg = text
	msg_t = seconds

func on_landed() -> void:
	Game.sfx("thud")
	shake = 3.0

func open_text(pages: Array) -> void:
	read_pages = pages
	read_idx = 0
	read_lock = 0.3
	state = St.READ
	player.moving = false
	player.running = false

# ======================================================================== loop
func _physics_process(delta: float) -> void:
	time += delta
	if card_t > 0.0:
		card_t -= delta
	elif not hint_shown:
		hint_shown = true
		say(data.hint, 5.0)
	msg_t = maxf(0.0, msg_t - delta)
	alarm_t = maxf(0.0, alarm_t - delta)
	flash_t = maxf(0.0, flash_t - delta)
	heal_msg_t = maxf(0.0, heal_msg_t - delta)
	match state:
		St.PLAY:
			_play(delta)
		St.COLLAPSE:
			_collapse(delta)
		St.CAUGHT:
			_caught(delta)
		St.READ:
			_read(delta)
	if state != St.COLLAPSE:
		shake = maxf(0.0, shake - delta * 5.0)
	_update_camera()
	_update_darkness()

func _play(delta: float) -> void:
	player.tick(delta)
	chasers = 0
	for m in monsters:
		m.tick(delta)
		if m.state == Monster.S.CHASE and not m.scripted:
			chasers += 1
	_extra_tick(delta)
	_update_bullets(delta)
	if data.combat:
		_try_fire()
	_update_pickups()
	_strangle_tick(delta)
	_interactions()
	_check_catch()
	if state == St.PLAY:
		_check_tiles()

func _read(delta: float) -> void:
	read_lock -= delta
	if read_lock <= 0.0 and Input.is_action_just_pressed("confirm"):
		read_idx += 1
		read_lock = 0.15
		Game.sfx("blip")
		if read_idx >= read_pages.size():
			state = St.PLAY

# ============================================================== interações
func _stealth_target():
	if not data.combat or player.hiding:
		return null
	var best = null
	var bd := 19.0
	for m in monsters:
		if m.scripted or m.sees or m.state == Monster.S.CHASE or m.awareness > 0.5:
			continue
		var d: float = m.pos.distance_to(player.pos)
		if d < bd:
			bd = d
			best = m
	return best

## Estrangular leva tempo: segure E por `strangle_time` segundos.
## Soltar antes cancela (ele fica desconfiado); se outro capanga te enxergar, a cena é descoberta.
func _begin_strangle(m) -> void:
	strangle_target = m
	strangle_t = 0.0
	strangle_noise_t = 0.4
	m.held = true
	player.frozen = true
	player.moving = false
	player.running = false
	player.facing = _dir_from(m.pos - player.pos)
	Game.sfx("hide")

func _cancel_strangle(alert: bool) -> void:
	if strangle_target == null:
		return
	var m = strangle_target
	strangle_target = null
	strangle_t = 0.0
	player.frozen = false
	if is_instance_valid(m):
		m.held = false
		if alert and m.state != Monster.S.CHASE:
			m._start_chase()
		else:
			m.awareness = maxf(m.awareness, 0.35)

func _strangle_tick(delta: float) -> void:
	if strangle_target == null:
		return
	var m = strangle_target
	if not Input.is_action_pressed("interact"):
		_cancel_strangle(false)
		return
	for o in monsters:
		if o != m and o.sees:
			say("ALGUÉM VIU VOCÊ!", 2.0)
			_cancel_strangle(true)
			return
	strangle_t += delta
	strangle_noise_t -= delta
	if strangle_noise_t <= 0.0:
		strangle_noise_t = 0.7
		make_noise(m.pos, 45.0)       # o esperneio faz um barulhinho
	if strangle_t >= strangle_time:
		_finish_strangle(m)

func _finish_strangle(m) -> void:
	strangle_target = null
	strangle_t = 0.0
	player.frozen = false
	m.held = false
	Game.sfx("stab")
	shake = 1.0
	kill_monster(m, true)

## Atalho instantâneo (usado em testes/desenvolvimento).
func _stealth_kill(m) -> void:
	player.facing = _dir_from(m.pos - player.pos)
	_finish_strangle(m)

func _interactions() -> void:
	prompt = ""
	if player.drop > 0.0 or strangle_target != null:
		return
	var press := Input.is_action_just_pressed("interact")
	if player.hiding:
		prompt = "E: SAIR"
		if press:
			player.leave_hide()
			Game.sfx("hide")
		return
	if _extra_interactions(press):
		return
	if not key_taken and data.key.x >= 0 and key_area.overlaps_area(player.hurtbox):
		key_taken = true
		key_area.queue_free()
		has_key = true
		Game.sfx("key")
		say("ARRETADO! PEGOU A CHAVE!")
	var door_near := false
	if data.door.x >= 0 and not door_open:
		door_near = player.pos.distance_to(cell_center(data.door)) < 20.0
	if door_near:
		prompt = "E: ABRIR" if has_key else "E: OLHAR"
		if press:
			if has_key:
				_open_door()
			else:
				Game.sfx("deny")
				say("TRANCADA, OXE! CADÊ A CHAVE?")
		return
	var tgt = _stealth_target()
	if tgt != null:
		prompt = "SEGURE E: ESTRANGULAR"
		if press:
			_begin_strangle(tgt)
		return
	var best: Furniture = null
	var bd := 11.0
	for f in furniture:
		if f.hideable:
			var d := rect_dist(f.rect, player.pos)
			if d < bd:
				bd = d
				best = f
	if best != null:
		prompt = "E: SE ESCONDER"
		if press:
			_try_hide(best)

func _try_hide(f: Furniture) -> void:
	for m in monsters:
		if m.sees:
			Game.sfx("deny")
			say("OS CABRAS TÃO TE VENDO!", 1.5)
			return
		if m.state == Monster.S.CHASE and m.pos.distance_to(player.pos) < 70.0:
			Game.sfx("deny")
			say("TÃO PERTO! CORRA, CABRA!", 1.5)
			return
	player.hide_in(f)
	Game.sfx("hide")

func _open_tile(dc: Vector2i) -> void:
	var idx := dc.y * data.w + dc.x
	cells[idx] = "o"
	solid[idx] = 0
	opaque[idx] = 0
	astar.set_point_solid(dc, false)
	if door_bodies.has(dc):
		door_bodies[dc].queue_free()      # a porta deixa de ser parede para os projéteis
		door_bodies.erase(dc)
	tile_layer.queue_redraw()

func _open_door() -> void:
	door_open = true
	_open_tile(data.door)
	Game.sfx("door")
	if data.exit_mode == "collapse":
		say("EITA... A PORTA RANGEU. VIXE MARIA!", 3.5)
	else:
		say("O PORTÃO ABRIU... TÁ TUDO MUITO QUIETO.", 2.5)

# ================================================================== combate
func _try_fire() -> void:
	if not Game.WEAPONS_ENABLED or not player.has_gun or player.hiding or player.frozen or player.drop > 0.0 or player.falling:
		return
	if player.shoot_cd > 0.0 or not Input.is_action_just_pressed("fire"):
		return
	var aim := player.aim
	var best = null
	var bd := 140.0
	for m in monsters:
		if m.scripted:
			continue
		var to: Vector2 = m.pos - player.pos
		var d := to.length()
		if d < bd and absf(angle_difference(aim.angle(), to.angle())) < 0.5 and line_of_sight(player.pos, m.pos):
			bd = d
			best = m
	if best != null:
		aim = (best.pos - player.pos).normalized()      # mira assistida
	var b: Bullet = BALA_SCENE.instantiate()
	b.level = self
	b.pos = player.pos + aim * 6.0
	b.vel = aim * 220.0
	b.from_player = true
	add_child(b)
	bullets.append(b)
	player.aim = aim
	player.facing = _dir_from(aim)
	player.shoot_cd = 0.4
	player.flash_t = 0.08
	Game.sfx("shot")
	make_noise(player.pos, 150.0)

func monster_shoot(m) -> void:
	var dir: Vector2 = (player.pos - m.pos).normalized().rotated(randf_range(-0.07, 0.07))
	var b: Bullet = BALA_SCENE.instantiate()
	b.level = self
	b.pos = m.pos + dir * 8.0
	b.vel = dir * 125.0
	b.from_player = false
	add_child(b)
	bullets.append(b)
	Game.sfx("shot")
	make_noise(m.pos, 110.0)

func _update_bullets(_delta: float) -> void:
	# as balas são Area2D e se movem/colidem sozinhas; aqui só limpamos a lista
	bullets = bullets.filter(func(b): return is_instance_valid(b) and not b.is_queued_for_deletion())

func hurt_player(amount: float) -> void:
	if player.invuln > 0.0 or state != St.PLAY:
		return
	player.hp = maxf(0.0, player.hp - amount)
	_cancel_strangle(true)
	player.invuln = 1.0
	flash_t = 0.3
	shake = 2.5
	Game.sfx("hurt")
	if player.hp <= 0.0:
		state = St.CAUGHT
		caught_t = 0.0
		player.moving = false
		player.running = false
		Game.sfx("catch")

func _check_catch() -> void:
	if player.hiding or player.falling or state != St.PLAY:
		return
	for m in monsters:
		if m.scripted or m.held:
			continue
		if m.body_area.overlaps_area(player.hurtbox):      # camadas: inimigos x jogador
			if data.combat:
				if m.melee_cd <= 0.0:
					m.melee_cd = 1.0
					Game.sfx("stab")
					hurt_player(1.0)
			else:
				state = St.CAUGHT
				caught_t = 0.0
				player.moving = false
				player.running = false
				shake = 3.0
				Game.sfx("catch")
				return

func kill_monster(m, _stealth: bool) -> void:
	monsters.erase(m)
	var c := Corpse.new()
	c.pos = m.pos
	c.position = m.pos.round()
	c.flip = cos(m.facing) < 0.0
	add_child(c)
	corpses.append(c)
	m.queue_free()
	on_monster_killed(m)

## Barulho (tiros): capangas por perto vão investigar.
func make_noise(p: Vector2, radius: float) -> void:
	for m in monsters:
		if m.scripted or m.held or m.state == Monster.S.CHASE:
			continue
		if m.pos.distance_to(p) < radius:
			m.state = Monster.S.INVESTIGATE
			m.target = p
			m.wait = 0.0
			m._set_path(p)

## Um capanga achou um corpo: todos os capangas da fase entram em alerta.
func raise_alarm(p: Vector2, finder) -> void:
	alarm_t = 25.0
	Game.sfx("alarm")
	say("ALARME! ACHARAM UM CORPO!", 3.0)
	for m in monsters:
		m.on_alarm(p)
	if finder != null:
		finder.alarm_icon_t = 2.0

# ================================================================ itens
func _update_pickups() -> void:
	if player.hiding or player.drop > 0.0:
		return
	for pk in pickups:
		if not pk["taken"] and pk["area"].overlaps_area(player.hurtbox):      # camadas: itens x jogador
			take_pickup(pk)

func take_pickup(pk: Dictionary) -> void:
	var k: String = pk["kind"]
	if k == "guardkey":
		_consume(pk)
		has_key = true
		Game.sfx("key")
		say("PEGOU A CHAVE DA SAÍDA!", 4.0)
		return
	if k == "arsenal":
		_consume(pk)
		player.has_gun = true
		player.has_knife = true
		has_key = true
		Game.has_gun = true
		Game.has_knife = true
		Game.sfx("key")
		say("REVÓLVER, FACA E A CHAVE DA SAÍDA!\nJ = ATIRAR. 3 TIROS MATAM UM CAPANGA.", 5.0)
		return
	var amt: float = HEAL.get(k, 0.5)
	if player.hp >= player.max_hp - 0.01:
		if heal_msg_t <= 0.0:
			say("VIDA CHEIA! DEIXA PRA DEPOIS.", 1.5)
			heal_msg_t = 3.0
		return
	_consume(pk)
	player.hp = minf(player.max_hp, player.hp + amt)
	Game.sfx("heal")
	say("%s! %s" % [NAMES.get(k, "ITEM"), "+1 VIDA" if amt >= 1.0 else "+1/2 VIDA"], 2.0)

func _check_tiles() -> void:
	var pc := world_to_cell(player.pos)
	var ch := cell_at(pc.x, pc.y)
	if ch == "X" and data.exit_mode == "collapse":
		_start_collapse()
	elif ch == "Z" or ch == "T":
		state = St.DONE
		player.frozen = true
		player.moving = false
		Game.sfx("key")
		reached_exit.emit()

# ===================================================== o chão que desmorona
func _start_collapse() -> void:
	state = St.COLLAPSE
	collapse_t = 0.0
	player.frozen = true
	player.moving = false
	player.running = false
	Game.sfx("rumble")
	say("EITA! O CHÃO TÁ CEDENDO!", 3.0)
	var pc := world_to_cell(player.pos)
	var xs: Array[Vector2i] = []
	var maxd := 1.0
	for y in range(data.h):
		for x in range(data.w):
			if cells[y * data.w + x] == "X":
				xs.append(Vector2i(x, y))
				maxd = maxf(maxd, Vector2(x, y).distance_to(Vector2(pc)))
	for c in xs:
		var dist := Vector2(c).distance_to(Vector2(pc))
		break_times[c] = CRACK_TIME + (maxd - dist) * 0.07 + randf() * 0.1
	break_times[pc] = CRACK_TIME + maxd * 0.07 + 0.15
	player_break = break_times[pc]

func _collapse(delta: float) -> void:
	collapse_t += delta
	shake = 1.0 + minf(collapse_t, 2.5) * 0.8
	if collapse_t >= player_break and not player.falling:
		player.start_fall()
		Game.sfx("fall")
	player.tick(delta)
	tile_layer.queue_redraw()
	if player.falling and player.fall_t > 1.0 and not fall_sent:
		fall_sent = true
		fell_to_next.emit()

func _caught(delta: float) -> void:
	caught_t += delta
	if caught_t > 1.8 or (caught_t > 1.0 and Input.is_action_just_pressed("confirm")):
		state = St.DONE
		defeated.emit()

# ===================================================== câmera e escuridão
func _update_camera() -> void:
	var mapsize := Vector2(data.w * T, data.h * T)
	var cam := player.pos + Vector2(0, -6) - SCREEN * 0.5
	cam.x = clampf(cam.x, 0.0, maxf(0.0, mapsize.x - SCREEN.x))
	cam.y = clampf(cam.y, 0.0, maxf(0.0, mapsize.y - SCREEN.y))
	var so := Vector2.ZERO
	if shake > 0.05:
		so = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake
	position = (-cam.round() + so).round()

func _update_darkness() -> void:
	var c := player.position + position + Vector2(0, -6)
	var r := 86.0 + sin(time * 2.7) * 1.5
	if chasers > 0:
		r -= 8.0
	if state == St.CAUGHT:
		r = maxf(18.0, r - caught_t * 45.0)
	darkness_mat.set_shader_parameter("center", c)
	darkness_mat.set_shader_parameter("radius", r)

# ============================================================== física e itens
## Corpos estáticos nas camadas: paredes e móveis altos (camada 1).
func _build_physics() -> void:
	wall_body = PAREDES_SCENE.instantiate()
	add_child(wall_body)
	for y in range(data.h):
		var x := 0
		while x < data.w:
			var i := y * data.w + x
			if opaque[i] == 1 and cells[i] != "D":
				var x0 := x
				while x < data.w and opaque[y * data.w + x] == 1 and cells[y * data.w + x] != "D":
					x += 1
				wall_body.add_child(PhysUtil.rect_shape(Vector2((x - x0) * T, T), Vector2(x0 * T + (x - x0) * T / 2.0, y * T + T / 2.0)))
			else:
				x += 1
			if cells[i] == "D":
				var body: StaticBody2D = PORTA_SCENE.instantiate()
				body.position = Vector2(x0_of(i), y * T)
				add_child(body)
				door_bodies[Vector2i(i % data.w, y)] = body

func x0_of(i: int) -> float:
	return float((i % data.w) * T)

## Tochas das paredes de pedra: AnimatedSprite2D com a animação "flame".
func _spawn_torch_flames() -> void:
	if data.theme != "cellar":
		return
	for y in range(data.h):
		for x in range(data.w):
			if cell_at(x, y) == "#" and cell_at(x, y + 1) != "#" and (x * 7 + y * 13) % 11 == 3:
				var fl := Art.make_flame()
				fl.position = Vector2(x * T + 8, y * T + 6)
				fl.z_index = -9
				add_child(fl)

func _add_pickup(kind: String, p: Vector2) -> Dictionary:
	var area: Area2D = ITEM_SCENE.instantiate()
	area.position = p
	add_child(area)
	var pk := {"kind": kind, "pos": p, "taken": false, "area": area}
	pickups.append(pk)
	return pk

func _consume(pk: Dictionary) -> void:
	pk["taken"] = true
	if is_instance_valid(pk["area"]):
		pk["area"].queue_free()
