extends Node2D

@onready var characters_data = Global.characters_data
@onready var owned_characters = Global.owned_characters
@onready var random_character = get_random_character_by_rarity(get_random_rarity())
@onready var icon_display: TextureRect = $TextureRect
@onready var label = $Label
@onready var normalBG = $NormalBG
@onready var basicBG = $BasicSummonBG
@onready var summon_button_pressed = false
@onready var basic_sumnmon_crystal: Node2D = $Basic_summon_crystal
@onready var rare_sumnmon_crystal: Node2D = $Rare_summon_crystal
@onready var epic_sumnmon_crystal: Node2D = $Epic_summon_crystal
var glow_duration: float = 0.5
	
func _ready() -> void:
	Global.next_opening_item = false
	Global.in_summon = true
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

func _on_button_pressed() -> void:
	if Global.BasicSummonCrystal > 0 and summon_button_pressed == false:
		summon_button_pressed = true
		var chosen = get_random_character_by_rarity(get_random_rarity())
		print(chosen)
		basic_transition()
		Global.BasicSummonCrystal -= 1
		Global.spawn_only_once = true
		Global.summon_spawn = true
		random_character = chosen
		print("Nahodne vybrana postava: ", random_character["name"])
		await get_tree().create_timer(1.0).timeout
		add_character_to_owned(random_character["name"])
		add_new_scene()
		var spawner_scene = load(random_character["spawner_path"])
		var spawner_instance = spawner_scene.instantiate()
		spawner_instance.position = Vector2(900,350)
		spawner_instance.scale *= 5
		var spawner_layer = CanvasLayer.new()
		spawner_layer.layer = 2  # Vyšší než canvas_layer
		spawner_layer.add_child(spawner_instance)
		add_child(spawner_layer)
		#PRIDAME TRAINING DUMMYHO
		spawner_scene = load("res://Characters/Enemy/training_dummy.tscn")
		spawner_instance = spawner_scene.instantiate()
		spawner_instance.position = Vector2(320,350)
		spawner_instance.scale *= 5
		var spawner_layer_2 = CanvasLayer.new()
		spawner_layer.layer = 2 # Vyšší než canvas_layer
		spawner_layer.add_child(spawner_instance)
		add_child(spawner_layer_2)
		GameSaveGl.save_game()
	else:
		print("Nemáš dostatek BasicSummonCrystalů")
		
#funkce na animaci pri odemknuti jednotky
func add_new_scene():
	var new_scene = load("res://Scenes/MainScenes/summonBaner.tscn").instantiate()
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 1
	canvas_layer.add_child(new_scene)
	add_child(canvas_layer)  # Přidá novou scénu jako dítě hlavní scény
	new_scene.visible = true

func _on_button_2_pressed() -> void:
	Global.spawn_only_once = false
	Global.summon_spawn = false
	
func get_random_rarity() -> int:
	var rarity_chance = randf()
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

func basic_transition():
	var tween = create_tween()
	tween.tween_property(normalBG, "modulate:a", 0.0, 1.5)
	tween.tween_callback(normalBG.set_visible.bind(false))
