extends Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	GL.level["clicks"] += 1
	print(GL.level, " после клика")
	# 2. Проверяем, набралось ли нужное количество кликов для получения XP
	if GL.level["clicks"] >= GL.level["earn"][0]:
		GL.level["exp"][0] += 1
		GL.level["clicks"] = 0 # Сбрасываем клики в 0 (обычно лучше начинать с нуля, а не с 1)
		
	# 3. Проверяем, набралось ли XP для повышения уровня (выполняется сразу)
	if GL.level["exp"][0] >= GL.level["exp"][1]:
		GL.level["level"] += 1
		GL.level["exp"][0] = 0 # Сбрасываем текущий опыт
		GL.level["exp"][1] += 25
		# Здесь можно увеличить GL.level["exp"][1] или GL.level["earn"][0], чтобы усложнить следующий уровень
		
