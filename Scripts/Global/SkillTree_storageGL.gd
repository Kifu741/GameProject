extends Node
#přidat skilly do on_spawn_skills a dalších podle toho kdy se mají spustit
#přidat celý seznam skillu podle classy/frakce do skill_map podle AA --> Goliath, BB...

var unit_name: String
var on_spawn_skills: Dictionary = {
	#TANK
	"Goliath": [],
	"Sentinel": [],
	"Juggernaut": [],
	"Colossus_Strike": [],
	"Frost_Aura": [],
	"Behemont_Size": [],
	"Vanguard": [],
	"Breakguard_Aura": [],
	"Tenacity": [],
	"Spiked_Armor": [],
	"Push_Push_Push": [],
	"Arrowproof": [],
	"Heavy_Plating": [],
	"Immovable_Object": [],
	"Against_All_Ods": [],
	"Crippling_Strike": [],
	"Light_Armor": [],
	#MAGE
	"Archmage": [],
	"Hexer": [],
	"Oracle": [],
	"Freezing_Focus": [],
	"First_Cast": [],
	"Mana_Storm": [],
	"Burning_Focus": [],
	"Mystic_Shock": [],
	"Arcane_Expansion": [],
	"Haste_Form": [],
	"Scholar": [],
	"Curse_Of_Shattering": [],
	"Suffering_Feeds_Me": [],
	"Chain_Reaction": [],
	"Battle_Mage": [],
	"Doombringer": [],
	"Plague_Cloud": [],
	"Soul_Leech": [],
	#MARKSMAN
	"Sniper": [],
	"Gunner": [],
	"Duelist": [],
	"Spray_Fire": [],
	"Rampage": [],
	"Duel_Mode": [],
	"Mega_Headshot": [],
	"Distance_Bonus": [],
	"Inferno_Trigger": [],
	"Suppression_Fire": [],
	"Focus_Shot": [],
	"Burn_The_Witch": [],
	"Pierce": [],
	"Herbalist": [],
	"Specialist": [],
	"Flesh_Tax": [],
	"Better_Aim": [],
	"Perfect_Opener": [],
	"Eagle_Eye": [],
}

var on_death_skills: Dictionary = {
	#TANK
	"Healing_Ground": [],
	"Booooooom": [],
	#MAGE
	"Spell_Collapse": [],
	#MARKSMAN
}

var on_request_attack_skills: Dictionary = {
	#TANK
	"XXXXXX": [],
	"XXXXXXXXXXX": [],
	#MAGE
	#MARKSMAN
}

var on_take_hit_skills: Dictionary = {
	#TANK
	"Recovery": [],
	#MAGE
	"Phase_Shift": [],
	"Curse_Catalyst": [],
	#MARKSMAN
	"Step_Back": [],
}

var on_kill_skills: Dictionary = {
	#TANK
	"Iron_Will": [],
	#MARKSMAN
	"Quick_Reload": [],
}

var tank_skill_map: Dictionary = { #překladový slovník z AA --> Goliath
	"AA": "Goliath",
	"BB": "Sentinel",
	"CC": "Juggernaut",
	"DD": "Crippling_Strike",
	"EE": "Frost_Aura",
	"FF": "Colossus_Strike",
	"GG": "Light_Armor",
	"HH": "Breakguard_Aura",
	"II": "Healing_Ground",
	"JJ": "Vanguard",
	"KK": "Iron_Will",
	"LL": "Immovable_Object",
	"MM": "Recovery",
	"NN": "Spiked_Armor",
	"OO": "Booooooom",
	"PP": "Tenacity",
	"QQ": "Heavy_Plating",
	"RR": "Against_All_Ods",
	"SS": "Behemont_Size",
	"TT": "Arrowproof",
	"UU": "Push_Push_Push",
	}
var scout_skill_map: Dictionary = {}
var bruiser_skill_map: Dictionary = {}
var marksman_skill_map: Dictionary = {
	"AA": "Sniper",
	"BB": "Gunner",
	"CC": "Duelist",
	"DD": "Flesh_Tax",
	"EE": "Better_Aim",
	"FF": "Perfect_Opener",
	"GG": "Eagle_Eye",
	"HH": "Focus_Shot",
	"II": "Burn_The_Witch",
	"JJ": "Pierce",
	"KK": "Herbalist",
	"LL": "Specialist",
	"MM": "Distance_Bonus",
	"NN": "Inferno_Trigger",
	"OO": "Suppression_Fire",
	"PP": "Step_Back",
	"QQ": "Quick_Reload",
	"RR": "Spray_Fire",
	"SS": "Rampage",
	"TT": "Duel_Mode",
	"UU": "Mega_Headshot",}
var mage_skill_map: Dictionary = {
	"AA": "Archmage",
	"BB": "Hexer",
	"CC": "Oracle",
	"DD": "Freezing_Focus",
	"EE": "First_Cast",
	"FF": "Mana_Storm",
	"GG": "Burning_Focus",
	"HH": "Mystic_Shock",
	"II": "Phase_Shift",
	"JJ": "Arcane_Expansion",
	"KK": "Haste_Form",
	"LL": "Scholar",
	"MM": "Curse_Catalyst",
	"NN": "Spell_Collapse",
	"OO": "Curse_Of_Shattering",
	"PP": "Suffering_Feeds_Me",
	"QQ": "Chain_Reaction",
	"RR": "Battle_Mage",
	"SS": "Doombringer",
	"TT": "Plague_Cloud",
	"UU": "Soul_Leech",
	}
var support_skill_map: Dictionary = {}

func unlock_skill_for_unit(unit_name: String, skill_name: String):
	# Zkontrolujeme, jestli takový skill vůbec v našem seznamu existuje
	if on_spawn_skills.has(skill_name):
		# POJISTKA: Zkontrolujeme, jestli tam ta jednotka už náhodou není
		if not on_spawn_skills[skill_name].has(unit_name):
			on_spawn_skills[skill_name].append(unit_name)
			print("✅ Skill '", skill_name, "' úspěšně odemčen pro jednotku: ", unit_name)
		else:
			print("⚠️ Jednotka '", unit_name, "' už tento skill má!")
	
	elif on_death_skills.has(skill_name):
		# POJISTKA: Zkontrolujeme, jestli tam ta jednotka už náhodou není
		if not on_death_skills[skill_name].has(unit_name):
			on_death_skills[skill_name].append(unit_name)
			print("✅ Skill '", skill_name, "' úspěšně odemčen pro jednotku: ", unit_name)
		else:
			print("⚠️ Jednotka '", unit_name, "' už tento skill má!")
	
	elif on_request_attack_skills.has(skill_name):
		# POJISTKA: Zkontrolujeme, jestli tam ta jednotka už náhodou není
		if not on_request_attack_skills[skill_name].has(unit_name):
			on_request_attack_skills[skill_name].append(unit_name)
			print("✅ Skill '", skill_name, "' úspěšně odemčen pro jednotku: ", unit_name)
		else:
			print("⚠️ Jednotka '", unit_name, "' už tento skill má!")
	
	elif on_take_hit_skills.has(skill_name):
		# POJISTKA: Zkontrolujeme, jestli tam ta jednotka už náhodou není
		if not on_take_hit_skills[skill_name].has(unit_name):
			on_take_hit_skills[skill_name].append(unit_name)
			print("✅ Skill '", skill_name, "' úspěšně odemčen pro jednotku: ", unit_name)
		else:
			print("⚠️ Jednotka '", unit_name, "' už tento skill má!")
	
	elif on_kill_skills.has(skill_name):
		# POJISTKA: Zkontrolujeme, jestli tam ta jednotka už náhodou není
		if not on_kill_skills[skill_name].has(unit_name):
			on_kill_skills[skill_name].append(unit_name)
			print("✅ Skill '", skill_name, "' úspěšně odemčen pro jednotku: ", unit_name)
		else:
			print("⚠️ Jednotka '", unit_name, "' už tento skill má!")
	
	else:
		print("❌ Chyba: Snažíš se přidat neexistující skill: ", skill_name)
	dictionaries_check()

# --- 2. FUNKCE PRO KONTROLU (MÁ HO?) ---
func has_skill(unit_name: String, skill_name: String) -> bool:
	if on_spawn_skills.has(skill_name):
		# Vrátí 'true', pokud se jméno jednotky nachází v Array daného skillu
		return on_spawn_skills[skill_name].has(unit_name)
	
	elif on_death_skills.has(skill_name):
		# Vrátí 'true', pokud se jméno jednotky nachází v Array daného skillu
		return on_death_skills[skill_name].has(unit_name)
	
	elif on_request_attack_skills.has(skill_name):
		# Vrátí 'true', pokud se jméno jednotky nachází v Array daného skillu
		return on_request_attack_skills[skill_name].has(unit_name)
	
	elif on_take_hit_skills.has(skill_name):
		# Vrátí 'true', pokud se jméno jednotky nachází v Array daného skillu
		return on_take_hit_skills[skill_name].has(unit_name)
	
	elif on_kill_skills.has(skill_name):
		# Vrátí 'true', pokud se jméno jednotky nachází v Array daného skillu
		return on_kill_skills[skill_name].has(unit_name)
	
	return false

func dictionaries_check():
	print("on_spawn_skills: ",on_spawn_skills)
	print("on_death_skills: ",on_death_skills)
	print("on_request_attack_skills: ",on_request_attack_skills)
	print("on_take_hit_skills: ",on_take_hit_skills)
	print("on_kill_skills: ",on_kill_skills)

func _ready() -> void:
	pass
	#unlock_skill_for_unit("Knight","Spiked_Armor")

var incoming_list = [] : #prichozi promena
	set(new_array):
		if new_array != incoming_list:
			incoming_list = new_array
			print("Nová hodnota incoming_list je: ", incoming_list, " z skillTreeGL storage")
 
			separate_unit_name(incoming_list)
			print(incoming_list, " = incoming_list")
			print(unit_name," = unit name")
			print(Global.ally_classes[unit_name]," Global ally classes")
			print(Global.ally_fractions[unit_name]["fraction_name"]," Global ally fractions")
			choose_class(unit_name,incoming_list) #nejdrive rozdelime podle class
			#choose_fraction() #rozdelime podle frakce

func separate_unit_name(skill_tree_array: Array):
	unit_name = skill_tree_array.pop_back()
	return unit_name
	#vezmi last vec v tom array, vyndej ji a zapamatuj si ji, je to jmeno postavicky

func choose_class(unit_name: String, incoming_list: Array):
	match Global.ally_classes[unit_name]:
		"Tank": Tank_skills(unit_name,incoming_list)
		"Scout": Scout_skills(unit_name,incoming_list)
		"Bruiser": Bruiser_skills(unit_name,incoming_list)
		"Marksman": Marksman_skills(unit_name,incoming_list)
		"Mage": Mage_skills(unit_name,incoming_list)
		"Support": Support_skills(unit_name,incoming_list)

func Tank_skills(unit_name: String, incoming_list: Array):
	for code in incoming_list:
		if tank_skill_map.has(code): #Podíváme se, jestli takový kód máme v překladovém slovníku pro Tanka
			var real_skill_name = tank_skill_map[code] #získamo jmeno skillu z AA
			unlock_skill_for_unit(unit_name, real_skill_name) #Rovnou to odemkneme!
		else:
			print("⚠️ Pozor, kód '", code, "' neexistuje v tank_skill_map!")

func Scout_skills(unit_name: String, incoming_list: Array):
	for code in incoming_list:
		if scout_skill_map.has(code): #Podíváme se, jestli takový kód máme v překladovém slovníku pro scout
			var real_skill_name = scout_skill_map[code] #získamo jmeno skillu z AA
			unlock_skill_for_unit(unit_name, real_skill_name) #Rovnou to odemkneme!
		else:
			print("⚠️ Pozor, kód '", code, "' neexistuje v scout_skill_map!")

func Bruiser_skills(unit_name: String, incoming_list: Array):
	for code in incoming_list:
		if bruiser_skill_map.has(code): #Podíváme se, jestli takový kód máme v překladovém slovníku pro bruiser
			var real_skill_name = bruiser_skill_map[code] #získamo jmeno skillu z AA
			unlock_skill_for_unit(unit_name, real_skill_name) #Rovnou to odemkneme!
		else:
			print("⚠️ Pozor, kód '", code, "' neexistuje v bruiser_skill_map!")

func Marksman_skills(unit_name: String, incoming_list: Array):
	for code in incoming_list:
		if marksman_skill_map.has(code): #Podíváme se, jestli takový kód máme v překladovém slovníku pro marksman
			var real_skill_name = marksman_skill_map[code] #získamo jmeno skillu z AA
			unlock_skill_for_unit(unit_name, real_skill_name) #Rovnou to odemkneme!
		else:
			print("⚠️ Pozor, kód '", code, "' neexistuje v marksman_skill_map!")

func Mage_skills(unit_name: String, incoming_list: Array):
	for code in incoming_list:
		if mage_skill_map.has(code): #Podíváme se, jestli takový kód máme v překladovém slovníku pro mage
			var real_skill_name = mage_skill_map[code] #získamo jmeno skillu z AA
			unlock_skill_for_unit(unit_name, real_skill_name) #Rovnou to odemkneme!
		else:
			print("⚠️ Pozor, kód '", code, "' neexistuje v mage_skill_map!")

func Support_skills(unit_name: String, incoming_list: Array):
	for code in incoming_list:
		if support_skill_map.has(code): #Podíváme se, jestli takový kód máme v překladovém slovníku pro support
			var real_skill_name = support_skill_map[code] #získamo jmeno skillu z AA
			unlock_skill_for_unit(unit_name, real_skill_name) #Rovnou to odemkneme!
		else:
			print("⚠️ Pozor, kód '", code, "' neexistuje v support_skill_map!")


# --- PŘIDEJ DO: SkillTreeStorage.gd ---

func get_unlocked_codes_for_ui(unit_name: String) -> Array:
	var unlocked_real_skills = []
	var ui_codes = []
	
	# 1. KROK: Posbíráme všechny skutečné skilly (Goliath, atd.), které už jednotka má
	# Dáme všechny tvé slovníky do jednoho pole, ať to nemusíme vypisovat 5x
	var all_skill_dicts = [on_spawn_skills, on_death_skills, on_request_attack_skills, on_take_hit_skills, on_kill_skills]
	
	for dict in all_skill_dicts:
		for skill_name in dict.keys():
			# Pokud má tento skill v sobě zapsanou naši jednotku, zapamatujeme si ho
			if dict[skill_name].has(unit_name):
				unlocked_real_skills.append(skill_name)
				
	# 2. KROK: Zjistíme, do jaké classy jednotka patří (abychom věděli, který slovník použít)
	var unit_class = Global.ally_classes[unit_name]
	var target_map = {}
	
	match unit_class:
		"Tank": target_map = tank_skill_map
		"Scout": target_map = scout_skill_map
		"Bruiser": target_map = bruiser_skill_map
		"Marksman": target_map = marksman_skill_map
		"Mage": target_map = mage_skill_map
		"Support": target_map = support_skill_map
		
	# 3. KROK: Přeložíme skutečná jména zpět na UI kódy (Goliath -> AA)
	for real_skill in unlocked_real_skills:
		for code in target_map.keys():
			if target_map[code] == real_skill:
				ui_codes.append(code)
				break # Našli jsme kód pro tento skill, jdeme na další
				
	return ui_codes
# --- SYSTÉM UKLÁDÁNÍ (SAVE / LOAD) ---

# Tuto funkci zavoláš, když se hra ukládá. Vytvoří jeden velký balíček dat.
func get_save_data() -> Dictionary:
	var save_dict = {
		"on_spawn": on_spawn_skills,
		"on_death": on_death_skills,
		"on_request_attack": on_request_attack_skills,
		"on_take_hit": on_take_hit_skills,
		"on_kill": on_kill_skills
	}
	return save_dict


# 1. BEZPEČNÉ NAČÍTÁNÍ (Data se vloží do existujících klíčů)
func load_save_data(saved_data: Dictionary):
	var dict_map = {
		"on_spawn": on_spawn_skills,
		"on_death": on_death_skills,
		"on_request_attack": on_request_attack_skills,
		"on_take_hit": on_take_hit_skills,
		"on_kill": on_kill_skills
	}
	
	for key in dict_map.keys():
		if saved_data.has(key):
			var saved_dict = saved_data[key]
			var runtime_dict = dict_map[key]
			# Projdeme klíče v uložených datech
			for skill_name in saved_dict.keys():
				# Zápis proběhne JEN POKUD tento skill v aktuálním kódu existuje
				if runtime_dict.has(skill_name):
					runtime_dict[skill_name] = saved_dict[skill_name]
	
	print("✅ Skilly načteny (nové skilly z kódu zůstaly zachovány)")

# 2. CHYTRÝ RESET (Vrátí slovníky do stavu "prázdné pole", ale nesmaže klíče)
func reset_skills():
	var all_dicts = [on_spawn_skills, on_death_skills, on_request_attack_skills, on_take_hit_skills, on_kill_skills]
	for d in all_dicts:
		for key in d.keys():
			d[key] = [] # Vyčistí pole jednotek, ale klíč (jméno skillu) nechá
	print("🔄 Všechny skilly vyresetovány, struktura zachována.")
