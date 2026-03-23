extends CharacterBody2D


@export var stats: UnitStats : set = set_stats
@onready var collision_shape_2d: CollisionShape2D = $dmg_area/CollisionShape2D
@onready var name_list: Array = []
@onready var rdy_to_attack = true
@onready var target: Array = []
@onready var walk_animation: AnimatedSprite2D = $WalkAnimation
@onready var attack_animation: AnimatedSprite2D = $AttackAnimation
@onready var attack_cd: Timer = $AttackCD
@onready var respawn: Timer = $Respawn
@onready var DMG = stats.Dmg
@onready var Buff_chance = stats.BuffChance
@onready var dead = false

func set_stats(value: UnitStats) -> void: #importuje staty
	
	stats = value 
	
	if value == null:
		return
		
	if not is_node_ready():
		await ready
	
func _ready() -> void: #při spuštění
	var unique_material := material.duplicate()
	$".".material = unique_material
	$AnimatedSprite2D.material = unique_material
	Global.connect("damage_to_enemy", Callable(self, "_on_damage_dealt"))

func _process(delta: float) -> void: #pořád se aktivuje
	pass

func _on_damage_dealt(damage: int, target_name: Array, attacker: CharacterBody2D) -> void:
	play_hit_flash()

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

func play_hit_flash():
	var mat := $AnimatedSprite2D.material as ShaderMaterial
	var tween := get_tree().create_tween()
	tween.tween_property(mat, "shader_parameter/flash_amount", 0.45, 0.1) #TADY DRUHE CISLO JE DULEZITE
	tween.chain()
	tween.tween_property(mat, "shader_parameter/flash_amount", 0.0, 0.1)#.set_delay(0.05)
	
