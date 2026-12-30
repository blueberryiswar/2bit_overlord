class_name LevelManager

extends Node2D

@export var waves : Array[Wave]

@export var pathfinder : Pathfinder
@export var tile_map : TileMapLayer
@export var avatar : PackedScene
@export var placeholder_list : Array = []

var remaining_enemies : int = 99

func _ready() -> void:
	var data := GameManager.load_current_level()
	if data != null:
		build_from(data)
	GameManager.hero_died.connect(on_hero_exit)
	GameManager.hero_escaped.connect(on_hero_exit)
	GameManager.number_of_waves = waves.size()
	GameManager.hero_summoned.connect(func(): remaining_enemies += 1)

func build_from(data: LevelData) -> void:
	tile_map.build_from(data)
	pathfinder.rebuild()
	if data.entrance.x >= 0:
		move_to_cell(get_tree().get_first_node_in_group("entrance"), data.entrance)
	if not data.exits.is_empty():
		var exit = get_tree().get_first_node_in_group("exit")
		# in exit.tscn the group is on the Area2D, so move its parent
		if exit is Area2D:
			exit = exit.get_parent()
		move_to_cell(exit, data.exits[0])
		for i in range(1, data.exits.size()):
			var extra_exit = exit.duplicate()
			add_child(extra_exit)
			move_to_cell(extra_exit, data.exits[i])
	if not data.waves.is_empty():
		waves = data.waves
		preview_wave(waves[0])
		

func preview_wave(wave: Wave) -> void:
	var start_pos := Vector2(28.0,-19.0)
	for enemy in wave.enemies:
		var placeholder = avatar.instantiate()
		placeholder.global_position = start_pos
		placeholder.set_sprite(enemy.placeholder_frame)
		placeholder.title = enemy.name
		placeholder.info = enemy.description
		add_child(placeholder)
		placeholder_list.append(placeholder)
		start_pos.x += 16.0

func move_to_cell(node: Node2D, cell: Vector2i) -> void:
	node.global_position = tile_map.to_global(tile_map.grid_to_global(cell))

func _process(_delta: float) -> void:
	if Input.is_action_pressed("ui_select") and GameManager.build_phase:
		try_to_start_wave()

func try_to_start_wave() -> void:
	pathfinder.update()
	var entrances = get_tree().get_nodes_in_group("entrance")
	var exits = get_tree().get_nodes_in_group("exit")

	# one reachable exit is enough
	var entrance_cell = tile_map.global_to_grid(entrances[0].global_position)
	if not exits.any(func(exit): return pathfinder.has_valid_path(entrance_cell, tile_map.pos_chest, tile_map.global_to_grid(exit.global_position))):
		return
	GameManager.build_phase = false
	wave_start()

func wave_start():
	if waves.size() < GameManager.wave:
		return
	var currentWave = waves[GameManager.wave - 1]
	# copy, because the spawner removes heroes from the array it is given
	var enemies : Array[HeroData] = currentWave.enemies.duplicate()
	remaining_enemies = enemies.size()
	var entrances = get_tree().get_nodes_in_group("entrance")
	
	for entrance in entrances:
		entrance.set_heroes(enemies)
		entrance.hero_spawned.connect(on_hero_spawn)
		var target = tile_map.pos_chest
		entrance.set_target(target)
		if currentWave.spawn_delay > 0:
			entrance.spawnDelay = currentWave.spawn_delay
		entrance.spawn_hero()
		
func end_wave():
	collect_remains()
	await get_tree().create_timer(1.0).timeout
	if GameManager.gold > 0 and GameManager.wave >= GameManager.number_of_waves:
		await tile_map.transition()
	GameManager.next_wave()
	preview_wave(waves[GameManager.wave - 1])
	GameManager.build_phase = true
		
func on_hero_exit() -> void:
	remaining_enemies -= 1
	if(remaining_enemies <= 0):
		await get_tree().create_timer(2.0).timeout
		end_wave()

func on_hero_spawn(_hero : HeroData) -> void:
	var ph = placeholder_list.pop_front()
	ph.queue_free()
	for placeholder in placeholder_list:
		placeholder.global_position.x -= 16

func collect_remains() -> void:
	var all_remains = get_tree().get_nodes_in_group("remains")
	
	for remains in all_remains:
		remains.collect_coin()
		remains.queue_free()
