extends Control
## Cena 3: créditos. Volta para a tela inicial.

func _ready() -> void:
	$Back.pressed.connect(func(): Game.change_scene(Game.TITLE))
	$Back.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Game.change_scene(Game.TITLE)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 240, 160), Color("0b0716"))
	PixelFont.center(self, "CRÉDITOS", 120, 8, Color("c8364b"), 2)
	var lines := [
		["JOGO", "NOITES CABULOSAS (DEMO)"],
		["DESENVOLVIMENTO", "LUCAS PYETRO DA SILVA NUNES"],
		["DESIGN E ROTEIRO", "LUCAS PYETRO DA SILVA NUNES"],
		["MOTOR", "GODOT 4 (GDSCRIPT)"],
		["ARTE E SONS", "GERADOS POR CÓDIGO"],
		["APOIO DE IA", "CLAUDE (ANTHROPIC)"],
	]
	for i in range(lines.size()):
		var y := 32 + i * 15
		PixelFont.center(self, lines[i][0], 120, y, Color("e0a040"), 1)
		PixelFont.center(self, lines[i][1], 120, y + 7, Color("d8d0b8"), 1)
	PixelFont.center(self, "OBRIGADO POR JOGAR!", 120, 126, Color("8c84a8"), 1)
