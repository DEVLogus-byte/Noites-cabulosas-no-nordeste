extends Control
## Cena 4: mapa de comandos. Volta para a tela inicial.

func _ready() -> void:
	$Back.pressed.connect(func(): Game.change_scene(Game.TITLE))
	$Back.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Game.change_scene(Game.TITLE)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 240, 160), Color("0b0716"))
	PixelFont.center(self, "COMANDOS", 120, 8, Color("c8364b"), 2)
	var rows := [
		["MOVER", "WASD OU SETAS"],
		["CORRER (FAZ BARULHO)", "SHIFT OU X"],
		["INTERAGIR / ESCONDER", "E, Z OU ESPAÇO"],
		["ESTRANGULAR", "SEGURE E (2,5 S)"],
		["CONFIRMAR / MENUS", "ENTER"],
		["VOLTAR AO MENU", "ESC"],
		["CONTROLE", "D-PAD + A + B"],
	]
	for i in range(rows.size()):
		var y := 32 + i * 13
		PixelFont.draw(self, rows[i][0], Vector2(10, y), Color("d8d0b8"), 1)
		PixelFont.draw(self, rows[i][1], Vector2(118, y), Color("f6d35a"), 1)
	PixelFont.center(self, "ESCONDA-SE EM MESAS E CAMAS. NÃO SEJA VISTO!", 120, 126, Color("8c84a8"), 1)
