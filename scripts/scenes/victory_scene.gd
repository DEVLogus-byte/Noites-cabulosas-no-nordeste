extends Control
## Cena 6: fim de jogo - VITÓRIA. Volta para a tela inicial.

var t := 0.0

func _ready() -> void:
	$Menu.pressed.connect(func(): Game.change_scene(Game.TITLE))
	$Menu.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Game.change_scene(Game.TITLE)

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _draw() -> void:
	ScreenArt.eyes_bg(self, t, Color("050308"), Color("d83a3a"))
	PixelFont.center(self, "VITÓRIA!", 120, 20, Color("f6d35a"), 2)
	PixelFont.center(self, "OBRIGADO POR JOGAR!", 120, 46, Color("d8d0b8"), 3)
	PixelFont.center(self, Epilogue.ending_title(), 120, 78, Color("c8364b"), 2)
	PixelFont.center(self, "NOITES CABULOSAS - FIM DA DEMO", 120, 98, Color("8c84a8"), 1)
	var line := ""
	match Game.choice:
		"boy":
			line = "VOCÊ POUPOU O RAPAZ."
		"girl":
			line = "VOCÊ POUPOU A MOÇA."
		"none":
			line = "VOCÊ NÃO ESCOLHEU NINGUÉM."
	if line != "":
		PixelFont.center(self, line, 120, 112, Color("8c84a8"), 1)
