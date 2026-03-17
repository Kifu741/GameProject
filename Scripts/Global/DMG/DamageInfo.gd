class_name DamageInfo

var amount: float
var attacker: Node
var target: Node
var is_crit: bool = false
var damage_type: String = "physical" # physical, magic, atd.

func _init(_attacker, _target, _amount):
	attacker = _attacker
	target = _target
	amount = _amount
