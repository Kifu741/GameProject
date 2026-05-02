extends Control

@onready var grid: GridContainer = $HeroContainer
@onready var item_grid: GridContainer = $ItemWindow/ItemContainer
@onready var item_window: NinePatchRect = $ItemWindow
@onready var selected_container: HBoxContainer = $SelectedContainer
var vybrany: String = ""
var vybrana_unit
var vybrany_zmena = true
var zmena_itemu = false
@onready var characters_data = Global.owned_characters
signal character_selected(icon_instance, character_name, spawner_path)
signal vybrany_changed(value)
var last_child_count: int = 0
@onready var itemslot1 :  GridContainer = $ItemSlot1
@onready var itemslot2 :  GridContainer = $ItemSlot2
@onready var Label1 : Label = $Label1
@onready var Label2 : Label = $Label2
@onready var Label3 : Label = $Label3
@onready var Label4 : Label = $Label4

var DMG1 = 0
var HP1 = 0
var SPD1 = 0
var CD1 = 0
var BCH1 = 0
var DMG2 = 0
var HP2 = 0
var SPD2 = 0
var CD2 = 0
var BCH2 = 0

func _ready():
	Global.in_item_selection = true
	Global.in_upgrade = true
	Global.connect("lvl_changed", Callable(self, "_on_lvl_changed"))
	last_child_count = grid.get_child_count()  # Načteme aktuální počet dětí
	
	for item in ItemManager.storaged_items: #při načtení zobrazí itemy v storage
		var icon = make_item_icon(item)
		item_grid.add_child(icon)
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

func _process(delta):
	dissable_mini_icons() #aplikoje nebo neaplikuje miniIconky
	open_item_window() #zkontroluje jestli nemám otevrit item window
	if itemslot1.get_child_count() == 0:
		DMG1 = 0
		HP1 = 0
		SPD1 = 0
		CD1 = 0
		BCH1 = 0
	if itemslot2.get_child_count() == 0:
		DMG2 = 0
		HP2 = 0
		SPD2 = 0
		CD2 = 0
		BCH2 = 0
	if zmena_itemu == true:
		await get_tree().process_frame
		zmena_itemu = false
	if grid.get_child_count() > last_child_count:
		print("-")
		vybrany = ""
		last_child_count = grid.get_child_count()  # Uložíme nový počet dětí
	if vybrany_zmena == true:
		print("+")
		vybrany_zmena =  false
		remove_items_from_slots()
		last_child_count = grid.get_child_count()
		if vybrany != "":
			await get_tree().process_frame
			_add_items_to_slot(vybrany)
			update_unit_stats_label(vybrany)
	if vybrany != "" : #dava popisky k itemum
		if itemslot1.get_child_count() == 1: #má v sobě ikonku
			var left_item = itemslot1.get_child(0)
			Label1.text = get_item_stats_text(left_item.name,1)
		else:
			Label1.text = ""
		if itemslot2.get_child_count() == 1: #má v sobě ikonku
			var right_item = itemslot2.get_child(0)
			Label2.text = get_item_stats_text(right_item.name, 2)
		else:
			Label2.text = ""
	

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
		vybrana_unit = data
		vybrany_zmena = true  # OPRAVA: Řekneme systému, že proběhla změna!
		print("✅ Uložena postava:", character_name, "| Spawner:", spawner_path)

	# Pokud přetahujeme zpět do `grid`, odstraníme ji ze seznamu
	elif parent_container == selected_container:
		# Odstraníme z `selected_container`
		data.get_parent().remove_child(data)
		grid.add_child(data)
		
func move_icon_to_slot(clicked_icon: TextureButton) -> void: #dá jednotku do slotu
	zmena_itemu = true
	if selected_container.get_child_count() == 0:
		grid.remove_child(clicked_icon)
		selected_container.add_child(clicked_icon)
		vybrany = clicked_icon.name
		vybrana_unit = clicked_icon  # OPRAVA: Odkomentováno a vráceno!
		vybrany_zmena = true
	elif selected_container.get_child(0) != clicked_icon:
		var icon_in_slot = selected_container.get_child(0)
		selected_container.remove_child(icon_in_slot)
		grid.remove_child(clicked_icon)

		selected_container.add_child(clicked_icon)
		grid.add_child(icon_in_slot)
		vybrany = clicked_icon.name
		vybrana_unit = clicked_icon  # OPRAVA: Přidáno i sem!
		vybrany_zmena = true

func move_item_icon_to_slot(clicked_icon: TextureButton) -> void: 
	if clicked_icon.get_parent() == itemslot1: #odebira itemy
		itemslot1.remove_child(clicked_icon)
		item_grid.add_child(clicked_icon)
		ItemManager.unequip_item(clicked_icon.name)
		Label1.text = ""
		print("TADY jde out")
		return
	if clicked_icon.get_parent() == itemslot2:
		itemslot2.remove_child(clicked_icon)
		item_grid.add_child(clicked_icon)
		ItemManager.unequip_item(clicked_icon.name)
		Label2.text = ""
		return
	if clicked_icon.get_parent() == item_grid and itemslot1.get_child_count() == 0: #vlozi item do slotu1
		if $SelectedContainer.get_child_count() == 0: #pokud není žádná unit vybrána
			print("VYBER JEDNOTKU")
		else:
			item_grid.remove_child(clicked_icon)
			itemslot1.add_child(clicked_icon)
			ItemManager.assign_item_to_character(clicked_icon.name,vybrany)
			Label1.text = get_item_stats_text(clicked_icon.name,1)
			print("TADY jde in")
			return
	if clicked_icon.get_parent() == item_grid and itemslot1.get_child_count() != 0 and itemslot2.get_child_count() == 0 :
		if $SelectedContainer.get_child_count() == 0: #pokud není žádná unit vybrána
			print("VYBER JEDNOTKU")
		else:
			#vlozi item do slotu2
			item_grid.remove_child(clicked_icon)
			itemslot2.add_child(clicked_icon)
			ItemManager.assign_item_to_character(clicked_icon.name,vybrany)
			Label2.text = get_item_stats_text(clicked_icon.name,2)

		return
	elif itemslot1.get_child_count() != 0 and itemslot2.get_child_count() != 0:
		print("ŽÁDNÝ SLOT NENÍ VOLNÝ, Z ARMORY")
		return

func _on_button_button_up() -> void:
	print(vybrany)
	print(ItemManager.owned_items)
	if item_window.visible == true:
		item_window.visible = false
	else:
		item_window.visible = true
	if vybrany != "" :
		print(ItemManager.owned_items[vybrany])
		

var ItemIconScene = preload("res://Scripts/Icons/item_icon.gd")

func _add_items_to_slot(unit: String):
	var item_names = ItemManager.owned_items[unit]
	
	for item_name in item_names:
		var icon_node = make_item_icon(item_name)
		if itemslot1.get_child_count() == 0:
			itemslot1.add_child(icon_node)
			icon_node.source_container = itemslot1
		elif itemslot2.get_child_count() == 0:
			itemslot2.add_child(icon_node)
			icon_node.source_container = itemslot2
		else:
			item_grid.add_child(icon_node)
			icon_node.source_container = item_grid

func remove_items_from_slots():
	for child in itemslot1.get_children():
		child.queue_free()
	for child in itemslot2.get_children():
		child.queue_free()

func make_item_icon(item_name):
	var ItemIconScene = preload("res://Scenes/Ikons/uni_item_icon.tscn")  # TSCN má připojený ItemIcon.gd
	var item_icon_tex = load(ItemManager.items_icon[item_name])
	if item_icon_tex:
		var icon_node = ItemIconScene.instantiate()
		var name_rarity = ItemManager.get_rarity_from_item_name(item_name)
		print(name_rarity,"ASDADADASDA")
		icon_node.rarity = ItemManager.get_nuber_rarity(name_rarity)
		icon_node.name = item_name
		icon_node.texture_normal = item_icon_tex
		icon_node.item_name = item_name
		icon_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_node.custom_minimum_size = Vector2(45,45)
		icon_node.menu_ref_item = self
		return icon_node
		
func get_item_stats_text(item_name: String, slot_number: int) -> String:
	if not ItemManager.items.has(item_name):
		return "Neznámý item"
	var all_stats = [ "DMG","HP", "SPD", "CD","BCH"]
	var stat_dict = ItemManager.items[item_name]
	var result := ""
	var a = 0
	for key in all_stats:
		var value = stat_dict.get(key, 0)
		var sign = "+ " if value >= 0 else ""
		if sign == "":
			value = "- " + str(abs(value))
		result += sign + str(value) + " " + key + "\n"
	for line in result.strip_edges().split("\n"):
		var parts = line.strip_edges().split(" ")
		if parts.size() >= 3:
			var value = int(parts[1])
			var stat = parts[2]
			if slot_number == 1: #dává hodnoty do DMG1,...
				match stat:
					"DMG":
						DMG1 = value
					"HP":
						HP1 = value
					"SPD":
						SPD1 = value
					"CD":
						CD1 = value
					"BCH":
						BCH1 = value
			if slot_number == 2: #dává hodnoty do DMG2,...
				match stat:
					"DMG":
						DMG2 = value
					"HP":
						HP2 = value
					"SPD":
						SPD2 = value
					"CD":
						CD2 = value
					"BCH":
						BCH2 = value

	return result.strip_edges()

func dissable_mini_icons():
	if DMG1 == 0:
		$"Dmg-pixilart".disabled = true
	else:
		$"Dmg-pixilart".disabled = false
	if HP1 == 0:
		$"Hp-pixilart".disabled = true
	else:
		$"Hp-pixilart".disabled = false
	if SPD1 == 0:
		$"Spd-pixilart".disabled = true
	else:
		$"Spd-pixilart".disabled = false
	if CD1 == 0:
		$"Cd-pixilart".disabled = true
	else:
		$"Cd-pixilart".disabled = false
	if BCH1 == 0:
		$"Bch-pixilart".disabled = true
	else:
		$"Bch-pixilart".disabled = false
	if DMG2 == 0:
		$"Dmg-pixilart2".disabled = true
	else:
		$"Dmg-pixilart2".disabled = false
	if HP2 == 0:
		$"Hp-pixilart2".disabled = true
	else:
		$"Hp-pixilart2".disabled = false
	if SPD2 == 0:
		$"Spd-pixilart2".disabled = true
	else:
		$"Spd-pixilart2".disabled = false
	if CD2 == 0:
		$"Cd-pixilart2".disabled = true
	else:
		$"Cd-pixilart2".disabled = false
	if BCH2 == 0:
		$"Bch-pixilart2".disabled = true
	else:
		$"Bch-pixilart2".disabled = false

func update_unit_stats_label(unit_name: String) -> void:
	# 1. Sestavíme přesnou cestu k .tres souboru podle jména jednotky
	var resource_path = "res://Data/Units/Ally/" + unit_name + ".tres"
	
	# 2. Zkontrolujeme, jestli soubor na dané cestě existuje
	if ResourceLoader.exists(resource_path):
		# 3. Načteme resource
		var unit_data = load(resource_path)
		
		# 4. Vytáhneme hodnoty přesně podle tvých názvů proměnných z obrázku/dat
		var hp_val = unit_data.HP
		var dmg_val = unit_data.Dmg
		var cd_val = unit_data.CD
		var spd_val = abs(unit_data.speed)
		var bch_val = unit_data.BuffChance
		
		# 5. Sestavíme text a vložíme ho do Label3 přesně podle tvého zadání
		var result = ""
		result += str(dmg_val) + " DMG\n"
		result += str(hp_val) + " HP\n"
		result += str(spd_val) + " SPD\n"
		result += str(cd_val) + " CD\n"
		result += str(bch_val) + " BCH"
		
		Label3.text = result
	else:
		# Vypsání chyby do konzole, pokud soubor neexistuje (dobré pro kontrolu překlepů)
		print("❌ Chyba: Resource pro jednotku '", unit_name, "' nebyl nalezen na cestě: ", resource_path)
		Label3.text = "Data nenalezena"

func open_item_window():
	if Global.open_item_window == true:
		item_window.visible = true
		Global.open_item_window = false

func _on_missing_item_1_pressed() -> void:
	item_window.visible = true

func _on_missing_item_2_pressed() -> void:
	item_window.visible = true

func _on_items_close_button_pressed() -> void:
	item_window.visible = false

func _on_missing_unit_pressed() -> void:
	item_window.visible = false

func _unhandled_input(event):
	if event.is_action_pressed("esc"):
		$ItemWindow.visible = false
