extends Control

signal character_selected(icon_instance, character_name, spawner_path)

signal vybrany_changed(value)
var vybrany_zmena = false
@onready var emblem_slot1 = $EmblemSlot1
@onready var emblem_slot2 = $EmblemSlot2
@onready var grid: GridContainer = $GridContainer
@onready var selected_container: HBoxContainer = $HBoxContainer
var last_child_count: int = 0  # Uložíme si počet dětí na začátku
var vybrany: String

func name_to_path(name: String) -> String:
	var fixed_name = name.to_snake_case()
	var full_path = "res://Characters/Ally/" + fixed_name + ".tscn"
	
	print(fixed_name)
	return full_path

func get_unit_stats_by_name(name: String) -> Dictionary:
	var path = name_to_path(name)
	print(path)
	var scene = load(path)
	if scene == null:
		push_error("Scéna pro jednotku '" + name + "' se nepodařila načíst z: " + path)
		return {}

	var instance = scene.instantiate()
	if instance == null:
		push_error("Instanci jednotky '" + name + "' nelze vytvořit.")
		return {}

	var stats := {
		"NAME": instance.stats.name.to_upper(),
		"HP0": instance.stats.HP,
		"DMG": instance.stats.Dmg,
		"SPEED": abs(instance.stats.speed),
		"AttackSpeed": instance.stats.CD,
		"Buff_chance": instance.stats.BuffChance,
		"RES. TIME:": str(Global.respawn_time[name]),
		"RES. COUNT": str(Global.respawn_count[name]),
		"SPECIAL": str(Global.special[name]).to_upper(),
		"ON EVOLVE": str(Global.on_evolve[name]).to_upper(),
	}

	instance.queue_free()
	return stats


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
	if vybrany_zmena == true:
		update_emblems()
		var stats = get_unit_stats_by_name(vybrany)
		var values_array = stats.values()
		$SkilTreeBG.visible = true
	if grid.get_child_count() > last_child_count:
		print("-")
		vybrany = ""
		last_child_count = grid.get_child_count()  # Uložíme nový počet dětí
	if vybrany_zmena == true:
		print("+")
		visible_skill_tree_class(Global.ally_classes[vybrany])
		if Global.ally_classes[vybrany] == "Tank":
			$SkilTreeBG/Tank.load_unit_tree(vybrany)
		if Global.ally_classes[vybrany] == "Mage":
			$SkilTreeBG/Mage.load_unit_tree(vybrany)
		if Global.ally_classes[vybrany] == "Marksman":
			$SkilTreeBG/Marksman.load_unit_tree(vybrany)
		if Global.ally_classes[vybrany] == "Support":
			$SkilTreeBG/Support.load_unit_tree(vybrany)
		if Global.ally_classes[vybrany] == "Bruiser":
			$SkilTreeBG/Bruiser.load_unit_tree(vybrany)
		if Global.ally_classes[vybrany] == "Scout":
			$SkilTreeBG/Scout.load_unit_tree(vybrany)
		vybrany_zmena =  false
	

func _on_button_3_pressed() -> void:
	Global.in_upgrade = false
	get_tree().change_scene_to_file("res://Scenes/MainScenes/MainScene.tscn")
	GameSaveGl.save_game()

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

func update_emblems(): #přidá erby, do Slotu1 frakce, do Slotu2 clasu jednotky
	var emblem_scene = load(Global.get_fraction_icon(vybrany)) #emblem frakce první
	if emblem_scene is PackedScene:
		var emblem_node = emblem_scene.instantiate()
		emblem_node.scale = Vector2(4,4)
		emblem_slot1.add_child(emblem_node)
	var class_emblem = load(Global.get_class_icon(Global.get_unit_class_name(vybrany)))
	if class_emblem is PackedScene:
		var class_emblem_node = class_emblem.instantiate()
		class_emblem_node.scale = Vector2(4,4)
		emblem_slot2.add_child(class_emblem_node)


func _on_button_pressed() -> void: #spusti se cervenym tlacitkem kdyz se zavira skill tree
	$SkilTreeBG.visible = false
#dál se pak bude ukládat to co si vybral do globálních var, ze kterých pak jednotka bude čerpat
	if vybrany != "": #pokud je vybrana postava, pak posilám skillTree do SkillTreeGL
		var sending_array = [] #poté v if rozřadíme který skill tree máme poslat
		if Global.ally_classes[vybrany] == "Tank":
			sending_array = get_clear_name($SkilTreeBG/Tank.choosen_icons)
			print("Posílám z skill_tree_room sending array pro Tank")
		if Global.ally_classes[vybrany] == "Bruiser":
			sending_array = get_clear_name($SkilTreeBG/Bruiser.choosen_icons)
			print("Posílám z skill_tree_room sending array pro Bruiser")
		if Global.ally_classes[vybrany] == "Scout":
			sending_array = get_clear_name($SkilTreeBG/Scout.choosen_icons)
			print("Posílám z skill_tree_room sending array pro Scout")
		if Global.ally_classes[vybrany] == "Marksman":
			sending_array = get_clear_name($SkilTreeBG/Marksman.choosen_icons)
			print("Posílám z skill_tree_room sending array pro Marksman")
		if Global.ally_classes[vybrany] == "Mage":
			sending_array = get_clear_name($SkilTreeBG/Mage.choosen_icons)
			print("Posílám z skill_tree_room sending array pro Mage")
		if Global.ally_classes[vybrany] == "Support":
			sending_array = get_clear_name($SkilTreeBG/Support.choosen_icons)
			print("Posílám z skill_tree_room sending array pro Support")
		sending_array.append(vybrany)
		SkillTreeStorageGl.incoming_list = sending_array
		print(sending_array, " sending_array")
	reset_all_skills()
	emblem_slot1.visible = false
	emblem_slot2.visible = false
	

func get_clear_name(icon_name_array:Array):
	var clear_array = []
	for name in icon_name_array:
		var clear_text = name.replace("&","")
		clear_array.append(clear_text)
	return clear_array
	
func visible_skill_tree_class(Class:String):
	var other_classes = Global.classes_emblems.keys()
	other_classes.erase(Class)
	for class1 in other_classes:
		get_node("SkilTreeBG/" + class1).visible = false
	get_node("SkilTreeBG/" + Class).visible = true
	print("ted je videt jen:",Class)
	emblem_slot1.visible = true
	emblem_slot2.visible = true

func reset_all_skills():
	$SkilTreeBG/Tank.reset_selection()
	$SkilTreeBG/Mage.reset_selection()
	$SkilTreeBG/Scout.reset_selection()
	$SkilTreeBG/Support.reset_selection()
	$SkilTreeBG/Marksman.reset_selection()
	$SkilTreeBG/Bruiser.reset_selection()
	
