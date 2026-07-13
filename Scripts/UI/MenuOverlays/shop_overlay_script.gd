extends VBoxContainer

@onready var scroll_container = $".."
@onready var click_button = $BuyClickMultButton
@onready var passive_button = $BuyPassiveMultButton
@onready var offline_button = $BuyOfflineMultButton
@onready var limit_energy_button = $BuyLimitEnergyButton # Убедитесь, что путь к узлу верный!

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_update_buttons_text()


func _process(delta: float) -> void:
	# Обновление текста в каждом кадре, если данные меняются часто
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
		# Безопасная проверка индекса, как было в старом скрипте
		var base_chekushka_cost = GL.multipliers[type][2] if GL.multipliers[type].size() > 2 else 1
		if base_chekushka_cost <= 0: base_chekushka_cost = 1
		
		var total_chekushka_cost = multiplier_factor * base_chekushka_cost
		return prefix + " (%s чекуш.)" % total_chekushka_cost
	else:
		var money_cost = GL.multipliers[type][1]
		return prefix + " (%s%s)" % [money_cost, suffix]

# Отдельная функция для текста кнопки энергии
func _update_energy_button_text() -> void:
	var money_cost = GL.energy["limit"][1]
	
	# Вычисляем номер следующей покупки на основе цены (стартуем с 500$, шаг 500$)
	# Эта логика должна быть стабильной, как в старом скрипте
	var current_purchase_count = max(0, (money_cost - 500) / 500) # Гарантируем не-отрицательное число покупок
	var next_purchase_num = current_purchase_count + 1
	
	if next_purchase_num % 10 == 0:
		var multiplier_factor = next_purchase_num / 10
		var base_chekushka_cost = GL.energy["limit"][2] if GL.energy["limit"].size() > 2 else 1
		if base_chekushka_cost <= 0: base_chekushka_cost = 1
		
		var total_chekushka_cost = multiplier_factor * base_chekushka_cost
		limit_energy_button.text = "купить лимит\nкликов энергии\n(%s ЧЕКУШ.)" % total_chekushka_cost
	else:
		# Выводим текущую стоимость в $ и показываем, что покупка даст +50 кликов
		limit_energy_button.text = "купить лимит\nкликов энергии\n(%s$ / +50 КЛИКОВ)" % money_cost 

func _buy_multiplier(type: String) -> void:
	var current_level = GL.multipliers[type][0]
	var next_purchase_num = current_level + 1
	
	if next_purchase_num % 10 == 0:
		# Покупка за чекушки
		var multiplier_factor = next_purchase_num / 10
		var base_chekushka_cost = GL.multipliers[type][2] if GL.multipliers[type].size() > 2 else 1
		if base_chekushka_cost <= 0: base_chekushka_cost = 1
		var total_chekushka_cost = multiplier_factor * base_chekushka_cost
		
		if GL.chekushkas >= total_chekushka_cost:
			GL.chekushkas -= total_chekushka_cost
			GL.multipliers[type][0] += 1
			# Предполагаем, что при покупке увеличивается и стоимость следующей покупки (по умолчанию +10)
			if GL.multipliers[type].size() > 1:
				GL.multipliers[type][1] += 10
	else:
		# Покупка за доллары
		var money_cost = GL.multipliers[type][1]
		if GL.money >= money_cost:
			GL.money -= money_cost
			GL.multipliers[type][0] += 1
			if GL.multipliers[type].size() > 1:
				GL.multipliers[type][1] += 10


func _on_shop_toggle_button_pressed() -> void:
	$"..".toggle_cur_container($".", "shop")


func _on_buy_click_mult_pressed() -> void: _buy_multiplier("click")


func _on_buy_passive_mult_button_pressed() -> void: _buy_multiplier("passive")


func _on_buy_offline_mult_button_pressed() -> void: _buy_multiplier("offline")


func _on_buy_limit_energy_button_pressed() -> void:
	var money_cost = GL.energy["limit"][1]
	
	# Определяем текущее количество покупок для расчета стоимости
	var current_purchase_count = max(0, (money_cost - 500) / 500)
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
