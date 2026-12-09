class_name PixelButton
extends Button
## Botão com visual pixel art (usa a fonte bitmap do jogo). É um Button de verdade:
## tem o sinal `pressed`, foco por teclado/controle e clique do mouse.

@export var label := "BOTÃO"
@export var font_scale := 1

func _init() -> void:
	flat = true
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for n in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		add_theme_stylebox_override(n, StyleBoxEmpty.new())

func _ready() -> void:
	mouse_entered.connect(func():
		if not disabled:
			grab_focus())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	pressed.connect(func(): Game.sfx("key"))

func set_enabled(on: bool) -> void:
	disabled = not on
	focus_mode = Control.FOCUS_ALL if on else Control.FOCUS_NONE
	queue_redraw()

func _process(_delta: float) -> void:
	if has_focus():
		queue_redraw()

func _draw() -> void:
	var focused := has_focus()
	var col := Color("ffffff") if focused else Color("a89cc8")
	if disabled:
		col = Color("4a4560")
	var y := (size.y - 5.0 * font_scale) / 2.0
	PixelFont.draw(self, label, Vector2(10 * font_scale, y), col, font_scale)
	if focused and int(Time.get_ticks_msec() / 250.0) % 2 == 0:
		PixelFont.draw(self, ">", Vector2(1, y), Color("f6d35a"), font_scale)
