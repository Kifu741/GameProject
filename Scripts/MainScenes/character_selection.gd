extends Control

@onready var grid: GridContainer = $GridContainer

# Seznam dat o postavách: jméno a odkaz na odpovídající scénu
@export var characters_data: Array[Dictionary] = [
	{"name": "12", "icon": preload("res://Scenes/Ikons/CharacterIcon.tscn")},
	{"name": "99", "icon": preload("res://Scenes/Ikons/CharacterIcon2.tscn")},
	{"name": "57", "icon": preload("res://Scenes/Ikons/CharacterIcon2.tscn")},
	{"name": "53", "icon": preload("res://Scenes/Ikons/Ally/bsm_icon.tscn")},
]

func _ready():
	
	print(characters_data)
	# Kontrola, zda máme nějaká data
	if characters_data.is_empty():
		push_error("Žádná postava není definována!")
		return

	for data in characters_data:
		# Ověření, že slovník obsahuje klíč "icon"
		if not data.has("icon"):
			push_error("Slovník neobsahuje klíč 'icon': " + str(data))
			continue  # Přeskočí tento prvek

		# Ověření, že "icon" obsahuje validní PackedScene
		var icon_scene = data.icon
		if not icon_scene is PackedScene:
			push_error("Hodnota 'icon' není validní PackedScene: " + str(icon_scene))
			continue

		# Vytvoříme instanci scény pro danou postavu
		var icon_instance = icon_scene.instantiate()
		print("Vytvořena instance pro: ", data.name)

		# Nastavíme text labelu, pokud existuje
		if icon_instance.has_node("Label"):
			icon_instance.get_node("Label").text = data.name
			print("Nastaven text pro postavu:", data.name)

		# Přidáme instanci do mřížky
		grid.add_child(icon_instance)
		print("Přidána do GridContainer:", icon_instance)
		
