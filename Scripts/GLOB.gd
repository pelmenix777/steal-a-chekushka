extends Node

const SAVE_PATH = "user://save_data.cfg"

func save_game_data():
	var config = ConfigFile.new()
	
	config.set_value("Multipliers", "click_multiplier", MULTIPLIER["CLICK"])
	config.set_value("Multipliers", "passive_multiplier", MULTIPLIER["PASSIVE"])
	config.set_value("Multipliers", "offline_multiplier", MULTIPLIER["OFFLINE"])
	
	config.set_value("Stats", "money", MONEY)
	
	config.set_value("Stats", "logoff_unix_time", Time.get_unix_time_from_system())
	
	var error = config.save(SAVE_PATH)
	if error != OK:
		print("ОШИБКА СОХРАНЕНИЯ ДАННЫХ")

func load_game_data():
	var config = ConfigFile.new()
	
	if config.load(SAVE_PATH) != OK:
		print("ОШИБКА ЗАГРУЗКИ ДАННЫХ")
		return
	
	MULTIPLIER["CLICK"] = config.get_value("Multipliers", "click_multiplier", 1)
	MULTIPLIER["PASSIVE"] = config.get_value("Multipliers", "passive_multiplier", 1)
	MULTIPLIER["OFFLINE"] = config.get_value("Multipliers", "offline_multiplier", 0)
	
	MONEY = config.get_value("Stats", "money", 0)
	
	LOGOFF_UNIX_TIME = config.get_value("Stats", "logoff_unix_time", Time.get_unix_time_from_system())
	
	print("ДАННЫЕ ЗАГРУЖЕНЫ")

## Сигнал для обработки анимации и звука
signal money_passive_tick

## Сигнал для обработки успешной загрузки данных
signal data_load_success

## Сигнал для закрытия всех UI панелей перед открытием определенной (null = закрыть все)
signal close_UIs(untouched_panel)

## Глобальные деньги
@export var MONEY := 0

var LOGOFF_UNIX_TIME

## Глобальный список множителей.
## ТИПЫ МНОЖЕТЕЛЕЙ:
## GLOB.MULTIPLIER["CLICK"],
## GLOB.MULTIPLIER["PASSIVE"],
## GLOB.MULTIPLIER["OFFLINE"]
@export var MULTIPLIER := {
	"CLICK" = 1,
	"PASSIVE" = 1,
	"OFFLINE" = 0
}

func _ready() -> void:
	load_game_data() # Функция загрузки данных
	data_load_success.emit.call_deferred(MULTIPLIER) # Сигнал успешной загрузки данных
	
	close_UIs.emit.call_deferred(null) # Закрытие всех UI панелей

func _exit_tree() -> void:
	save_game_data()
