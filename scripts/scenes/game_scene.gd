extends Node
## Cena 2: o jogo. Controla a sequência fase 1 -> fase 2 -> cutscenes -> fase 3 -> fase 4 -> vitória.
## Perder (vida zerada / ser pego) leva à cena de derrota; vencer leva à cena de vitória.

var current: Node = null
var busy := false

func _ready() -> void:
	var first := [0, false]
	Game.reset_progress()
	if Game.start_mode == "continue" or Game.start_mode == "level":
		var d := SaveGame.read()
		if not d.is_empty():
			Game.choice = str(d.get("choice", ""))
			Game.has_gun = bool(d.get("has_gun", false))
			Game.has_knife = bool(d.get("has_knife", false))
			Game.guards_alive = int(d.get("guards_alive", 0))
			if Game.start_mode == "level":
				# fase escolhida no seletor (só até a mais avançada já alcançada)
				var top := int(d.get("max_level", d["level"]))
				var sel := clampi(Game.start_level, 0, top)
				first = [sel, sel == 1]
			else:
				first = [int(d["level"]), bool(d.get("landing", false))]
	if first[0] >= 4:
		SaveGame.write(4, false)
		current = _make_cut("meet")
	else:
		current = _make_level(first[0], first[1])
	add_child(current)

func _unhandled_input(event: InputEvent) -> void:
	# ESC volta à tela inicial (o autosave fica guardado)
	if event.is_action_pressed("ui_cancel") and (current is Level or current is Runner):
		Game.change_scene(Game.TITLE)

func _transition(make: Callable) -> void:
	if busy:
		return
	busy = true
	await Game.fade_to(1.0, 0.4)
	if current != null:
		remove_child(current)
		current.queue_free()
	current = make.call()
	add_child(current)
	await Game.fade_to(0.0, 0.4)
	busy = false

func _make_level(index: int, landing: bool) -> Node:
	SaveGame.write(index, landing)      # autosave no início de cada fase
	var lv: Level
	if index == 2:
		lv = CellLevel.new()
	else:
		lv = Level.new()
	lv.setup(LevelData.get_level(index), landing)
	lv.defeated.connect(func(): Game.change_scene(Game.DEFEAT))
	lv.fell_to_next.connect(func(): _transition(func(): return _make_level(1, true)))
	lv.reached_exit.connect(func(): _on_level_exit(index))
	return lv

## Fase 1 -> (chão quebra) -> Fase 2 -> cutscene da emboscada -> cutscene da cela
## -> Fase 3 (cela) -> Fase 4 (fuga) -> VITÓRIA
func _on_level_exit(index: int) -> void:
	match index:
		1:
			_transition(func(): return _make_cut("trap"))
		2:
			_transition(func(): return _make_level(3, false))
		_:
			# fim da fase 4: guarda quantos capangas sobraram (define o final) e segue para o Lampião
			Game.guards_alive = current.monsters.size()
			SaveGame.write(4, false)
			_transition(func(): return _make_cut("meet"))

func _make_cut(kind: String) -> Node:
	var c := Cutscene.new()
	c.kind = kind
	c.finished.connect(_on_cut_done.bind(kind))
	return c

func _on_cut_done(kind: String) -> void:
	match kind:
		"trap":
			_transition(func(): return _make_cut("cell"))
		"cell":
			_transition(func(): return _make_level(2, false))
		"meet":
			_transition(_make_runner)
		_:
			_transition(_make_epilogue)

## Fase 5: corrida pela floresta atrás do Lampião
func _make_runner() -> Node:
	var r := Runner.new()
	r.finished.connect(func(): _transition(func(): return _make_cut("capture")))
	r.defeated.connect(func(): Game.change_scene(Game.DEFEAT))
	return r

## Final: polícia, narração e cartas; depois a cena de "obrigado por jogar" (vitória)
func _make_epilogue() -> Node:
	var e := Epilogue.new()
	e.finished.connect(func(): Game.change_scene(Game.VICTORY))
	return e
