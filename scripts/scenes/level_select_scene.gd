extends Control
## Seletor de fases (aberto pelo botão CONTINUAR). Libera as fases até a mais avançada já alcançada.
## ANDAR 5 = o encontro com o Lampião, a corrida pela floresta e o final.

const NAMES := ["O CASARÃO", "O PORÃO", "A CELA", "A FUGA", "O LAMPIÃO"]

func _ready() -> void:
	var top := SaveGame.max_level()
	var checkpoint := int(SaveGame.read().get("level", 0))
	for i in range(NAMES.size()):
		var b = get_node("Lv%d" % i)
		var open: bool = i <= top
		b.label = "ANDAR %d - %s" % [i + 1, NAMES[i] if open else "???"]
		b.set_enabled(open)
		b.pressed.connect(func(): _play(i))
	var first = get_node("Lv%d" % clampi(checkpoint, 0, NAMES.size() - 1))
	if first.disabled:
		first = $Lv0
	first.grab_focus()
	$Back.pressed.connect(func(): Game.change_scene(Game.TITLE))

func _play(i: int) -> void:
	Game.start_mode = "level"
	Game.start_level = i
	Game.change_scene(Game.GAME)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Game.change_scene(Game.TITLE)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 240, 160), Color("0b0716"))
	PixelFont.center(self, "ESCOLHER FASE", 120, 8, Color("c8364b"), 2)
	var cp := int(SaveGame.read().get("level", 0))
	PixelFont.center(self, "ÚLTIMO CHECKPOINT: ANDAR %d" % [cp + 1], 120, 28, Color("e0a040"), 1)
