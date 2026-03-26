extends Node2D

@onready var characters_data = Global.characters_data
@onready var owned_characters = Global.owned_characters
@onready var random_character = get_random_character_by_rarity(get_random_rarity())
var last_summoned_name: String =  ""

func add_character_to_owned(character_name: String):
	for character in characters_data:
		if character["name"] == character_name:
			# Zkontrolujeme, zda už postava není ve vlastněných
			for owned in owned_characters:
				if owned["name"] == character_name:
					Global.new_unit = false
					print("⚠️ Postava", character_name, "už je ve vlastněných!")
					print(character_name," Dostane LVL +1, protože už je ve vlastněných")
					Global.level_up(character_name)
					return
			# Přidáme postavu do owned_characters
			owned_characters.append(character.duplicate(true))
			print("✅ Přidána postava:", character_name)
			Global.new_unit = true
			return  

	print("❌ Postava ", character_name, " nebyla nalezena v characters_data.")

func get_random_rarity() -> int:
	var rarity_chance = randf()
	
	if Global.owned_characters.size() <= 2:
		rarity_chance = randf_range(0.51, 1.0)
		print("Zaručená Uncommon nebo lepší")
	
	if rarity_chance < 0.5:
		return 1  # Common
	elif rarity_chance < 0.75:
		return 2  # Uncommon
	elif rarity_chance < 0.9:
		print("nemas rare unity")
		return 3 # Rare
	elif rarity_chance < 0.98:
		print("nemas epic unity")
		return 2  # Epic
	else:
		print("nemas legendary unity")
		return 2  # Legendary

func get_random_character_by_rarity(rarity: int) -> Dictionary:
	var filtered = characters_data.filter(func(c): return int(c.rarity) == rarity)

	if filtered.size() > 0:
		return filtered.pick_random()
	else:
		print(rarity)
		return filtered.pick_random()  # nebo null, nebo jiná výchozí hodnota

func add_new_scene():
	var new_scene = load("res://Scenes/MainScenes/summonBaner.tscn").instantiate()
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 1
	canvas_layer.add_child(new_scene)
	add_child(canvas_layer)  # Přidá novou scénu jako dítě hlavní scény
	new_scene.visible = true
