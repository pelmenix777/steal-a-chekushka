extends Control

@onready var container = $ScrollContainer
@onready var vbox_container = $ScrollContainer/VBoxContainer

var chekushka_button_template = preload("res://Scenes/UI/chekushka_button_template_scene.tscn")


func _ready() -> void:
	GL.close_UIs.connect(_on_close_UIs)
	GL.rare_chekushka_added.connect(_on_chekushka_added)
	GL.close_UIs.emit.call_deferred(null)

func _on_close_UIs(ignored_ui: ScrollContainer) -> void:
	if not ignored_ui or ignored_ui != container:
		container.visible = false
		container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_chekushka_added() -> void:
	for chekushka in GL.owned_chekushkas:
		print(chekushka)


func _on_chekushkas_button_pressed() -> void:
	GL.close_UIs.emit.call_deferred(container)
	GL.toggle_panel(container)
