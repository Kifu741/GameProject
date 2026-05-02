extends Node2D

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

@onready var LVL = Global.get_level(stats.name)
@onready var HP0 = stats.HP * (1 + (Global.postavy[stats.name] - 1) * 0.1)
@onready var HP = HP0
@onready var DMG = stats.Dmg * (1 + (Global.postavy[stats.name] - 1) * 0.1)
@onready var SPEED = stats.speed
@onready var CD = stats.CD # SJEDNOCENO: AttackSpeed přejmenováno na CD
@onready var Buff_chance = stats.BuffChance

@onready var debuff_duration : int = 0
@onready var SlowEffect : float = 1
@onready var WeakEffect : float = 1
@onready var BurnEffect : float = 0
@onready var Stuned = false
@onready var Slowed = false
@onready var animation_speed : float = 1
@onready var buffcontainer = $BuffSlot
@onready var health_bar: Control = $HP_Bar
@onready var current_animation : AnimatedSprite2D = $WalkAnimation
@onready var is_attacking: bool = false
@onready var idle = true
@onready var dead = false
@onready var rarity: String = "table1" 

@onready var actual_animation_frame: int = 0
@onready var unStuned = false

# --- NOVÉ STATY Z KNIGHTA / SKILLTREE ---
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
@onready var skill_bar_max = stats.skill_bar_max 
@onready var skill_bar_start_count = stats.skill_bar_start_count
@onready var spell_shield_count = stats.spell_shield_count

# --- SPECIFIKA SWORDSMANA ---
var attack_count: int = 0 # Začátek počítání special
@onready var on_evolve_dmg: float = 1
@onready var special_dmg: float = 1

# --- SYSTÉMOVÁ POLE PRO COMBAT MANAGER A SKILLTREE ---
var attack_effects: Array[StatusEffect] = [] 
var on_attack_effects: Array[Callable] = []    
var damage_taken_modifiers: Array[Callable] = []
var on_hit_reactions_modifiers: Array[Callable] = []


func set_stats(value: UnitStats) -> void: 
	stats = value 
	if value == null:
		return
	if not is_node_ready():
		await ready

@warning_ignore("unused_signal")
func _ready() -> void:
	var unique_material := material.duplicate()
	$".".material = unique_material
	apply_item_bonuses()
	range_set_up(range) # PŘIDÁNO
	health_bar.max_hp = HP0
	health_bar.current_hp = HP0
	SkillTreeGl.skill_tree_prock_on_spawn(self)
	$HP_Bar/Skill_Bar.set_max_charges(skill_bar_max) #pecka
	for i in range(skill_bar_start_count):
		$HP_Bar/Skill_Bar.add_charge()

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
			position.x += delta * SPEED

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
		if $HP_Bar/Skill_Bar.current_charges >= skill_bar_max and Global.evolved_icon[stats.name] == true:
			await on_evolve()
		# 2. Pokud není plno, hodíme si kostkou na multi-hit (např. 25% šance = 0.25)
		elif randf() <= 0.25: 
			await multi_hit()
		# 3. Když nepadne šance na multi-hit, udělá obyčejný útok
		else:
			await attack_sequence()

# --- STANDARTNÍ ÚTOK (Nový systém) ---
func attack_sequence(): 
	idle = false
	is_attacking = true
	change_to_attack_animation()
	attack_animation.play("utok1")
	await attack_animation.animation_finished
	attack_animation.play("utok2")
	
	if dead == false:
		var result = SkillTreeGl.request_attack_to_Combat_Manager(self, target, DMG, attack_effects)
		process_attack_results(result)
		$HP_Bar/Skill_Bar.add_charge()
		attack_count += 1
		
	await attack_animation.animation_finished
	$AttackCD.start(CD)
	idle = true
	is_attacking = false

# --- MULTI HIT (Nový systém) ---
func multi_hit(): 
	idle = false
	is_attacking = true
	change_to_special_animation()
	special_animation.play("utok1")
	await special_animation.animation_finished
	
	special_animation.play("utok2")
	if dead == false:
		var result1 = SkillTreeGl.request_attack_to_Combat_Manager(self, target, DMG * special_dmg, attack_effects)
		process_attack_results(result1)
		$HP_Bar/Skill_Bar.add_charge() 
		attack_count += 1
	await special_animation.animation_finished
	
	special_animation.play("utok3")
	if dead == false:
		var result2 = SkillTreeGl.request_attack_to_Combat_Manager(self, target, DMG * special_dmg, attack_effects)
		process_attack_results(result2)
		$HP_Bar/Skill_Bar.add_charge() 
		attack_count += 1
	await special_animation.animation_finished
	
	special_animation.play("utok4")
	if dead == false:
		var result3 = SkillTreeGl.request_attack_to_Combat_Manager(self, target, DMG * special_dmg, attack_effects)
		process_attack_results(result3)
		$HP_Bar/Skill_Bar.add_charge() 
		attack_count += 1
	await special_animation.animation_finished
	
	$AttackCD.start(CD)
	idle = true
	is_attacking = false

# --- EVOLVED MULTI HIT (Nový systém - 7 útoků!) ---
func on_evolve(): 
	idle = false
	is_attacking = true
	change_to_on_evolve_animation()
	on_evolve_animation.play("utok1")
	await on_evolve_animation.animation_finished
	
	# Pomocná proměnná pro snížené poškození za každý hit
	var partial_dmg = (DMG * on_evolve_dmg) / 2.0
	
	on_evolve_animation.play("utok2")
	if dead == false: process_attack_results(SkillTreeGl.request_attack_to_Combat_Manager(self, target, partial_dmg, attack_effects))
	await on_evolve_animation.animation_finished
	
	on_evolve_animation.play("utok3")
	if dead == false: process_attack_results(SkillTreeGl.request_attack_to_Combat_Manager(self, target, partial_dmg, attack_effects))
	await on_evolve_animation.animation_finished
	
	on_evolve_animation.play("utok4")
	if dead == false: process_attack_results(SkillTreeGl.request_attack_to_Combat_Manager(self, target, partial_dmg, attack_effects))
	await on_evolve_animation.animation_finished
	
	on_evolve_animation.play("utok5")
	if dead == false: process_attack_results(SkillTreeGl.request_attack_to_Combat_Manager(self, target, partial_dmg, attack_effects))
	await on_evolve_animation.animation_finished
	
	on_evolve_animation.play("utok6")
	if dead == false: process_attack_results(SkillTreeGl.request_attack_to_Combat_Manager(self, target, partial_dmg, attack_effects))
	await on_evolve_animation.animation_finished
	
	on_evolve_animation.play("utok7")
	if dead == false: process_attack_results(SkillTreeGl.request_attack_to_Combat_Manager(self, target, partial_dmg, attack_effects))
	await on_evolve_animation.animation_finished
	
	on_evolve_animation.play("utok8")
	if dead == false:
		process_attack_results(SkillTreeGl.request_attack_to_Combat_Manager(self, target, partial_dmg, attack_effects))
		$HP_Bar/Skill_Bar.use_skill()
	await on_evolve_animation.animation_finished
	
	$AttackCD.start(CD)
	idle = true
	is_attacking = false

func process_attack_results(result: Dictionary):
	if result.hit_count == 0:
		return
	for effect in on_attack_effects:
		effect.call(result, self)

# --- NOVÝ PŘÍJEM POŠKOZENÍ (BEZ BLOKU) ---
func take_hit(damage: float, attacker: Node) -> float:
	if dead: return 0.0
	
	# 1. DODGE LOGIKA (Swordsman nemá blok, o to víc může spoléhat na úhyb)
	if stats.dodge_chance > 0 and randf() < stats.dodge_chance:
		Fx.show_dodge(self)
		return 0.0

	# 2. VÝPOČET POŠKOZENÍ A APLIKACE MODIFIKÁTORŮ
	var actual_damage = damage
	for modifier in damage_taken_modifiers:
		actual_damage = modifier.call(actual_damage, attacker, self)
		
	if actual_damage < 0: actual_damage = 0 
	
	# 3. APLIKACE DO HP
	play_hit_flash()
	SkillTreeGl.skill_tree_prock_on_take_hit(self)
	HP -= actual_damage
	
	# 4. REAKCE NA ZÁSAH
	for reaction in on_hit_reactions_modifiers:
		reaction.call(actual_damage, attacker, self)

	# 5. SMRT NEBO UPDATE UI
	if HP <= 0:
		dead = true
		change_to_death_animation()
		SkillTreeGl.skill_tree_prock_on_death(self)
		$HP_Bar.visible = false
	else:
		health_bar.set_hp(HP, HP0)
	
	return actual_damage

# --- PŘIDÁNA CHYBĚJÍCÍ FUNKCE PRO NASTAVENÍ DOSAHU ---
func range_set_up(new_range: float):
	var checked_range = additional_for_range(new_range)
	var col_shape_node = $dmg_areax/CollisionShape2D2
	var shape = col_shape_node.shape
	
	if shape is RectangleShape2D:
		if col_shape_node.shape.resource_local_to_scene == false:
			col_shape_node.shape = shape.duplicate()
			shape = col_shape_node.shape 
			col_shape_node.shape.resource_local_to_scene = true
		shape.size.x = abs(checked_range)
		col_shape_node.position.x = checked_range / 2
	else:
		print("RANGE NENÍ RECTANGLESHAPE2D, z: ", stats.name)
	
func additional_for_range(new_range: float) -> float:
	if self.is_in_group("Ally"):
		return abs(new_range) * (-1)
	if self.is_in_group("Enemy"):
		return abs(new_range)
	return new_range * 99

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		name_list.append(body)
		target.append(body)

func _on_dmg_areax_body_exited(body: Node2D) -> void:
	name_list.erase(body)
	target.erase(body)

func _on_timer_timeout() -> void: 
	rdy_to_attack = true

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
	tween.tween_property(mat, "shader_parameter/flash_amount", 0.45, 0.05) 
	tween.chain()
	tween.tween_property(mat, "shader_parameter/flash_amount", 0.0, 0.1)
	
func apply_item_bonuses():
	var bonuses = ItemManager.get_item_bonus_for(stats.name)
	HP0 = (bonuses.get("HP", 0) + 100)/100.0 * HP0
	DMG = (bonuses.get("DMG", 0) + 100)/100.0 * DMG
	SPEED = (bonuses.get("SPD", 0) + 100)/100.0 * SPEED
	CD = (100 - bonuses.get("CD", 0))/100.0 * CD
	Buff_chance = (bonuses.get("BCH", 0) + 100)/100.0 * Buff_chance
	print("z ", stats.name," dole bonusy aktivovany", bonuses)
	print(HP0," HP ",DMG," DMG ",SPEED," SPEED ",CD," CD ",Buff_chance," buffchance")
