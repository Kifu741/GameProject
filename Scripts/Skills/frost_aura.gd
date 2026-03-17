extends Area2D

func _ready():
	print("frost aurtaadas zavolala rdy")
	# Připojení signálů (pokud jsi to neudělal v editoru ručně)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D):
	# Zkontrolujeme, jestli to je opravdu nepřítel a jestli není mrtvý
	if body.is_in_group("Enemy") and not body.dead:
		print("❄️ Nepřítel ", body.name, " vstoupil do Frost Aury!")
		# Aplikujeme zpomalení
		body.CD *= 0.8
		Fx._spawn_text(body, "FROSTED", Color.CYAN, 0.8)

func _on_body_exited(body: Node2D):
	# Když odejde, vrátíme mu rychlost zpět!
	if body.is_in_group("Enemy"):
		print("🔥 Nepřítel ", body.name, " opustil Frost Auru.")
		body.CD *= 1.25
