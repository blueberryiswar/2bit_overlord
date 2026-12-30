class_name SummonAbility
extends CustomAbility

@export var scene : PackedScene

func on_spawn(hero: Hero) -> void:
	if hero.path_queue.is_empty():
		return
	var pet : Hero = scene.instantiate()
	pet.set_pathfinder(hero.pathfinder)
	hero.get_parent().add_child(pet)
	# start one tile ahead and follow the same path
	pet.path_queue = hero.path_queue.duplicate()
	pet.global_position = pet.path_queue.pop_front()
	pet.lastPosition = pet.global_position
	GameManager.hero_summoned.emit()
