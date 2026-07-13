extends TextureButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pressed() -> void:
	if GL.player:
		print(GL.equipped_rare_chekushka)
		if GL.equipped_rare_chekushka == "Скоростная чекушка":
			print("ЩИТ ЭКИПИРОВАН")
			GL.equipped_rare_chekushka = "Защитная чекушка"
			texture_normal = GL.owned_chekushkas["Защитная чекушка"].icon.texture
		elif GL.equipped_rare_chekushka == "Защитная чекушка":
			print("СКОРОСТЬ ЭКИПИРОВАНА")
			GL.equipped_rare_chekushka = "Скоростная чекушка"
			texture_normal = GL.owned_chekushkas["Скоростная чекушка"].icon.texture
