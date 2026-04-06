extends Node

const WINDOWED = DisplayServer.WINDOW_MODE_WINDOWED
const FULLSCREEN = DisplayServer.WINDOW_MODE_FULLSCREEN
var full_screen = false
var sound_master = 0
var sound_music = 0
var sound_sfx = 0
var enemy_max_spawn: int = 40
var enemy_min_spawn: int = -5
var enemy_1_spawn_max: int = 50
var enemy_1_spawn_min: int = -12
var ally_max_spawn: int = 40
var ally_min_spawn: int = -5
var ally_1_spawn_max: int = 50
var ally_1_spawn_min: int = -12
signal vybrany_changed(value)  # Toto PŘÍJMÁ SIGNÁL
var selected_characters = []
var selected_ikons = []
var level_number : int = 0
@onready var new_unit_data = {}
@onready var new_item_name = ""
@onready var turn_to_item  = false
@onready var in_summon = false
@onready var in_LVL = false
@onready var in_item_selection = false
@onready var in_level_banner = false
@onready var spawn_only_once = false
@onready var summon_spawn = false
@onready var new_unit = false
var open_item_window = false
var auto_spawn = true
var is_fast_forward: bool = false
signal lvl_changed(key: String, new_value)
@onready  var upgrade_vybrany = []
signal LevelDone(level: int)
@onready var in_upgrade = false
@onready var in_level_selection = false
@onready var open_slots: int = 0
var Wood: int = 0
var BasicSummonCrystal: int = 0
var RareSummonCrystal: int = 0
var EpicSummonCrystal: int = 0
var BlueEvolveStone: int = 0 #common
var GreenEvolveStone: int = 0 #common
var RedEvolveStone: int = 0 #common
var DarkBlueEvolveStone: int = 0 #common
var PurpleEvolveStone: int = 0 #uncommon
var YellowEvolveStone: int = 0 #uncommon
var BlackEvolveStone: int = 0 #rare
var ShineEvolveStone: int = 0 #legendary
var stone_colors = ["red", "blue", "green","darkblue","yellow","purple","black","shine"]
var ItemToken: int = 0
@onready var gamemode: int = 0
var next_opening_unit = false
var next_opening_item = false
var danger_multiplier: float = 1.0
var my_base_HP: int = 100
var game_end: bool = false
const cursor1 = "res://Pictures/Cursor/cursor.png"
const cursor2 = "res://Pictures/Cursor/cursor2.png"
const cursor3 = "res://Pictures/Cursor/cursor3.png"
var tick_count: int = 0 #zastavim v process na 20 
var characters_data: Array[Dictionary] = [
	{"lvl": "99","rarity": "1", "name": "Soldier", "icon": "res://Scenes/Ikons/Ally/soldier_icon.tscn", "spawner_path": "res://Characters/Ally Spawners/soldier_spawner.tscn"},
	{"lvl": "99","rarity": "1", "name": "Knight", "icon": "res://Scenes/Ikons/Ally/knight_icon.tscn", "spawner_path": "res://Characters/Ally Spawners/knight_spawner.tscn"},
	{"lvl": "99","rarity": "2", "name": "Lancer", "icon":"res://Scenes/Ikons/Ally/lancer_icon.tscn", "spawner_path": "res://Characters/Ally Spawners/lancer_spawner.tscn"},
	{"lvl": "99","rarity": "2", "name": "Archer", "icon": "res://Scenes/Ikons/Ally/archer_icon.tscn", "spawner_path": "res://Characters/Ally Spawners/archer_spawner.tscn"},
	{"lvl": "99","rarity": "2", "name": "Templar", "icon": "res://Scenes/Ikons/Ally/templar_icon.tscn", "spawner_path": "res://Characters/Ally Spawners/templar_spawner.tscn"},
	{"lvl": "99","rarity": "3", "name": "IceWizard", "icon": "res://Scenes/Ikons/Ally/ice_wizard_icon.tscn", "spawner_path": "res://Characters/Ally Spawners/ice_wizard_spawner.tscn"},
	{"lvl": "99","rarity": "3", "name": "Swordsman", "icon": "res://Scenes/Ikons/Ally/swordsman_icon.tscn", "spawner_path": "res://Characters/Ally Spawners/swordsman_spawner.tscn"},
]


@export var owned_characters: Array = []

var ally_fractions = { #každé slovo ve jméně začíná velkým písmenem
	"Soldier": {"fraction_name": "Wilds","icon_scene_path": "res://Scenes/Shields/wilds_shield.tscn"},
	"Archer": {"fraction_name": "Tech","icon_scene_path": "res://Scenes/Shields/glacia_shield.tscn"},
	"Knight": {"fraction_name": "Pyre","icon_scene_path": "res://Scenes/Shields/pyre_shield.tscn"},
	"Lancer": {"fraction_name": "Wilds","icon_scene_path": "res://Scenes/Shields/wilds_shield.tscn"},
	"Templar": {"fraction_name": "Divine","icon_scene_path": "res://Scenes/Shields/divine_shield.tscn"},
	"IceWizard": {"fraction_name": "Glacia","icon_scene_path": "res://Scenes/Shields/glacia_shield.tscn"},
	"Swordsman": {"fraction_name": "Divine","icon_scene_path": "res://Scenes/Shields/divine_shield.tscn"},
	"BOB": {"fraction_name": "Noctis","icon_scene_path": "res://Scenes/Shields/noctis_shield.tscn"},
} 

var enemy_fractions = { #každé slovo ve jméně začíná velkým písmenem
	"Skeleton": {"fraction_name": "Skeletons","icon_scene_path": "res://Scenes/Shields/skeleton_shield.tscn"},
	"Skeleton_Archer": {"fraction_name": "Skeletons","icon_scene_path": "res://Scenes/Shields/skeleton_shield.tscn"},
	"Skeleton_Armored": {"fraction_name": "Skeletons","icon_scene_path": "res://Scenes/Shields/skeleton_shield.tscn"},
	"Skeleton_Great_Swordman": {"fraction_name": "Skeletons","icon_scene_path": "res://Scenes/Shields/skeleton_shield.tscn"},
	"Orc": {"fraction_name": "Orcs","icon_scene_path": "res://Scenes/Shields/orc_shield.tscn"},
	"Orc_Armored": {"fraction_name": "Orcs","icon_scene_path": "res://Scenes/Shields/orc_shield.tscn"},
	"Orc_Elite": {"fraction_name": "Orcs","icon_scene_path": "res://Scenes/Shields/orc_shield.tscn"},
}

var ally_classes = { #tank, bruiser,scout, marksman, mage, support
	"Soldier": "Bruiser",
	"Archer": "Marksman",
	"Knight": "Tank",
	"Lancer": "Scout",
	"Templar": "Tank",
	"IceWizard": "Mage",
	"Swordsman": "Scout",
}

var enemy_classes = { #tank, bruiser,scout, marksman, mage, support
	"Skeleton": "Scout",
	"Skeleton_Armored": "Tank",
	"Skeleton_Archer": "Marksman",
	"Skeleton_Great_Swordman": "Bruiser",
	"Orc": "Bruiser",
	"Orc_Armored": "Tank",
	"Orc_Elite": "Bruiser",
}

var classes_emblems = { #tank, bruiser,scout, marksman, mage, support, pridat obrazky
	"Tank": "res://Scenes/Shields/Class_Shields/tank_shield.tscn",
	"Bruiser": "res://Scenes/Shields/Class_Shields/bruiser_shield.tscn",
	"Scout": "res://Scenes/Shields/Class_Shields/scout_shield.tscn",
	"Marksman": "res://Scenes/Shields/Class_Shields/marksman_shield.tscn",
	"Mage": "res://Scenes/Shields/Class_Shields/mage_shield.tscn",
	"Support": "res://Scenes/Shields/Class_Shields/support_shield.tscn",
}
func _ready():
	var custom_cursor = load(cursor1)
	Input.set_custom_mouse_cursor(custom_cursor, Input.CURSOR_ARROW)
	#connect("mouse_entered", Callable(self, "_on_Button_mouse_entered"))
	#connect("mouse_exited", Callable(self, "_on_Button_mouse_exited"))
	Global.connect("vybrany_changed", Callable(self, "_on_vybrany_changed"))

func _process(delta: float) -> void:
	if tick_count <= 20:
		tick_count += 1
		if full_screen == true:
			DisplayServer.window_set_mode(FULLSCREEN)
		else:
			DisplayServer.window_set_mode(WINDOWED)
	else:
		pass
	
func _on_Button_mouse_entered():
	var custom_cursor = load(cursor2)
	Input.set_custom_mouse_cursor(custom_cursor, Input.CURSOR_ARROW)

func _on_Button_mouse_exited():
	var custom_cursor = load(cursor1)
	Input.set_custom_mouse_cursor(custom_cursor, Input.CURSOR_ARROW)
func _on_vybrany_changed(value):
	# Tato metoda bude volána, když přijde signál 'vybrany_changed'
	print("🌍 Signál 'vybrany_changed' přijat s hodnotou 🌍:", value)
	level_up(value)
	#Slovník se POSTAVAMI a jejich LVL
var postavy =  {
	"Soldier": 1,
	"Archer": 1,
	"BOB": 18,
	"Knight": 1,
	"Lancer": 1,
	"Templar": 1,
	"IceWizard": 1,
	"Swordsman": 1,
}

var respawn_count =  {
	"Soldier": 3,
	"Knight": 2,
	"Lancer": 3,
	"Archer": 3,
	"Templar": 3,
	"IceWizard": 3,
	"Swordsman": 3,
}

var respawn_time =  {
	"Soldier": 10,
	"Knight": 20,
	"Lancer": 17,
	"Archer": 11,
	"Templar": 15,
	"IceWizard": 15,
	"Swordsman": 13,
}

var enemy_respawn_count =  {
	"Orc": 3,
	"ArmoredOrc": 2,
	"EliteOrc": 2,
	"OrcRider": 1,
	"Skeleton": 4,
	"SkeletonArmored": 3,
	"SkeletonGreatSwordMan": 3,
	"SkeletonArcher": 3,
	"Slime": 1,
	"Werewolf": 3,
	"Werebear": 3,
}

var enemy_respawn_time =  {
	"Orc": 10,
	"ArmoredOrc": 12,
	"EliteOrc": 20,
	"OrcRider": 60,
	"Skeleton": 8,
	"SkeletonArmored": 15,
	"SkeletonGreatSwordMan": 30,
	"SkeletonArcher": 12,
	"Slime": 60,
	"Werewolf": 16,
	"Werebear": 30,
}

var special =  { #pokud nemá, tak ---
	"Soldier": "---",
	"Archer": "---",
	"Knight": "Block",
	"Lancer": "Charge",
	"Templar": "Block",
	"IceWizard": "---",
	"Swordsman": "Multi Hit",
}

var on_evolve =  { #pokud nemá, tak ---
	"Soldier": "Range Attack",
	"Archer": "Power Attack",
	"Knight": "Fire Attack",
	"Lancer": "---",
	"Templar": "Double Tap",
	"IceWizard": "---",
	"Swordsman": "Multi Hit",
}

var evolve_description = { #pokud nemá, tak ---
	"Soldier": "Only 1st attack\n200% DMG",
	"Archer": "Every 3rd attack\n300% DMG",
	"Knight": "Every 3rd attack\n300% DMG + Burn",
	"Lancer": "---",
	"Templar": "Every 3rd attack\nMulti Hit: 100% DMG + 200% DMG",
	"IceWizard": "---",
	"Swordsman": "Every 4rd attack\nMutli Hit: 6x 50% DMG",
}

var evolved_icon = {
	"Soldier": false,
	"Archer": false,
	"Knight": false,
	"Lancer": false,
	"Templar": false,
	"IceWizard": false,
	"Swordsman": false,
	"OrcRider": false,
	"ArmoredOrc": false,
	"EliteOrc": false,
	"SkeletonGreatSwordMan": false,
}

var allowed_units =  {
	"0": 69,
	"1": 1,
	"2": 1,
	"3": 2,
	"4": 2,
	"5": 3,
	"6": 3,
	"7": 4,
	"8": 4,
	"9": 5,
	"10": 5,
	"11": 3,
	"12": 3,
	"13": 3,
	"14": 3,
	"15": 3,
	"16": 4,
	"17": 1,
	"18": 3,
	"19": 5,
	"20": 5,
}

func get_level(jmeno: String) -> int: #get_level("jmeno toho koho level chci") se bude rovnat jeho levelu
	if postavy.has(jmeno):
		return postavy[jmeno]
	else:
		print("Postava '" + jmeno + "' neexistuje.", postavy.keys())
		return 1  # Vrátíme 1, pokud jméno neexistuje

func get_rarity(character_name: String) -> String:
	for character in characters_data:
		if character.get("name", "") == character_name:
			return character.get("rarity", "Unknown")  # Vrátí raritu nebo "Unknown" pokud neexistuje
	print("❌ Postava '" + character_name + "' nebyla nalezena.")
	return "Unknown"


func level_up(jmeno: String):
	if postavy.has(jmeno):
		postavy[jmeno] += 1  # Přičtení 1
		print("🛠️ ", jmeno, " dostal LVL UP na ", postavy[jmeno])
		# 🔥 Vyslání signálu s novým levelem
		emit_signal("lvl_changed", jmeno, postavy[jmeno])
		
	else:
		print("⚠️ Postava '" + jmeno + "' neexistuje.")
#HERNÍ MĚNY

func add_Wood(amount: int) -> void:
	Wood += amount
	print("Přidáno Wood: ", amount, " Nový zůstatek: ", Wood)
	
func spend_Wood(amount: int) -> bool:
	if Wood >= amount:
		Wood -= amount
		print("Utraceno Wood: ", amount, " Nový zůstatek: ",Wood)
		return true
	else:
		print("Nedostatek Wood! Aktuální zůstatek: ", Wood)
		return false

func get_Wood() -> int:
	return Wood
	
var all_levels = { #zde všechny levly
	1: false,
	2: false,
	3: false,
	4: false,
	5: false,
	6: false,
	7: false,
	8: false,
	9: false,
	10: false,
	11: false,
	12: false,
	13: false,
	14: false,
	15: false,
	16: false,
	17: false,
	18: false,
	19: false,
	20: false,
}
var levels_done = {} #zde se dají na true hotové levly

# ✅ Označíme level jako dokončený
func complete_level(level_number: String):
	var key = level_number # necháme int
	if levels_done.has(key):
		if levels_done[key] == true:
			replayed_level_reward(level_number)
		else:
			levels_done[key] = true
			print(level_number, " dokončen!")
			get_player_reward_from_lvl(level_number)
	else:
		print("Level nenalezen: ", level_number)


	
# ✅ Kontrola, jestli je level hotový
func is_level_completed(level_name: String) -> bool:
	return levels_done.get(level_name, false)  # Pokud neexistuje, vrátí false
	
var level_rewards = { #MAX 1 unit, MAX 1 ITEM
	"0": [
		{"type": "evolve_stone", "id": "Red", "amount": 69},
		{"type": "wood", "id": "Wood", "amount": 20},
		{"type": "weapon", "id": "Iron_Axe", "amount": 1},
		{"type": "character", "id": "Knight", "amount": 1},
		{"type": "summon_crystal", "id": "Basic", "amount": 15},
	],
	"1": [
		{"type": "wood", "id": "Wood", "amount": 20}, #open upgrade room
	],
	"2": [
		{"type": "wood", "id": "Wood", "amount": 30},
		{"type": "character", "id": "Knight", "amount": 1}, #open Hall of units
	],
	"3": [
		{"type": "wood", "id": "Wood", "amount": 30}, 
		{"type": "summon_crystal", "id": "Basic", "amount": 1},
	],
	"4": [
		{"type": "wood", "id": "Wood", "amount": 30},
		{"type": "weapon", "id": "Bronzed_War_Spear", "amount": 1}, #open armory
	],
	"5": [
		{"type": "wood", "id": "Wood", "amount": 30},
		{"type": "summon_crystal", "id": "Basic", "amount": 1}, #open summon
	],
	"6": [
		{"type": "wood", "id": "Wood", "amount": 35},
		{"type": "evolve_stone", "id": "Red", "amount": 1}
		],
	"7": [
		{"type": "wood", "id": "Wood", "amount": 40}
		],
	"8": [
		{"type": "weapon", "id": "Iron_Dagger", "amount": 1},
		{"type": "evolve_stone", "id": "Red", "amount": 1},
	],
	"9": [
		{"type": "evolve_stone", "id": "Red", "amount": 1}, #open evolve
		{"type": "summon_crystal", "id": "Basic", "amount": 1},
	],
	"10": [
		{"type": "wood", "id": "Wood", "amount": 50},
		{"type": "summon_crystal", "id": "Basic", "amount": 1},
		{"type": "evolve_stone", "id": "Blue", "amount": 1},
	],
	#ORC LEVELS
		"11": [
		{"type": "wood", "id": "Wood", "amount": 20}, 
	],
		"12": [
		{"type": "wood", "id": "Wood", "amount": 30},
		{"type": "evolve_stone", "id": "Red", "amount": 1}, #open evolve
	],
		"13": [
		{"type": "weapon", "id": "Steel_Kunai", "amount": 1},
	],
		"14": [
		{"type": "wood", "id": "Wood", "amount": 30}, 
		{"type": "evolve_stone", "id": "Red", "amount": 2},
	],
		"15": [
		{"type": "wood", "id": "Wood", "amount": 20},
		{"type": "summon_crystal", "id": "Basic", "amount": 1},
	],
		"16": [
		{"type": "wood", "id": "Wood", "amount": 20},
		{"type": "evolve_stone", "id": "Blue", "amount": 1},
	],
		"17": [
		{"type": "wood", "id": "Wood", "amount": 35},
	],
		"18": [
		{"type": "weapon", "id": "Iron_Trident", "amount": 1},
		{"type": "wood", "id": "Wood", "amount": 20},
	],
		"19": [
		{"type": "evolve_stone", "id": "Blue", "amount": 1},
		{"type": "wood", "id": "Wood", "amount": 50},
	],
		"20": [
		{"type": "wood", "id": "Wood", "amount": 50},
		{"type": "summon_crystal", "id": "Basic", "amount": 5},
	],
}


func get_player_reward_from_lvl(level: String):
	if not level_rewards.has(level):
		print("❌ Tento level nemá žádné odměny!")
		return
	
	var rewards = level_rewards[level]
	
	for reward in rewards:
		match reward.type:
			"evolve_stone":
				add_evolve_stone(reward.id, reward.amount) # tvoje funkce na přidávání evolve_stone
				print("✅ Dal jsem", reward.amount, reward.id, "EvolveStone")
			
			"wood":
				add_Wood(reward.amount)
				print("✅ Dal jsem", reward.amount, "Wood")
			
			"weapon":
				ItemManager.add_item_to_storage(reward.id)
				print("✅ Dal jsem zbraň:", reward.id)
			
			"character":
				add_character_to_owned(reward.id)
				print("✅ Odemkl jsem postavu:", reward.id)
			"summon_crystal":
				if reward.id == "Basic": #pro basic crystal pouze
					Global.BasicSummonCrystal += reward.amount
					print("✅ Dal jsem ", reward.amount, " BasicSummonCrystalu")
				if reward.id == "Rare": 
					Global.RareSummonCrystal += reward.amount
					print("✅ Dal jsem ", reward.amount, " RareSummonCrystalu")
				if reward.id == "Epic": 
					Global.EpicSummonCrystal += reward.amount
					print("✅ Dal jsem ", reward.amount, " EpicSummonCrystalu")
				
			_:
				print("❌ Neznámý typ odměny:", reward.type)

func replayed_level_reward(level: String):
	if not level_rewards.has(level):
		print("❌ Tento level nemá žádné odměny!")
		return
	
	var rewards = level_rewards[level]
	
	for reward in rewards:
		if reward.type != "wood":
			continue
		match reward.type:
			"evolve_stone":
				add_evolve_stone(reward.id, reward.amount) # tvoje funkce na přidávání evolve_stone
				print("✅ Dal jsem", reward.amount, reward.id, "EvolveStone")
			
			"wood":
				add_Wood(int(reward.amount/2))
				print("✅ Dal jsem", int(reward.amount/2), "Wood")
			
			"weapon":
				ItemManager.add_item_to_storage(reward.id)
				print("✅ Dal jsem zbraň:", reward.id)
			
			"character":
				add_character_to_owned(reward.id)
				print("✅ Odemkl jsem postavu:", reward.id)
			"summon_crystal":
				if reward.id == "Basic": #pro basic crystal pouze
					Global.BasicSummonCrystal += reward.amount
					print("✅ Dal jsem ", reward.amount, " BasicSummonCrystalu")
			_:
				print("❌ Neznámý typ odměny:", reward.type)


func add_evolve_stone(stone_color: String, amount: int): #přidá evolve stone
	var var_name = stone_color + "EvolveStone"
	var current_value = get(var_name)
	if typeof(current_value) != TYPE_NIL:
		set(var_name, current_value + amount)
		print("✅ Přidáno", amount, stone_color, "→ nový stav:", get(var_name))
	else:
		print("❌ EvolveStone", var_name, "neexistuje!")

func add_character_to_owned(character_name: String) -> void:
	# Zkontrolujeme, jestli už postava není vlastněná
	for owned in owned_characters:
		if owned["name"] == character_name:
			print("⚠️ Postava", character_name, "už je ve vlastněných!")
			return
	
	Summon.last_summoned_name = character_name
	# Najdeme postavu v characters_data
	for char_data in characters_data:
		if char_data["name"] == character_name:
			owned_characters.append(char_data.duplicate()) # přidáme kopii, aby se to nepropojilo
			print("✅ Přidána postava:", character_name)
			return
	
	# Pokud nenajdeme
	print("❌ Postava", character_name, "neexistuje v characters_data!")

var reward_icon_map = {
	"evolve_stone": {
		"Red": "res://Pictures/EvolveStones/crystal---2-pixilart.png",
		"Green": "res://Pictures/EvolveStones/crystal---3-pixilart.png",
		"Blue": "res://Pictures/EvolveStones/crystal---1-pixilart.png",
		"DarkBlue":"res://Pictures/EvolveStones/crystal---6-pixilart.png" ,
		"Purple": "res://Pictures/EvolveStones/crystal---4-pixilart.png",
		"Yellow": "res://Pictures/EvolveStones/crystal---5-pixilart.png",
		"Black": "res://Pictures/EvolveStones/crystal---7-pixilart.png",
		"Shine": ""
		
		# atd.
	},
	"wood": {
		"Wood": "res://Pictures/Resources/wood20-pixilart.png"
	},
	"character": {
		"Character": "res://Pictures/Resources/unknown-unit-pixilart.png"
	},
	"weapon": {
		"Weapon": "res://Pictures/Resources/unknown-unit-pixilart.png"
	},
	"summon_crystal": {
		"Basic": "res://Pictures/Resources/summon_crystals/single_crystal_green.png",
		"Rare":"res://Pictures/Resources/summon_crystals/single_crystal_blue1.png",
		"Epic":"res://Pictures/Resources/summon_crystals/single_crystal_purple1.png"
	}
}

func get_fraction_data(unit_name:String):
	if unit_name in ally_fractions:
		return ally_fractions.get(unit_name, {})
		
	if unit_name in enemy_fractions:
		return enemy_fractions.get(unit_name, {})
	
func get_fraction_name(unit_name):
	var data = get_fraction_data(unit_name)
	return data.get("fraction_name", "Unknown Faction")

func get_fraction_icon(unit_name):
	var data = get_fraction_data(unit_name)
	return data.get("icon_scene_path","")

func get_unit_class_name(unit_name:String):
	if unit_name in ally_classes:
		return ally_classes.get(unit_name)
	if unit_name in enemy_classes:
		return enemy_classes.get(unit_name)

func get_class_icon(class_type: String):
	if class_type in classes_emblems:
		return classes_emblems.get(class_type)

func _input(event: InputEvent) -> void:
	# Tady kontrolujeme, jestli tester zmáčkl klávesu "F" (Fast Forward)
	# (Ideálně si v Project -> Project Settings -> Input Map vytvoř akci "speed_up" a přiřaď k ní klávesu)
	if event.is_action_pressed("speed_up"): 
		toggle_speed()

func toggle_speed() -> void:
	is_fast_forward = !is_fast_forward
	
	if is_fast_forward:
		Engine.time_scale = 5.0  # Hra poletí 5x rychleji!
		print("⏩ Game Speed: 5x")
	else:
		Engine.time_scale = 1.0  # Návrat do normálu
		print("▶️ Game Speed: 1x")

func get_unlocked_mage_count() -> int:
	var mage_count: int = 0
	
	# Projdeme všechny postavy, které už hráč vlastní
	for character in owned_characters:
		var char_name = character.get("name", "")
		
		# Podíváme se do slovníku tříd, jestli postava existuje a je to Mage
		if ally_classes.has(char_name) and ally_classes[char_name] == "Mage":
			mage_count += 1
			
	return mage_count
