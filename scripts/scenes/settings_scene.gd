extends Control
## Cena 5: configurações de ÁUDIO. Três canais (barramentos do AudioServer):
##   GERAL = Master | MÚSICA = Music (trilha sonora) | EFEITOS = SFX (efeitos + ambiente)
## Os valores são salvos em user://settings.cfg.

func _ready() -> void:
	$Master.value = round(Game.vol_master * 10.0)
	$Music.value = round(Game.vol_music * 10.0)
	$Sfx.value = round(Game.vol_sfx * 10.0)
	$Master.value_changed.connect(func(v): Game.set_volume("master", v / 10.0))
	$Music.value_changed.connect(func(v): Game.set_volume("music", v / 10.0))
	$Sfx.value_changed.connect(func(v):
		Game.set_volume("sfx", v / 10.0)
		Game.sfx("shot"))
	$Back.pressed.connect(_back)
	$Master.grab_focus()

func _back() -> void:
	Game.save_settings()
	Game.change_scene(Game.TITLE)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 240, 160), Color("0b0716"))
	PixelFont.center(self, "CONFIGURAÇÕES", 120, 8, Color("c8364b"), 2)
	PixelFont.center(self, "ÁUDIO", 120, 30, Color("e0a040"), 1)
	PixelFont.center(self, "SETAS: CIMA/BAIXO ESCOLHE  ESQ/DIR AJUSTA", 120, 108, Color("8c84a8"), 1)
