extends TileMapLayer

const TILE_FLOOR : Vector2i = Vector2i(7,0)
const TILE_SOLID : Vector2i = Vector2i(6,0)
const TILE_DIGGABLE : Array[Vector2i] = [Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(3,0), Vector2i(4,0)]
const TILE_CHEST : Vector2i = Vector2i(9,0)


var pos_chest : Vector2i = Vector2i.ZERO

@export var trap_scenes : Dictionary[GameManager.BuildType, PackedScene] = {}
@export var treasure_scene : PackedScene

var occupied_spaces : Dictionary = {}
var build_active : bool = false

func _input(event):
	# Mouse in viewport coordinates.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and GameManager.build_phase:
		var current_pos = get_local_mouse_position()
		try_to_build(current_pos)
		build_active = true
		
	if event is InputEventMouseButton and event.pressed == false and event.button_index == MOUSE_BUTTON_LEFT and GameManager.build_phase:
		build_active = false

func _process(_delta: float) -> void:
	if build_active and Input.is_action_pressed("build"):
		var current_pos = get_local_mouse_position()
		try_to_build(current_pos)
		
func build_from(data: LevelData) -> void:
	for y in 16:
		for x in 16:
			var cell := Vector2i(x, y)
			match data.rows[y][x]:
				"#": set_cell(cell, 0, TILE_SOLID)
				"0": set_cell(cell, 0, TILE_DIGGABLE.pick_random())
				"T": set_cell(cell, 0, TILE_FLOOR); pos_chest = cell
				_:   set_cell(cell, 0, TILE_FLOOR)   # '.', E, G
	place_treasure()

func transition() -> void:
	for y in 16:
		for x in 16:
			await get_tree().create_timer(0.01).timeout
			set_cell(Vector2i(x, y), 0, TILE_SOLID)

func try_to_build(current_pos : Vector2):
	# check if within map area
	if current_pos.x < 0 or current_pos.y < 0 or current_pos.y > 255 or current_pos.x > 255:
		return
	if !GameManager.can_afford(GameManager.current_build_cost):
		return
	place_build(global_to_grid(current_pos), GameManager.current_build_type)

func place_build(map_coords: Vector2i, build_type : GameManager.BuildType) -> void:
	if build_type == GameManager.BuildType.DIG:
		if not is_wall(map_coords) or is_solid(map_coords):
			return
		GameManager.remove_gold(GameManager.current_build_cost)
		dig_into_wall(map_coords)
	elif trap_scenes.has(build_type):
		if not can_build_here(map_coords):
			return
		GameManager.remove_gold(GameManager.current_build_cost)
		var trap = trap_scenes[build_type].instantiate()
		trap.global_position = to_global(grid_to_global(map_coords))
		trap.set_tile_map(self)
		get_tree().current_scene.add_child(trap)
		trap.trap_removed.connect(_on_trap_removed)
		set_occupant(map_coords, trap)

func can_build_here(map_coords: Vector2i) -> bool:
	if is_wall(map_coords) or is_occupied(map_coords):
			return false
	return true

func global_to_grid(current_pos : Vector2) -> Vector2i:	
	var x = floor(current_pos.x / tile_set.tile_size.x)
	var y = floor(current_pos.y / tile_set.tile_size.y)
	return Vector2i(x,y)

func grid_to_global(gridPos : Vector2i) -> Vector2:
	var x = gridPos.x * tile_set.tile_size.x
	var y = gridPos.y * tile_set.tile_size.y
	return Vector2(x,y)

func is_wall(gridPos : Vector2i) -> bool:
	var data = get_cell_tile_data(gridPos)
	return data != null and data.get_custom_data("wall")
	
func is_solid(gridPos : Vector2i) -> bool:
	var data = get_cell_tile_data(gridPos)
	return data != null and data.get_custom_data("solid")

func dig_into_wall(gridPos:Vector2i) -> void:
	if is_wall(gridPos) and !is_solid(gridPos):
		set_cell(gridPos, 0, TILE_FLOOR)
	
func place_treasure():	
	var treasure = treasure_scene.instantiate()
	treasure.global_position = to_global(grid_to_global(pos_chest))
	get_tree().current_scene.add_child.call_deferred(treasure)
	dig_into_wall(pos_chest)
	set_occupant(pos_chest, treasure)

func is_occupied(pos: Vector2i) -> bool:
	return occupied_spaces.has(pos)

func get_occupant(pos: Vector2i):
	return occupied_spaces.get(pos)

func set_occupant(pos: Vector2i, occupant: Node) -> void:
	occupied_spaces[pos] = occupant

func clear_occupant(pos: Vector2i) -> void:
	occupied_spaces.erase(pos)
	
func _on_trap_removed(pos: Vector2) -> void:
	clear_occupant(global_to_grid(pos))
