extends Control

@onready var container = $ScrollContainer

@onready var click_button = $ScrollContainer/VBoxContainer/BuyClickMultButton
@onready var passive_button = $ScrollContainer/VBoxContainer/BuyPassiveMultButton
@onready var offline_button = $ScrollContainer/VBoxContainer/BuyOfflineMultButton
@onready var limit_energy_button = $ScrollContainer/VBoxContainer/BuyLimitEnergyButton # Убедитесь, что путь к узлу верный!

func _ready() -> void:
	GL.close_UIs.connect(_on_close_UIs)
	GL.data_loaded.connect(_on_data_loaded)
	GL.close_UIs.emit.call_deferred(null)

func _on_close_UIs(ignored_ui: ScrollContainer) -> void:
	if not ignored_ui or ignored_ui != container:
		container.visible = false
		container.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _on_data_loaded() -> void:
	_update_buttons_text()

func _process(_delta: float) -> void:
	_update_buttons_text()

# Обновление текста на кнопках
func _update_buttons_text() -> void:
	click_button.text = _get_button_text("Купить доход\nза клик", "click", "$")
	passive_button.text = _get_button_text("Купить пассивный\nдоход", "passive", "$/сек")
	offline_button.text = _get_button_text("Купить оффлайн\nдоход", "offline", "$/сек")
	_update_energy_button_text()

# Формирование строки цены для обычных множителей
func _get_button_text(prefix: String, type: String, suffix: String) -> String:
	var current_level = GL.multipliers[type][0]
	var next_purchase_num = current_level + 1
	
	if next_purchase_num % 10 == 0:
		var multiplier_factor = next_purchase_num / 10
		var base_chekushka_cost = GL.multipliers[type][2] if GL.multipliers[type].size() > 2 else 1
		if base_chekushka_cost <= 0: base_chekushka_cost = 1
		
		var total_chekushka_cost = multiplier_factor * base_chekushka_cost
		return prefix + " (%s чекуш.)" % total_chekushka_cost
	else:
		var money_cost = GL.multipliers[type][1]
		return prefix + " (%s%s)" % [money_cost, suffix]

# Отдельная функция для текста кнопки энергии (так как уровень рассчитывается из шага +100)
func _update_energy_button_text() -> void:
	var money_cost = GL.energy["limit"][1]
	
	# Вычисляем номер следующей покупки на основе цены (стартуем с 500$, шаг 500$)
	var current_purchase_count = (money_cost - 500) / 500
	var next_purchase_num = current_purchase_count + 1
	
	if next_purchase_num % 10 == 0:
		var multiplier_factor = next_purchase_num / 10
		var base_chekushka_cost = GL.energy["limit"][2] if GL.energy["limit"].size() > 2 else 1
		if base_chekushka_cost <= 0: base_chekushka_cost = 1
		
		var total_chekushka_cost = multiplier_factor * base_chekushka_cost
		limit_energy_button.text = "КУПИТЬ ЛИМИТ\nКЛИКОВ ЭНЕРГИИ\n(%s ЧЕКУШ.)" % total_chekushka_cost
	else:
		# Выводим текущую стоимость в $ и показываем, что покупка даст +50 кликов
		limit_energy_button.text = "КУПИТЬ ЛИМИТ\nКЛИКОВ ЭНЕРГИИ\n(%s$ / +50 КЛИКОВ)" % money_cost


func _on_shop_button_pressed() -> void:
	GL.close_UIs.emit.call_deferred(container)
	GL.toggle_panel(container)

# Универсальный метод покупки множителей
func _buy_multiplier(type: String) -> void:
	var current_level = GL.multipliers[type][0]
	var next_purchase_num = current_level + 1
	
	if next_purchase_num % 10 == 0:
		var multiplier_factor = next_purchase_num / 10
		var base_chekushka_cost = GL.multipliers[type][2] if GL.multipliers[type].size() > 2 else 1
		if base_chekushka_cost <= 0: base_chekushka_cost = 1
		var total_chekushka_cost = multiplier_factor * base_chekushka_cost
		
		if GL.chekushkas >= total_chekushka_cost:
			GL.chekushkas -= total_chekushka_cost
			GL.multipliers[type][0] += 1
			GL.multipliers[type][1] += 10
	else:
		var money_cost = GL.multipliers[type][1]
		if GL.money >= money_cost:
			GL.money -= money_cost
			GL.multipliers[type][0] += 1
			GL.multipliers[type][1] += 10

# Кнопки обычных множителей
func _on_click_mult_button_pressed() -> void: _buy_multiplier("click")
func _on_passive_mult_button_pressed() -> void: _buy_multiplier("passive")
func _on_offline_button_pressed() -> void: _buy_multiplier("offline")

# Отдельная функция для текста кнопки энергии (прибавление лимита +50, цена +100)


func _on_limit_energy_button_pressed() -> void:
	var money_cost = GL.energy["limit"][1]
	var current_purchase_count = (money_cost - 500) / 500
	var next_purchase_num = current_purchase_count + 1
	
	# Каждая 10-я покупка за чекушки
	if next_purchase_num % 10 == 0:
		var multiplier_factor = next_purchase_num / 10
		var base_chekushka_cost = GL.energy["limit"][2] if GL.energy["limit"].size() > 2 else 1
		if base_chekushka_cost <= 0: base_chekushka_cost = 1
		var total_chekushka_cost = multiplier_factor * base_chekushka_cost
		
		if GL.chekushkas >= total_chekushka_cost:
			GL.chekushkas -= total_chekushka_cost
			GL.energy["limit"][0] += 50   # Прибавляем 50 к максимальной энергии
			GL.energy["limit"][1] += 500  # Добавляем 500 к стоимости следующей покупки
	
	# Обычная покупка за доллары
	else:
		if GL.money >= money_cost:
			GL.money -= money_cost
			GL.energy["limit"][0] += 50   # Прибавляем 50 к максимальной энергии
			GL.energy["limit"][1] += 500  # Добавляем 500 к стоимости следующей покупки
