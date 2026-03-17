extends Control

signal character_selected(icon_instance, character_name, spawner_path)

signal vybrany_changed(value)
var vybrany_zmena = true
@onready var grid: GridContainer = $UnitsBG/GridContainer
@onready var selected_container: HBoxContainer = $HBoxContainer
var last_child_count: int = 0  # Uložíme si počet dětí na začátku
var vybrany: String
@onready var unitBG: NinePatchRect = $UnitsBG
@onready var characters_data = Global.owned_characters
var evolve_requirements := {
	"1": {  # rarity 1
		"red": 1,
		"blue": 0,
		"green": 0,
		"darkblue": 0,
		"purple": 0,
		"yellow": 0,
		"black": 0,
		"shine": 0,
	},
	"2": {  # rarity 2
		"red": 0,
		"blue": 1,
		"green": 0,
		"darkblue": 0,
		"purple": 0,
		"yellow": 0,
		"black": 0,
		"shine": 0,
	},
	"3": {  # rarity 3
		"red": 1,
		"blue": 1,
		"green": 0,
		"darkblue": 0,
		"purple": 0,
		"yellow": 0,
		"black": 0,
		"shine": 0,
	},
	"4": {  # rarity 4
		"red": 1,
		"blue": 1,
		"green": 1,
		"darkblue": 2,
		"purple": 2,
		"yellow": 2,
		"black": 0,
		"shine": 4,
	},
	"5": {  # rarity 5
		"red": 1,
		"blue": 1,
		"green": 1,
		"darkblue": 2,
		"purple": 2,
		"yellow": 2,
		"black": 0,
		"shine": 5,
	},
}

func _ready():
	Global.in_upgrade = true
	Global.connect("lvl_changed", Callable(self, "_on_lvl_changed"))
	last_child_count = grid.get_child_count()  # Načteme aktuální počet dětí
	if characters_data.is_empty():
		push_error("Žádná postava není definována!")
		return

	for data in characters_data:
		if Global.evolved_icon[data["name"]] == false:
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
	$EvolveLabel.text = vybrany
	if vybrany != "":
		$OnEvolveSpecialLabel.text = Global.on_evolve[vybrany]
	if vybrany != "":
		$OnEvolveDescriptionLabel.text = Global.evolve_description[vybrany]
	label_status()
	if grid.get_child_count() > last_child_count:
		print("-")
		vybrany = ""
		last_child_count = grid.get_child_count()  # Uložíme nový počet dětí
	if vybrany_zmena == true:
		unitBG.visible = false
		print("+")
		vybrany_zmena =  false
		last_child_count = grid.get_child_count()  # Uložíme nový počet dětí
	if vybrany != "" and can_evolve() == true:
		$EvolveButton.disabled = false
	else:
		$EvolveButton.disabled = true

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


func _on_evolve_button_pressed() -> void:
	if vybrany != "":
		if can_evolve() == true and Global.evolved_icon[vybrany] == false: #můžeš evolve?
			print("Evolvnuty: ",Global.evolved_icon[vybrany])
			Global.evolved_icon[vybrany] = true
			print("Evolvnuty: ",Global.evolved_icon[vybrany])
			remove_stones() #odebere EvolveStones z global (ze zásob)
			#PŘIDAT EVOLVE ANIMACI

func label_status():
	$Red.text = str(Global.RedEvolveStone) #vlastnene stones
	$Blue.text = str(Global.BlueEvolveStone)
	$Green.text = str(Global.GreenEvolveStone)
	$DarkBlue.text = str(Global.DarkBlueEvolveStone)
	$Purple.text = str(Global.PurpleEvolveStone)
	$Yellow.text = str(Global.YellowEvolveStone)
	$Black.text = str(Global.BlackEvolveStone)
	$Shine.text = str(Global.ShineEvolveStone)
	if vybrany != "" and Global.evolved_icon[vybrany] == false: #potrebne stones
		var req = evolve_requirements[Global.get_rarity(vybrany)]
		$RedNeed.text = str(req["red"])
		$BlueNeed.text = str(req["blue"])
		$GreenNeed.text = str(req["green"])
		$DarkBlueNeed.text = str(req["darkblue"])
		$PurpleNeed.text = str(req["purple"])
		$YellowNeed.text = str(req["yellow"])
		$BlackNeed.text = str(req["black"])
		$ShineNeed.text = str(req["shine"])
	else:
		$RedNeed.text = ""
		$BlueNeed.text = ""
		$GreenNeed.text = ""
		$DarkBlueNeed.text = ""
		$PurpleNeed.text = ""
		$YellowNeed.text = ""
		$BlackNeed.text = ""
		$ShineNeed.text = ""
		
		
func can_evolve():
	var req = evolve_requirements[Global.get_rarity(vybrany)]
	var able_evolve = true
	
	if req["red"] > Global.RedEvolveStone:
		#print("Nedostatek RED")
		able_evolve = false
	if req["blue"] > Global.BlueEvolveStone:
		#print("Nedostatek BLUE")
		able_evolve = false
	if req["green"] > Global.GreenEvolveStone:
		#print("Nedostatek GREEN")
		able_evolve = false
	if req["darkblue"] > Global.DarkBlueEvolveStone:
		##print("Nedostatek DARKBLUE")
		able_evolve = false
	if req["purple"] > Global.PurpleEvolveStone:
		#print("Nedostatek PURPLE")
		able_evolve = false
	if req["yellow"] > Global.YellowEvolveStone:
		#print("Nedostatek YELLOW")
		able_evolve = false
	if req["black"] > Global.BlackEvolveStone:
		##print("Nedostatek BLACK")
		able_evolve = false
	if req["shine"] > Global.ShineEvolveStone:
		#print("Nedostatek SHINE")
		able_evolve = false
	else:
		return able_evolve
		
func remove_stones():
	var req = evolve_requirements[Global.get_rarity(vybrany)]
	Global.RedEvolveStone -= req["red"]
	Global.BlueEvolveStone -= req["blue"]
	Global.GreenEvolveStone -= req["green"]
	Global.DarkBlueEvolveStone -= req["darkblue"]
	Global.PurpleEvolveStone -= req["purple"]
	Global.YellowEvolveStone -= req["yellow"]
	Global.BlackEvolveStone -= req["black"]
	Global.ShineEvolveStone -= req["shine"]

func _on_open_unit_pressed() -> void:
	if unitBG.visible == true:
		unitBG.visible = false
	else:
		unitBG.visible = true

func _on_missing_unit_pressed() -> void:
	unitBG.visible = true
	
func _unhandled_input(event):
	if event.is_action_pressed("esc"):
		$UnitsBG.visible = false
