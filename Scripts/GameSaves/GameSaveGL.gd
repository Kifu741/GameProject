extends Node

@export var save_data2 = {} 
@export var storage_items = {}

func save_game():
	var save_data1 = {
		"postavy": Global.postavy,  # Slovník s úrovněmi postav
		"vlastnene": Global.owned_characters, #Vlastnene Postavy
		"BasicSummonCrystal": Global.BasicSummonCrystal,
		"levels": Global.levels_done,  # Seznam dokončených levelů
		"Wood": Global.Wood, # Např. Wood
		"Red": Global.RedEvolveStone, 
		"Blue": Global.BlueEvolveStone,
		"Green": Global.GreenEvolveStone,
		"DarkBlue": Global.DarkBlueEvolveStone,
		"Purple": Global.PurpleEvolveStone,
		"Yellow": Global.YellowEvolveStone,
		"Black": Global.BlackEvolveStone,
		"Shine": Global.ShineEvolveStone,
		"evolved_icon": Global.evolved_icon,
		"owned_items": ItemManager.owned_items, #seznam itemu přiřazených k postavam
		"storage_items": ItemManager.storaged_items,
		"ItemToken": Global.ItemToken,
		"MasterAudio": Global.sound_master,
		"MusicAudio": Global.sound_music,
		"SFXAudio": Global.sound_sfx,
		"FullScreen": Global.full_screen,
		"skill_tree": SkillTreeStorageGl.get_save_data(),
	}
	var file = FileAccess.open("user://savegame.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(save_data1, "\t"))  # Krásně formátovaný JSON
	file.close()
	print("💾 Hra byla uložena!")
	print(save_data1)

func load_game():
	var save_path = "user://savegame.json"
	
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		var content = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(content)
		
		if parse_result == OK:
			save_data2 = json.get_data()
			Global.postavy = save_data2.get("postavy", {})
			# Zde byla chyba - řádek byl zakomentovaný a měl špatný typ
			Global.owned_characters = save_data2.get("vlastnene", []) 
			Global.levels_done = save_data2.get("levels", [])
			Global.Wood = save_data2.get("Wood", 0)
			Global.RedEvolveStone = save_data2.get("Red", 0)
			Global.BlueEvolveStone = save_data2.get("Blue", 0)
			Global.GreenEvolveStone = save_data2.get("Green", 0)
			Global.DarkBlueEvolveStone = save_data2.get("DarkBlue", 0)
			Global.PurpleEvolveStone = save_data2.get("Purple", 0)
			Global.YellowEvolveStone = save_data2.get("Yellow", 0)
			Global.BlackEvolveStone = save_data2.get("Black", 0)
			Global.ShineEvolveStone = save_data2.get("Shine", 0)
			Global.evolved_icon = save_data2.get("evolved_icon",{})
			Global.BasicSummonCrystal = save_data2.get("BasicSummonCrystal",0)
			Global.ItemToken = save_data2.get("ItemToken",0)
			Global.sound_master = save_data2.get("MasterAudio",50)
			Global.sound_music = save_data2.get("MusicAudio",50)
			Global.sound_sfx = save_data2.get("SFXAudio",50)
			Global.full_screen = save_data2.get("FullScreen",false)
			if save_data2.has("skill_tree"):
				SkillTreeStorageGl.load_save_data(save_data2["skill_tree"])
			print("✅ Progres byl načten:")
		else:
			print("❌ Chyba při načítání JSON souboru!")
	else:
		print("⚠️ Uložený soubor neexistuje, začínáme s novou hrou!")
	
	var loaded_icons = save_data2.get("evolved_icon", {})
	for char_name in Global.evolved_icon.keys():
		if loaded_icons.has(char_name):
			Global.evolved_icon[char_name] = loaded_icons[char_name]
		else:
			Global.evolved_icon[char_name] = false

func reset_levels():
	for character in Global.postavy:
		Global.postavy[character] = 1  # Resetuje level na 1, ale ponechá klíče

func reset_progress():
	reset_levels()
	ItemManager.add_all_characters()
	Global.levels_done = convert_keys_to_String(Global.all_levels)
	Global.Wood = 0  # Resetuje měnu
	Global.BasicSummonCrystal = 0
	ItemManager.clear_items()
	reset_evolve_stones()
	reset_evolve_icons()
	Global.owned_characters = []
	SkillTreeStorageGl.reset_skills()
	print("🔄 Progres byl resetován!")
	Global.postavy = {
		"BasicSwordman": 1,
		"Soldier": 1,
		"Knight": 1,
		"Lancer": 1,
		"Archer": 1,
		"Templar": 1,
		"IceWizard": 1,
		"Swordsman": 1,
	}
	Global.add_character_to_owned("Soldier")  
	save_game()  # Okamžitě uloží resetovaný stav

func _ready() -> void:
	load_game()
	
func convert_keys_to_String(dict: Dictionary) -> Dictionary:
	var new_dict = {}
	for key in dict.keys():
		new_dict[str(key)] = dict[key]
	return new_dict

func reset_evolve_stones():
	Global.RedEvolveStone = 0
	Global.BlueEvolveStone = 0
	Global.GreenEvolveStone = 0
	Global.DarkBlueEvolveStone = 0
	Global.PurpleEvolveStone = 0
	Global.YellowEvolveStone = 0
	Global.BlackEvolveStone = 0
	Global.ShineEvolveStone = 0

func reset_evolve_icons():
	for key in Global.evolved_icon.keys():
		Global.evolved_icon[key] = false
