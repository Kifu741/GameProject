class_name StatusEffect extends Resource

# Co všechno efekt potřebuje vědět?
var type: String       # "burn", "slow", "stun", "weak"
var duration: float    # Jak dlouho trvá (v sekundách)
var power: float       # Jak je silný (např. 0.5 pro 50% slow, nebo 10 pro damage ohněm)
var chance: float      # Šance na aplikaci (0.0 až 1.0)
var fx_text: String # NOVÁ PROMĚNNÁ

# Konstruktor pro snadné vytvoření efektu na jednom řádku
func _init(_type: String, _duration: float, _power: float, _chance: float = 1.0, _fx_text: String = ""):
	type = _type
	duration = _duration
	power = _power
	chance = _chance
	fx_text = _fx_text
