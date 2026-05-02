extends Area2D

var units_in_range: Array = []

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D):
	# Přidal jsem raději i pojistku "not in", aby se někdo nepřidal 2x
	if body.is_in_group("Enemy") and not body in units_in_range:
		units_in_range.append(body)


func _on_body_exited(body: Node2D):
	if body.is_in_group("Enemy"):
		units_in_range.erase(body)
