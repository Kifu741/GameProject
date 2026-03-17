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
}

var on_death_skills: Dictionary = {
	#TANK
	"Healing_Ground": [],
	"Booooooom": [],
}

var on_request_attack_skills: Dictionary = {
#TANK
	"XXXXXX": [],
	"XXXXXXXXXXX": [],
}

var on_take_hit_skills: Dictionary = {
	#TANK
	"Recovery": [],
}

var on_kill_skills: Dictionary = {
	#TANK
	"Iron_Will": [],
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
var marksman_skill_map: Dictionary = {}
var mage_skill_map: Dictionary = {}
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
