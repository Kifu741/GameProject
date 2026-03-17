extends Node

#udelat funkce jako, pokud má modifier Armor I, pak dostává menší DMG o 10%
func armor_I_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage * 0.95
	return new_dmg

func armor_II_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage * 0.9
	return new_dmg

func armor_III_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage * 0.85
	return new_dmg

func armor_IV_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage * 0.8
	return new_dmg

func armor_V_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage * 0.75
	return new_dmg

func vulnerability_I_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage / 0.95
	return new_dmg

func vulnerability_II_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage / 0.9
	return new_dmg

func vulnerability_III_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage / 0.85
	return new_dmg

func vulnerability_IV_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage / 0.8
	return new_dmg

func vulnerability_V_math(current_damage: float, attacker: Node, victim: Node) -> float:
	var new_dmg: float = current_damage / 0.75
	return new_dmg

#reaction.call(actual_damage, attacker, self)

func thorns_I_math(current_damage: float, attacker: Node, victim: Node):
	if victim.dead == false:
		CombatManager.request_attack(victim,[attacker],current_damage*0.2,[])
		#print(victim, " dal jsem Thorns dmg: ", current_damage*0.2, " do ", attacker)

func arrow_proof_math(current_damage: float, attacker: Node, victim: Node):
	var aa = victim.get_node_or_null("CollisionShape2D")
	if aa.has_node("ArrowProof"):
		var ArrowProof = aa.get_node("ArrowProof")
		if attacker not in ArrowProof.units_in_range:
			current_damage *= 0.5
			Fx._spawn_text(victim,"Arrow Proof", Color.DIM_GRAY,0.7)
	return current_damage
