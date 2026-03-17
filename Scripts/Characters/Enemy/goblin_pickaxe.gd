extends Node2D

const Name = String("GoblinPickaxe")

@export var stats: UnitStats : set = set_stats
@onready var collision_shape_2d: CollisionShape2D = $Dmg_area/CollisionShape2D
@onready var walk_animaton: AnimatedSprite2D = $WalkAnimation
@onready var collision_shape_dmg_area: CollisionShape2D = $Dmg_area/CollisionShape2D
@onready var name_list: Array = []
@onready var rdy_to_attack = true
@onready var target: Array = []
@onready var attack_animation: AnimatedSprite2D = $AttackAnimation
@onready var HP0 = stats.HP
@onready var HP = HP0
@onready var health_bar: ProgressBar = $HealthBar


func set_stats(value: UnitStats) -> void: #nastavi staty
	
	stats = value 
	
	if value == null:
		return
		
	if not is_node_ready():
		await ready
	
@warning_ignore("unused_signal")


func _ready() -> void:
	health_bar.max_value = HP0
	health_bar.value = HP0
	Global.connect("damage_to_enemy", Callable(self, "_on_damage_dealt"))

func _process(delta: float) -> void:
	if name_list.size() != 0:
		pass
	else:
		position.x += delta * stats.speed
	if name_list.size() > 0 and rdy_to_attack == true : #vysle dmg
		rdy_to_attack = false
		#change_to_attack_animation()
		#attack_animation.play()
		#await attack_animation.animation_finished
		Global.emit_signal("damage_to_ally", stats.Dmg, target, self)
		$AttackCD.start(stats.CD)
		change_to_walk_animation()
		$WalkAnimation.stop()
	if name_list.size() == 0:
		$WalkAnimation.play()

func _on_damage_dealt(damage: int, target_name: Array, attacker: CharacterBody2D) -> void: #dostane hit
	if self in target_name and dead == false:
		if attacker.is_in_group("GobPickSlayer"):
			damage = damage * 3
		HP -= damage
		if HP <= 0:
			HP = 0
			queue_free()
			
		else:
			health_bar.value = HP

	
func _on_dmg_area_body_exited(body: Node2D) -> void:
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


func _on_dmg_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Ally"):
		name_list.append(body)
		target.append(body)


func _on_attack_cd_timeout() -> void:
	rdy_to_attack = true
