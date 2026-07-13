extends VBoxContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_settings_toggle_button_pressed() -> void:
	$"..".toggle_cur_container($".", "settings")


func _on_wipe_data_settings_button_pressed() -> void:
	GL.clear_game()
	get_tree().quit()
