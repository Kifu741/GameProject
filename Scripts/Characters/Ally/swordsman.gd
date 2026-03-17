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
@onready var HP0 = stats.HP * (1 + (Global.postavy[stats.name] - 1) * 0.1)
@onready var HP = HP0
@onready var DMG = stats.Dmg * (1 + (Global.postavy[stats.name] - 1) * 0.1)
@onready var SPEED = stats.speed
@onready var AttackSpeed = stats.CD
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
@onready var actual_animation_frame: int = 0
@onready var unStuned = false
var attack_count: int = 0 #začátek počítání special
@onready var on_evolve_dmg: float = 1
@onready var special_dmg: float = 1

func set_stats(value: UnitStats) -> void: #nastavi staty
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
	health_bar.max_hp = HP0
	health_bar.current_hp = HP0
	Global.connect("damage_to_ally", Callable(self, "_on_damage_dealt"))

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
		if attack_count >= 2: #tady nastavit jak často má silně zautočit 3 utok special, 4 evolve
			if attack_count == 3:
				await evolved_multi_hit()
				attack_count = 0

			if attack_count == 2:
				await  multi_hit()
				if Global.evolved_icon[stats.name] == false:
					attack_count = 0
				else:
					attack_count += 1
		else:
			await attack_sequence()
			attack_count += 1
			

func attack_sequence(): #prikaz utok
	idle = false
	is_attacking = true
	change_to_attack_animation()
	attack_animation.play("utok1")
	await attack_animation.animation_finished
	attack_animation.play("utok2")
	if dead == false:
		Global.emit_signal("damage_to_enemy", DMG, target, self)
	await attack_animation.animation_finished
	$AttackCD.start(AttackSpeed)
	idle = true
	is_attacking = false

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		name_list.append(body)
		target.append(body)

func _on_damage_dealt(damage: int, target_name: Array, attacker: CharacterBody2D) -> void: #dostane hit
	if self in target_name and dead == false:
		play_hit_flash()
		HP -= damage
		if HP <= 0:
			HP = 0
			dead = true
			$HP_Bar.visible = false
			change_to_death_animation()
			
			
		else:
			print("Swm HP: ",HP)
			health_bar.set_hp(HP,HP0)
		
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
	tween.tween_property(mat, "shader_parameter/flash_amount", 0.45, 0.05) #TADY DRUHE CISLO JE DULEZITE
	tween.chain()
	tween.tween_property(mat, "shader_parameter/flash_amount", 0.0, 0.1).set_delay(0.05)
	
func apply_item_bonuses():
	var bonuses = ItemManager.get_item_bonus_for(stats.name)
	HP0 = (bonuses.get("HP", 0) + 100)/100.0 * HP0
	DMG = (bonuses.get("DMG", 0) + 100)/100.0 * DMG
	SPEED = (bonuses.get("SPD", 0) + 100)/100.0 * SPEED
	AttackSpeed = (100 - bonuses.get("CD", 0))/100.0 * AttackSpeed
	Buff_chance = (bonuses.get("BCH", 0) + 100)/100.0 * Buff_chance
	print("z ", stats.name," dole bonusy aktivovany", bonuses)
	print(HP0," HP ",DMG," DMG ",SPEED," SPEED ",AttackSpeed," CD ",Buff_chance," buffchance")

func multi_hit(): #toto je případ double multi hitu
	idle = false
	is_attacking = true
	change_to_special_animation()
	special_animation.play("utok1")
	await special_animation.animation_finished
	print("K1")
	special_animation.play("utok2")
	if dead == false:
		Global.emit_signal("damage_to_enemy", DMG*special_dmg, target, self) #lze upravit i DMG, ted 1x
	await special_animation.animation_finished
	print("K2")
	special_animation.play("utok3")
	if dead == false:
		Global.emit_signal("damage_to_enemy", DMG*special_dmg, target, self) #lze upravit i DMG, ted 1x
	await special_animation.animation_finished
	print("K3")
	special_animation.play("utok4")
	if dead == false:
		Global.emit_signal("damage_to_enemy", DMG*special_dmg, target, self) #lze upravit i DMG, ted 1x
	await special_animation.animation_finished
	print("K4")
	$AttackCD.start(AttackSpeed)
	idle = true
	is_attacking = false

func evolved_multi_hit(): #toto je případ double multi hitu
	idle = false
	is_attacking = true
	change_to_on_evolve_animation()
	on_evolve_animation.play("utok1")
	await on_evolve_animation.animation_finished
	on_evolve_animation.play("utok2")
	if dead == false:
		Global.emit_signal("damage_to_enemy", (DMG*on_evolve_dmg)/2, target, self) #lze upravit i DMG, ted 1x
	await on_evolve_animation.animation_finished
	on_evolve_animation.play("utok3")
	if dead == false:
		Global.emit_signal("damage_to_enemy", (DMG*on_evolve_dmg)/2, target, self) #lze upravit i DMG, ted 1x
	await on_evolve_animation.animation_finished
	on_evolve_animation.play("utok4")
	if dead == false:
		Global.emit_signal("damage_to_enemy", (DMG*on_evolve_dmg)/2, target, self) #lze upravit i DMG, ted 1x
	await on_evolve_animation.animation_finished
	on_evolve_animation.play("utok5")
	if dead == false:
		Global.emit_signal("damage_to_enemy", (DMG*on_evolve_dmg)/2, target, self) #lze upravit i DMG, ted 1x
	await on_evolve_animation.animation_finished
	on_evolve_animation.play("utok6")
	if dead == false:
		Global.emit_signal("damage_to_enemy", (DMG*on_evolve_dmg)/2, target, self) #lze upravit i DMG, ted 1x
	await on_evolve_animation.animation_finished
	on_evolve_animation.play("utok7")
	if dead == false:
		Global.emit_signal("damage_to_enemy", (DMG*on_evolve_dmg)/2, target, self) #lze upravit i DMG, ted 1x
	await on_evolve_animation.animation_finished
	on_evolve_animation.play("utok8")
	if dead == false:
		Global.emit_signal("damage_to_enemy", (DMG*on_evolve_dmg)/2, target, self) #lze upravit i DMG, ted 1x
	await on_evolve_animation.animation_finished
	$AttackCD.start(AttackSpeed)
	idle = true
	is_attacking = false
