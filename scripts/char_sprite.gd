class_name CharSprite
extends AnimatedSprite2D
## AnimatedSprite2D de personagem, montado a partir de uma SPRITESHEET em imagem (assets/sprites/*.png).
## As sheets são geradas por tools/bake_sprites.gd e têm células de 32x40 px, com os pés em (16, 34):
##   colunas = variante (4 quadros cada) | linhas = 4 direções x 3 animações (idle, walk, run).
## Nomes das animações no SpriteFrames: "<variante>_<anim>_<direção>", ex.: "0_walk_3".
## Direções: 0 baixo, 1 cima, 2 esquerda, 3 direita.

const CELL := Vector2i(32, 40)
const FEET := Vector2(16, 34)
const ANIMS := ["idle", "walk", "run"]
const ANIM_FPS := {"idle": 1.0, "walk": 16.0, "run": 12.0}
const ANIM_FRAMES := {"idle": 1, "walk": 4, "run": 2}
const VARIANTS := {"player": 2, "capanga": 7, "lampiao": 2}

static var _cache := {}

## kind: "player", "capanga" ou "lampiao"
## Usa o recurso salvo (assets/sprites/<kind>_frames.tres, visível no editor); se não existir, monta por código.
static func frames_for(kind: String) -> SpriteFrames:
	if _cache.has(kind):
		return _cache[kind]
	var path := "res://assets/sprites/%s_frames.tres" % kind
	var sf: SpriteFrames = load(path) if ResourceLoader.exists(path) else build_frames(kind)
	_cache[kind] = sf
	return sf

## Recorta a spritesheet (PNG) em animações. Usado por tools/bake_frames.gd para gerar os .tres.
static func build_frames(kind: String) -> SpriteFrames:
	var tex: Texture2D = load("res://assets/sprites/%s.png" % kind)
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	for v in range(VARIANTS[kind]):
		for d in range(4):
			for a in range(3):
				var an: String = ANIMS[a]
				var anim_name := "%d_%s_%d" % [v, an, d]
				sf.add_animation(anim_name)
				sf.set_animation_loop(anim_name, true)
				sf.set_animation_speed(anim_name, ANIM_FPS[an])
				for f in range(ANIM_FRAMES[an]):
					var at := AtlasTexture.new()
					at.atlas = tex
					at.region = Rect2((v * 4 + f) * CELL.x, (d * 3 + a) * CELL.y, CELL.x, CELL.y)
					sf.add_frame(anim_name, at)
	return sf

func setup(kind: String) -> void:
	sprite_frames = frames_for(kind)
	centered = false
	offset = -FEET
	play_anim(0, "idle", 0)

func play_anim(variant: int, anim: String, dir: int) -> void:
	var n := "%d_%s_%d" % [variant, anim, dir]
	if animation != n:
		play(n)
