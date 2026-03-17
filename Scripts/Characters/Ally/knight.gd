extends Node2D

@onready var LVL = Global.get_level(stats.name) #Archer
@export var stats: UnitStats : set = set_stats
@onready var collision_shape_2d: CollisionShape2D = $dmg_areax/CollisionShape2D2
@onready var collision_shape_dmg_area: CollisionShape2D = $dmg_areax/CollisionShape2D2
@onready var name_list: Array = []
@onready var rdy_to_attack = true
@onready var target: Array = []
@onready var walk_animation: AnimatedSprite2D = $WalkAnimation
@onready var attack_animation: AnimatedSprite2D = $AttackAnimation
@onready var death_animation: AnimatedSprite2D = $DeathAnimation
@onready var idle_animation: AnimatedSprite2D = $IdleAnimation
@onready var special_animation: AnimatedSprite2D = $SpecialAnimation
@onready var on_evolve_animation: AnimatedSprite2D = $OnEvolveAnimation
@onready var HP0 = stats.HP * (1 + (Global.postavy[stats.name] - 1) * 0.1)
@onready var HP = HP0
@onready var DMG = stats.Dmg * (1 + (Global.postavy[stats.name] - 1) * 0.1)
@onready var SPEED = stats.speed
@onready var CD = stats.CD
@onready var Buff_chance = stats.BuffChance
@onready var debuff_duration : int = 0
@onready var SlowEffect : float = 1
@onready var WeakEffect : float = 1
@onready var BurnEffect : float = 0
@onready var Stuned = false
@onready var Slowed = false
@onready var animation_speed : float = 1
@onready var buffcontainer = $BuffSlot
@onready var enemy_buff_chance : float = 1
@onready var health_bar: Control = $HP_Bar
@onready var current_animation : AnimatedSprite2D = $WalkAnimation
@onready var is_attacking: bool = false
@onready var idle = true
@onready var dead = false
@onready var rarity: String = "table1" 
@export var block_chance: int = 20
@onready var real_block_chance = 0
@onready var can_block = true
var remaining_time: float = 0
var attack_count: int = 0
@onready var actual_animation_frame: int = 0
@onready var unStuned = false
@onready var max_targets: int = stats.max_targets
@onready var crit_chance: float = stats.crit_chance
@onready var crit_multiplier: float = stats.crit_multiplier
@onready var dodge_chance: float = stats.dodge_chance
@onready var range = stats.range
@onready var life_steal = stats.life_steal
@onready var on_evolve_dmg_mult = stats.on_evolve_dmg_mult
@onready var special_dmg_mult = stats.special_dmg_mult
@onready var knockback_power = stats.knockback_power
@onready var weight_class = stats.weight_class
@onready var debuff_duration_mult = stats.debuff_duration_mult
@onready var buff_duration_mult = stats.buff_duration_mult
var attack_effects: Array[StatusEffect] = [] #nové??
# 2. ÚTOK (NOVÉ) - "Když já trefím někoho"
var on_attack_effects: Array[Callable] = []    # Lifesteal, Chain Reaction...??
# Seznam funkcí, které mění damage PŘED odečtením životů (např. Stone Skin, Armor Buff)
var damage_taken_modifiers: Array[Callable] = []
# Seznam funkcí, které reagují PO zásahu (např. Thorns, Rage gain)
var on_hit_reactions_modifiers: Array[Callable] = []

func set_stats(value: UnitStats) -> void: #nastavi staty
	stats = value 
	if value == null:
		return
	if not is_node_ready():
		await ready
@warning_ignore("unused_signal")

func _ready() -> void:
	apply_item_bonuses()
	range_set_up(range)
	SkillTreeGl.skill_tree_prock_on_spawn(self)
	
	#attack_effects.append(StatusEffect.new("slow", 2.0, 0.3, 1.0,"")) #nové
	real_block_chance = block_chance / 100.0
	var unique_material := material.duplicate()
	$".".material = unique_material
	health_bar.max_hp = HP0
	health_bar.current_hp = HP0
	Global.connect("damage_to_ally", Callable(self, "_on_damage_dealt"))
	print("Stat check I z: ",stats.name,". ", HP0," HP0 ", HP, " HP ",DMG," DMG ",SPEED," SPEED ",CD," CD ",)
	print("Stat check II z: ",stats.name,". ",max_targets," max_targets ",crit_chance," crit_chance ",crit_multiplier," mult_crit ",dodge_chance," dodge_chance")
	print("Stat check III z: ",stats.name,". ",range," range ",life_steal," life_steal ",on_evolve_dmg_mult," on_evolve_dmg_mult ",special_dmg_mult," special_dmg_mult")
func _process(delta: float) -> void:
	current_animation.material = material
	walk_animation.speed_scale = animation_speed
	attack_animation.speed_scale = animation_speed
	idle_animation.speed_scale = animation_speed
	if Global.gamemode == 0:
		if name_list.size() != 0:
			if idle and not is_attacking and not dead:
				change_to_idle_animation()
				idle_animation.play()
		elif Stuned == false and idle == true and not dead:
			position.x += delta * SPEED #pohyb

	if name_list.size() == 0 and idle == true and not dead:
		change_to_walk_animation()
		
	if Stuned == true :
		unStuned = true
		actual_animation_frame = current_animation.frame
		current_animation.stop()
	elif unStuned == true:
		unStuned = false
		current_animation.frame = actual_animation_frame
		current_animation.play()
	
	if name_list.size() > 0 and rdy_to_attack and not Stuned and not is_attacking and not dead:
		rdy_to_attack = false
		if attack_count % 3 == 0 and Global.evolved_icon[stats.name] == true: #tady nastavit jak často má silně zautočit,teď 1 za 3 utoky
			await  on_evolve()
		else:
			await attack_sequence()

func attack_sequence(): #prikaz utok
	can_block = false
	idle = false
	is_attacking = true
	change_to_attack_animation()
	attack_animation.play("utok1")
	await attack_animation.animation_finished
	attack_animation.play("utok2")
	if dead == false:
		var result = SkillTreeGl.request_attack_to_Combat_Manager(self, target, DMG, attack_effects) #zaútočí + získá z toho útoku info (kolik dmg, kolik unit dostalo hit, jestli nekdo umrel...)
		process_attack_results(result) #do SK i, to nad tim pr
	await attack_animation.animation_finished
	$AttackCD.start(CD)
	idle = true
	is_attacking = false
	can_block = true
	attack_count += 1
	
func range_set_up(new_range: float):
	# Získáme hodnotu (např. 100 pro enemy, -100 pro ally)
	var checked_range = additional_for_range(new_range)
	
	var col_shape_node = $dmg_areax/CollisionShape2D2
	var shape = col_shape_node.shape
	
	if shape is RectangleShape2D:
		if col_shape_node.shape.resource_local_to_scene == false:
			col_shape_node.shape = shape.duplicate()
			shape = col_shape_node.shape # Aktualizujeme proměnnou na nový unikátní shape
			col_shape_node.shape.resource_local_to_scene = true
		shape.size.x = abs(checked_range)
		col_shape_node.position.x = checked_range / 2
		
		print("Range nastaven. Size: ", shape.size.x, " Pos: ", col_shape_node.position.x)
		
	else:
		print("RANGE NENÍ RECTANGLESHAPE2D, z: ", stats.name)
	
func additional_for_range(new_range: float) -> float:
	if self.is_in_group("Ally"):
		return abs(new_range) * (-1)
	if self.is_in_group("Enemy"):
		return abs(new_range)
	else:
		print(stats.name," z jeho kodu: Není ani v Ally ani v Enemy, nefunguje mu range")
	return new_range * 99
# Tuto funkci zavoláš hned po CombatManager.request_attack()
func process_attack_results(result: Dictionary):
	# result obsahuje: { "total_damage": float, "hit_count": int, "killed_targets": Array }
	# Pokud jsme nikoho netrefili, efekty nespouštíme (nebo podle potřeby)
	if result.hit_count == 0:
		return
	if result.killed_targets.size() > 0:
		SkillTreeGl.skill_tree_prock_on_kill(self)

	# Projdeme všechny aktivní útočné skilly (Lifesteal, atd.)
	for effect in on_attack_effects:
		# Předáme jim výsledek a sebe (jako útočníka)
		effect.call(result, self)
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		name_list.append(body)
		target.append(body)

func _on_damage_dealt(damage: int, target_name: Array, attacker: CharacterBody2D) -> void: #dostane hit
	if self in target_name and dead == false:
		if block_attack() == true:
			idle = false
			change_to_special_animation()
			special_animation.play()
			print("zablokovano", damage)
			await special_animation.animation_finished
			change_to_walk_animation()
			resume_timer()
			can_block = true
			idle = true
		else:
			var actual_damage: int = damage
	# Tady projedeme všechny funkce ze Skill Tree (např. "Snížit dmg o 20%")
			for modifier in damage_taken_modifiers:
# Zavoláme cizí funkci a předáme jí (dmg, utocnika, obet)
				actual_damage = modifier.call(actual_damage, attacker, self)
	# Pojistka (Armor mohl snížit dmg pod 0)
			if actual_damage < 0: actual_damage = 0 
			play_hit_flash()
			HP -= damage
			if HP <= 0:
				HP = 0
				dead = true
				$HP_Bar.visible = false
				SkillTreeGl.skill_tree_prock_on_death(self)
				change_to_death_animation()
			else:
				health_bar.set_hp(HP,HP0)
				SkillTreeGl.skill_tree_prock_on_take_hit(self)
				for reaction in on_hit_reactions_modifiers:
					reaction.call(damage, attacker, self)

		
		if attacker.is_in_group("1s"):
			debuff_duration = 1
		if attacker.is_in_group("2s"):
			debuff_duration = 2
		if attacker.is_in_group("4s"):
			debuff_duration = 4
		if attacker.is_in_group("8s"):
			debuff_duration = 8
		if attacker.is_in_group("BuffTier I"):
			SlowEffect = BuffManager.slow_effect["I"]
			WeakEffect = BuffManager.weak_effect["I"]
			BurnEffect = BuffManager.burn_effect["I"]
		if attacker.is_in_group("BuffTier II"):
			SlowEffect = BuffManager.slow_effect["II"]
			WeakEffect = BuffManager.weak_effect["II"]
			BurnEffect = BuffManager.burn_effect["II"]
		if attacker.is_in_group("BuffTier III"):
			SlowEffect = BuffManager.slow_effect["III"]
			WeakEffect = BuffManager.weak_effect["III"]
			BurnEffect = BuffManager.burn_effect["III"]
		#EFEKTY
		enemy_buff_chance = attacker.Buff_chance
		print(attacker.stats.BuffChance)
		if attacker.is_in_group("slow"):
			BuffManager.apply_slow(self,stats.speed,SlowEffect,debuff_duration,enemy_buff_chance)
		if attacker.is_in_group("weak"):
			BuffManager.apply_weak(self,stats.Dmg,WeakEffect,debuff_duration,enemy_buff_chance)
		if attacker.is_in_group("burn"):
			BuffManager.apply_burn(self,stats.HP,BurnEffect,debuff_duration,enemy_buff_chance)
		if is_instance_valid(attacker) and attacker.is_in_group("stun"):
			BuffManager.apply_stun(self,debuff_duration,enemy_buff_chance)

func _on_timer_timeout() -> void: #attack je znovu rdy
	rdy_to_attack = true
	
func _on_dmg_areax_body_exited(body: Node2D) -> void:
	name_list.erase(body)
	target.erase(body)

func _on_attack_cd_timeout() -> void:
	rdy_to_attack = true
	
func change_to_idle_animation() : 
	special_animation.visible = false
	on_evolve_animation.visible = false
	attack_animation.visible = false
	walk_animation.visible = false
	idle_animation.visible = true
	current_animation = $IdleAnimation

func change_to_attack_animation() : 
	special_animation.visible = false
	on_evolve_animation.visible = false
	attack_animation.visible = true
	walk_animation.visible = false
	idle_animation.visible = false
	current_animation = $AttackAnimation
	
func change_to_walk_animation():
	special_animation.visible = false
	on_evolve_animation.visible = false
	attack_animation.visible = false
	walk_animation.visible = true
	idle_animation.visible = false
	current_animation = $WalkAnimation
	
func change_to_special_animation():
	print("blokuju")
	on_evolve_animation.visible = false
	attack_animation.visible = false
	walk_animation.visible = false
	idle_animation.visible = false
	special_animation.visible = true
	current_animation = $SpecialAnimation

func change_to_on_evolve_animation():
	attack_animation.visible = false
	walk_animation.visible = false
	idle_animation.visible = false
	special_animation.visible = false
	on_evolve_animation.visible = true
	current_animation = $OnEvolveAnimation

func change_to_death_animation():
	special_animation.visible = false
	on_evolve_animation.visible = false
	buffcontainer.visible = false
	walk_animation.visible = false
	attack_animation.visible = false
	idle_animation.visible = false
	current_animation = $DeathAnimation
	attack_animation.stop()
	death_animation.visible = true
	death_animation.play()
	await death_animation.animation_finished
	queue_free()
	
func play_hit_flash():
	var mat := current_animation.material as ShaderMaterial
	var tween := get_tree().create_tween()
	# První animace - rychlý záblesk.
	# Není zde žádné zpoždění.
	tween.tween_property(mat, "shader_parameter/flash_amount", 0.45, 0.05)
	# Nyní použijeme `chain()` pro oddělení animací.
	tween.chain()
	# Druhá animace, která vrátí flash_amount na 0.
	# Aplikujeme zpoždění pomocí metody `set_delay` PŘÍMO na této animaci.
	tween.tween_property(mat, "shader_parameter/flash_amount", 0.0, 0.1)#.set_delay(0.05)

func apply_item_bonuses():
	var bonuses = ItemManager.get_item_bonus_for(stats.name)
	HP0 = (bonuses.get("HP", 0) + 100)/100.0 * HP0
	DMG = (bonuses.get("DMG", 0) + 100)/100.0 * DMG
	SPEED = (bonuses.get("SPD", 0) + 100)/100.0 * SPEED
	CD = (100 - bonuses.get("CD", 0))/100.0 * CD
	Buff_chance = (bonuses.get("BCH", 0) + 100)/100.0 * Buff_chance
	print("z ", stats.name," dole bonusy aktivovany", bonuses)
	print(HP0," HP ",DMG," DMG ",SPEED," SPEED ",CD," CD ",Buff_chance," buffchance")

func block_attack():
	if randf() < real_block_chance and can_block == true:
		can_block = false
		pause_timer()
		return true
	else:
		return false

func pause_timer():
	remaining_time = $AttackCD.time_left
	$AttackCD.stop()
	
func resume_timer():
	if remaining_time > 0:
		$AttackCD.start(remaining_time)
		
func on_evolve() -> void: #POWER ATTACK
	var base_evolve_dmg_mult = 1.5
	add_to_group("2s")
	add_to_group("BuffTier II")
	add_to_group("burn")
	var basic_Buff_chance = Buff_chance 
	Buff_chance = 1
	can_block = false
	idle = false
	is_attacking = true
	change_to_on_evolve_animation()
	on_evolve_animation.play("utok1")
	await on_evolve_animation.animation_finished
	on_evolve_animation.play("utok2")
	if dead == false:
		Global.emit_signal("damage_to_enemy", DMG*on_evolve_dmg_mult*base_evolve_dmg_mult, target, self) #taky dám kolikrát chci aby byl silnější, teď 3x
	await on_evolve_animation.animation_finished
	$AttackCD.start(CD)
	idle = true
	is_attacking = false
	can_block = true
	Buff_chance = basic_Buff_chance
	remove_from_group("2s")
	remove_from_group("BuffTier II")
	remove_from_group("burn")
	attack_count += 1
