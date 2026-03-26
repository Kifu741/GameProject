extends Node
var unit_name: String 
signal  skill_tree_changed(new_array)
var efect_scena = preload("res://Scenes/Ikons/Currency/common_summon_crystal_icon.tscn")
var testing_group = []
var UltraHP = []
const FROST_AURA_SCENE = preload("res://Scenes/SkillTree/Skils/frost_aura.tscn") 
const VANGUARD_RANGE = preload("res://Scenes/SkillTree/Skils/vanguard_range.tscn")
const HEALING_GROUND = preload("res://Scenes/SkillTree/Skils/healing_ground.tscn")
const BREAKGUARD_AURA = preload("res://Scenes/SkillTree/Skils/breakguard_aura.tscn")
const BOOOOOM_RANGE = preload("res://Scenes/SkillTree/Skils/boooom_range.tscn")
const ARROWPROOF_RANGE = preload("res://Scenes/SkillTree/Skils/arrowproof_range.tscn")
const AGGAINST_ALL_ODS_RANGE = preload("res://Scenes/SkillTree/Skils/against_all_ods_range.tscn")

const dmg_color = Color.WHITE
const crit_execute = Color.DARK_RED
const tank_class_color = Color.DIM_GRAY
const bruiser_class_color = Color.INDIAN_RED
const scout_class_color = Color.DARK_ORANGE
const marksman_class_color = Color.DODGER_BLUE
const mage_class_color = Color.WEB_PURPLE
const support_class_color = Color.SADDLE_BROWN
const heal_regen_lifesteal = Color.LAWN_GREEN
const armor_reduction_modifiers = Color.SLATE_GRAY
const armor_debuff_modifiers = Color.WEB_MAROON
const heavy_cc = Color.REBECCA_PURPLE
const debuff_light_cc = Color.MEDIUM_PURPLE
const offensive_buff = Color.GHOST_WHITE
const deffensive_buff = Color.DARK_CYAN
const loot_meta = Color.SIENNA
#const respawn_ultimate 

# ==========================================
# SPOUŠTĚCÍ FUNKCE (PROCK)
# ==========================================

func skill_tree_prock_on_spawn(unit):
	var u_name = unit.stats.name
	# Projde všechny skilly ve slovníku on_spawn_skills
	for skill in SkillTreeStorageGl.on_spawn_skills.keys():
		# Pokud je jméno jednotky zapsané v poli u tohoto skillu...
		if SkillTreeStorageGl.on_spawn_skills[skill].has(u_name):
			call(skill, unit) # ...tak se skill okamžitě spustí!
	#PRO TESTOVANI
	Hexer(unit)
	Oracle(unit)
	

func skill_tree_prock_on_death(unit):
	var u_name = unit.stats.name
	for skill in SkillTreeStorageGl.on_death_skills.keys():
		if SkillTreeStorageGl.on_death_skills[skill].has(u_name):
			call(skill, unit)

func skill_tree_prock_on_request_attack(unit):
	var u_name = unit.stats.name
	for skill in SkillTreeStorageGl.on_request_attack_skills.keys():
		if SkillTreeStorageGl.on_request_attack_skills[skill].has(u_name):
			call(skill, unit)

func skill_tree_prock_on_take_hit(unit):
	var u_name = unit.stats.name
	for skill in SkillTreeStorageGl.on_take_hit_skills.keys():
		if SkillTreeStorageGl.on_take_hit_skills[skill].has(u_name):
			call(skill, unit)

func skill_tree_prock_on_kill(unit):
	var u_name = unit.stats.name
	for skill in SkillTreeStorageGl.on_kill_skills.keys():
		if SkillTreeStorageGl.on_kill_skills[skill].has(u_name):
			call(skill, unit)

func request_attack_to_Combat_Manager(attacker: Node, targets: Array, damage_amount: float, effects: Array = []) -> Dictionary: #přeposílá upravené útoky do Combat Manageru
	var new_attacker = attacker #bez uprav
	var new_targets = targets #bez uprav
	var new_damage = damage_amount #bez uprav
	var new_effects = effects #bez uprav
	#prostor na úpravy útoků skrze SkillTree
	var new_result = CombatManager.request_attack(new_attacker,new_targets,new_damage,new_effects) #závěr funkce, posílá dál do CombatManageru
	#life steal funkce zde
	#sem if pokud udela jednotka kill, tedy: if kill v new_result, pak zavolej funkci ze 
	if new_result["killed_targets"].size() > 0:
		skill_tree_prock_on_kill(new_attacker)
	return new_result

func grant_armor_to_unit(unit: Node, incoming_tier: int):
	# 1. ZJISTÍME AKTUÁLNÍ TIER JEDNOTKY
	var current_tier = 0
	if Modifiers.armor_V_math in unit.damage_taken_modifiers: current_tier = 5
	elif Modifiers.armor_IV_math in unit.damage_taken_modifiers: current_tier = 4
	elif Modifiers.armor_III_math in unit.damage_taken_modifiers: current_tier = 3
	elif Modifiers.armor_II_math in unit.damage_taken_modifiers: current_tier = 2
	elif Modifiers.armor_I_math in unit.damage_taken_modifiers: current_tier = 1
	# 2. LOGIKA SKLÁDÁNÍ (MERGE)
	var final_tier = current_tier
	if incoming_tier > current_tier:
		# Nový je silnější, bereme ten
		final_tier = incoming_tier 
	elif incoming_tier == current_tier and current_tier > 0:
		# Jsou stejné, vylepšujeme o úroveň výš!
		final_tier = current_tier + 1
		print("🌟 SYNERGIE! Armor se vylepšil na úroveň ", final_tier)
	# Zastropujeme na Tier 5 (aby nevznikl Armor 6, který neexistuje)
	if final_tier > 5:
		final_tier = 5
	# 3. ÚKLID (Smažeme všechny staré armory, ať se to nevrství)
	# Funkce 'erase' nic neudělá, pokud to v poli není, takže je to bezpečné
	unit.damage_taken_modifiers.erase(Modifiers.armor_I_math)
	unit.damage_taken_modifiers.erase(Modifiers.armor_II_math)
	unit.damage_taken_modifiers.erase(Modifiers.armor_III_math)
	unit.damage_taken_modifiers.erase(Modifiers.armor_IV_math)
	unit.damage_taken_modifiers.erase(Modifiers.armor_V_math)
	# 4. APLIKACE FINÁLNÍHO ARMORU
	match final_tier:
		1: unit.damage_taken_modifiers.append(Modifiers.armor_I_math)
		2: unit.damage_taken_modifiers.append(Modifiers.armor_II_math)
		3: unit.damage_taken_modifiers.append(Modifiers.armor_III_math)
		4: unit.damage_taken_modifiers.append(Modifiers.armor_IV_math)
		5: unit.damage_taken_modifiers.append(Modifiers.armor_V_math)
	match final_tier:
		1: Fx.show_armor(unit,"Armor I")
		2: Fx.show_armor(unit,"Armor II")
		3: Fx.show_armor(unit,"Armor III")
		4: Fx.show_armor(unit,"Armor IV")
		5: Fx.show_armor(unit,"Armor V")
	print("🛡️ Jednotka ", unit.name, " má nyní Armor Tier, ze SkillTreeGL ", final_tier)

#---TANK CLASS---
func Goliath(unit: Node):
	unit.HP = unit.HP * 1.05
	unit.HP0 = unit.HP0 * 1.05 # +5% HP
	unit.DMG = unit.DMG * 1.05 # +5% DMG
	unit.CD = unit.CD * 1.05 # -5% CD
	Fx.show_skill(unit,"Goliath",tank_class_color)

func Sentinel(unit: Node):
	unit.HP = unit.HP * 1.1
	unit.HP0 = unit.HP0 * 1.1 # +10% HP
	unit.SPEED = unit.SPEED * 0.95 # -5% SPEED
	Fx.show_skill(unit,"Sentinel",tank_class_color)

func Juggernaut(unit: Node):
	unit.DMG = unit.DMG * 1.05 
	unit.SPEED = unit.SPEED * 1.05
	unit.CD = unit.CD * 1.05 # -5% CD
	Fx.show_skill(unit,"Juggernaut",tank_class_color)

func Colossus_Strike(unit: Node):
	unit.DMG += (unit.HP0 * 0.01)
	Fx.show_skill(unit,"Colossus Strike", offensive_buff) 

func Frost_Aura(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D") #hledame stred jednotky
	if center_node == null:
		center_node = unit
	if center_node.has_node("FrostAura"):
		print("Jednotka ",unit," už Frost Auru má!")
		return
	else:
		var aura_instance = FROST_AURA_SCENE.instantiate()
		aura_instance.name = "FrostAura" #pojistka aby nemohla mít auru dvakrát
		center_node.add_child(aura_instance)

func Behemont_Size(unit: Node):
	unit.scale *= 1.4
	unit.HP0 *= 1.3
	unit.HP *= 1.3
	unit.SPEED *= 0.7
	Fx.show_skill(unit,"Behemont Size",deffensive_buff)

func Iron_Will(unit: Node):
	#po killu
	if randf() < 0.5:
		BuffManager.apply_regen_I(unit,unit.HP0)
		Fx.show_skill(unit,"Iron Will",heal_regen_lifesteal)

func Vanguard(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D") #hledame stred jednotky
	if center_node == null:
		center_node = unit
		
	if center_node.has_node("VanguardCheck"):
		print("Jednotka ",unit," už Vanguard Check má!")
		return
	else:
		var vanguard_range_instance = VANGUARD_RANGE.instantiate()
		vanguard_range_instance.name = "VanguardCheck" 
		# Řekneme auře, která jednotka je její "majitel"
		vanguard_range_instance.my_unit = unit 
		center_node.add_child(vanguard_range_instance)
		# Hned po přidání do scény zkontrolujeme buff (co když je jednotka sama už při spawnu)

func Healing_Ground(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D") #hledame stred jednotky
	if center_node == null:
		center_node = unit
	else:
		var aura_instance = HEALING_GROUND.instantiate()  #pojistka aby nemohla mít auru dvakrát
		center_node.add_child(aura_instance)
		await get_tree().create_timer(0.05).timeout
		for in_range_unit in aura_instance.units_in_range:
			if in_range_unit != unit:
				BuffManager.heal(in_range_unit,unit.HP0*0.05)
				print("Healnul jsem: ",in_range_unit," za ",unit.HP0*0.05)
				Fx.show_skill(in_range_unit,unit.HP0*0.05,heal_regen_lifesteal)

func Breakguard_Aura(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D") #hledame stred jednotky
	if center_node == null:
		center_node = unit
	if center_node.has_node("BreakguardAura"):
		print("Jednotka ",unit," už Breakguard Auru má!")
		return
	else:
		var aura_instance = BREAKGUARD_AURA.instantiate()
		aura_instance.name = "BreakguardAura" #pojistka aby nemohla mít auru dvakrát
		center_node.add_child(aura_instance)

func Tenacity(unit: Node):
	unit.debuff_duration_mult *= 0.5
	Fx.show_skill(unit,"Tenacity",deffensive_buff)

func Booooooom(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D") #hledame stred jednotky
	if center_node == null:
		center_node = unit
	else:
		var aura_instance = BOOOOOM_RANGE.instantiate()  #pojistka aby nemohla mít auru dvakrát
		center_node.add_child(aura_instance)
		await get_tree().create_timer(0.05).timeout
		for in_range_unit in aura_instance.units_in_range:
			CombatManager.request_attack(unit,[in_range_unit],unit.HP0*0.15,[])
			#print("Explozí jsem způsobil jednotce: ",in_range_unit," za ",unit.HP0*0.15)
			Fx.show_damage(in_range_unit,unit.HP0*0.15,true)

func Spiked_Armor(unit: Node):
	unit.on_hit_reactions_modifiers.append(Modifiers.thorns_I_math)
	Fx.show_armor(unit,"Spiked Armor")

func Recovery(unit: Node):
	if unit.HP < unit.HP0/2:
		#remove unit from recovery group
		if unit.get_meta("recovery_prock", false):
			print("Už se Recovery jednou procnulo")
		else:
			unit.set_meta("recovery_prock",true)
			BuffManager.apply_regen_II(unit,unit.HP0)
			Fx.show_skill(unit,"Recovery",heal_regen_lifesteal)

func Push_Push_Push(unit: Node):
	BuffManager.apply_speed_II(unit)
	unit.CD /= 1.5
	Fx.show_skill(unit,"Push Push Push",offensive_buff)
	await get_tree().create_timer(8.0).timeout
	if is_instance_valid(unit) and not unit.dead:
		unit.CD *= 1.5
		BuffManager.apply_stun(unit,1.0,1.0)
		Fx.show_skill(unit,"Push Push Push",heavy_cc)

func Arrowproof(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D") #hledame stred jednotky
	if center_node == null:
		center_node = unit
	else:
		var arrowproof_range_instance = ARROWPROOF_RANGE.instantiate()
		arrowproof_range_instance.name = "ArrowProof"
		center_node.add_child(arrowproof_range_instance)
		unit.damage_taken_modifiers.append(Modifiers.arrow_proof_math)

func Heavy_Plating(unit: Node):
	grant_armor_to_unit(unit,5)
	unit.SPEED *= 0.9

func Immovable_Object(unit: Node):
	unit.weight_class = "immovable"
	Fx.show_skill(unit,"Immovable Object",deffensive_buff)

func Against_All_Ods(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D") #hledame stred jednotky
	if center_node == null:
		center_node = unit
	else:
		var arrowproof_range_instance = AGGAINST_ALL_ODS_RANGE.instantiate()
		arrowproof_range_instance.owner_unit = unit
		center_node.add_child(arrowproof_range_instance)

func Crippling_Strike(unit: Node):
	unit.attack_effects.append(StatusEffect.new("weak",2.0,0.9,0.1,"Crippled!"))
	Fx.show_skill(unit,"Crippling Strike",offensive_buff)

func Light_Armor(unit: Node):
	grant_armor_to_unit(unit,2)

#---MAGE CLASS---

func Archmage(unit: Node):
	unit.SPEED *= 0.95
	unit.DMG = unit.DMG * 1.10
	Fx.show_skill(unit,"Archmage",mage_class_color)

func Hexer(unit: Node):
	unit.SPEED *= 0.95
	unit.DMG = unit.DMG * 1.05
	unit.CD *= 0.95
	Fx.show_skill(unit,"Hexer",mage_class_color)

func Oracle(unit: Node):
	unit.Buff_chance *= 1.10
	unit.DMG = unit.DMG * 0.95
	Fx.show_skill(unit,"Oracle",mage_class_color)
