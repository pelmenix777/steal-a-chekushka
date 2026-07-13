extends Panel

@onready var bg_panel: Panel = $"."
@onready var chekushka_texture: TextureRect = $Texture
@onready var counter_panel: Panel = $CounterPanel
@onready var counter_label: Label = $CounterPanel/Counter

var cur_usages
# 1. Добавляем переменную на уровне класса, чтобы хранить ссылку на текущую чекушку
var active_chekushka: Chekushka = null

func _ready() -> void:
	GL.player_inited.connect(_on_player_inited)

func _on_player_inited() -> void:
	await get_tree().process_frame
	
	var equipped_key = GL.equipped_rare_chekushka
	
	if equipped_key in GL.owned_chekushkas:
		var chekushka_data = GL.owned_chekushkas[equipped_key]
		
		if chekushka_data != null:
			# 2. Сохраняем найденную чекушку в нашу переменную класса
			active_chekushka = chekushka_data
			cur_usages = active_chekushka.usages
			chekushka_texture.texture = active_chekushka.icon.texture
			counter_label.text = str(cur_usages)
		else:
			print("Ошибка: Ключ '" + str(equipped_key) + "' найден, но равен null!")
	else:
		self.visible = false


func _on_abil_button_pressed() -> void:
	# 1. Проверяем, что чекушка вообще экипирована
	if active_chekushka == null:
		print("Невозможно использовать способность: чекушка не экипирована.")
		return # Выходим из функции
		
	# 2. ЖЕСТКАЯ ПРОВЕРКА: Если заряды кончились, блокируем нажатие
	if cur_usages <= 0:
		print("Способность нельзя использовать: закончились заряды!")
		return # Выходим из функции, handle_press() ниже не вызовется

	# 3. Если заряды есть, проверяем наличие метода и активируем
	if active_chekushka.has_method("handle_press"):
		active_chekushka.handle_press()
		
		# Уменьшаем количество зарядов
		cur_usages -= 1
		active_chekushka.usages = cur_usages
		counter_label.text = str(cur_usages)
	else:
		print("Ошибка: У этой чекушки нет метода handle_press!")
