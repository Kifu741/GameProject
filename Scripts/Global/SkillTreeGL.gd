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
const SPELL_COLLAPSE = preload("res://Scenes/SkillTree/Skils/spell_collapse_range.tscn")
const SUPPRESSION_FIRE_RANGE = preload("res://Scenes/SkillTree/Skils/suppression_fire_range.tscn")
const DUEL_MODE_RANGE = preload("res://Scenes/SkillTree/Skils/duel_mode_range.tscn")

const dmg_color = Color.WHITE
const crit_execute = Color.DARK_RED
const tank_class_color = Color.DIM_GRAY
const bruiser_class_color = Color.INDIAN_RED
const scout_class_color = Color.WEB_GREEN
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
	#TATO FUNKCE NEEXISTUJE V JEDNOTKÁCH, NIKDY SE NESPOUŠTÍ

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
	if attacker.is_in_group("First_Cast") and attacker.attack_count == 0:
		new_damage *= 1.6
	if attacker.is_in_group("Perfect_Opener") and attacker.attack_count == 0:
		new_damage *= 1.5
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

func spawn_damage_zone(spawn_pos: Vector2, dps: float, duration: float, attacker: Node) -> void:
	# 1. Vytvoříme samotnou zónu (Area2D)
	var zone = Area2D.new()
	zone.global_position = spawn_pos
	
	# 2. Dáme jí tvar kruhu (poloměr 60 pixelů - uprav si podle potřeby)
	var shape_node = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 60.0 
	shape_node.shape = circle
	zone.add_child(shape_node)
	
	# 3. Časovač pro "tikání" poškození každou vteřinu
	var tick_timer = Timer.new()
	tick_timer.wait_time = 1.0
	tick_timer.autostart = true
	zone.add_child(tick_timer)
	
	# 4. Časovač pro životnost zóny (za 5s zmizí)
	var death_timer = Timer.new()
	death_timer.wait_time = duration
	death_timer.one_shot = true
	death_timer.autostart = true
	zone.add_child(death_timer)
	
	# 5. Přidáme zónu do hry (do hlavní scény)
	get_tree().current_scene.add_child(zone)
	
	# --- LOGIKA TIKÁNÍ (Co se stane každou vteřinu) ---
	tick_timer.timeout.connect(func():
		# Najdeme všechno, co v zóně zrovna stojí
		var overlapping_bodies = zone.get_overlapping_bodies()
		
		for body in overlapping_bodies:
			# Zkontrolujeme, jestli je to živá jednotka a umí dostat ránu
			if is_instance_valid(body) and not body.get("dead") and body.has_method("take_hit") and body.is_in_group("Enemy"):
				body.take_hit(dps,attacker)
				Fx.show_damage(body,dps,false)
				#CombatManager.request_attack(attacker,[body],dps,[])
					# Fx._spawn_text(body, "Zone DMG", Color.PURPLE, 0.8) # Volitelný efekt
	)
	
	# --- LOGIKA SMRTI (Zóna zmizí) ---
	death_timer.timeout.connect(func():
		zone.queue_free()
	)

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

func Burning_Focus(unit: Node):
	unit.add_to_group("Burning_Focus")
	Fx.show_skill(unit,"Burning Focus",offensive_buff)

func Freezing_Focus(unit: Node):
	unit.add_to_group("Freezing_Focus")
	Fx.show_skill(unit,"Freezing Focus",offensive_buff)

func First_Cast(unit: Node):
	unit.add_to_group("First_Cast")
	Fx.show_skill(unit,"First Cast",offensive_buff)

func Mystic_Shock(unit: Node):
	unit.attack_effects.append(StatusEffect.new("stun", 1,1,0.1*(1+unit.Buff_chance),"Mystic Shock"))
	Fx.show_skill(unit,"Mystic Shock",heavy_cc)

func Arcane_Expansion(unit: Node):
	unit.scale *= 1.3
	unit.HP0 *= 1.10
	unit.HP *= 1.10
	Fx.show_skill(unit,"Arcana Expansion",deffensive_buff)

func Haste_Form(unit: Node):
	unit.scale *= 0.7
	unit.CD *= 0.7
	unit.SPEED *= 0.85
	Fx.show_skill(unit,"Haste Form",offensive_buff)

func Suffering_Feeds_Me(unit: Node):
	unit.add_to_group("Suffering_Feeds_Me")
	Fx.show_skill(unit,"Suffering Feeds Me",debuff_light_cc)

func Phase_Shift(unit: Node):
	if unit.HP < unit.HP0/2:
		if unit.get_meta("phase_shift_prock", false):
			print("Už se Phase Shift jednou procnulo")
		else:
			unit.set_meta("phase_shift_prock", true)
			BuffManager.apply_immunity(unit, 2, 1)
			var immunity_timer = unit.get_meta("immunity_timer", null)
			#Pokud se imunita úspěšně aplikovala, počkáme na její konec
			if immunity_timer != null:
				await immunity_timer.timeout 
			#Kód se sem dostane AŽ PO skončení imunity (za ~2 vteřiny)
			# Musíme se ujistit, že jednotka mezitím neumřela (např. na starý Burn nebo jed)
			if is_instance_valid(unit) and "dead" in unit and not unit.dead:
				#Odskok dozadu
				var skok_vzdalenost = 70 # Uprav si podle toho, jak daleko má skočit
				if unit.is_in_group("Ally"):
					unit.position.x += skok_vzdalenost  # Spojenci uskočí doprava
				elif unit.is_in_group("Enemy"):
					unit.position.x -= skok_vzdalenost  # Nepřátelé uskočí doleva
				Fx.show_skill(unit, "Phase Shift", deffensive_buff)

func Curse_Catalyst(unit: Node):
	if BuffManager.get_debuff_count(unit) > 0:
		if unit.Buff_chance < 0.8:
			unit.Buff_chance += 0.2
			if unit.dead == false: Fx.show_skill(unit,"Curse Catalyst",debuff_light_cc)
		else:
			unit.Buff_chance = 1

func Spell_Collapse(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D") #hledame stred jednotky
	if center_node == null:
		center_node = unit
	else:
		var aura_instance = SPELL_COLLAPSE.instantiate()  #pojistka aby nemohla mít auru dvakrát
		center_node.add_child(aura_instance)
		await get_tree().create_timer(0.05).timeout
		for in_range_unit in aura_instance.units_in_range:
			Fx.show_skill(unit,"Spell Collapse",crit_execute)
			CombatManager.request_attack(unit,[in_range_unit],unit.DMG*0.75,[])

func Curse_Of_Shattering(unit: Node):
	unit.add_to_group("Curse_Of_Shattering")
	#Fx v Combat Manageru

func Soul_Leech(unit: Node):
	unit.life_steal += 30
	Fx.show_skill(unit,"Soul Leech",deffensive_buff)

func Plague_Cloud(unit: Node):
	unit.add_to_group("Plague_Cloud")
	Fx.show_skill(unit,"Plague Cloud",debuff_light_cc)

func Battle_Mage(unit: Node):
	# 1. Rovnou jednotce vytvoříme meta proměnné
	unit.set_meta("last_battle_mage_dmg", 0.0)
	unit.set_meta("battle_mage_cd_active", false)
	# NOVÁ META: Pamatuje si, kolik bonusových stacků zrovna má
	unit.set_meta("battle_mage_stacks", 0) 
	
	# Vytvoříme hlídače, který zkontroluje HP 2x za vteřinu (0.5s)
	var watcher = Timer.new()
	watcher.wait_time = 0.5
	watcher.autostart = true
	unit.add_child(watcher)
	
	watcher.timeout.connect(func():
		# Kontrola, zda jednotka nezemřela (abychom neupravovali mrtvolu)
		if not is_instance_valid(unit) or unit.get("dead"):
			watcher.queue_free() # Smažeme hlídače
			return
			
		# --- LOGIKA POŠKOZENÍ (+10% za 10% chybějícího HP) ---
		var missing_hp_percent = 1.0 - (unit.HP / unit.HP0)
		var stacks = int(missing_hp_percent / 0.1) # Kolik desítek % chybí
		
		# --- NOVÁ LOGIKA PRO FX TEXT ---
		var stare_stacky = unit.get_meta("battle_mage_stacks", 0)
		
		# Pokud se počet stacků změnil (dostal ránu a klesl pod další 10% hranici)
		if stacks != stare_stacky:
			# Pokud má VÍCE stacků než předtím (aby to nespamovalo, když ho někdo vyléčí)
			if stacks > stare_stacky:
				# Tady zavoláš svůj oblíbený FX efekt. Můžeš ukázat i přesné procento!
				var text_bonusu = "Battle Mage +" + str(stacks * 10) + "%"
				# Fx._spawn_text(unit, text_bonusu, Color.RED, 1.0)
				Fx.show_skill(unit, text_bonusu, offensive_buff) # Zvol si ten svůj
				
			# Aktualizujeme meta proměnnou, ať to nepíše každého půl sekundy
			unit.set_meta("battle_mage_stacks", stacks)
		# -------------------------------
		
		# Vytáhneme si ten STARÝ bonus z meta proměnné
		var stary_bonus = unit.get_meta("last_battle_mage_dmg", 0.0)
		
		# Nejdřív odečteme ten starý bonus (vrátíme DMG do čistého základu)
		unit.DMG -= stary_bonus
		
		# Spočítáme NOVÝ bonus z toho čistého základu
		var novy_bonus = unit.DMG * (stacks * 0.10)
		# Přičteme ho k poškození a uložíme ho do meta proměnné pro příště!
		unit.DMG += novy_bonus
		unit.set_meta("last_battle_mage_dmg", novy_bonus)

		
		# --- LOGIKA COOLDOWNU (+25% rychlosti při 50% HP) ---
		# Zjistíme z meta, jestli už je bonus aktivní
		var je_cd_aktivni = unit.get_meta("battle_mage_cd_active", false)
		
		if unit.HP <= (unit.HP0 / 2.0):
			# Pokud kleslo HP pod polovinu a bonus ještě NENÍ aktivní
			if not je_cd_aktivni:
				unit.set_meta("battle_mage_cd_active", true)
				
				# TADY UPRAV PODLE SVÉ PROMĚNNÉ PRO RYCHLOST ÚTOKU
				# unit.attack_speed *= 1.25 
				print(unit.DMG," DMG ", unit.name)
				
				# I sem můžeš hodit FX text, když zapne tuhle fázi!
				# Fx.show_skill(unit, "RAGE!", offensive_buff)
		else:
			# Pokud se jednotka vyléčila nad 50% a bonus JE aktivní
			if je_cd_aktivni:
				unit.set_meta("battle_mage_cd_active", false)
				# VRÁTÍME ZPĚT DO NORMÁLU
				# unit.attack_speed /= 1.25 
	)

func Chain_Reaction(unit: Node):
	# Napíchneme se na její útoky
	var chain_callable = Callable(self, "_on_unit_attacked_chain_reaction")
	if not unit.on_attack_effects.has(chain_callable):
		unit.on_attack_effects.append(chain_callable)

func _on_unit_attacked_chain_reaction(result: Dictionary, attacker: Node) -> void:
	# Pokud útok nikoho nezabil, rovnou končíme
	if not result.has("killed_targets") or result["killed_targets"].is_empty():
		return
		
	# POJISTKA PROTI NEKONEČNÉ SMYČCE (zabrání pádu hry!)
	# Zkontrolujeme, jestli tohle už náhodou není ten odražený útok
	if attacker.get_meta("is_chaining", false) == true:
		return 
		
	# --- NAJDEME NOVÝ CÍL ---
	# Tady předpokládám, že chceš trefit nepřátele (uprav si podle toho, na koho jednotka útočí)
	var all_enemies = get_tree().get_nodes_in_group("Enemy")
	var valid_targets = []
	
	for e in all_enemies:
		# Vyfiltrujeme mrtvoly a ty, které jsme právě teď zabili
		if is_instance_valid(e) and not e.get("dead") and not e in result["killed_targets"]:
			valid_targets.append(e)
			
	# --- PROVEDEME CHAIN REACTION ---
	if valid_targets.size() > 0:
		var new_target = valid_targets.pick_random() # Vezme náhodného přeživšího
		
		# Spočítáme si 50% poškození (bereme základní DMG útočníka)
		var chain_dmg = attacker.DMG * 0.30
		
		# Vizuální efekt
		Fx.show_skill(attacker, "CHAIN REACTION!", offensive_buff)
		
		# ZAPNEME POJISTKU: Řekneme jednotce, že teď dělá Chain útok
		attacker.set_meta("is_chaining", true)
		
		# Provedeme útok! 
		CombatManager.request_attack(attacker, [new_target], chain_dmg, [])
		
		# VYPNEME POJISTKU: Aby její další normální útoky zase mohly chainovat
		attacker.set_meta("is_chaining", false)

func Doombringer(unit: Node):
	unit.debuff_duration_mult *= 2.0
	Fx.show_skill(unit,"Doombringer",debuff_light_cc)

func Scholar(unit: Node):
	unit.HP0 += unit.stats.HP * 0.1 * int(Global.postavy[unit.stats.name] / 3)
	unit.DMG += unit.stats.Dmg * 0.1 * int(Global.postavy[unit.stats.name] / 3)
	Fx.show_skill(unit,"Scholar",mage_class_color)

func Mana_Storm(unit: Node):
	var unlocked_mage_count: int = Global.get_unlocked_mage_count()
	unit.HP0 *= 1 +(0.02 * unlocked_mage_count) 
	unit.HP *= 1 +(0.02 * unlocked_mage_count) 
	unit.DMG *= 1 +(0.02 * unlocked_mage_count) 
	unit.SPEED *= 1 +(0.02 * unlocked_mage_count) 
	unit.CD /= 1 +(0.02 * unlocked_mage_count) 
	var text = "Mana Storm: " + str(unlocked_mage_count) + "x"
	Fx.show_skill(unit,text,deffensive_buff)

#---MARKSMAN CLASS---

func Sniper(unit: Node):
	unit.DMG *= 1.10
	unit.CD *= 1.05
	Fx.show_skill(unit,"Sniper",scout_class_color)

func Gunner(unit: Node):
	unit.DMG *= 1.05
	unit.CD *= 0.95
	unit.SPEED *= 0.95
	Fx.show_skill(unit,"Gunner",scout_class_color)

func Duelist(unit: Node):
	unit.DMG *= 0.95
	unit.CD *= 0.95
	unit.HP = unit.HP * 1.05
	unit.HP0 = unit.HP0 * 1.05 
	Fx.show_skill(unit,"Duelist",scout_class_color)

func Flesh_Tax(unit: Node):
	unit.add_to_group("Flesh_Tax")
	Fx.show_skill(unit,"Flesh Tax",offensive_buff)

func Pierce(unit: Node):
	unit.max_targets += 1
	unit.DMG += 0.75
	Fx.show_skill(unit,"Pierce",offensive_buff)

func Burn_The_Witch(unit: Node):
	unit.add_to_group("Burn_The_Witch")
	Fx.show_skill(unit,"Burn The Witch",offensive_buff)

func Distance_Bonus(unit: Node):
	unit.add_to_group("Distance_Bonus")
	Fx.show_skill(unit,"Distance Bonus",marksman_class_color)

func Inferno_Trigger(unit: Node):
	unit.add_to_group("Inferno_Trigger")
	#Fx v CM

func Better_Aim(unit: Node):
	unit.crit_chance += 0.25
	unit.crit_multiplier += 0.25

func Perfect_Opener(unit: Node):
	unit.add_to_group("Perfect_Opener")
	Fx.show_skill(unit,"Perfect Opener",offensive_buff)

func Eagle_Eye(unit: Node): 
	var range_plus = unit.range * 1.30
	unit.range_set_up(range_plus)
	unit.range = range_plus
	Fx.show_skill(unit,"Eagle Eye",offensive_buff)

func Quick_Reload(unit: Node): 
	for i in range(3):
		unit.get_node("HP_Bar/Skill_Bar").add_charge()
	Fx.show_skill(unit,"Quick Reload",crit_execute)

func Specialist(unit: Node):
	unit.on_evolve_dmg_mult *= 1.4
	Fx.show_skill(unit,"Specialist",offensive_buff)

func Spray_Fire(unit: Node):
	unit.add_to_group("Spray_Fire")
	unit.DMG *= 1.1
	unit.CD *= 0.9
	Fx.show_skill(unit,"Spray Fire",offensive_buff)

func Mega_Headshot(unit: Node):
	unit.add_to_group("Mega_Headshot")
	#Fx v CM

func Step_Back(unit: Node) -> bool:
	if unit.get_meta("step_back_prock", false):
		return false # Už bylo použito, damage projde
	# Pokud jsme se dostali sem, skill se právě aktivuje
	unit.set_meta("step_back_prock", true)
	if is_instance_valid(unit) and "dead" in unit and not unit.dead:
		var skok_vzdalenost = 50
		if unit.is_in_group("Ally"):
			get_tree().create_tween().tween_property(unit, "position:x", unit.position.x + skok_vzdalenost, 0.2)
		elif unit.is_in_group("Enemy"):
			get_tree().create_tween().tween_property(unit, "position:x", unit.position.x - skok_vzdalenost, 0.2)
		Fx.show_skill(unit, "Step Back", scout_class_color)
		BuffManager.apply_DmgBoost(unit,unit.DMG,1.50,10,1)
		return true
	return false

func Herbalist(unit: Node):
	unit.buff_duration_mult *= 1.3
	Fx.show_skill(unit,"Herbalist",deffensive_buff)

func Suppression_Fire(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D") #hledame stred jednotky
	if center_node == null:
		center_node = unit
	else:
		var suppression_fire_range_instance = SUPPRESSION_FIRE_RANGE.instantiate()
		suppression_fire_range_instance.name = "SuppressionFire"
		center_node.add_child(suppression_fire_range_instance)
	unit.add_to_group("Suppression_Fire")

func Rampage(unit: Node):
	unit.add_to_group("Rampage")

func zkontroluj_rampage_meta(unit: Node):
	var current_pos = unit.global_position
	# --- 1. ZÁCHRANA PŮVODNÍHO COOLDOWNU ---
	# Pokud střílí úplně poprvé, uložíme si jeho čistý CD do lepíku.
	# get_meta se zeptá: "Máš původní CD?" Pokud ne, vezme jeho aktuální (čistý) unit.CD
	var base_cd = unit.get_meta("rampage_base_cd", unit.CD)
	if not unit.has_meta("rampage_base_cd"):
		unit.set_meta("rampage_base_cd", base_cd) # Navždy si zapamatuje čistý základ
	# --- 2. ČTENÍ STACKŮ A POZICE ---
	var last_pos = unit.get_meta("rampage_last_pos", current_pos)
	var stacks = unit.get_meta("rampage_stacks", 0)
	# --- 3. LOGIKA STACKOVÁNÍ ---
	if current_pos.distance_to(last_pos) < 1.0:
		stacks += 1
		if stacks > 10:
			stacks = 10 # Maximálně 10 stacků
		Fx.show_skill(unit, "RAMPAGE " + str(stacks), Color.DARK_ORANGE)
	else:
		stacks = 1 # Reset po pohybu
		Fx.show_skill(unit, "Rampage Reset", Color.GRAY)
	# Uložíme nové hodnoty do lepíků
	unit.set_meta("rampage_last_pos", current_pos)
	unit.set_meta("rampage_stacks", stacks)
	# --- 4. BEZPEČNÝ VÝPOČET COOLDOWNU ---
	# Spočítáme bonus: 5% za stack, max 50% (0.50)
	var cd_sleva = stacks * 0.05 
	# Aplikujeme slevu na ten PŮVODNÍ ZAPAMATOVANÝ ZÁKLAD, ne na ten aktuální!
	# Tím pádem se to nikdy nepropadne do nekonečna.
	unit.CD = base_cd * (1.0 - cd_sleva)

func Duel_Mode(unit: Node):
	var center_node = unit.get_node_or_null("CollisionShape2D")
	if center_node == null:
		center_node = unit
	# Vytvoření instance radaru
	var duel_mode_radar = DUEL_MODE_RANGE.instantiate()
	duel_mode_radar.name = "DuelMode"
	# PROPOJENÍ: Řekneme radaru, kdo je jeho "páníček"
	duel_mode_radar.moje_jednotka = unit 
	# Nalepíme radar na jednotku
	center_node.add_child(duel_mode_radar)
	unit.add_to_group("Duel_Mode")

func Focus_Shot(unit: Node):
	unit.add_to_group("Focus_Shot")

func vypocitej_focus_shot(unit: Node, zakladni_dmg: float) -> float:
	var nyni = Time.get_ticks_msec() # Aktuální čas v ms
	
	# 1. Přečteme, kdy se naposledy útočilo (pokud nikdy, dáme 0)
	var posledni_utok = unit.get_meta("focus_last_attack_time", 0)
	
	# 2. Rozdíl v čase (5 vteřin = 5000 ms)
	var rozdil = nyni - posledni_utok
	var vysledna_dmg = zakladni_dmg
	
	if rozdil >= 8000:
		# Uplynulo dost času! Bonus +30%
		vysledna_dmg = zakladni_dmg * 1.3
		Fx.show_skill(unit, "Focus Shot", Color.ORANGE_RED)
	
	# 3. Aktualizujeme lepík na aktuální čas (každý útok resetuje časovač)
	unit.set_meta("focus_last_attack_time", nyni)
	
	return vysledna_dmg
