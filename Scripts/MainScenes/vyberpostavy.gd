extends Control

signal character_selected(icon_instance, character_name, spawner_path)
var selected_level = Global.level_number
@onready var grid: GridContainer = $GridContainer
@onready var selected_container: HBoxContainer = $HBoxContainer
var allowed_units: int = Global.allowed_units[str(selected_level)] #nastavitelne v global
@onready var characters_data = Global.owned_characters

func _ready():
	missing_unit_visible()
	Global.game_end = false
	Global.spawn_only_once = false
	add_to_group("menu")
	Global.in_level_selection = true
	emit_signal("character_selected", null, "", null)
	if characters_data.is_empty():
		push_error("Žádná postava není definována!")
		return

	for data in characters_data:
		var icon_scene_path = data["icon"]
		var icon_scene = load(icon_scene_path)
		if not data.has("icon"):
			push_error("Slovník neobsahuje klíč 'icon': " + str(data))
			continue  
		if icon_scene is not PackedScene:
			push_error("Hodnota 'icon' není validní PackedScene: " + str(icon_scene))
			continue

		var icon_instance = icon_scene.instantiate()
		icon_instance.name = data.name  # Nastavíme jméno pro identifikaci

		# Přidáme meta data pro character_name a spawner_path
		icon_instance.set_meta("character_name", data.name)  # Uložíme jméno postavy
		icon_instance.set_meta("spawner_path", data.spawner_path)  # Přidáme spawner_path!
		icon_instance.set_meta("icon", data.icon)
		#icon_instance.set_ignore_texture_size(true)
		#icon_instance.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_instance.mouse_filter = Control.MOUSE_FILTER_PASS

		grid.add_child(icon_instance)
		print("pridano")
# Přidání funkce pro `selected_container` (aby podporoval drop)
func _can_drop_data(position, data):
	return data is TextureButton and selected_container.get_child_count() < 5
	
func _drop_data(position, data):
	var parent_container = data.get_parent()
	# Pokud přetahujeme do `selected_container`
	if parent_container == grid:
		# Přidáme do `selected_container`
		data.get_parent().remove_child(data)
		selected_container.add_child(data)
		var character_name = data.get_meta("character_name")
		var spawner_path = data.get_meta("spawner_path")
		var icon_path = data.get_meta("icon")
		emit_signal("character_selected", data, character_name, spawner_path)
		# Uložíme do Global.selected_characters
		Global.selected_characters.append({"name": character_name, "spawner": spawner_path, "icon": icon_path})
	# Pokud přetahujeme zpět do `grid`, odstraníme ji ze seznamu
	elif parent_container == selected_container:
		# Odstraníme z `selected_container`
		data.get_parent().remove_child(data)
		grid.add_child(data)

func _on_button_2_pressed() -> void:
	Global.selected_characters.clear()
	if Global.level_number <= 10:
		get_tree().change_scene_to_file("res://Scenes/MainScenes/skeleton_level_selection.tscn")
	elif Global.level_number <= 20:
		get_tree().change_scene_to_file("res://Scenes/MainScenes/orc_levels_selection.tscn")
	Global.in_level_selection = false

func _on_button_pressed() -> void:
	if Global.selected_characters != []:
		get_tree().change_scene_to_file("res://Scenes/Levels/LVL 1.1/LVL 1.1.tscn")
		Global.in_level_selection = false
	else:
		print("NENÍ NIKDO VYBRANÝ z vyberpostavy")
	
var vybrany: String

func move_icon_to_slot(clicked_icon: TextureButton) -> void: #TO SE STANE, KDYŽ KLIKNU NA IKONKU
	if clicked_icon.get_parent() == grid:
		if selected_container.get_child_count() < allowed_units: #přidáváme
			grid.remove_child(clicked_icon)
			selected_container.add_child(clicked_icon)
			vybrany = clicked_icon.name
			var character_name = clicked_icon.get_meta("character_name")
			var spawner_path = clicked_icon.get_meta("spawner_path")
			var icon_path = clicked_icon.get_meta("icon")
			emit_signal("character_selected", clicked_icon, character_name, spawner_path,icon_path)
		# Uložíme do Global.selected_characters
			Global.selected_characters.append({"name": character_name, "spawner": spawner_path, "icon": icon_path})
			print("✅ Uložena postava:", character_name, "| Spawner:", spawner_path,"| Icon:", icon_path) #FUNKČNÍ PRINT
			print(typeof(character_name),typeof(spawner_path),typeof(icon_path))
		else :
			print("uz mas plny GridContainera")
			add_error_layer()
	elif clicked_icon.get_parent() == selected_container:
		selected_container.remove_child(clicked_icon)
		grid.add_child(clicked_icon)
		vybrany = clicked_icon.name
		var character_name = clicked_icon.get_meta("character_name")
		var spawner_path = clicked_icon.get_meta("spawner_path")
		var icon_path = clicked_icon.get_meta("icon")
		Global.selected_characters.erase({"name": character_name, "spawner": spawner_path, "icon": icon_path})
		print("--")
		print(typeof(character_name),typeof(spawner_path),typeof(icon_path))
		print(Global.selected_characters)

func add_error_layer():
	var new_scene = load("res://Scenes/MainScenes/moc_jednotak_baner.tscn").instantiate()
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 100
	new_scene.position = Vector2(600, 200)  # X = doprava, Y = dolů
	canvas_layer.add_child(new_scene)
	add_child(canvas_layer)  # Přidá novou scénu jako dítě hlavní scény
	new_scene.z_index = 10000
	new_scene.visible = true
	await get_tree().create_timer(2.0).timeout
	new_scene.visible = false

func missing_unit_visible():
	if allowed_units > 1:
		$MissingUnit2.visible = true
		if allowed_units > 2:
			$MissingUnit3.visible = true
			if allowed_units > 3:
				$MissingUnit4.visible = true
				if allowed_units > 4:
					$MissingUnit5.visible = true
