extends Node2D


@onready var LVL = Global.get_level("BasicSwordman")
@export var stats: UnitStats : set = set_stats
@onready var collision_shape_2d: CollisionShape2D = $dmg_areax/CollisionShape2D2
@onready var walk_animaton: AnimatedSprite2D = $WalkAnimation
@onready var collision_shape_dmg_area: CollisionShape2D = $dmg_areax/CollisionShape2D2
@onready var name_list: Array = []
@onready var rdy_to_attack = true
@onready var target: Array = []
@onready var attack_animation: AnimatedSprite2D = $AttackAnimation
@onready var HP0 = stats.HP 
@onready var HP = HP0
@onready var health_bar: Control = $HP_Bar
@onready var DMG = stats.Dmg 
@onready var rarity: String = "table1" 
@onready var buffcontainer = $BuffSlot
@onready var Buff_chance = stats.BuffChance
@onready var dead = false

func set_stats(value: UnitStats) -> void: #nastavi staty
	
	stats = value 
	
	if value == null:
		return
		
	if not is_node_ready():
		await ready

@warning_ignore("unused_signal")


func _ready() -> void:
	health_bar.max_hp = HP0
	health_bar.current_hp = HP0
	Global.connect("damage_to_ally", Callable(self, "_on_damage_dealt"))
	var texture = load("res://Pictures/Other/rewardbox-pixilart.png")
	var icon = TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(10, 10)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH 
	buffcontainer.add_child(icon)
	
	print(LVL, name)
	
	var texture2 = load("res://Pictures/Other/rewardbox-pixilart.png")
	var icon2 = TextureRect.new()
	icon2.texture = texture2
	icon2.custom_minimum_size = Vector2(10, 10)
	icon2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon2.expand_mode = TextureRect.EXPAND_FIT_WIDTH 
	buffcontainer.add_child(icon2)
	
func _process(delta: float) -> void:
	if Global.gamemode == 0:
		if name_list.size() != 0:
			pass
		else:
			position.x += delta * stats.speed
	if name_list.size() > 0:
		$WalkAnimation.stop()
		if rdy_to_attack == true : #vysle dmg
			rdy_to_attack = false
			change_to_attack_animation()
			attack_animation.play("utok1")
			await attack_animation.animation_finished
			Global.emit_signal("damage_to_enemy", DMG, target, self)
			attack_animation.play("utok2")
			await attack_animation.animation_finished
			$AttackCD.start(stats.CD)
			change_to_walk_animation()
			$WalkAnimation.stop()
	if name_list.size() == 0:
		$WalkAnimation.play()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		name_list.append(body)
		target.append(body)

func _on_damage_dealt(damage: int, target_name: Array, attacker: CharacterBody2D) -> void: #dostane hit
	if self in target_name and dead == false:
		HP -= damage
		if HP <= 0:
			HP = 0
			health_bar.current_hp = HP
			walk_animaton.visible = false
			attack_animation.visible = false
			attack_animation.stop()

			queue_free()
			
		else:
			health_bar.set_hp(HP,HP0)
			print(HP)

	

func _on_timer_timeout() -> void: #attack je znovu rdy
	rdy_to_attack = true
	
func _on_dmg_areax_body_exited(body: Node2D) -> void:
	name_list.erase(body)
	target.erase(body)

func change_to_attack_animation() : 
	attack_animation.visible = true
	walk_animaton.visible = false
	
func change_to_walk_animation():
	attack_animation.visible = false
	walk_animaton.visible = true
	
	
func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
