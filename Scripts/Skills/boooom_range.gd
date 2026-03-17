extends Area2D

var units_in_range: Array = []

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# 1. Donutíme auru, ať okamžitě updatuje svou pozici ve světě
	force_update_transform()
	
	await get_tree().physics_frame
	
	# 2. Vytáhneme si všechna těla a VYPÍŠEME JE DO KONZOLE
	var bodies = get_overlapping_bodies()
	
	for body in bodies:
		if body.is_in_group("Enemy") and not body in units_in_range:
			units_in_range.append(body)
			print("✅ Přidán existující nepřítel: ", body.name)

func _on_body_entered(body: Node2D):
	# Přidal jsem raději i pojistku "not in", aby se někdo nepřidal 2x
	if body.is_in_group("Enemy") and not body in units_in_range:
		units_in_range.append(body)

func _on_body_exited(body: Node2D):
	if body.is_in_group("Enemy"):
		units_in_range.erase(body)
