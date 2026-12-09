extends Control
## Cena 7: fim de jogo - DERROTA. Tentar de novo (volta ao início da fase salva) ou voltar à tela inicial.

var t := 0.0

func _ready() -> void:
	$Retry.pressed.connect(func():
		Game.start_mode = "continue"
		Game.change_scene(Game.GAME))
	$Menu.pressed.connect(func(): Game.change_scene(Game.TITLE))
	$Retry.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Game.change_scene(Game.TITLE)

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _draw() -> void:
	ScreenArt.eyes_bg(self, t, Color("1a0508"), Color("ff4a4a"))
	PixelFont.center(self, "DERROTA", 120, 22, Color("d8d0b8"), 2)
	PixelFont.center(self, "LASCOU-SE!", 120, 44, Color("ff4a4a"), 4)
	PixelFont.center(self, "OS CABRAS DO LAMPIÃO TE PEGARAM...", 120, 84, Color("d8c0a0"), 1)
