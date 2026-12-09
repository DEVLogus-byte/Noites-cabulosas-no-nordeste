class_name SaveGame
extends RefCounted
## Sistema de saves (um slot, autosave no início de cada fase).
## Fica em user://noites_cabulosas.save. No navegador, o Godot guarda isso no IndexedDB
## do site, então o progresso continua lá depois de fechar a aba.

const PATH := "user://noites_cabulosas.save"
const VERSION := 1
const LEVEL_NAMES := ["O CASARÃO", "O PORÃO", "A CELA", "A FUGA", "O LAMPIÃO"]

static func write(level: int, landing: bool) -> void:
	var prev := read()
	# "max_level" = fase mais avançada já alcançada (as fases do seletor liberam até ela)
	var mx := maxi(level, int(prev.get("max_level", prev.get("level", 0))))
	# um novo jogo não apaga a escolha do casal nem os capangas vivos já salvos
	var ch := Game.choice
	if ch == "" and not prev.is_empty():
		ch = str(prev.get("choice", ""))
	var ga := Game.guards_alive
	if level < 4 and not prev.is_empty():
		ga = int(prev.get("guards_alive", 0))
	var d := {
		"version": VERSION,
		"level": level,
		"max_level": mx,
		"landing": landing,
		"choice": ch,
		"has_gun": Game.has_gun,
		"has_knife": Game.has_knife,
		"guards_alive": ga,
	}
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		push_warning("Não foi possível salvar o jogo.")
		return
	f.store_string(JSON.stringify(d))
	f.close()

## Devolve o save ou um Dictionary vazio se não existir / estiver inválido.
static func read() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return {}
	var parsed = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	if int(parsed.get("version", 0)) != VERSION:
		return {}
	var lv := int(parsed.get("level", -1))
	if lv < 0 or lv >= LEVEL_NAMES.size():
		return {}
	return parsed

## Fase mais avançada já alcançada (-1 se não houver save).
static func max_level() -> int:
	var d := read()
	if d.is_empty():
		return -1
	return int(d.get("max_level", d["level"]))

static func exists() -> bool:
	return not read().is_empty()

static func erase() -> void:
	var da := DirAccess.open("user://")
	if da != null and da.file_exists(PATH.get_file()):
		da.remove(PATH.get_file())
