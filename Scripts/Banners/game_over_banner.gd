extends Control

@onready var rewards_container = $HBoxContainer
@onready var label = $Label
@onready var button = $Button
@export var separace = -180 #vzdálenost mezi ikonkami v HBoxContaineru

func _ready():
	Global.next_opening_unit = false
	Global.next_opening_item = false
	$HBoxContainer.add_theme_constant_override("separation", separace)
	self.visible = false  # Skryje banner na začátku
	button.pressed.connect(_on_button_pressed)
	if Global.levels_done[str(Global.level_number)] == true: #tohle zobrazím, pokud byl už level jednou poražen
		#show_rewards([{ "type": "summon_crystal", "id": "Basic", "amount": 99 }]) #opakující odměna je jen dřevo
		show_rewards([{ "type": "wood", "id": "Wood", "amount": 99 }])
	else:
		show_rewards(Global.level_rewards[str(Global.level_number)]) #vybírám, které rewardy dostanu, když porazím lvl poprvé
func show_banner(level_number):
	self.visible = true  # Zobrazí UI pruh
	label.text = "❌ Báze zničena! Level " + str(level_number) + " prohraný!"
	
	# Animace průhlednosti (Tween)
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.5)  # Zviditelní pruh během 0.5s
func _process(delta: float) -> void:
	if Global.turn_to_item == true:
		Global.turn_to_item = false
		open_item_animation()
func _on_button_pressed():
	GameSaveGl.save_game()
	print("Z gameover banneru, puštěn příkaz GameSaveGl.save_game()")
	Global.selected_characters.clear()
	print("selected_characters promazano z game_over_banneru")
	if Global.next_opening_unit == false and Global.next_opening_item == false: #není tam jednotka ani item
		if Global.level_number <= 10: #zda ji je skeleton level
			get_tree().change_scene_to_file("res://Scenes/MainScenes/skeleton_level_selection.tscn") 
		if Global.level_number <= 20 and Global.level_number > 10:
			get_tree().change_scene_to_file("res://Scenes/MainScenes/orc_levels_selection.tscn") 
			print("Z GAME OVER BANNER RADEK 35 NEVÍM KAM MÁM TED PREPNOUT SCENU")
	if Global.next_opening_unit == true: #pokud je tam jednotka
		print("opening se spustil")
		Global.in_level_banner = true
		$".".visible = false
		if Global.new_unit_data != {}: #je tam jednotka
			print("pusti se animace")
			play_next_animation()
	elif Global.next_opening_item == true: #je tam item
		Global.in_level_banner = true
		print("elif se spustil")
		$".".visible = false
		#make_item_icon()
		open_item_animation()
func set_level_name(level_name):
	$Label.text = str("Victory: Level ",level_name)

var reward_display_scene = preload("res://Scenes/Levels/reward_display.tscn")

func show_rewards(rewards: Array):
	rewards_container.get_children().map(func(c): c.queue_free())

	for i in range(rewards.size()):
		var reward = rewards[i]
		print("reward přidán ", reward)

		var reward_ui = reward_display_scene.instantiate()
		reward_ui.set_reward_data(reward)
		rewards_container.add_child(reward_ui)

		# Přidáme přepážku, ale ne za poslední odměnu
		if i < rewards.size() - 1:
			var separator = ColorRect.new()
			separator.color = Color(1, 1, 1, 0.15)  # světle šedá, poloprůhledná
			separator.custom_minimum_size = Vector2(4, 64)  # tenká svislá čára
			rewards_container.add_child(separator)

func play_next_animation():
	var chosen = Global.new_unit_data
	print(chosen)
	Global.spawn_only_once = true
	Global.summon_spawn = true
	print("Nahodne vybrana postava: ", chosen["name"])
	#Summon.add_character_to_owned(chosen["name"])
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

func open_item_animation():
	var pick_item = Global.new_item_name
	var ItemIconScene = preload("res://Scenes/Ikons/uni_item_icon.tscn")
	if ItemManager.items.has(pick_item):
		var item_icon_tex = load(ItemManager.items_icon[pick_item])
		if item_icon_tex:
			var icon_node = ItemIconScene.instantiate()
			icon_node.name = pick_item
			var name_rarity = ItemManager.get_rarity_from_item_name(pick_item)
			print(name_rarity,"ASDADADASDA")
			icon_node.rarity = ItemManager.get_nuber_rarity(name_rarity)
			var tex_node = TextureRect.new()
			tex_node.custom_minimum_size = Vector2(45,45)
			tex_node.texture = item_icon_tex
			icon_node.add_child(tex_node)
			icon_node.item_name = pick_item
			icon_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_node.custom_minimum_size = Vector2(45,45)
			icon_node.menu_ref_item = self
			ItemManager.add_item_to_storage(pick_item)
			var new_scene = load("res://Scenes/MainScenes/item_banner.tscn").instantiate()
			var hbox_container = new_scene.get_node("HBoxContainer")
			if hbox_container:
				hbox_container.add_child(icon_node)
			else:
				print("CHYBA: Uzel 'HBoxContainer' nebyl nalezen v item_banner.tscn")
			var canvas_layer = CanvasLayer.new()
			canvas_layer.layer = 1
			canvas_layer.add_child(new_scene)
			add_child(canvas_layer)
			new_scene.visible = true
