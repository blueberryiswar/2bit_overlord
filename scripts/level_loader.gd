class_name LevelLoader
extends RefCounted

const SIZE : int = 16

# Paths instead of preloads, because the hero scripts need GameManager to exist first.
const HEROES : Dictionary[String, String] = {
	"r": "res://objects/heroes/rogue.tscn",
	"m": "res://objects/heroes/mage.tscn",
	"k": "res://objects/heroes/knight.tscn",
	"w": "res://objects/heroes/wizard.tscn",
	"h": "res://objects/heroes/hunter.tscn",
	"c": "res://objects/heroes/crusader.tscn",
	"g": "res://objects/heroes/king.tscn",
	"p": "res://objects/heroes/paladin.tscn", 
}


# load_file expects a file with the level.
# formating is:
# name: name of the level
# [map]
# 16x16 ASCII block representing the map
# [waves]
# delay:units
# eg: 20:k,k,k,m,w,r
# one row per wave
static func load_file(path: String) -> LevelData:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Can't open %s (error %d)" % [path, FileAccess.get_open_error()])
		return null

	var data : LevelData = LevelData.new()
	var section : String = "header"
	var line_no : int = 0

	while not file.eof_reached():
		var line := file.get_line()
		line_no += 1
		var trimmed := line.strip_edges()

		if trimmed.is_empty() or trimmed.begins_with(";"):
			# commentary or empty line
			continue
		if trimmed == "[map]":
			section = "map"
			continue
		if trimmed == "[waves]":
			section = "waves"
			continue

		match section:
			# base sections for various map/level wide variables, currently only name
			"header":
				var kv := trimmed.split(":", true, 1)
				if kv.size() == 2:
					match kv[0].strip_edges():
						"name": data.level_name = kv[1].strip_edges()
						"creator": data.level_creator = kv[1].strip_edges()
			# 16x16 block representing the map in ASCII
			"map":
				if line.length() != SIZE:
					push_error("%s:%d row has %d characters, expected %d" % [path, line_no, line.length(), SIZE])
					return null
				var y := data.rows.size()
				data.rows.append(line)
				for x in SIZE:
					match line[x]:
						"E": data.entrance = Vector2i(x, y)
						"T": data.treasure = Vector2i(x, y)
						"G": data.exits.append(Vector2i(x, y))
			# one line per wave
			"waves":
				var parts := trimmed.split(":")
				var wave := Wave.new()
				wave.spawn_delay = max(float(parts[0]), 1.5)
				for code in parts[1].split(","):
					code = code.strip_edges()
					if not HEROES.has(code):
						push_error("unknown hero '%s'" % code)
					wave.enemies.append(load(HEROES[code]))
				data.waves.append(wave)

	if data.rows.size() != SIZE:
		push_error("%s: map has %d rows, expected %d" % [path, data.rows.size(), SIZE])
		return null
	if data.entrance.x < 0 or data.treasure.x < 0 or data.exits.size() == 0:
		push_error("%s: map needs an E, a T and a G" % path)
		return null
	return data
