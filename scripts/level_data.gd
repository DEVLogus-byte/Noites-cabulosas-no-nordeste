class_name LevelData
extends RefCounted
## Dados de uma fase: mapa, móveis, capangas, itens e textos.
##
## Legenda das células:  #=parede  .=chão  X=chão frágil (quebra)  D=porta trancada
##   o=porta aberta  Z=escada de saída  T=gatilho (cutscene)  G=grade  B=porta de grade
## Posições são em "tiles" de 16x16 pixels.

var w := 30
var h := 20
var cells := PackedStringArray()
var theme := "mansion"          # "mansion", "cellar" ou "adobe"
var card_title := ""
var card_sub := ""
var hint := ""
var obj_key := "ACHE A CHAVE"
var obj_door := "ABRA A PORTA"
var obj_exit := "SAIA"
var exit_mode := "collapse"
var combat := false             # fases com vida, tiros, alarme e capangas armados
var monster_speed := 1.0
var start := Vector2i.ZERO
var key := Vector2i(-1, -1)
var door := Vector2i(-1, -1)
var objects: Array = []
var monsters: Array = []
var pickups: Array = []

func _init(width: int = 30, height: int = 20) -> void:
	w = width
	h = height
	cells.resize(w * h)
	cells.fill("#")

func get_cell(x: int, y: int) -> String:
	if x < 0 or y < 0 or x >= w or y >= h:
		return "#"
	return cells[y * w + x]

func set_cell(x: int, y: int, c: String) -> void:
	cells[y * w + x] = c

func carve(x: int, y: int, cw: int, ch: int, c: String = ".") -> void:
	for yy in range(y, y + ch):
		for xx in range(x, x + cw):
			set_cell(xx, yy, c)

## type: table, bed (escondem) | shelf, wardrobe, plant, barrel, crate | cot, ironbed, bucket, blanket
func add_obj(type: String, x: int, y: int, ow: int = 1, oh: int = 1) -> void:
	objects.append({"type": type, "x": x, "y": y, "w": ow, "h": oh})

## route: lista de [x, y] em tiles. start_idx: em qual ponto da rota o capanga nasce.
func add_monster(route: Array, start_idx: int = 0) -> void:
	monsters.append({"route": route, "start": start_idx})

## kind: medkit (+1 vida) | cuscuz, queijo, tapioca, rapadura, pacoca, carne (+1/2 vida)
func add_pickup(kind: String, x: int, y: int) -> void:
	pickups.append({"kind": kind, "x": x, "y": y})

static func get_level(index: int) -> LevelData:
	match index:
		0:
			return _level1()
		1:
			return _level2()
		2:
			return _level3()
	return _level4()

# ===================================================================== FASE 1
static func _level1() -> LevelData:
	var d := LevelData.new(30, 20)
	d.theme = "mansion"
	d.card_title = "ANDAR 1"
	d.card_sub = "O CASARÃO DO CORONEL"
	d.hint = "OS CAPANGAS DO LAMPIÃO INVADIRAM O CASARÃO!\nSE AVEXE NÃO: ANDE DEVAGAR, SEM BARULHO.\nPERTO DE MESA OU CAMA: E = SE ESCONDER"
	d.obj_key = "ACHE A CHAVE"
	d.obj_door = "ABRA A PORTA TRANCADA"
	d.obj_exit = "ENTRE NO QUARTO"
	d.exit_mode = "collapse"

	d.carve(1, 1, 7, 5)
	d.carve(9, 1, 10, 5)
	d.carve(20, 1, 9, 5)
	d.carve(1, 7, 28, 2)
	d.carve(1, 10, 7, 9)
	d.carve(9, 10, 10, 9)
	d.carve(20, 10, 9, 9, "X")
	d.carve(4, 6, 1, 1)
	d.carve(13, 6, 2, 1)
	d.carve(24, 6, 1, 1)
	d.carve(4, 9, 1, 1)
	d.carve(13, 9, 2, 1)
	d.set_cell(24, 9, "D")

	d.start = Vector2i(13, 17)
	d.key = Vector2i(27, 4)
	d.door = Vector2i(24, 9)

	d.add_obj("shelf", 1, 1, 2)
	d.add_obj("shelf", 5, 1, 3)
	d.add_obj("table", 3, 3, 2)
	d.add_obj("plant", 7, 5)
	d.add_obj("shelf", 9, 1, 2)
	d.add_obj("shelf", 16, 1, 3)
	d.add_obj("table", 11, 3, 5)
	d.add_obj("plant", 18, 5)
	d.add_obj("wardrobe", 20, 1, 2)
	d.add_obj("bed", 26, 1, 2, 2)
	d.add_obj("table", 22, 3, 2)
	d.add_obj("bed", 1, 11, 2, 2)
	d.add_obj("shelf", 6, 10, 2)
	d.add_obj("table", 4, 14, 2)
	d.add_obj("wardrobe", 1, 17, 2)
	d.add_obj("plant", 7, 18)
	d.add_obj("table", 10, 13, 3)
	d.add_obj("table", 15, 15, 3)
	d.add_obj("plant", 9, 10)
	d.add_obj("plant", 18, 10)

	d.add_monster([[2, 7], [13, 8], [27, 7], [27, 8], [13, 7], [2, 8]], 0)
	d.add_monster([[5, 4], [4, 7], [14, 4], [14, 7], [24, 7], [24, 3], [21, 5], [24, 7]], 2)
	d.add_monster([[16, 11], [10, 16], [14, 8], [4, 8], [4, 12], [5, 16], [4, 8], [14, 8]], 4)
	return d

# ===================================================================== FASE 2
static func _level2() -> LevelData:
	var d := LevelData.new(30, 20)
	d.theme = "cellar"
	d.card_title = "ANDAR 2"
	d.card_sub = "O PORÃO DO CORONEL"
	d.hint = "OS CABRAS TÃO MAIS ARRETADOS AQUI EMBAIXO.\nACHE A CHAVE E A ESCADA, MEU REI."
	d.obj_key = "ACHE A CHAVE"
	d.obj_door = "ABRA O PORTÃO"
	d.obj_exit = "VEJA O QUE TEM LÁ DENTRO"
	d.exit_mode = "end"
	d.monster_speed = 1.1

	d.carve(1, 1, 11, 5)
	d.carve(1, 7, 11, 6)
	d.carve(1, 14, 11, 5)
	d.carve(16, 1, 13, 5)
	d.carve(16, 7, 13, 6)
	d.carve(16, 14, 13, 5)
	d.carve(13, 1, 2, 18)
	d.carve(12, 3, 1, 1)
	d.carve(12, 9, 1, 1)
	d.carve(12, 16, 1, 1)
	d.carve(15, 2, 1, 1)
	d.carve(15, 10, 1, 1)
	d.carve(15, 15, 1, 1)
	# alcova atrás do portão: qualquer passo lá dentro dispara a cutscene da emboscada
	for yy in range(1, 6):
		d.set_cell(24, yy, "#")
	d.set_cell(24, 3, "D")
	d.carve(25, 1, 4, 5, "T")

	d.start = Vector2i(3, 17)
	d.key = Vector2i(2, 2)
	d.door = Vector2i(24, 3)

	d.add_obj("shelf", 1, 1, 3)
	d.add_obj("barrel", 1, 5)
	d.add_obj("table", 5, 3, 2)
	d.add_obj("crate", 9, 1, 2)
	d.add_obj("barrel", 11, 5)
	d.add_obj("bed", 1, 8, 2, 2)
	d.add_obj("table", 6, 10, 3)
	d.add_obj("crate", 10, 7, 2)
	d.add_obj("barrel", 1, 12)
	d.add_obj("barrel", 11, 12)
	d.add_obj("shelf", 1, 14, 3)
	d.add_obj("table", 6, 16, 2)
	d.add_obj("crate", 9, 14)
	d.add_obj("barrel", 10, 18)
	d.add_obj("barrel", 11, 18)
	d.add_obj("shelf", 17, 1, 3)
	d.add_obj("bed", 16, 4, 2, 2)
	d.add_obj("table", 19, 4, 3)
	d.add_obj("barrel", 22, 1)
	d.add_obj("barrel", 22, 5)
	d.add_obj("table", 18, 8, 2)
	d.add_obj("bed", 25, 9, 2, 2)
	d.add_obj("crate", 21, 11, 2)
	d.add_obj("barrel", 28, 7)
	d.add_obj("barrel", 28, 12)
	d.add_obj("table", 20, 16, 3)
	d.add_obj("shelf", 25, 14, 4)
	d.add_obj("barrel", 28, 18)
	d.add_obj("crate", 17, 18)

	d.add_monster([[13, 2], [13, 17], [14, 17], [14, 2]], 0)
	d.add_monster([[4, 2], [10, 4], [13, 3], [10, 9], [4, 11], [8, 8], [13, 9]], 3)
	d.add_monster([[17, 3], [22, 4], [14, 5], [17, 9], [27, 11], [21, 9], [14, 12]], 0)
	d.add_monster([[18, 16], [26, 16], [24, 18], [14, 15], [14, 12], [20, 10], [27, 8]], 1)
	return d

# ===================================================================== FASE 3 (a cela)
static func _level3() -> LevelData:
	var d := LevelData.new(28, 16)
	d.theme = "cellar"
	d.combat = true
	d.card_title = "ANDAR 3"
	d.card_sub = "A CELA"
	d.hint = "VOCÊ TÁ PRESO NUMA CELA...\nOLHE EMBAIXO DO TRAVESSEIRO DA CAMA (E)."

	d.carve(1, 1, 8, 6)           # a cela
	d.carve(10, 1, 11, 6)         # salão da masmorra
	for yy in range(1, 7):
		d.set_cell(9, yy, "G")    # grade
	d.set_cell(9, 4, "B")         # porta da cela
	d.carve(15, 7, 2, 1)
	d.carve(1, 8, 26, 2)          # corredor
	d.carve(10, 11, 9, 4)         # sala do guarda
	d.carve(14, 10, 2, 1)
	d.carve(1, 11, 7, 4)          # depósito
	d.carve(4, 10, 1, 1)
	d.carve(20, 11, 7, 4)         # sala da saída
	d.set_cell(23, 10, "D")       # porta da saída
	d.set_cell(23, 13, "Z")

	d.start = Vector2i(4, 4)
	d.door = Vector2i(23, 10)

	d.add_obj("cot", 1, 1, 2, 2)
	d.add_obj("ironbed", 6, 1, 2, 2)
	d.add_obj("bucket", 7, 5)
	d.add_obj("blanket", 2, 5, 2, 1)
	d.add_obj("table", 12, 2, 3)
	d.add_obj("barrel", 20, 1)
	d.add_obj("barrel", 20, 6)
	d.add_obj("table", 11, 12, 3)
	d.add_obj("barrel", 17, 11)
	d.add_obj("barrel", 18, 11)
	d.add_obj("crate", 17, 14, 2)
	d.add_obj("crate", 1, 11, 2)
	d.add_obj("barrel", 7, 11)
	d.add_obj("table", 4, 13, 2)
	d.add_obj("barrel", 26, 11)
	d.add_obj("crate", 20, 14)

	d.add_pickup("medkit", 6, 12)
	d.add_pickup("cuscuz", 2, 13)

	d.add_monster([[12, 13], [16, 12]], 0)      # o guarda (rota real definida em CellLevel)
	return d

# ===================================================================== FASE 4 (o esconderijo)
static func _level4() -> LevelData:
	var d := LevelData.new(36, 22)
	d.theme = "adobe"
	d.combat = true
	d.card_title = "ANDAR 4"
	d.card_sub = "A FUGA"
	d.hint = "SEM ARMAS: OS CAPANGAS TÃO ARMADOS E VOCÊ NÃO!\nESCONDA-SE E SEGURE E PERTO DE UM DESATENTO\nPRA ESTRANGULAR. CORPO ACHADO = ALARME GERAL!"
	d.obj_key = "ACHE A CHAVE DO PORTÃO"
	d.obj_door = "ABRA O PORTÃO"
	d.obj_exit = "FUJA!"
	d.monster_speed = 1.0

	d.carve(1, 1, 10, 10)         # cozinha
	d.carve(12, 1, 11, 10)        # salão
	d.carve(24, 1, 11, 10)        # quarto do Lampião
	d.carve(1, 12, 34, 2)         # corredor
	d.carve(1, 15, 8, 6)          # onde você sai
	d.carve(10, 15, 9, 6)         # enfermaria
	d.carve(20, 15, 8, 6)         # depósito
	d.carve(29, 15, 6, 6)         # sala do portão
	d.carve(5, 11, 1, 1)
	d.carve(16, 11, 2, 1)
	d.carve(29, 11, 1, 1)
	d.carve(4, 14, 1, 1)
	d.carve(13, 14, 1, 1)
	d.carve(23, 14, 1, 1)
	d.set_cell(31, 14, "D")
	d.set_cell(31, 18, "Z")

	d.start = Vector2i(3, 18)
	d.key = Vector2i(33, 4)
	d.door = Vector2i(31, 14)

	# cozinha
	d.add_obj("shelf", 1, 1, 3)
	d.add_obj("barrel", 9, 1)
	d.add_obj("barrel", 10, 1)
	d.add_obj("table", 5, 4, 3)
	d.add_obj("table", 1, 6, 2)
	d.add_obj("crate", 1, 9, 2)
	d.add_obj("barrel", 10, 9)
	# salão
	d.add_obj("shelf", 19, 1, 4)
	d.add_obj("table", 14, 4, 6)
	d.add_obj("table", 14, 7, 3)
	d.add_obj("plant", 12, 1)
	d.add_obj("plant", 22, 10)
	d.add_obj("barrel", 12, 6)
	# quarto do Lampião
	d.add_obj("wardrobe", 24, 1, 2)
	d.add_obj("bed", 32, 1, 2, 2)
	d.add_obj("table", 27, 2, 3)
	d.add_obj("table", 28, 6, 3)
	d.add_obj("shelf", 30, 9, 3)
	d.add_obj("barrel", 34, 9)
	# início
	d.add_obj("table", 6, 17, 2)
	d.add_obj("barrel", 1, 20)
	d.add_obj("barrel", 2, 20)
	d.add_obj("crate", 8, 20)
	# enfermaria
	d.add_obj("bed", 11, 16, 2, 2)
	d.add_obj("bed", 15, 16, 2, 2)
	d.add_obj("shelf", 11, 20, 4)
	d.add_obj("plant", 18, 20)
	# depósito
	d.add_obj("crate", 20, 15, 2)
	d.add_obj("barrel", 26, 15)
	d.add_obj("barrel", 27, 15)
	d.add_obj("table", 21, 18, 3)
	d.add_obj("crate", 26, 19, 2)
	# sala do portão
	d.add_obj("barrel", 29, 20)
	d.add_obj("barrel", 34, 20)
	d.add_obj("table", 33, 17, 2)

	d.add_pickup("medkit", 12, 19)
	d.add_pickup("medkit", 17, 18)
	d.add_pickup("medkit", 25, 3)
	d.add_pickup("cuscuz", 8, 3)
	d.add_pickup("queijo", 4, 8)
	d.add_pickup("tapioca", 21, 2)
	d.add_pickup("rapadura", 25, 17)
	d.add_pickup("pacoca", 31, 7)
	d.add_pickup("carne", 7, 19)

	d.add_monster([[2, 12], [33, 13], [33, 12], [2, 13]], 1)
	d.add_monster([[3, 3], [8, 3], [8, 9], [3, 8]], 0)
	d.add_monster([[14, 2], [21, 2], [21, 9], [14, 9]], 0)
	d.add_monster([[20, 5], [17, 10], [10, 12], [17, 12]], 2)
	d.add_monster([[26, 3], [32, 3], [32, 8], [26, 8], [27, 5]], 0)
	d.add_monster([[11, 18], [17, 18], [14, 13], [22, 17], [26, 19], [22, 16]], 0)
	return d
