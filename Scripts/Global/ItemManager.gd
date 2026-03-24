extends Node

const  MAX_ITEMS_PER_UNIT := 2

#Iron<Bronzed<Steel<Golden<Artifact
#Iron: 10-20
#Bronzed: 20-40
#Steel: 40-80
#Golden: 80-200
#Artifact: ???

@onready var items := { #seznam itemů,buffy v %, zadat jako: "DMG","HP","SPD","CD","BCH"
	"Iron_Sword": {"DMG": 10},
	"Iron_Spear": {"DMG": 6, "SPD": 6}, #
	"Iron_Axe": {"DMG": 8,"HP": 4,"SPD": 1,"CD": 2,"BCH": 3}, # 
	"Iron_Dagger": {"CD": 12}, #
	"Iron_Saber": {"DMG": 16},
	"Iron_Trident": {"DMG": 4,"HP": 10}, #
	"Golden_Broadsword": {"DMG": 180,"SPD": -60},
	"Golden_Curved_Dagger": {"DMG": 25,"SPD": 60,"CD": 25},
	"Bronzed_Polearm": {"HP": 15 ,"BCH": 15},
	"Bronzed_War_Spear": {"DMG": 25,"SPD": -10,"HP": 20},
	"Steel_Kunai": {"SPD": 15, "CD": 35},
	"Steel_Katana": {"DMG": 40, "SPD": 30},
}
@onready var items_icon := { #seznam ikon itemů
	"Iron_Spear": "res://Pictures/Items/Iron/spear.png",
	"Iron_Sword": "res://Pictures/Items/Iron/sword.png",
	"Iron_Axe": "res://Pictures/Items/Iron/axe.png",
	"Iron_Dagger": "res://Pictures/Items/Iron/dagger.png",
	"Iron_Saber": "res://Pictures/Items/Iron/saber.png",
	"Iron_Trident": "res://Pictures/Items/Iron/trident.png",
	"Golden_Broadsword": "res://Pictures/Items/Golden/broadsword.png",
	"Golden_Curved_Dagger": "res://Pictures/Items/Golden/curved dagger.png",
	"Bronzed_Polearm": "res://Pictures/Items/Bronze/polearm.png",
	"Bronzed_War_Spear": "res://Pictures/Items/Bronze/war spear.png",
	"Steel_Kunai": "res://Pictures/Items/Steel/kunai.png",
	"Steel_Katana": "res://Pictures/Items/Steel/katana.png",
}

@onready var storaged_items := {}

@onready var owned_items:= { #kdo co vlastní, sem se přídá jednotka autamoticky poduk by měla vlastnit item
	"Bob": [],
	}

func _ready() -> void:
	storaged_items = GameSaveGl.save_data2.get("storage_items",{})
	owned_items = GameSaveGl.save_data2.get("owned_items",{})
	add_all_characters()
func assign_item_to_character(item_name: String, character_name: String) -> void:
	# 1. Najdi, kdo item aktuálně vlastní, a odeber ho
	if item_name in storaged_items:
		storaged_items.erase(item_name)
	for owner_unit in owned_items.keys():
		if item_name in owned_items[owner_unit]:
			owned_items[owner_unit].erase(item_name)
	
	# 2. Pokud postava v seznamu ještě není, vytvoř jí záznam
	if not owned_items.has(character_name):
		owned_items[character_name] = []
	var items_aa = owned_items[character_name]
	
	# 2,5. Zkontroluje jestli není překročen maximální počet itemů u jednotky
	if items_aa.size() >= MAX_ITEMS_PER_UNIT:
		print("Tato postava už má plný inventář.")
		return
	
	# 3. Přidej item nové postavě (jen pokud ho ještě nemá)
	if not item_name in owned_items[character_name]:
		owned_items[character_name].append(item_name)

	# Vrací celkový bonus pro jednotku
func get_item_bonus_for(unit_name: String) -> Dictionary:
	var result := {"HP": 0, "DMG": 0, "SPD": 0,"CD": 0,"BCH": 0}
	if owned_items.has(unit_name):
		for item in owned_items[unit_name]:
			var stat : Dictionary = items.get(item, {})
			for key in stat:
				result[key] += stat[key]
	return result

func add_all_characters():
	for unit in Global.postavy.keys():
		if not owned_items.has(unit):
			owned_items[unit] = []

func get_owner_of_item(item_name: String) -> String:
	for character_name in owned_items.keys():
		var items_bb = owned_items[character_name]
		if item_name in items_bb:
			return character_name  # Vrátí jméno vlastníka
	print("nikdo item nevlasstní")
	return ""  # Pokud item nikdo nevlastní
	
func unequip_item(item_to_unequip):
	var item_owner = get_owner_of_item(item_to_unequip)
	#odebere item jednotce
	var filtered_items = []
	if owned_items.has(item_owner):
		var all_items = owned_items[item_owner]
		for item in all_items:
			if item != item_to_unequip:
				filtered_items.append(item)
	owned_items[item_owner] = filtered_items
	storaged_items[item_to_unequip] = items[item_to_unequip]

func add_item_to_storage(item_name: String):
	if items.has(item_name):
		if is_item_equipped(item_name) == false:
			storaged_items[item_name] = items[item_name]
	
func clear_items():
	for character_name in owned_items.keys():
		owned_items[character_name].clear()
	storaged_items.clear()
	
func is_item_equipped(item_name: String) -> bool:
	for owner_unit in ItemManager.owned_items.keys():
		if item_name in ItemManager.owned_items[owner_unit]:
			return true
	return false

var rarity_weights = {
	"Iron": 55,
	"Bronzed": 30,
	"Steel": 10,
	"Golden": 4,
	"Legendary": 1,
}

func pick_random_rarity() -> String:
	var total_weight = 0
	for weight in rarity_weights.values():
		total_weight += weight

	var rand = randi() % total_weight
	var cumulative = 0

	for rarity in rarity_weights.keys():
		cumulative += rarity_weights[rarity]
		if rand < cumulative:
			return rarity
	return "Iron"

func get_random_weighted_unowned_item() -> String:
	var selected_rarity = pick_random_rarity()

	var all_items = items.keys()
	var globally_owned := []

	for unit_items in owned_items.values():
		globally_owned += unit_items

	for stored_item in storaged_items.keys():
		if stored_item not in globally_owned:
			globally_owned.append(stored_item)

	var candidates := []
	for item_name in all_items:
		if get_rarity_from_item_name(item_name) == selected_rarity and item_name not in globally_owned:
			candidates.append(item_name)

	if candidates.is_empty():
		print(selected_rarity)
		return ""
	var final_choose = candidates.pick_random()
	print(final_choose, " Přidána do storage!")
	return final_choose


func get_rarity_from_item_name(item_name: String) -> String:
	return item_name.split("_")[0]  # vezme část před podtržítkem

func get_nuber_rarity(rarity_name: String): #příjmá Golden, Bronzed, Iron, Steel
	match rarity_name:
		"Iron":
			return 1
		"Bronzed":
			return 2
		"Steel":
			return 3
		"Golden":
			return 4
