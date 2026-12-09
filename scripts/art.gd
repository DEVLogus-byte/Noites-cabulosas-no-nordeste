class_name Art
extends RefCounted
## Sprites desenhados por código. A origem (0,0) fica nos pés do personagem.
## Usados no jogo e nas cutscenes (onde são ampliados 2x).

static func _r(ci, x: float, y: float, w: float, h: float, c: Color) -> void:
	ci.draw_rect(Rect2(x, y, w, h), c)

# ------------------------------------------------------------------ jogador
static func player(ci, facing: int, moving: bool, step: int, gun: bool) -> void:
	var ll := 1 if (moving and step == 0) else 0
	var lr := 1 if (moving and step == 1) else 0
	var pants := Color("2b2a3d")
	var shoe := Color("15121c")
	var coat := Color("3a78ad")
	var coat_d := Color("285a85")
	var skin := Color("f1c9a5")
	var hair := Color("4b2d1c")
	var dark := Color("1b1020")
	_r(ci, -3, -4, 2, 4 - ll, pants)
	_r(ci, 1, -4, 2, 4 - lr, pants)
	_r(ci, -3, -1 - ll, 2, 1, shoe)
	_r(ci, 1, -1 - lr, 2, 1, shoe)
	_r(ci, -4, -10, 8, 7, coat)
	_r(ci, -4, -5, 8, 1, coat_d)
	_r(ci, -5, -9, 1, 5, coat_d)
	_r(ci, 4, -9, 1, 5, coat_d)
	_r(ci, -3, -15, 6, 6, skin)
	match facing:
		0:
			_r(ci, -3, -16, 6, 2, hair)
			_r(ci, -4, -15, 1, 3, hair)
			_r(ci, 3, -15, 1, 3, hair)
			_r(ci, -2, -12, 1, 2, dark)
			_r(ci, 1, -12, 1, 2, dark)
		1:
			_r(ci, -4, -16, 8, 7, hair)
		2:
			_r(ci, -3, -16, 6, 2, hair)
			_r(ci, 0, -15, 4, 5, hair)
			_r(ci, -2, -12, 1, 2, dark)
		3:
			_r(ci, -3, -16, 6, 2, hair)
			_r(ci, -4, -15, 4, 5, hair)
			_r(ci, 1, -12, 1, 2, dark)
	var lx := 5
	match facing:
		1:
			lx = -7
		2:
			lx = -8
	_r(ci, lx, -6, 3, 3, Color("ffd966"))
	_r(ci, lx + 1, -7, 1, 1, Color("8a6a1c"))
	if gun:
		var gc := Color("2a2a30")
		match facing:
			0:
				_r(ci, -7, -8, 2, 4, gc)
			1:
				_r(ci, 5, -10, 2, 4, gc)
			2:
				_r(ci, -10, -9, 5, 2, gc)
			3:
				_r(ci, 5, -9, 5, 2, gc)

static func player_lying(ci) -> void:
	_r(ci, -9, -1, 18, 2, Color(0, 0, 0, 0.3))
	_r(ci, -12, -4, 5, 3, Color("2b2a3d"))
	_r(ci, -8, -6, 12, 6, Color("3a78ad"))
	_r(ci, -6, -7, 10, 5, Color("6b4a3a"))
	_r(ci, 4, -8, 6, 6, Color("f1c9a5"))
	_r(ci, 4, -8, 6, 2, Color("4b2d1c"))
	_r(ci, 8, -6, 1, 1, Color("1b1020"))

# ---------------------------------------------------------------- capanga
static func cangaceiro(ci, dir: int, moving: bool, step: int, lens: Color,
		chase: bool, ox: int, thick: bool, pistol: bool, laugh: bool) -> void:
	var b := -1 if (moving and step == 1) else 0
	var skin := Color("c98f62")
	var khaki := Color("a98a52")
	var khaki_d := Color("7d6338")
	var leather := Color("6b3f1d")
	var leather_l := Color("94602f")
	var gold := Color("f2c94c")
	var boot := Color("3a2414")
	var gun := Color("2a2a30")
	var wood := Color("5a3a1e")
	_r(ci, -6, -1, 12, 3, Color(0, 0, 0, 0.4))
	var ll := 1 if (moving and step == 0) else 0
	var lr := 1 if (moving and step == 1) else 0
	_r(ci, -3 + ox, -6, 2, 6 - ll, khaki_d)
	_r(ci, 1 + ox, -6, 2, 6 - lr, khaki_d)
	_r(ci, -3 + ox, -2 - ll, 2, 2, boot)
	_r(ci, 1 + ox, -2 - lr, 2, 2, boot)
	_r(ci, -5 + ox, -13 + b, 10, 8, khaki)
	if thick:
		# roupa grossa: gibão de couro reforçado com ombreiras
		_r(ci, -5 + ox, -13 + b, 10, 6, leather)
		_r(ci, -6 + ox, -13 + b, 2, 3, leather_l)
		_r(ci, 4 + ox, -13 + b, 2, 3, leather_l)
		_r(ci, -3 + ox, -10 + b, 1, 1, gold)
		_r(ci, 2 + ox, -10 + b, 1, 1, gold)
	_r(ci, -5 + ox, -6 + b, 10, 1, leather)
	_r(ci, -1 + ox, -6 + b, 2, 1, gold)
	_r(ci, -6 + ox, -12 + b, 1, 6, khaki_d)
	_r(ci, 5 + ox, -12 + b, 1, 6, khaki_d)
	for k in range(7):
		_r(ci, -4 + k + ox, -12 + k + b, 1, 1, leather_l if thick else leather)
		if k % 2 == 0:
			_r(ci, -4 + k + ox, -11 + k + b, 1, 1, gold)
		if dir == 1:
			_r(ci, 3 - k + ox, -12 + k + b, 1, 1, leather)
	_r(ci, -3 + ox, -18 + b, 6, 5, skin)
	_r(ci, -3 + ox, -13 + b, 6, 1, Color("b23a3a"))
	match dir:
		0:
			_r(ci, -3 + ox, -16 + b, 2, 2, lens)
			_r(ci, 1 + ox, -16 + b, 2, 2, lens)
			_r(ci, -1 + ox, -16 + b, 2, 1, khaki_d)
			_r(ci, -2 + ox, -14 + b, 4, 1, Color("2a1a10"))
			if chase or laugh:
				_r(ci, -1 + ox, -13 + b, 2, 1, Color("3a0c0c"))
		1:
			_r(ci, -3 + ox, -18 + b, 6, 5, Color("3a2414"))
		2:
			_r(ci, -3 + ox, -16 + b, 2, 2, lens)
			_r(ci, -3 + ox, -14 + b, 2, 1, Color("2a1a10"))
		3:
			_r(ci, 1 + ox, -16 + b, 2, 2, lens)
			_r(ci, 1 + ox, -14 + b, 2, 1, Color("2a1a10"))
	# chapéu de couro de aba virada (meia-lua) com estrela dourada
	_r(ci, -7 + ox, -20 + b, 14, 2, leather)
	_r(ci, -4 + ox, -24 + b, 8, 5, leather)
	_r(ci, -8 + ox, -23 + b, 2, 4, leather)
	_r(ci, 6 + ox, -23 + b, 2, 4, leather)
	_r(ci, -4 + ox, -24 + b, 8, 1, leather_l)
	_r(ci, -5 + ox, -20 + b, 1, 1, gold)
	_r(ci, 4 + ox, -20 + b, 1, 1, gold)
	if dir != 1:
		_r(ci, -1 + ox, -23 + b, 2, 2, gold)
	if pistol:
		match dir:
			0:
				_r(ci, 5 + ox, -8 + b, 2, 4, gun)
			1:
				_r(ci, -7 + ox, -8 + b, 2, 4, gun)
			2:
				_r(ci, -9 + ox, -9 + b, 5, 2, gun)
			3:
				_r(ci, 4 + ox, -9 + b, 5, 2, gun)
	else:
		match dir:
			0:
				_r(ci, 6 + ox, -15 + b, 1, 13, gun)
				_r(ci, 5 + ox, -4 + b, 3, 3, wood)
			1:
				_r(ci, -7 + ox, -15 + b, 1, 13, gun)
				_r(ci, -8 + ox, -4 + b, 3, 3, wood)
			2:
				_r(ci, -12 + ox, -9 + b, 10, 1, gun)
				_r(ci, -3 + ox, -8 + b, 3, 2, wood)
			3:
				_r(ci, 2 + ox, -9 + b, 10, 1, gun)
				_r(ci, 0 + ox, -8 + b, 3, 2, wood)

# ---------------------------------------------------------------- Lampião
## O chefe: mais alto, gibão preto com bordado dourado, capa vermelha,
## chapéu enorme cheio de moedas e a estrela de Salomão, óculos redondos.
static func lampiao(ci, dir: int, moving: bool, step: int, laugh: bool) -> void:
	var b := -1 if (moving and step == 1) else 0
	var ll := 1 if (moving and step == 0) else 0
	var lr := 1 if (moving and step == 1) else 0
	var coat := Color("2a1a14")
	var coat_l := Color("4a2c1e")
	var red := Color("c0262d")
	var red_d := Color("7e1519")
	var gold := Color("f6d35a")
	var gold_d := Color("b8902a")
	var skin := Color("c98f62")
	var boot := Color("140b08")
	var steel := Color("cfd6e0")
	var lens := Color("0e0b12")
	_r(ci, -8, -1, 16, 3, Color(0, 0, 0, 0.4))
	_r(ci, -3, -7, 2, 7 - ll, Color("1e1410"))
	_r(ci, 1, -7, 2, 7 - lr, Color("1e1410"))
	_r(ci, -3, -3 - ll, 2, 3, boot)
	_r(ci, 1, -3 - lr, 2, 3, boot)
	_r(ci, -4, -1 - ll, 1, 1, gold)
	_r(ci, 3, -1 - lr, 1, 1, gold)
	if dir == 1:
		_r(ci, -7, -15 + b, 14, 12, red)
		_r(ci, -7, -4 + b, 14, 1, gold)
		_r(ci, -1, -15 + b, 2, 12, red_d)
	else:
		_r(ci, -7, -14 + b, 2, 10, red)
		_r(ci, 5, -14 + b, 2, 10, red)
	_r(ci, -5, -15 + b, 10, 9, coat)
	_r(ci, -5, -15 + b, 10, 1, gold)
	if dir != 1:
		_r(ci, 0, -14 + b, 1, 8, gold_d)
		for k in range(8):
			_r(ci, -5 + k, -14 + k + b, 1, 1, coat_l)
			_r(ci, 4 - k, -14 + k + b, 1, 1, coat_l)
			if k % 2 == 0:
				_r(ci, -5 + k, -13 + k + b, 1, 1, gold)
				_r(ci, 4 - k, -13 + k + b, 1, 1, gold)
	_r(ci, -5, -7 + b, 10, 2, boot)
	_r(ci, -2, -7 + b, 4, 2, gold)
	_r(ci, 6, -8 + b, 1, 6, steel)
	_r(ci, 5, -9 + b, 3, 1, gold)
	_r(ci, -6, -14 + b, 1, 7, coat_l)
	_r(ci, -3, -21 + b, 6, 6, skin)
	_r(ci, -4, -15 + b, 8, 2, red)
	var sway := 1 if (moving and step == 1) else 0
	_r(ci, 3 + sway, -14 + b, 2, 4, red_d)
	match dir:
		0:
			_r(ci, -3, -19 + b, 2, 2, lens)
			_r(ci, 1, -19 + b, 2, 2, lens)
			_r(ci, -3, -19 + b, 1, 1, Color("e8f0ff"))
			_r(ci, 1, -19 + b, 1, 1, Color("e8f0ff"))
			_r(ci, -1, -19 + b, 2, 1, gold_d)
			_r(ci, -3, -17 + b, 6, 1, Color("1b100c"))
			if laugh:
				_r(ci, -1, -16 + b, 2, 2, Color("5a0e12"))
				_r(ci, -1, -16 + b, 2, 1, Color.WHITE)
			else:
				_r(ci, -1, -16 + b, 2, 1, Color("1b100c"))
		1:
			_r(ci, -3, -21 + b, 6, 6, coat)
		2:
			_r(ci, -3, -19 + b, 2, 2, lens)
			_r(ci, -3, -19 + b, 1, 1, Color("e8f0ff"))
			_r(ci, -3, -17 + b, 3, 1, Color("1b100c"))
		3:
			_r(ci, 1, -19 + b, 2, 2, lens)
			_r(ci, 2, -19 + b, 1, 1, Color("e8f0ff"))
			_r(ci, 0, -17 + b, 3, 1, Color("1b100c"))
	_r(ci, -9, -24 + b, 18, 2, coat_l)
	_r(ci, -5, -29 + b, 10, 6, coat_l)
	_r(ci, -10, -28 + b, 2, 5, coat_l)
	_r(ci, 8, -28 + b, 2, 5, coat_l)
	_r(ci, -10, -28 + b, 2, 1, gold)
	_r(ci, 8, -28 + b, 2, 1, gold)
	_r(ci, -5, -25 + b, 10, 1, gold)
	for x in range(-8, 8, 3):
		_r(ci, x, -24 + b, 1, 1, gold)
	if dir != 1:
		_r(ci, -1, -28 + b, 2, 3, gold)
		_r(ci, -2, -27 + b, 4, 1, gold)

# ------------------------------------------------------------------ reféns
## Casal de jovens adultos amarrados (rapaz de chapéu de palha, moça de trança).
static func captive(ci, who: String, kneel: bool) -> void:
	var k := 3 if kneel else 0
	var skin := Color("d9a074")
	var rope := Color("c9b27a")
	_r(ci, -6, -1, 12, 3, Color(0, 0, 0, 0.35))
	if who == "rapaz":
		var pants := Color("5a4a3a")
		if kneel:
			_r(ci, -5, -4, 10, 4, pants)
		else:
			_r(ci, -3, -6, 2, 6, pants)
			_r(ci, 1, -6, 2, 6, pants)
		_r(ci, -4, -12 + k, 8, 8, Color("3f6fa8"))
		_r(ci, -3, -17 + k, 6, 5, skin)
		_r(ci, -3, -18 + k, 6, 2, Color("1a1210"))
		_r(ci, -2, -15 + k, 1, 1, Color("1b1020"))
		_r(ci, 1, -15 + k, 1, 1, Color("1b1020"))
		_r(ci, -6, -19 + k, 12, 2, Color("d8b96a"))
		_r(ci, -4, -22 + k, 8, 4, Color("d8b96a"))
		_r(ci, -4, -19 + k, 8, 1, Color("a83232"))
	else:
		if kneel:
			_r(ci, -6, -5, 12, 5, Color("b8484a"))
		else:
			_r(ci, -3, -6, 2, 6, skin)
			_r(ci, 1, -6, 2, 6, skin)
			_r(ci, -6, -9, 12, 6, Color("b8484a"))
		_r(ci, -4, -12 + k, 8, 7, Color("e0b040"))
		_r(ci, -3, -17 + k, 6, 5, skin)
		_r(ci, -4, -18 + k, 8, 3, Color("3a2216"))
		_r(ci, 3, -15 + k, 2, 8, Color("3a2216"))
		_r(ci, 3, -8 + k, 2, 1, Color("d83a4a"))
		_r(ci, -2, -15 + k, 1, 1, Color("1b1020"))
		_r(ci, 1, -15 + k, 1, 1, Color("1b1020"))
	_r(ci, -4, -6 + k, 8, 1, rope)

# -------------------------------------------------------- corpo e itens
static func corpse(ci) -> void:
	_r(ci, -11, -1, 22, 3, Color(0, 0, 0, 0.45))
	_r(ci, -13, -4, 2, 3, Color("3a2414"))
	_r(ci, -11, -4, 6, 3, Color("7d6338"))
	_r(ci, -6, -7, 12, 6, Color("a98a52"))
	_r(ci, -6, -7, 12, 3, Color("6b3f1d"))
	_r(ci, 6, -8, 5, 5, Color("c98f62"))
	_r(ci, 9, -6, 1, 1, Color("1b1020"))
	_r(ci, 3, -9, 8, 2, Color("6b3f1d"))
	_r(ci, -6, -3, 1, 1, Color("f2c94c"))

static func pickup(ci, kind: String, t: float) -> void:
	var b := roundi(sin(t * 3.0))
	var glow := Color(1, 1, 0.6, 0.12)
	if kind == "medkit":
		glow = Color(1.0, 0.3, 0.3, 0.14)
	elif kind == "arsenal" or kind == "guardkey":
		glow = Color(0.8, 0.9, 1.0, 0.16)
	ci.draw_circle(Vector2(0, -5), 9.0 + sin(t * 4.0), glow)
	_r(ci, -5, -1, 10, 2, Color(0, 0, 0, 0.3))
	match kind:
		"medkit":
			_r(ci, -5, -9 + b, 10, 8, Color("f4f4f4"))
			_r(ci, -5, -9 + b, 10, 1, Color("c8c8c8"))
			_r(ci, -1, -8 + b, 2, 6, Color("d83a3a"))
			_r(ci, -3, -6 + b, 6, 2, Color("d83a3a"))
		"cuscuz":
			_r(ci, -5, -4 + b, 10, 3, Color("5a3a1e"))
			_r(ci, -4, -8 + b, 8, 4, Color("f2d27a"))
			_r(ci, -3, -9 + b, 6, 1, Color("fff0b0"))
		"queijo":
			_r(ci, -4, -8 + b, 8, 5, Color("f5df8a"))
			_r(ci, -2, -7 + b, 1, 3, Color("b8782c"))
			_r(ci, 1, -7 + b, 1, 3, Color("b8782c"))
			_r(ci, -1, -3 + b, 2, 3, Color("5a3a1e"))
		"tapioca":
			_r(ci, -5, -6 + b, 10, 4, Color("efe6d0"))
			_r(ci, -5, -6 + b, 10, 1, Color("fff8e6"))
			_r(ci, -3, -5 + b, 6, 1, Color("c8523a"))
		"rapadura":
			_r(ci, -5, -7 + b, 10, 6, Color("8a4b1c"))
			_r(ci, -5, -7 + b, 10, 1, Color("b56a2c"))
			_r(ci, -3, -5 + b, 2, 1, Color("5a2f10"))
		"pacoca":
			_r(ci, -5, -6 + b, 4, 5, Color("c9915a"))
			_r(ci, 0, -6 + b, 4, 5, Color("c9915a"))
			_r(ci, -3, -9 + b, 4, 4, Color("d9a56a"))
		"carne":
			_r(ci, -5, -7 + b, 10, 5, Color("a8442c"))
			_r(ci, -5, -7 + b, 10, 1, Color("d0684a"))
			_r(ci, 4, -8 + b, 3, 2, Color("efe8d8"))
		"guardkey":
			_r(ci, -4, -9 + b, 5, 5, Color("f2c94c"))
			_r(ci, -3, -8 + b, 3, 3, Color("8a6a1c"))
			_r(ci, 1, -8 + b, 7, 2, Color("f2c94c"))
			_r(ci, 5, -6 + b, 2, 2, Color("f2c94c"))
			_r(ci, 3, -6 + b, 1, 2, Color("f2c94c"))
		"arsenal":
			_r(ci, -7, -6 + b, 7, 2, Color("2a2a30"))
			_r(ci, -7, -5 + b, 2, 4, Color("5a3a1e"))
			_r(ci, 1, -5 + b, 7, 1, Color("cfd6e0"))
			_r(ci, 0, -6 + b, 2, 3, Color("5a3a1e"))
			_r(ci, -2, -10 + b, 3, 3, Color("f2c94c"))

# ----------------------------------------------------------- chama (AnimatedSprite2D)
static var _flame_frames: SpriteFrames

## SpriteFrames com 4 quadros da chama, desenhados pixel a pixel em Images.
static func flame_frames() -> SpriteFrames:
	if _flame_frames != null:
		return _flame_frames
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	sf.add_animation("flame")
	sf.set_animation_loop("flame", true)
	sf.set_animation_speed("flame", 9.0)
	var heights := [6, 8, 7, 9]
	var leans := [0, 1, 0, -1]
	for i in range(4):
		var h: int = heights[i]
		var lean: int = leans[i]
		var img := Image.create(8, 12, false, Image.FORMAT_RGBA8)
		img.fill_rect(Rect2i(2, 12 - h, 4, h), Color("ffb347"))
		img.fill_rect(Rect2i(3 + lean, 12 - h - 2, 2, 3), Color("ffb347"))
		img.fill_rect(Rect2i(3, 12 - h + 3, 2, h - 3), Color("ffe08a"))
		sf.add_frame("flame", ImageTexture.create_from_image(img))
	_flame_frames = sf
	return sf

## A origem fica na base da chama.
static func make_flame() -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = flame_frames()
	s.animation = "flame"
	s.centered = false
	s.offset = Vector2(-4, -12)
	s.frame = randi() % 4
	s.play("flame")
	return s

# ----------------------------------------------------------------- policial
static func policial(ci, dir: int, moving: bool, step: int) -> void:
	var b := -1 if (moving and step == 1) else 0
	var ll := 1 if (moving and step == 0) else 0
	var lr := 1 if (moving and step == 1) else 0
	var blue := Color("2f55a8")
	var navy := Color("1a2a55")
	var skin := Color("c98f62")
	var silver := Color("d0d6e0")
	var gold := Color("f2c94c")
	_r(ci, -6, -1, 12, 3, Color(0, 0, 0, 0.4))
	_r(ci, -3, -6, 2, 6 - ll, navy)
	_r(ci, 1, -6, 2, 6 - lr, navy)
	_r(ci, -3, -2 - ll, 2, 2, Color("101018"))
	_r(ci, 1, -2 - lr, 2, 2, Color("101018"))
	_r(ci, -5, -13 + b, 10, 8, blue)
	_r(ci, -6, -12 + b, 1, 6, navy)
	_r(ci, 5, -12 + b, 1, 6, navy)
	_r(ci, -5, -6 + b, 10, 1, Color("101018"))
	_r(ci, -1, -6 + b, 2, 1, silver)
	_r(ci, 0, -12 + b, 1, 1, silver)
	_r(ci, 0, -10 + b, 1, 1, silver)
	_r(ci, -4, -12 + b, 2, 1, gold)
	_r(ci, -3, -18 + b, 6, 5, skin)
	match dir:
		0:
			_r(ci, -2, -16 + b, 1, 1, Color("1b1020"))
			_r(ci, 1, -16 + b, 1, 1, Color("1b1020"))
		1:
			_r(ci, -3, -18 + b, 6, 5, Color("3a2414"))
		2:
			_r(ci, -2, -16 + b, 1, 1, Color("1b1020"))
		3:
			_r(ci, 1, -16 + b, 1, 1, Color("1b1020"))
	_r(ci, -5, -20 + b, 10, 3, navy)
	_r(ci, -4, -23 + b, 8, 4, navy)
	_r(ci, -1, -22 + b, 2, 2, gold)
	match dir:
		0:
			_r(ci, 5, -8 + b, 2, 4, Color("2a2a30"))
		1:
			_r(ci, -7, -8 + b, 2, 4, Color("2a2a30"))
		2:
			_r(ci, -9, -9 + b, 5, 2, Color("2a2a30"))
		3:
			_r(ci, 4, -9 + b, 5, 2, Color("2a2a30"))

## Saco de pertences do Lampião (cena da fuga).
static func sack(ci) -> void:
	_r(ci, -7, -1, 14, 3, Color(0, 0, 0, 0.35))
	_r(ci, -6, -10, 12, 10, Color("b89a5a"))
	_r(ci, -6, -10, 12, 2, Color("d4b878"))
	_r(ci, -2, -13, 4, 4, Color("a8884a"))
	_r(ci, -3, -11, 6, 1, Color("6b4a2a"))
	_r(ci, 2, -6, 2, 2, Color("f2c94c"))

## Revólver caído no chão.
static func gun_item(ci) -> void:
	_r(ci, -5, -1, 10, 2, Color(0, 0, 0, 0.35))
	_r(ci, -4, -4, 7, 2, Color("2a2a30"))
	_r(ci, -4, -3, 2, 3, Color("5a3a1e"))
	_r(ci, 2, -5, 1, 1, Color("cfd6e0"))
