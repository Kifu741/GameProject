extends Node

@onready var Stuned : Array = []
@onready var Slowed : Array = []
@onready var Weaked : Array = []
@onready var Burning : Array = []

@onready var Charging : Array = []
@onready var Regen : Array = []
@onready var Speeded : Array = []
@onready var DmgBoosted : Array = []
@onready var Immunity : Array = []


func _process(delta: float) -> void:
	for unit in get_tree().get_nodes_in_group("Enemy") + get_tree().get_nodes_in_group("Ally"):
		if unit in Stuned:
			apply_debuff_icon(unit,"stun")
		if unit in Slowed:
			apply_debuff_icon(unit,"slow")
		if unit in Burning:
			apply_debuff_icon(unit,"burn")
		if unit in Weaked:
			apply_debuff_icon(unit,"weak")
		if unit in Charging:
			apply_debuff_icon(unit,"charging")
		if unit in Regen:
			apply_debuff_icon(unit,"regen")
		if unit in Speeded:
			apply_debuff_icon(unit,"speed")
		if unit in DmgBoosted:
			apply_debuff_icon(unit,"DmgBoost")
		if unit in Immunity:
			apply_debuff_icon(unit,"immunity")

func apply_slow(target, speed: float, multiplier: float, duration: float, buffChance: float) -> void:
	if randf() < buffChance:
		var actual_duration = duration
		if "debuff_duration_mult" in target and target.debuff_duration_mult:
			actual_duration *= target.debuff_duration_mult
		if not target.has_meta("slow_timer"):
			Slowed.append(target)
			var timer := Timer.new()
			timer.name = "SlowTimer"
			timer.one_shot = true
			timer.wait_time = actual_duration
			target.add_child(timer)
			target.set_meta("slow_timer", timer)

		# Připoj signál
			timer.timeout.connect(func():
				Slowed.erase(target)
				target.SPEED = speed
				target.animation_speed = 1
				timer.queue_free()
				target.set_meta("slow_timer", null)
				remove_debuff_icon(target,"slow")
			)

			timer.start()
			target.SPEED = speed * multiplier
			target.animation_speed = multiplier
		else:
			var timer: Timer = target.get_meta("slow_timer")
			if timer.time_left < actual_duration:
				timer.stop()
				timer.wait_time = actual_duration
				timer.start()

func apply_weak(target, dmg: float, multiplier: float, duration: float,buffChance: float, fx_text: String = "") -> void:
	if randf() < buffChance:
		var actual_duration = duration
		if "debuff_duration_mult" in target and target.debuff_duration_mult:
			actual_duration *= target.debuff_duration_mult
		if not target.has_meta("weak_timer"):
			Weaked.append(target)
			target.DMG = dmg * multiplier
			var timer := Timer.new()
			timer.name = "WeakTimer"
			timer.one_shot = true
			timer.wait_time = actual_duration
			target.add_child(timer)
			target.set_meta("weak_timer", timer)
			# Připoj signál
			timer.timeout.connect(func():
				Weaked.erase(target)
				target.DMG = dmg
				timer.queue_free()
				target.set_meta("weak_timer", null)
				remove_debuff_icon(target,"weak")
			)
			timer.start()
		else:
			var timer: Timer = target.get_meta("weak_timer")
			if timer.time_left < actual_duration:
				timer.stop()
				timer.wait_time = actual_duration
				timer.start()
		
		if fx_text != "":
			Fx._spawn_text(target, fx_text,SkillTreeGl.debuff_light_cc,1.0)

func apply_burn(target, base_hp: float, multiplier: float, duration: float,buffChance: float) -> void:
	if randf() < buffChance:
		var actual_duration = duration
		if "debuff_duration_mult" in target and target.debuff_duration_mult:
			actual_duration *= target.debuff_duration_mult
		if not target.has_meta("burn_timer"):
			Burning.append(target)
			var timer := Timer.new()
			timer.name = "BurnTimer"
			timer.one_shot = true
			timer.wait_time = actual_duration
			target.add_child(timer)
			target.set_meta("burn_timer", timer)

			# Připoj signál
			timer.timeout.connect(func():
				Burning.erase(target)
				timer.queue_free()
				target.set_meta("burn_timer", null)
				remove_debuff_icon(target,"burn")
			)
			timer.start()
		else:
			var timer: Timer = target.get_meta("burn_timer")
			if timer.time_left < actual_duration:
				timer.stop()
				timer.wait_time = actual_duration
				timer.start()
		while is_instance_valid(target) and target in Burning and target.HP > 0:
			target.HP -= base_hp * multiplier
			target.play_hit_flash()
			if target.HP <= 0:
				target.HP = 0
				target.change_to_death_animation()
				# Zde odstraněno target.queue_free(), animace smrti by měla řešit smazání sama
				return
			else:
				target.health_bar.set_hp(target.HP, target.HP0)
				await get_tree().create_timer(0.5).timeout

func apply_stun(target, duration: float,buffChance: float, fx_text: String = "") -> void:
	if randf() < buffChance and "Stuned" in target:
		var actual_duration = duration
		if "debuff_duration_mult" in target and target.debuff_duration_mult:
			actual_duration *= target.debuff_duration_mult
		if not target.has_meta("stun_timer"):
			Stuned.append(target)
			var timer := Timer.new()
			timer.name = "StunTimer"
			timer.one_shot = true
			timer.wait_time = actual_duration
			target.add_child(timer)
			target.set_meta("stun_timer", timer)
			# Připoj signál
			timer.timeout.connect(func():
				Stuned.erase(target)
				target.Stuned = false
				timer.queue_free()
				target.set_meta("stun_timer", null)
				remove_debuff_icon(target,"stun")
			)
			timer.start()
			target.Stuned = true
		else:
			var timer: Timer = target.get_meta("stun_timer")
			if timer.time_left < actual_duration:
				timer.stop()
				timer.wait_time = actual_duration
				timer.start()

func apply_immunity(target, duration: float, buffChance: float) -> void:
	if randf() < buffChance:
		var actual_duration = duration
		# Zkontrolujeme, jestli jednotka má buff_duration_mult
		if "buff_duration_mult" in target and target.buff_duration_mult:
			actual_duration *= target.buff_duration_mult
			
		if not target.has_meta("immunity_timer"):
			Immunity.append(target)
			var timer := Timer.new()
			timer.name = "ImmunityTimer"
			timer.one_shot = true
			timer.wait_time = actual_duration
			target.add_child(timer)
			target.set_meta("immunity_timer", timer)
			
			# Připoj signál pro konec imunity
			timer.timeout.connect(func():
				Immunity.erase(target)
				timer.queue_free()
				target.set_meta("immunity_timer", null)
				remove_debuff_icon(target,"immunity")
			)
			timer.start()
			
			#Fx vyřešeno v Combat Manageru
		else:
			# Obnova času, pokud už imunitu má
			var timer: Timer = target.get_meta("immunity_timer")
			if timer.time_left < actual_duration:
				timer.stop()
				timer.wait_time = actual_duration
				timer.start()

func apply_charging(target) -> void:
	Charging.append(target)

func end_charging(target) -> void:
	Charging.erase(target)

func apply_regen(target, base_hp: float, multiplier: float, duration: float, buffChance: float) -> void:
	if randf() < buffChance:
		var actual_duration = duration
		if "buff_duration_mult" in target and target.buff_duration_mult:
			actual_duration *= target.buff_duration_mult
		if not target.has_meta("regen_timer"):
			Regen.append(target)
			var timer := Timer.new()
			timer.name = "RegenTimer"
			timer.one_shot = true
			timer.wait_time = actual_duration
			target.add_child(timer)
			target.set_meta("regen_timer", timer)

			# Připoj signál
			timer.timeout.connect(func():
				Regen.erase(target)
				timer.queue_free()
				target.set_meta("regen_timer", null)
				remove_debuff_icon(target,"regen")
			)
			timer.start()
		else:
			var timer: Timer = target.get_meta("regen_timer")
			if timer.time_left < actual_duration:
				timer.stop()
				timer.wait_time = actual_duration
				timer.start()
		while is_instance_valid(target) and target in Regen and target.HP > 0:
			if target.HP <= 0:
				target.HP = 0
				target.queue_free()
				return
			if target.HP > base_hp:
				target.HP = base_hp
			else:
				target.health_bar.set_hp(target.HP,target.HP0)
				target.HP += (base_hp * multiplier)
				if target.dead == false: Fx.show_heal(target,base_hp * multiplier)
				await get_tree().create_timer(0.5).timeout

func apply_speed(target, speed: float, multiplier: float, duration: float,buffChance: float) -> void:
	if randf() < buffChance:
		var actual_duration = duration
		if "buff_duration_mult" in target and target.buff_duration_mult:
			actual_duration *= target.buff_duration_mult
		if not target.has_meta("speed_timer"):
			Speeded.append(target)
			var timer := Timer.new()
			timer.name = "SpeedTimer"
			timer.one_shot = true
			timer.wait_time = actual_duration
			target.add_child(timer)
			target.set_meta("speed_timer", timer)

			# Připoj signál
			timer.timeout.connect(func():
				Speeded.erase(target) # OPRAVENO: Původně tu bylo Slowed.erase()
				target.SPEED = speed
				target.animation_speed = 1
				timer.queue_free()
				target.set_meta("speed_timer", null)
				remove_debuff_icon(target,"speed")
			)

			timer.start()
			target.SPEED = speed * multiplier
			target.animation_speed = multiplier
		else:
			var timer: Timer = target.get_meta("speed_timer")
			if timer.time_left < actual_duration:
				timer.stop()
				timer.wait_time = actual_duration
				timer.start()

func apply_DmgBoost(target, dmg: float, multiplier: float, duration: float,buffChance: float) -> void:
	if randf() < buffChance:
		var actual_duration = duration
		if "buff_duration_mult" in target and target.buff_duration_mult:
			actual_duration *= target.buff_duration_mult
		if not target.has_meta("DmgBoost_timer"):
			DmgBoosted.append(target)
			target.DMG = dmg * multiplier
			var timer := Timer.new()
			timer.name = "DmgBoostTimer"
			timer.one_shot = true
			timer.wait_time = actual_duration
			target.add_child(timer)
			target.set_meta("DmgBoost_timer", timer)
			# Připoj signál
			timer.timeout.connect(func():
				DmgBoosted.erase(target)
				target.DMG = dmg
				timer.queue_free()
				target.set_meta("DmgBoost_timer", null)
				remove_debuff_icon(target,"DmgBoost")
			)
			timer.start()
		else:
			var timer: Timer = target.get_meta("DmgBoost_timer")
			if timer.time_left < actual_duration:
				timer.stop()
				timer.wait_time = actual_duration
				timer.start()


	#ICONS

func apply_debuff_icon(target: Node, debuff_type: String) -> void:
	var icon_texture: Texture2D

	match debuff_type:
		"slow":
			icon_texture = preload("res://Pictures/Buffs/slow-pixilart.png")
		"burn":
			icon_texture = preload("res://Pictures/Buffs/debuff-pixilart (3).png")
		"stun":
			icon_texture = preload("res://Pictures/Buffs/stun-pixilart (1).png")
		"weak":
			icon_texture = preload("res://Pictures/Buffs/debuff-pixilart (2).png")
		"regen":
			icon_texture = preload("res://Pictures/Buffs/regenbuff-pixilart.png")
		"charging":
			icon_texture = preload("res://Pictures/Buffs/chargeicon-pixilart.png")
		"speed":
			icon_texture = preload("res://Pictures/Buffs/speedbuff-pixilart.png")
		"DmgBoost":
			icon_texture = preload("res://Pictures/Buffs/strenght-pixilart.png")
		"immunity": # <-- NOVÁ CESTA PRO IMUNITU (Uprav si cestu k obrázku)
			icon_texture = preload("res://Pictures/Buffs/chargeicon-pixilart.png")
		_:
			print("Neznámý debuff:", debuff_type)
			return
	
	var icon = TextureRect.new()
	icon.texture = icon_texture
	icon.size = Vector2(6,6)
	icon.custom_minimum_size = Vector2(6,6)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH 
	icon.name = debuff_type  
	var icon_container = target.get_node("BuffSlot")
	if not icon_container.has_node(debuff_type):
		icon_container.add_child(icon)

func remove_debuff_icon(target: Node, debuff_type: String) -> void:
	var icon_container = target.get_node("BuffSlot")
	var icon = icon_container.get_node_or_null(debuff_type) # Použito get_node_or_null pro prevenci pádu
	if icon:
		icon.queue_free()

func apply_regen_I(target, base_hp: float) -> void:
	var regen_I_mult = 0.01
	var regen_I_dur = 5
	apply_regen(target,base_hp,regen_I_mult,regen_I_dur,1)

func apply_regen_II(target, base_hp: float) -> void:
	var regen_II_mult = 0.03
	var regen_II_dur = 5
	apply_regen(target,base_hp,regen_II_mult,regen_II_dur,1)

func heal(target: Node,amount: int):
	var custom_hp: int = amount
	if (target.HP + amount) > target.HP0:
		target.HP = target.HP0
	else:
		target.HP += amount
	target.health_bar.set_hp(target.HP,target.HP0)
	Fx.show_heal(target,amount)

func apply_speed_II(unit: Node): 
	var speed_mult = 3 
	var speed_duration = 8
	apply_speed(unit,unit.SPEED,speed_mult, speed_duration,1)

func get_debuff_count(unit: Node) -> int:
	var count: int = 0
	var current_debuffs = [Stuned, Slowed, Weaked, Burning]
	for debuff_list in current_debuffs:
		if unit in debuff_list:
			count += 1
	print("BF: ", count)
	return count
