class_name CustomAbility
extends Resource

func on_spawn(_hero: Hero) -> void:
	pass

func avoids_trap(_hero: Hero, _trap: Node) -> bool:
	return false

func blocks_effect(_hero: Hero, _effect: StatusEffect) -> bool:
	return false
