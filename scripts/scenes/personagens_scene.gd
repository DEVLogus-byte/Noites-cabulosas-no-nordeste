extends Node2D
## Cena de demonstração das animações: 9 nós AnimatedSprite2D (protagonista, capanga e Lampião,
## cada um em idle, walk e run), usando os SpriteFrames gerados das spritesheets em assets/sprites.
## Abra no editor (a árvore de nós mostra os AnimatedSprite2D) e rode com F6.

func _draw() -> void:
	draw_rect(Rect2(0, 0, 240, 160), Color("0b0716"))
	PixelFont.center(self, "ANIMATEDSPRITE2D - SPRITESHEETS", 120, 3, Color("c8364b"), 1)
	var cols := ["IDLE", "WALK", "RUN"]
	for i in range(3):
		PixelFont.center(self, cols[i], 60 + i * 60, 14, Color("e0a040"), 1)
	var names := ["PROTAGONISTA", "CAPANGA", "LAMPIÃO"]
	for i in range(3):
		PixelFont.draw(self, names[i], Vector2(2, 28 + i * 46), Color("8c84a8"), 1)
