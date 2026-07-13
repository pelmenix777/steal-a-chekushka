extends Button

var level_path = "res://Scenes/Game/StealingShops/"

func _on_pressed() -> void:
	var rand_level: PackedScene = get_random_scene_from_folder(level_path)
	if rand_level:
		print("ВЫБРАН УРОВЕНЬ")
		get_tree().change_scene_to_packed(rand_level)

func get_random_scene_from_folder(path: String) -> PackedScene:
	var scene_paths: Array[String] = []
	var dir = DirAccess.open(path)
	
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		
		while file_name != "":
			if not dir.current_is_dir():
				# Проверяем расширение. 
				# В экспортированном проекте файлы .tscn могут превращаться в .tscn.remap
				if file_name.ends_with(".tscn") or file_name.ends_with(".tscn.remap"):
					# Очищаем имя от .remap, если оно есть
					var clean_name = file_name.replace(".remap", "")
					scene_paths.append(path + "/" + clean_name)
					
			file_name = dir.get_next()
	else:
		printerr("Не удалось открыть папку: ", path)
		return null

	# Если сцены найдены, выбираем одну случайную и загружаем её
	if scene_paths.size() > 0:
		var random_path = scene_paths.pick_random()
		return load(random_path) as PackedScene
		
	printerr("В папке нет доступных сцен.")
	return null
