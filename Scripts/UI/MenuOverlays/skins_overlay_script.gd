extends VBoxContainer

@onready var anim_choose_button = preload("res://Scenes/UI/animaition_choose_button_scene.tscn")

func _ready() -> void:
	# Подключаем сигналы к контейнеру ВСЕГО ПО ОДНОМУ РАЗУ
	GL.anims_changed.connect(_on_anims_changed)
	GL.equipped_click_anim_changed.connect(_on_equipped_changed)
	
	await get_tree().process_frame
	GL.anims_changed.emit.call_deferred()


func _on_anims_changed() -> void:
	# 1. Удаляем старые кнопки.
	# Так как к кнопкам больше не привязаны глобальные сигналы, 
	# они удаляются мгновенно и без каких-либо утечек памяти!
	for child in get_children():
		if child is SkinChooseButton:
			child.queue_free()
	
	# 2. Перебираем анимации и создаем кнопки
	for anim in GL.animaitions["click"]["owned"]:
		print(anim)
		var anim_dict = GL.existing_skins["animaitions"]["click"][anim]
		var anim_button = anim_choose_button.instantiate() as SkinChooseButton
		
		anim_button.display_name = anim_dict[0]
		anim_button.icon = load(anim_dict[1])
		anim_button.name_as_anim = anim
		
		anim_button.get_node("IconRect").texture = load(anim_dict[1])
		anim_button.get_node("NameLabel").text = anim_dict[0]
		
		if GL.animaitions["click"]["equipped"] == anim_button.name_as_anim:
			anim_button.get_node("NameLabel").add_theme_constant_override("outline_size", 16)
			
		add_child(anim_button)
		
		var bottom_index = $EnergyOutAnimaitionsLabel.get_index() 
		move_child(anim_button, bottom_index)
		
		# Локальное нажатие (работает отлично, так как кнопка у каждого вызова своя)
		anim_button.get_node("Button").pressed.connect(
			_on_button_pressed.bind(anim_button)
		)


# Метод обработки нажатия кнопки
func _on_button_pressed(button: SkinChooseButton) -> void:
	if is_instance_valid(button):
		var anim = button.name_as_anim
		if anim in GL.animaitions["click"]["owned"]:
			if GL.animaitions["click"]["equipped"] != anim:
				GL.animaitions["click"]["equipped"] = anim
				GL.equipped_click_anim_changed.emit.call_deferred(anim)


# Метод обновления обводки текста.
# Теперь он срабатывает ОДИН раз для всего контейнера и обновляет ВСЕ кнопки внутри.
func _on_equipped_changed(anim_name: String) -> void:
	for child in get_children():
		if child is SkinChooseButton and is_instance_valid(child):
			var label = child.get_node("NameLabel")
			if anim_name == child.name_as_anim:
				label.add_theme_constant_override("outline_size", 16)
			else:
				label.add_theme_constant_override("outline_size", 0)




func _on_skins_toggle_button_pressed() -> void:
	$"..".toggle_cur_container(self, "skins")
