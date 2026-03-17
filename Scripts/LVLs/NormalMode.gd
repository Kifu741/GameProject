extends Node2D

@onready var character_selection = $CharacterSelection  # Najde uzel s výběrem postav
var level_number: int = Global.level_number  
@onready var enemy_base = $GoblinSpawn
@onready var my_base = $Base
@onready var loading_screen = $LoadingScreen
@onready var slots = [
	$IconSlot1,
	$IconSlot2,
	$IconSlot3,
	$IconSlot4,
	$IconSlot5,
]
@onready var konec = false


func _ready():
	loading_screen.visible = true
	add_icons()
	add_respawn_count()
	await get_tree().process_frame  # Počkej 1 frame, aby se vše načetlo správně
	enemy_base.base_padla.connect(_on_base_done)
	my_base.my_camp_gone.connect(_my_camp_gone)
	Engine.time_scale = 0.1
	await get_tree().create_timer(0.2).timeout
	Engine.time_scale = 1.0
	loading_screen.visible = false
	Global.my_base_HP = EnemySpawnersList.enemy_base_hp[Global.level_number]
	Global.in_LVL = true
	Global.in_summon = false

	
	var character_selection = get_node_or_null("CharacterSelection")
	if not character_selection:
		print("❌ CharacterSelection stále neexistuje!")
		return

	# Připojení signálu
	if character_selection.has_signal("character_selected"):
		character_selection.connect("character_selected", Callable(self, "_on_character_selected"))
		print("✅ Signál character_selected připojen!")
	else:
		print("❌ CharakterSelection NEMÁ signál character_selected!")
		
		await get_tree().process_frame  # Počkej na inicializaci
		print("🎮 Spuštěna hra!")

	# Načteme postavy z Global Ally
	for character in Global.selected_characters:
		# Načtení scény spawnera
		var spawner_scene = load(character.spawner)
		if spawner_scene:
			# Vytvoření instance scény
			var spawner_instance = spawner_scene.instantiate()
			spawner_instance.position = Vector2(140,20)
			
			# Přidání instance spawnera do proměnné se spawnery
			self.add_child(spawner_instance)
			print(spawner_instance.get_path()," CESTA")
			print("✅ Spawner přidán jako dítě do scény.")
		else:
			print("❌ Nepodařilo se načíst spawner scénu:", character.spawner)
	#Načteme postavy z Enemy
	for spawner in EnemySpawnersList.enemy_spawners[str(level_number)]:
		# Načtení scény spawnera
		var spawner_scene = load(spawner)
		if spawner_scene:
			# Vytvoření instance scény, spawn Enemy
			var spawner_instance = spawner_scene.instantiate()
			spawner_instance.position = Vector2(-130,20) 
			# Přidání instance spawnera jako dítě do aktuální scény
			self.add_child(spawner_instance)
			print("✅ Spawner přidán jako dítě do scény.")




func _on_character_selected(icon_instance, character_name, spawner_path):
	print("🔥 Vybraná postava:", character_name)
	print("📌 Spawner Path:", spawner_path)

func _on_base_done():
	if konec == false:
		add_new_scene(level_number)
		Global.complete_level(str(level_number))
		Global.selected_characters = []
		remove_respawn_count()
func _my_camp_gone():
	game_over_fade_and_quit()
	konec = true
	Global.selected_characters = []
	remove_respawn_count()
#Na ztmaveni a zpomaleni času
func game_over_fade_and_quit():
	# 1. Vytvoření FadeRect
	var fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.name = "FadeRect"
	fade_rect.size = get_viewport_rect().size
	fade_rect.anchor_right = 1
	fade_rect.anchor_bottom = 1
	fade_rect.z_index = 10000000
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.offset_left = -400
	fade_rect.offset_top = -400
	add_child(fade_rect)

	# 2. Okamžité zpomalení na 0.5
	Engine.time_scale = 0.5

	# 3. Tween na fade + zpomalení
	var tween = get_tree().create_tween()
	tween.tween_property(fade_rect, "color", Color(0, 0, 0, 1), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_method(Callable(self, "_set_time_scale"), 0.3, 0.1, 1).set_trans(Tween.TRANS_LINEAR)
	tween.tween_callback(Callable(self, "_on_game_over_fade_complete"))
	await get_tree().create_timer(1.4).timeout  # Čekáme jen 1 sekundu (trvání fade efektu)
	call_deferred("change_scene") # Přejdeme na novou scénu
	Engine.time_scale = 1

func change_scene():
	get_tree().change_scene_to_file("res://Scenes/MainScenes/MainScene.tscn")

func _set_time_scale(val: float) -> void:
	Engine.time_scale = val

func _on_game_over_fade_complete():
	Engine.time_scale = 1.0  # Reset zpět, pokud chceš
	get_tree().change_scene_to_file("res://Scenes/MainScenes/LevelSelection.tscn")

func add_new_scene(value_to_pass):
	var new_scene = load("res://Scenes/Levels/game_over_banner.tscn").instantiate()
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 100
	canvas_layer.add_child(new_scene)
	add_child(canvas_layer)  # Přidá novou scénu jako dítě hlavní scény
	new_scene.set_level_name(value_to_pass)
	new_scene.z_index = 10000
	new_scene.visible = true

func add_respawn_count():
	for jmeno in Global.postavy.keys():
		if jmeno in Global.respawn_count.keys():
			Global.respawn_count[jmeno] += int(Global.postavy[jmeno]/10)
			print("name: ",jmeno," Res.Count: ",Global.respawn_count[jmeno])

func remove_respawn_count():
	for jmeno in Global.postavy.keys():
		if jmeno in Global.respawn_count.keys():
			Global.respawn_count[jmeno] -= int(Global.postavy[jmeno]/10)
			print("name: ",jmeno," Res.Count: ",Global.respawn_count[jmeno])

func add_icons():
	var i = 0
	for unit in Global.selected_characters:
		if i >= slots.size():
			break
		var icon_scene: PackedScene = load(unit["icon"])
		if not icon_scene:
			push_error("Nelze načíst ikonu: " + str(unit["icon"]))
			continue
		var icon_instance = icon_scene.instantiate()
		icon_instance.set_meta("character_name", unit["name"])
		icon_instance.set_meta("spawner_path", unit["spawner"])
		icon_instance.visible = false
		var slot = slots[i]
		slot.add_child(icon_instance)
		icon_instance.position = Vector2(0,40)
		var visibility_timer = Timer.new()
		visibility_timer.wait_time = 0.3
		visibility_timer.one_shot = true
		add_child(visibility_timer)
		visibility_timer.timeout.connect(
			func():
				icon_instance.visible = true
				visibility_timer.queue_free()
		)
		visibility_timer.start()
		i += 1


func _on_button_pressed() -> void:
	$LeaveMenu.visible = true

func _unhandled_input(event):
	if event.is_action_pressed("esc"):
		$LeaveMenu.visible = true
