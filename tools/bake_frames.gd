extends SceneTree
## Ferramenta de desenvolvimento: transforma cada spritesheet (PNG) em um recurso SpriteFrames (.tres),
## para as animações aparecerem no painel "SpriteFrames" do editor do Godot.
## Rode DEPOIS de importar o projeto (e depois de tools/bake_sprites.gd, se mudar os PNGs):
##
##   godot --headless --path . --import
##   godot --headless --path . -s tools/bake_frames.gd
##
## Saída: assets/sprites/player_frames.tres, capanga_frames.tres e lampiao_frames.tres

func _init() -> void:
	for kind in ["player", "capanga", "lampiao"]:
		var sf := CharSprite.build_frames(kind)
		var path := "res://assets/sprites/%s_frames.tres" % kind
		var err := ResourceSaver.save(sf, path)
		print("%s: %d animações -> %s (erro=%d)" % [kind, sf.get_animation_names().size(), path, err])
	quit()
