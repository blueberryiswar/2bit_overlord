class_name DodgeAbility
extends CustomAbility

@export_range(0.0, 1.0) var chance : float = 0.3

func avoids_trap(hero: Hero, _trap: Node) -> bool:
	if randf() >= chance:
		return false
	hero.flash(Color.WHITE)
	return true
