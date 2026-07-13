extends VBoxContainer

@onready var chekushka_button_template = preload("res://Scenes/UI/chekushka_button_template_scene.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GL.rare_chekushka_added.connect(_on_chekushka_added)
	GL.rare_chekushka_added.emit.call_deferred()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_chekushkas_toggle_button_pressed() -> void:
	$"..".toggle_cur_container($".", "chekushkas")

"""func _on_chekushka_added() -> void:
	# 1. Очищаем только кнопки, НЕ трогая заголовок.
	for child in get_children():
		# Убедитесь, что "Header" - это правильное имя вашего заголовка
		if child.name != "Header":
			child.queue_free()

	# 2. Проходим по словарю и спавним кнопки под заголовком.
	for name in GL.owned_chekushkas.keys():
		var chekushka_data = GL.owned_chekushkas[name]
		
		# Создаем экземпляр кнопки из шаблона
		var btn_instance = chekushka_button_template.instantiate()
		btn_instance.name = "Btn_" + name 
		add_child(btn_instance)
		
		# --- БЛОК НАСТРОЙКИ UI И ИКОНЫ (ИЗМЕНЕН) ---
		var name_label: Label = btn_instance.get_node_or_null("ChekushkaName")
		
		# Настройка имени
		if name_label != null:
			name_label.text = name

		# Если нашли такой элемент и у него есть текстура, используем её.


		# 3. Насстраиваем иконку (теперь icon_rect должен быть настроен по найденной текстуре).
		# Мы предполагаем, что "ChekushkaIcon" — это целевой узел для установки текстуры.

		# --- КОНЕЦ БЛОКА НАСТРОЙКИ UI И ИКОНЫ ---
		
		# Подключаем логику нажатия
		btn_instance.pressed.connect(func():
			if GL.equipped_rare_chekushka == name:
				GL.equipped_rare_chekushka = ""
			else:
				GL.equipped_rare_chekushka = name

		)"""

func _on_chekushka_added() -> void:
	# 1. Очищаем только кнопки, НЕ трогая заголовок.
	for child in get_children():
		if child.name != "Header":
			child.queue_free()

	# 2. Проходим по словарю и спавним кнопки под заголовком.
	for name_ in GL.owned_chekushkas.keys():
		var chekushka_data = GL.owned_chekushkas[name_]
		
		# Получаем акцентный цвет из данных чекушки (предполагаем, что он там есть)
		# Если цвета нет, сработает запасной вариант (Color.WHITE)
		var accent: Color = chekushka_data.accent_color
		
		# Создаем экземпляр кнопки из шаблона
		var btn_instance = chekushka_button_template.instantiate()
		btn_instance.name = name_ + "Button"
		add_child(btn_instance)
		
		# --- НАСТРОЙКА ЦВЕТОВ КНОПКИ (NEW) ---
		# Создаем уникальные стили для каждого состояния, чтобы они не перезаписывали друг друга
		var create_style = func(bg_clr: Color) -> StyleBoxFlat:
			var sb = StyleBoxFlat.new()
			sb.bg_color = bg_clr
			
			# Настройка белой рамки (как на скриншоте)
			sb.set_border_width_all(8)               # Толщина рамки в пикселях
			sb.border_color = Color.WHITE            # Цвет рамки
			
			# Настройка скругления углов (как на скриншоте)
			sb.set_corner_radius_all(24)             # Радиус скругления углов
			
			# Включаем сглаживание углов, чтобы рамка не была пиксельной
			sb.anti_aliasing = true
			return sb

		# Создаем стили для разных состояний на основе акцентного цвета
		var style_normal = create_style.call(accent)
		var style_hover = create_style.call(accent.lightened(0.15))
		var style_pressed = create_style.call(accent.darkened(0.15))
		
		# Применяем созданные стили к кнопке
		btn_instance.add_theme_stylebox_override("normal", style_normal)
		btn_instance.add_theme_stylebox_override("hover", style_hover)
		btn_instance.add_theme_stylebox_override("pressed", style_pressed)
		btn_instance.add_theme_stylebox_override("focus", style_hover)

		# -------------------------------------
		
		# --- БЛОК НАСТРОЙКИ UI И ИКОНЫ ---
		var name_label: Label = btn_instance.get_node_or_null("ChekushkaName")
		
		# Настройка имени
		if name_label != null:
			name_label.text = name_
			# Инициализируем обводку при спавне (если уже экипирована)
			_update_label_outline(name_label, GL.equipped_rare_chekushka == name_)

		# --- КОНЕЦ БЛОКА НАСТРОЙКИ UI И ИКОНЫ ---
		
		# Подключаем логику нажатия
		btn_instance.pressed.connect(func():
			print("НОЖАТА CHEKRIX ",name_)
			if GL.equipped_rare_chekushka == name_:
				print("ШЕКУЖКА ОЧЩНА")
				GL.equipped_rare_chekushka = ""
			else:
				print("ГЯГУШКА ЕКЬУИППЕРОВАНА")
				GL.equipped_rare_chekushka = name_
			
			# После изменения состояния обновляем обводку у ВСЕХ кнопок в этом контейнере
			_refresh_all_labels_outlines()
		)

# Вспомогательная функция для обновления обводки конкретного Label
func _update_label_outline(label: Label, is_equipped: bool) -> void:
	if label == null: return
	
	if is_equipped:
		# Настраиваем обводку: толщина 4 пикселя (используем constant вместо int)
		label.add_theme_constant_override("outline_size", 16)
		label.add_theme_color_override("font_outline_color", Color.BLACK)
	else:
		# Убираем обводку (выставляем размер в 0)
		label.add_theme_constant_override("outline_size", 0)

# Вспомогательная функция, которая пробегает по кнопкам и обновляет их Label
func _refresh_all_labels_outlines() -> void:
	for child in get_children():
		if child.name != "Header":
			# Извлекаем чистое имя чекушки из имени узла (убираем "Btn_")
			var chekushka_name = child.name.replace("Button", "")
			var label: Label = child.get_node_or_null("ChekushkaName")
			
			if label != null:
				var is_equipped = (GL.equipped_rare_chekushka == chekushka_name)
				_update_label_outline(label, is_equipped)
