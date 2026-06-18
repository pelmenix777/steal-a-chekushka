extends Control

@onready var toggle_button = $SettingsButton
@onready var settings_panel = $SettingsPanel

# Функция готовности для сетапа обработки сигнала
func _ready() -> void:
	GLOB.close_UIs.connect(_on_close_UIs)

# Обработка сигнала закрытия UI панелей
func _on_close_UIs(untouched_panel) -> void:
	if not untouched_panel:
		settings_panel.visible = false
		settings_panel.mouse_filter = MOUSE_FILTER_IGNORE
	
	if untouched_panel != settings_panel:
		settings_panel.visible = false
		settings_panel.mouse_filter = MOUSE_FILTER_IGNORE
	else: return

# Обработка открытия / закрытия окна настроек
func _on_panel_toggle_pressed() -> void:
	GLOB.close_UIs.emit.call_deferred(settings_panel)
	
	if settings_panel.visible:
		settings_panel.visible = false
		settings_panel.mouse_filter = MOUSE_FILTER_IGNORE
	else:
		settings_panel.visible = true
		settings_panel.mouse_filter = MOUSE_FILTER_STOP
