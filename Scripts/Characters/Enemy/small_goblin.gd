extends CharacterBody2D


@export var stats: UnitStats : set = set_stats
@onready var collision_shape_2d: CollisionShape2D = $dmg_area/CollisionShape2D
@onready var name_list: Array = []
@onready var rdy_to_attack = true
@onready var target: Array = []
@onready var HP0 = stats.HP
@onready var HP = HP0
@onready var health_bar: ProgressBar = $HealthBar
@onready var walk_animation: AnimatedSprite2D = $WalkAnimation
@onready var attack_animation: AnimatedSprite2D = $AttackAnimation
@onready var attack_cd: Timer = $AttackCD
@onready var respawn: Timer = $Respawn



func set_stats(value: UnitStats) -> void: #importuje staty
	
	stats = value 
	
	if value == null:
		return
		
	if not is_node_ready():
		await ready
	
func _ready() -> void: #při spuštění
	health_bar.max_value = HP0
	health_bar.value = HP0
	
	Global.connect("damage_to_enemy", Callable(self, "_on_damage_dealt"))

func _process(delta: float) -> void: #pořád se aktivuje
	if name_list.size() != 0:
		pass
	else:
		position.x += delta * stats.speed #pohyb
		change_to_walk_animation()
	if name_list.size() > 0 and rdy_to_attack == true : #Dulezita funkce - vysle utok pokud je  nekdo v dosahu a cd je rdy
		rdy_to_attack = false
		change_to_attack_animation()
		attack_animation.play("default")
		await attack_animation.animation_finished
		Global.emit_signal("damage_to_ally", stats.Dmg, target,self)
		$AttackCD.start(stats.CD)
		attack_animation.play("idle")
		



func _on_damage_dealt(damage: int, target_name: Array, attacker: CharacterBody2D) -> void:
	if self in target_name:
		HP -= damage
		if HP <= 0:
			HP = 0
			queue_free()
			
		else:
			health_bar.value = HP


func _on_dmg_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Ally"):
		name_list.append(body)
		target.append(body)


func _on_dmg_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("Ally"):
		name_list.erase(body)
		target.append(body)
		
func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _on_attack_cd_timeout() -> void:
	rdy_to_attack = true

func _on_respawn_timeout() -> void:
	Global.emit_signal("respawn_enemy",0)

func change_to_attack_animation() : 
	attack_animation.visible = true
	walk_animation.visible = false
	
func change_to_walk_animation():
	attack_animation.visible = false
	walk_animation.visible = true
