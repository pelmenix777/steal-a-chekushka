extends HBoxContainer

@onready var clicker_scene = "res://Scenes/Game/clicker_scene.tscn"
@onready var stealing_scene = "res://Scenes/Game/steal_travel_scene.tscn"

func _on_clicker_button_pressed() -> void:
	if get_tree().current_scene.scene_file_path == "res://Scenes/Game/clicker_scene.tscn":
		return
	get_tree().change_scene_to_file(clicker_scene)



func _on_stealing_button_pressed() -> void:
	if get_tree().current_scene.scene_file_path == "res://Scenes/Game/steal_travel_scene.tscn":
		return
	get_tree().change_scene_to_file(stealing_scene)
