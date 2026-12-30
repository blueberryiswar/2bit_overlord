class_name LevelData
extends RefCounted

var level_name : String = ""
var level_creator : String = ""
var rows : Array[String] = []
var entrance : Vector2i = Vector2i(-1,0)
var treasure : Vector2i = Vector2i(-1,0)
var exits : Array[Vector2i] = []
var waves : Array[Wave] = []
