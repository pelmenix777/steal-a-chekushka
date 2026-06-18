extends Control

@onready var toggle_button = $ShopButton
@onready var shop_panel = $ShopPanel

# Функция готовности для сетапа обработки сигналов
func _ready() -> void:
	GLOB.data_load_success.connect(_on_data_load)
	GLOB.close_UIs.connect(_on_close_UIs)

# Обработка сигнала закрытия UI панелей
func _on_close_UIs(untouched_panel) -> void:
	if not untouched_panel:
		shop_panel.visible = false
		shop_panel.mouse_filter = MOUSE_FILTER_IGNORE
	
	if untouched_panel != shop_panel:
		shop_panel.visible = false
		shop_panel.mouse_filter = MOUSE_FILTER_IGNORE
	else: return

# Обработка открытия / закрытия панели магазина
func _on_panel_toggle_pressed() -> void:
	GLOB.close_UIs.emit.call_deferred(shop_panel)
	
	if shop_panel.visible:
		shop_panel.visible = false
		shop_panel.mouse_filter = MOUSE_FILTER_IGNORE
	else:
		shop_panel.visible = true
		shop_panel.mouse_filter = MOUSE_FILTER_STOP

# Обработка покупки множителя клика
func _on_click_button_pressed() -> void:
	if GLOB.MONEY >= 10 * GLOB.MULTIPLIER["CLICK"]:
		GLOB.MULTIPLIER["CLICK"] += 1
		GLOB.MONEY -= 10 * GLOB.MULTIPLIER["CLICK"]
	$ShopPanel/MultiplierFrame/ClickButton.text = "доход от клика (" + str(10 * GLOB.MULTIPLIER["CLICK"]) + "$)"

# Обработка покупки множителя пассивного дохода
func _on_passive_button_pressed() -> void:
	if GLOB.MONEY >= 10 * GLOB.MULTIPLIER["PASSIVE"]:
		GLOB.MULTIPLIER["PASSIVE"] += 1
		GLOB.MONEY -= 10 * GLOB.MULTIPLIER["PASSIVE"]
	$ShopPanel/MultiplierFrame/PassiveButton.text = "пассивный доход (" + str(10 * GLOB.MULTIPLIER["PASSIVE"]) + "$)"

# Обработка 
func _on_data_load(multiplier: Dictionary) -> void:
	$ShopPanel/MultiplierFrame/ClickButton.text = "доход от клика (" + str(10 * multiplier["CLICK"]) + "$)"
	$ShopPanel/MultiplierFrame/PassiveButton.text = "доход от клика (" + str(10 * multiplier["PASSIVE"]) + "$)"
