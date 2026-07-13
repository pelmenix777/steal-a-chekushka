extends Node

const SAVE_PATH = "user://data/game_data.cfg"

signal chekushka_pos_changed(pos: Vector2)
signal close_UIs(ignored_ui: ScrollContainer)
signal data_loaded
signal passive_ticked
signal player_inited
signal player_catched
signal rare_chekushka_added
signal equipped_click_anim_changed(anim: String)
signal anims_changed

var player: CharacterBody2D = null:
	set(new_plr):
		player = new_plr
		if player != null: 
			player_inited.emit.call_deferred()
			player_money_component = player.get_node_or_null("MoneyEarnComponent")
var player_money_component = null

var equipped_rare_chekushka := "Скоростная чекушка"
var chekushkas := 0
var money := 0
var success_escape := false

var logout_time = Time.get_unix_time_from_system()

var owned_chekushkas = {}: 
	set(new_chekushkas): 
		owned_chekushkas = new_chekushkas
		rare_chekushka_added.emit.call_deferred()

const defaults := {
	"multipliers": {
		"click": [1, 10, 1],
		"passive": [0, 10, 1],
		"offline": [0, 10, 1] 
	},
	"energy": {
		"limit": [200, 500, 1],
		"timeout": 5.0
	},
	"level": {
		"level": 1,
		"clicks": 1,
		"exp": [0, 100], 
		"earn": [25, 1000]
	},
	"skins": {
		"animaitions": {
			"click": {
				"equipped": "scream_anim",
				"owned": ["scream_anim", "bem_bem_bem_anim", "am_am_anim"]
			},
			"energy_out": {
				"equipped": "orig_krasniy_anim",
				"owned": ["orig_krasniy_anim", "krya_sniy_anim"]
			}
		},
		"backgrounds": {
			"equipped": "",
			"owned": [""]
		}
	}
}

const existing_skins := {
	"animaitions": {
		"click": {
			"scream_anim": ["крикун", "res://Sprites/Game/Player/ScreamAnimSequence/icon.png"],
			"am_am_anim": ["перекусонер", "res://Sprites/Game/Player/AmAmAnimSequence/icon.png"],
			"bem_bem_bem_anim": ["бембембемер", "res://Sprites/Game/Player/BemBemBemAnimSequence/icon.png"]
		}
	}
}

var multipliers := defaults["multipliers"]
var energy := defaults["energy"]
var level := defaults["level"]
var animaitions := defaults["skins"]["animaitions"]:
	set(new_anims):
		animaitions = new_anims
		anims_changed.emit.call_deferred()

var last_chekushka_pos:
	set(new_pos):
		last_chekushka_pos = new_pos
		if last_chekushka_pos != null:
			print("НОВАЯ ПОСЛЕДНЯЯ ПОЗИЦИЯ ЧЕКУШКИ: %s" % str(last_chekushka_pos))
			chekushka_pos_changed.emit.call_deferred(last_chekushka_pos)

func toggle_panel(panel: ScrollContainer) -> void:
	if panel.visible == true and panel.mouse_filter == Control.MOUSE_FILTER_PASS:
		panel.visible = false
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	elif panel.visible == false and panel.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		panel.visible = true
		panel.mouse_filter = Control.MOUSE_FILTER_PASS

func load_game() -> void:
	var config = ConfigFile.new()
	
	# Проверяем, существует ли файл
	if config.load(SAVE_PATH) != OK:
		print("НЕТ ФАЙЛА!!")
		return # Файла нет или он поврежден, оставляем значения по умолчанию
	
	# Загружаем словарь (дефолтное значение теперь тоже имеет 3 элемента)
	var loaded_multipliers = config.get_value("multipliers", "mult_dict", defaults["multipliers"])
	
	# ЗАЩИТА ОТ СТАРЫХ СОХРАНЕНИЙ: проверяем каждый массив на длину
	for key in loaded_multipliers.keys():
		if loaded_multipliers[key].size() < 3:
			loaded_multipliers[key].append(1) # Дописываем дефолтную 1 чекушку, если её нет
			
	multipliers = loaded_multipliers
	
	animaitions = config.get_value("animaitions", "anim_dict", defaults["skins"]["animaitions"])
	energy = config.get_value("energy", "energy_dict", defaults["energy"])
	level = config.get_value("level", "level_dict", defaults["level"])
	money = config.get_value("stats", "money", 0)
	chekushkas = config.get_value("stats", "chekushkas", 0)
	logout_time = config.get_value("multipliers", "logout_time", Time.get_unix_time_from_system())

func clear_game() -> void:
	# Проверяем, существует ли файл сохранения по этому пути
	if FileAccess.file_exists(SAVE_PATH):
		var error = DirAccess.remove_absolute(SAVE_PATH)
		if error == OK:
			print("Файл сохранения успешно удален!")
			money = 9999999999
			chekushkas = 0
			owned_chekushkas = {}
			animaitions = defaults["skins"]["animaitions"]
			multipliers = defaults["multipliers"]
			energy = defaults["energy"]
			level = defaults["level"]
			logout_time = null
		else:
			print("Ошибка при удалении файла: ", error)


func save_game() -> void:
	var config = ConfigFile.new()
	
	config.set_value("animaitions", "anim_dict", animaitions)
	config.set_value("multipliers", "mult_dict", multipliers)
	config.set_value("stats", "money", money)
	config.set_value("stats", "chekushkas", chekushkas)
	config.set_value("multipliers", "logout_time", Time.get_unix_time_from_system())
	config.set_value("energy", "energy_dict", energy)
	config.set_value("level", "level_dict", level)
	
	if not DirAccess.dir_exists_absolute("user://data/"):
		DirAccess.make_dir_absolute("user://data/")
	
	var error = config.save(SAVE_PATH)
	if error != OK:
		print("Ошибка сохранения данных: ", error)

func _ready() -> void:
	close_UIs.emit.call_deferred(null)
	load_game()
	data_loaded.emit.call_deferred()

func _exit_tree() -> void:
	save_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE: save_game()
	elif what == NOTIFICATION_PREDELETE: save_game()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT: save_game()
