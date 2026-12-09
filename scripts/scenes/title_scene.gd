extends Control
## Cena 1: tela inicial. Botões: JOGAR, CONTINUAR, COMANDOS, CONFIGURAÇÕES, CRÉDITOS.
## Animações (AnimationPlayer): "blink" (dica piscando) e "glow" (halo da lua).

var t := 0.0
var blink := 1          # animado pelo AnimationPlayer "blink"
var moon_glow := 0.0    # animado pelo AnimationPlayer "glow"
var stars: Array[Vector3] = []

func _ready() -> void:
	stars = ScreenArt.make_stars()
	AnimUtil.blink_player(self, "blink", 1.0)
	_glow_anim()
	var has_save := SaveGame.exists()
	$Continue.set_enabled(has_save)
	$Play.pressed.connect(func(): _start("new"))
	$Continue.pressed.connect(func(): Game.change_scene(Game.LEVELS))      # abre o seletor de fases
	$Controls.pressed.connect(func(): Game.change_scene(Game.CONTROLS))
	$Settings.pressed.connect(func(): Game.change_scene(Game.SETTINGS))
	$Credits.pressed.connect(func(): Game.change_scene(Game.CREDITS))
	if has_save:
		$Continue.grab_focus()
	else:
		$Play.grab_focus()

func _glow_anim() -> void:
	var ap := AnimationPlayer.new()
	ap.name = "GlowAnim"
	add_child(ap)
	var a := Animation.new()
	a.length = 3.0
	a.loop_mode = Animation.LOOP_LINEAR
	var tr := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(tr, NodePath(".:moon_glow"))
	a.track_insert_key(tr, 0.0, 0.0)
	a.track_insert_key(tr, 1.5, 1.0)
	a.track_insert_key(tr, 3.0, 0.0)
	var lib := AnimationLibrary.new()
	lib.add_animation("glow", a)
	ap.add_animation_library("", lib)
	ap.play("glow")

func _start(mode: String) -> void:
	Game.start_mode = mode
	Game.change_scene(Game.GAME)

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _draw() -> void:
	ScreenArt.title_bg(self, t, stars, moon_glow)
	PixelFont.center(self, "NOITES CABULOSAS", 120, 9, Color("c8364b"), 3)
	PixelFont.center(self, "- DEMO -", 120, 31, Color("d8d0b8"), 2)
	PixelFont.center(self, "CAPANGAS DO LAMPIÃO NO CASARÃO", 120, 47, Color("e0a040"), 1)
	ScreenArt.panel(self, Rect2(146, 60, 92, 82))
	if blink == 1:
		PixelFont.center(self, "SETAS: ESCOLHER   ENTER: CONFIRMAR", 120, 150, Color("8c84a8"), 1)
