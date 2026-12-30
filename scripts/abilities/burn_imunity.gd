class_name BurnImmunityAbility
extends CustomAbility

func blocks_effect(_hero: Hero, effect: StatusEffect) -> bool:
	return effect is BurnEffect
