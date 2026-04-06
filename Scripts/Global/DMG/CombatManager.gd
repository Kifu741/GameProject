extends Node
# V CombatManager.gd

# Tabulka slabostí a odolností. 
# Klíč 1 = Frakce obránce (kdo dostává ránu)
# Klíč 2 = Frakce útočníka (kdo dává ránu) a hodnota násobitele

const FACTION_MATCHUPS: Dictionary = {
	"Skeletons": {
		"Divine": 1.2,  # Skeleton dostane o 20 % víc dmg od Divine
		#"Blunt": 1.5,   # Od palcátů dostane o 50 % víc
		#"Poison": 0.0   # Je imunní vůči jedu (dmg * 0)
	},
	"Orc": {
		"Elf": 1.2,     # Orkové dostávají víc od Elfů
		"Beast": 0.8    # Zvířata jim dávají o 20 % menší dmg
	}
	# Sem si přidáš všechny své rasy a jejich vztahy!
}

# Změna: Funkce nyní vrací Dictionary (slovník s výsledky)
func request_attack(attacker: Node, targets: Array, damage_amount: float, effects: Array = []) -> Dictionary:
	
	# 1. PŘÍPRAVA VÝSLEDKU (Abychom měli co vrátit, i když nikoho netrefíme)
	var combat_result = {
		"total_damage": 0.0,   # Kolik dmg jsme celkem rozdali
		"hit_count": 0,        # Kolik cílů jsme trefili
		"killed_targets": []   # Seznam zabitých nepřátel
	}
	if targets.is_empty():
		return combat_result # Vracíme prázdný výsledek

	if typeof(targets) != TYPE_ARRAY:
		targets = [targets]
		
	var limit = 1 
	if attacker.get("stats") and "max_targets" in attacker.stats:
		limit = attacker.stats.max_targets
	
	if targets.size() > limit: 
		targets.sort_custom(func(a, b):
			var dist_a = a.global_position.distance_squared_to(attacker.global_position)
			var dist_b = b.global_position.distance_squared_to(attacker.global_position)
			print(dist_a, " = a, ",dist_b," = b")
			return dist_a < dist_b
		)
		targets = targets.slice(0, limit)
		
	for target in targets:
		apply_global_knockback(attacker,target,attacker.knockback_power,0.25)


	# --- CRIT LOGIKA ZAČÁTEK ---
	var final_damage = damage_amount
	var is_crit = false
	if attacker.get("stats"):
		if randf() < attacker.stats.crit_chance:
			is_crit = true
			final_damage *= attacker.stats.crit_multiplier
	# --- CRIT LOGIKA KONEC ---

	for target in targets: 
		if is_instance_valid(target) and target.dead == false:
			# --- FRAKCE LOGIKA ZAČÁTEK ---
			var current_target_damage = final_damage
			var faction_mult = get_faction_multiplier(attacker, target)
			current_target_damage *= faction_mult
			# --- FRAKCE LOGIKA KONEC ---
			
			# --- SKILL TREE LOGIKA ZAČÁTEK---
			if attacker.is_in_group("Burning_Focus") and target in BuffManager.Burning:
				current_target_damage *= 1.20
			if attacker.is_in_group("Freezing_Focus") and target in BuffManager.Slowed:
				current_target_damage *= 1.20
			if attacker.is_in_group("Suffering_Feeds_Me"):
				current_target_damage *= (1 + 0.2*BuffManager.get_debuff_count(target))
			if attacker.is_in_group("Curse_Of_Shattering"):
				if not target.damage_taken_modifiers.has(Modifiers.vulnerability_III_math):
					target.damage_taken_modifiers.append(Modifiers.vulnerability_III_math)
					Fx.show_skill(target,"Curse Of Shattering",SkillTreeGl.armor_debuff_modifiers)
			if attacker.is_in_group("Plague_Cloud"):
				SkillTreeGl.spawn_damage_zone(target.global_position,attacker.DMG/10,5,attacker)
			# --- SKILL TREE LOGIKA KONEC---
			
			#Imunita z BuffManageru
			if target in BuffManager.Immunity:
				current_target_damage *= 0
				if randf() < 0.001:
					Fx._spawn_text(target, "Gwen Is Immune!", Color.GOLDENROD, 1.0)
				else:
					Fx._spawn_text(target, "IMMUNITY!", Color.GOLDENROD, 1.0)
			# 2. ZÍSKÁNÍ SKUTEČNÉHO DMG Voláme take_hit a uložíme si, kolik to reálně ubralo
			var dealt_amount = 0.0
			if target.has_method("take_hit"):
				dealt_amount = target.take_hit(current_target_damage, attacker)
			
			# 3. ZAPISOVÁNÍ DO VÝSLEDKU
			combat_result["total_damage"] += dealt_amount
			combat_result["hit_count"] += 1
			
			# --- LIFESTEAL LOGIKA ZAČÁTEK ---
			# Zkontrolujeme, zda útočník přežil svůj vlastní útok (např. neumřel na trny/reflect)
			if is_instance_valid(attacker) and not attacker.get("dead"):
				# Zkontrolujeme, zda má útočník 'stats' a v nich 'lifesteal'
				if "life_steal" in attacker:
					var lsteal_amount = attacker.life_steal / 100
					# Pokud má lifesteal větší než 0 a reálně dal nějaký damage
					if lsteal_amount > 0.0 and dealt_amount > 0.0:
						var healed_hp = dealt_amount * lsteal_amount
						print("AAC")
						# Voláme tvoji existující heal funkci z BuffManageru!
						BuffManager.heal(attacker, int(healed_hp)) # int() to zaokrouhlí na celá čísla, pokud to heal vyžaduje
			# Pokud cíl zemřel, přidáme ho na seznam "trofejí"
			if target.dead: 
				combat_result["killed_targets"].append(target)
			
			# Vizualizace (použijeme reálné dmg 'dealt_amount')
			# Poznámka: Fx skript by měl přijímat 3. parametr is_crit
			if Fx.has_method("show_damage") and dealt_amount != 0.0 :
				Fx.show_damage(target, dealt_amount, is_crit)
			
			# 2. Aplikujeme efekty
			if dealt_amount != 0.0 :
				apply_effects(target, effects, attacker)
			
	# 4. ODEVZDÁNÍ VÝSLEDKU ÚTOČNÍKOVI
	#print(combat_result," COMBAT RESULT")
	return combat_result #toto vrací údaje

func apply_effects(target: Node, effects: Array, attacker: Node):
	for effect in effects:
		if randf() <= effect.chance:
			match effect.type:
				"slow":
		# Zkontrolujeme, zda má cíl 'stats', zda 'stats' nejsou prázdné a zda v nich je 'speed'
					if "stats" in target and target.stats != null and "speed" in target.stats:
						BuffManager.apply_slow(target, target.stats.speed, effect.power, effect.duration, 1.0)
				"burn":
					if "stats" in target and target.stats != null and "HP" in target.stats:
						BuffManager.apply_burn(target, target.stats.HP, effect.power, effect.duration, 1.0)
				"stun":
		# U stunu nepotřebujeme staty, stačí nám ověřit, že samotný target pořád platí a existuje
					if is_instance_valid(target):
						BuffManager.apply_stun(target, effect.duration, 1.0)
				"weak":
					if "stats" in target and target.stats != null and "Dmg" in target.stats:
						BuffManager.apply_weak(target, target.stats.Dmg, effect.power, effect.duration, 1.0)
						print("✅ Aplikován efekt: ", effect.type, " na ", effect.duration, "s")

func get_faction_multiplier(attacker: Node, target: Node) -> float:
	var final_multiplier: float = 1.0
	
	# Získáme všechny skupiny (Groups), ve kterých jednotky jsou
	var target_groups = target.get_groups()
	var attacker_groups = attacker.get_groups()
	
	# Projdeme všechny skupiny cíle (např. je to "Skeleton" a "Armored")
	for t_group in target_groups:
		if FACTION_MATCHUPS.has(t_group):
			# Projdeme všechny skupiny útočníka (např. je to "Divine" a "Hero")
			for a_group in attacker_groups:
				if FACTION_MATCHUPS[t_group].has(a_group):
					# Našli jsme shodu! Vynásobíme výsledek.
					final_multiplier *= FACTION_MATCHUPS[t_group][a_group]
					
					# Volitelné: Print pro kontrolu, že to funguje
					print("⚔️ Frakční bonus! ", a_group, " útočí na ", t_group, " s násobitelem ", FACTION_MATCHUPS[t_group][a_group])
	return final_multiplier

func apply_global_knockback(attacker: Node2D, target: Node2D, base_force: float, duration: float = 0.2):
	# 1. Kontrola, jestli cíl existuje a není to třeba už mrtvola
	if not is_instance_valid(target) or target.get("dead") == true:
		return
		
	# 2. Zjištění směru (od útočníka k cíli)
	var direction = (target.global_position - attacker.global_position).normalized()
	
	# 3. Zjištění váhy cíle a výpočet násobitele
	var multiplier: float = 1.0
	var weight = ""
	# Pokud cíl nemá proměnnou weight_class, bere se automaticky "immovable"
# Zeptáme se, jestli má jednotka v sobě PROMĚNNOU "weight_class"
	if "weight_class" in target:
		weight = target.weight_class
	else:
		weight = "immovable"
		print("Z Combat Manageru dostal: ", target.name, " immovable status, protoze ho neměl")
	match weight:
		"light":
			multiplier = 1.5   # Lehká jednotka odletí o 50 % dál
		"medium":
			multiplier = 1.0   # Střední odletí normálně
		"heavy":
			multiplier = 0.4   # Těžká se posune jen kousek (40 %)
		"immovable":
			multiplier = 0.0   # Bossové nebo budovy se nehnou vůbec
			
	# 4. Výpočet finální síly
	var final_force = base_force * multiplier
	
	# Pokud je síla 0 (např. boss), rovnou končíme
	if final_force <= 0:
		return
	var target_pos = target.global_position + (direction * final_force)
	
	# 5. Provedení pohybu pomocí Tweenu
	# DŮLEŽITÉ: Používáme target.create_tween(), aby se pohyb bezpečně 
	# zrušil, pokud by cíl během letu zemřel.
	var tween = target.create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(target, "global_position", target_pos, duration)
	
	print("🌪️ Knockback aplikován na ", target.name, " silou ", final_force)
