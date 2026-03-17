extends Button

func get_random_rarity() -> int:
	var rarity_chance = randf()
	if rarity_chance < 0.5:
		return 1  # Common
	elif rarity_chance < 0.75:
		return 2  # Uncommon
	elif rarity_chance < 0.9:
		print("nemas rare unity")
		return 2  # Rare
	elif rarity_chance < 0.98:
		print("nemas epic unity")
		return 2  # Epic
	else:
		print("nemas legendary unity")
		return 2  # Legendary


func _on_pressed() -> void:
	var chosen = get_random_character_by_rarity(get_random_rarity())
	print(chosen.name)
var characters_data = Global.characters_data

func get_random_character_by_rarity(rarity: int) -> Dictionary:
	var filtered = characters_data.filter(func(c): return int(c.rarity) == rarity)

	if filtered.size() > 0:
		return filtered.pick_random()
	else:
		print(rarity)
		return filtered.pick_random()  # nebo null, nebo jiná výchozí hodnota
