class_name PixelSlider
extends HSlider
## Slider (0 a 10) com visual pixel art. Toda a lógica (mouse, setas, foco) é do HSlider.

@export var label := "VOLUME"

func _init() -> void:
	min_value = 0
	max_value = 10
	step = 1
	value = 10
	focus_mode = Control.FOCUS_ALL
	for n in ["slider", "grabber_area", "grabber_area_highlight"]:
		add_theme_stylebox_override(n, StyleBoxEmpty.new())
	var clear := ImageTexture.create_from_image(Image.create(1, 1, false, Image.FORMAT_RGBA8))
	for n in ["grabber", "grabber_highlight", "grabber_disabled", "tick"]:
		add_theme_icon_override(n, clear)

func _ready() -> void:
	value_changed.connect(func(_v): queue_redraw())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(func(): grab_focus())

func _process(_delta: float) -> void:
	if has_focus():
		queue_redraw()

func _draw() -> void:
	var focused := has_focus()
	var col := Color("ffffff") if focused else Color("a89cc8")
	PixelFont.draw(self, label, Vector2(10, 3), col, 1)
	var x0 := 92.0
	for i in range(10):
		var on := float(i) < value
		draw_rect(Rect2(x0 + i * 10, 1, 8, 9), Color("2a1018"))
		if on:
			draw_rect(Rect2(x0 + i * 10 + 1, 2, 6, 7), Color("d8a43a") if focused else Color("a8803a"))
	PixelFont.draw(self, str(int(value)), Vector2(x0 + 104, 3), col, 1)
	if focused and int(Time.get_ticks_msec() / 250.0) % 2 == 0:
		PixelFont.draw(self, ">", Vector2(1, 3), Color("f6d35a"), 1)
