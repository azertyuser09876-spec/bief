extends Node
## Journalisation structurée par catégorie et par niveau.
## Sans elle, l'IA des créatures et le réseau des lots suivants seront indébogables.
## Autoload nommé `Log` : vérifié, aucun conflit avec la fonction intégrée log().

enum Level { DEBUG, INFO, WARN, ERROR }

@export var min_level: Level = Level.INFO

var enabled_categories: PackedStringArray = ["core", "player", "world"]


func debug(category: String, message: String) -> void:
	_write(Level.DEBUG, category, message)


func info(category: String, message: String) -> void:
	_write(Level.INFO, category, message)


func warn(category: String, message: String) -> void:
	_write(Level.WARN, category, message)


func error(category: String, message: String) -> void:
	_write(Level.ERROR, category, message)


func _write(level: Level, category: String, message: String) -> void:
	if int(level) < int(min_level):
		return
	if not enabled_categories.has(category):
		return
	var tag: String = ["DBG", "INF", "WRN", "ERR"][int(level)]
	print("[%s][%s] %s" % [tag, category, message])
