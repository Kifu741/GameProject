extends TextureButton

func _ready():
	draw.connect(_on_draw)
	
	# POJISTKA: Přinutíme tlačítko se překreslit hned, jakmile na něj najede/odjede myš
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)

func _on_draw():
	if disabled:
		# Ztmaví tlačítko, pokud je vypnuté
		modulate = Color(0.4, 0.4, 0.4, 1.0) 
	elif is_hovered() and not is_pressed():
		# GLOW EFEKT: Spustí se při najetí myši, ale ZMIZÍ, když tlačítko fyzicky stiskneš
		modulate = Color(1.3, 1.3, 1.3, 1.0)
	else:
		# Vrátí tlačítku normální barvy (tento stav teď platí i pro stisknutí)
		modulate = Color(1.0, 1.0, 1.0, 1.0)

func _make_custom_tooltip(for_text: String) -> Control:
	var rich_label = RichTextLabel.new()
	rich_label.bbcode_enabled = true
	rich_label.fit_content = true
	
	# ZMĚNA 1: Úplně vypneme automatické zalamování. Text se natáhne podle délky řádků.
	rich_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	
	# ZMĚNA 2: Smazali jsme custom_minimum_size, protože už mu nechceme 
	# diktovat pevnou šířku. Necháme ho, ať se přizpůsobí obsahu!
	
	# OPRAVA \n: Převede text z Inspectoru na skutečný nový řádek (Enter).
	var opraveny_text = for_text.replace("\\n", "\n")
	
	# Obalíme text do centrování
	rich_label.text = "[center]" + opraveny_text + "[/center]"
	
	# Vytvoříme Margin (okraje), aby text nebyl nalepený na stěny
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 4)
	margin.add_theme_constant_override("margin_right", 4)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 6)
	
	margin.add_child(rich_label)
	
	# Vracíme pouze margin s textem, Godot už to do svého rámečku obalí sám!
	return margin
