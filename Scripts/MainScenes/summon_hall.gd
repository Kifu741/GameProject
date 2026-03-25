extends Node2D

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

func _on_button_pressed() -> void:
	if Global.BasicSummonCrystal > 0 and summon_button_pressed == false:
		summon_button_pressed = true
		var chosen = Summon.get_random_character_by_rarity(Summon.get_random_rarity())
		print(chosen)
		Summon.last_summoned_name = chosen["name"] #posíla jmeno do banneru
		basic_transition()
		Global.BasicSummonCrystal -= 1
		Global.spawn_only_once = true
		Global.summon_spawn = true
		print("Nahodne vybrana postava: ", chosen["name"])
		await get_tree().create_timer(1.0).timeout
		Summon.add_character_to_owned(chosen["name"])
		Summon.add_new_scene()
		var spawner_scene = load(chosen["spawner_path"])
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

func _on_button_2_pressed() -> void:
	Global.spawn_only_once = false
	Global.summon_spawn = false

func basic_transition():
	var tween = create_tween()
	tween.tween_property(normalBG, "modulate:a", 0.0, 1.5)
	tween.tween_callback(normalBG.set_visible.bind(false))
