extends Control

signal character_selected(icon_instance, character_name, spawner_path)

signal vybrany_changed(value)
var vybrany_zmena = false
var level_up = false
var first_change = false
@onready var grid: GridContainer = $GridContainer
@onready var selected_container: HBoxContainer = $HBoxContainer
@onready var Wood_needed = 0
var last_child_count: int = 0  # Uložíme si počet dětí na začátku

var common_lvl_up_cost := {
	9: 150,
	19: 20,
}

var uncommon_lvl_up_cost := {
	9: 10,
	19: 20,
	30: 30,
	999: 9999
}

var rare_lvl_up_cost:= {
	10: 10,
	20: 20,
	30: 30,
	999: 9999
}

var epic_lvl_up_cost := {
	10: 10,
	20: 20,
	30: 30,
	999: 9999
}

var legendary_lvl_up_cost := {
	10: 10,
	20: 20,
	30: 30,
	999: 9999
}

var vybrany: String
@onready var characters_data = Global.owned_characters

func _ready():
	Global.in_upgrade = true
	Global.connect("lvl_changed", Callable(self, "_on_lvl_changed"))
	last_child_count = grid.get_child_count()  # Načteme aktuální počet dětí
	if characters_data.is_empty():
		push_error("Žádná postava není definována!")
		return

	for data in characters_data:
		var icon_scene_path = data["icon"]
		var icon_scene = load(icon_scene_path)
		if not data.has("icon"):
			push_error("Slovník neobsahuje klíč 'icon': " + str(data))
			continue  

		if not icon_scene is PackedScene:
			push_error("Hodnota 'icon' není validní PackedScene: " + str(icon_scene))
			continue

		var icon_instance = icon_scene.instantiate()
		icon_instance.name = data.name  # Nastavíme jméno pro identifikaci
		icon_instance.menu_ref = self
		# ✅ Přidáme signalizaci výběru
		icon_instance.set_meta("character_name", data.name)  # Uložíme jméno postavy
		icon_instance.set_meta("spawner_path", data.spawner_path)  # Přidáme spawner_path!
		
		# Nastavíme text labelu, pokud existuje
		if icon_instance.has_node("Label"):
			if Global.postavy.has(data.name):
				var tady = Global.get_level(data.name)
				icon_instance.get_node("Label").text = str(tady) #Přiřadí každé ikoně lvl
			else:
				print("Ve upgrade se nenaslo jmeno")

		grid.add_child(icon_instance)

# ✅ Přidání funkce pro `selected_container` (aby podporoval drop)
func _can_drop_data(position, data):
	return data is TextureButton and selected_container.get_child_count() < 10

func _drop_data(position, data):
	var parent_container = data.get_parent()

	# Pokud přetahujeme do `selected_container`
	if parent_container == grid:
		# Přidáme do `selected_container`
		data.get_parent().remove_child(data)
		selected_container.add_child(data)

		var character_name = data.get_meta("character_name")
		var spawner_path = data.get_meta("spawner_path")
		emit_signal("character_selected", data, character_name, spawner_path)

		# Uložíme do Global.upgrade
		vybrany = character_name  # Vjyčistíme předchozí postavy (vždy jedna)
		
		print("✅ Uložena postava:", character_name, "| Spawner:", spawner_path)

	# Pokud přetahujeme zpět do `grid`, odstraníme ji ze seznamu
	elif parent_container == selected_container:
		# Odstraníme z `selected_container`
		data.get_parent().remove_child(data)
		grid.add_child(data)

func _process(delta):
	if Wood_needed == 0 and first_change == true:
		$Button2.text = "MAX LEVEL"
		$Button2.disabled = true
	else:
		$Button2.text = "LEVEL UP"
		if Global.Wood >= Wood_needed and Wood_needed != 0 and vybrany != "":
			$Button2.disabled = false
			if $Label2.modulate == Color.RED:
				$Label2.modulate = Color.WHITE
		else: 
			$Button2.disabled = true
			if Global.Wood < Wood_needed and $Label2.modulate != Color.RED:
				$Label2.modulate = Color.RED
				print("cervena")
	
	$Label.text = str(Global.Wood)
	$Label2.text = str(Wood_needed)
	if grid.get_child_count() > last_child_count:
		print("-")
		vybrany = ""
		last_child_count = grid.get_child_count()  # Uložíme nový počet dětí
	if vybrany_zmena == true or level_up == true:
		print("+")
		level_up = false
		first_change = true
		vybrany_zmena =  false
		$Label2.text = str(Wood_needed)
		last_child_count = grid.get_child_count()  # Uložíme nový počet dětí
		var vybrany_lvl = Global.get_level(vybrany)
		if Global.get_rarity(vybrany) == "1": #pro common charactery
			Wood_needed = common_get_cost_for_level(vybrany_lvl)
		if Global.get_rarity(vybrany) == "2":
			Wood_needed = uncommon_get_cost_for_level(vybrany_lvl)
		if Global.get_rarity(vybrany) == "3":
			Wood_needed = rare_get_cost_for_level(vybrany_lvl)
		if Global.get_rarity(vybrany) == "4":
			Wood_needed = epic_get_cost_for_level(vybrany_lvl)
		if Global.get_rarity(vybrany) == "5":
			Wood_needed = legendary_get_cost_for_level(vybrany_lvl)
	
func _on_button_pressed() -> void:
	print(vybrany)
	print(Global.get_rarity(vybrany))
	print(Global.postavy[vybrany])

func common_get_cost_for_level(level: int) -> int:
	var max_levels = []
	for key in common_lvl_up_cost.keys():
		max_levels.append(key)

	# ruční seřazení klíčů vzestupně
	max_levels.sort()

	for max_lvl in max_levels:
		if level <= max_lvl:
			return 10 + ((level-1) * 5) #ZDE se vypočítá kolik dřeva je potřeba na upgrade

	return 0  # když žádný rozsah neodpovídá

func uncommon_get_cost_for_level(level: int) -> int:
	var max_levels = []
	for key in uncommon_lvl_up_cost.keys():
		max_levels.append(key)

	# ruční seřazení klíčů vzestupně
	max_levels.sort()

	for max_lvl in max_levels:
		if level <= max_lvl:
			return 20 + ((level-1) * 10)

	return 0  # když žádný rozsah neodpovídá

func rare_get_cost_for_level(level: int) -> int:
	var max_levels = []
	for key in rare_lvl_up_cost.keys():
		max_levels.append(key)

	# ruční seřazení klíčů vzestupně
	max_levels.sort()

	for max_lvl in max_levels:
		if level <= max_lvl:
			return 30 + ((level-1) * 15)

	return 0  # když žádný rozsah neodpovídá

func epic_get_cost_for_level(level: int) -> int:
	var max_levels = []
	for key in epic_lvl_up_cost.keys():
		max_levels.append(key)

	# ruční seřazení klíčů vzestupně
	max_levels.sort()

	for max_lvl in max_levels:
		if level <= max_lvl:
			return 50 + ((level-1) * 20)


	return 0  # když žádný rozsah neodpovídá

func legendary_get_cost_for_level(level: int) -> int:
	var max_levels = []
	for key in legendary_lvl_up_cost.keys():
		max_levels.append(key)

	# ruční seřazení klíčů vzestupně
	max_levels.sort()

	for max_lvl in max_levels:
		if level <= max_lvl:
			return 75 + ((level-1) * 25)

	return 0  # když žádný rozsah neodpovídá

func _on_button_2_button_up() -> void:
	print(Wood_needed)
	if Global.Wood >= Wood_needed and Wood_needed != 0:
		Global.Wood -= Wood_needed
		# Odeslat signál s hodnotou proměnné 'vybrany'
		Global.emit_signal("vybrany_changed", vybrany)
		level_up = true
		print("📢 Signál vybrany_changed odeslán s hodnotou: ", vybrany)
		GameSaveGl.save_game()
	elif Wood_needed == 0:
		print("MAX level")
	else :
		print("nedostatek MS")

func _on_button_3_pressed() -> void:
	Global.in_upgrade = false
	get_tree().change_scene_to_file("res://Scenes/MainScenes/MainScene.tscn")

func move_icon_to_slot(clicked_icon: TextureButton) -> void:
	if selected_container.get_child_count() == 0:
		grid.remove_child(clicked_icon)
		selected_container.add_child(clicked_icon)
		vybrany = clicked_icon.name
		vybrany_zmena = true
	else:
		var icon_in_slot = selected_container.get_child(0)
		selected_container.remove_child(icon_in_slot)
		grid.remove_child(clicked_icon)

		selected_container.add_child(clicked_icon)
		grid.add_child(icon_in_slot)
		vybrany = clicked_icon.name
		vybrany_zmena = true
