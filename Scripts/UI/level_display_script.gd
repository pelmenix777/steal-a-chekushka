extends Control

@onready var level_label = $LevelLabel
@onready var exp_label = $ExpLabel
@onready var exp_fill_bar = $ExpFillBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	exp_fill_bar.value = 0
	_update_exp_display()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_update_exp_display()

func _update_exp_display() -> void:
	# Безопасно проверяем, есть ли нужный ключ в глобальном словаре, чтобы игра не вылетала
	if not GL.level.has("clicks") or not GL.level.has("earn"):
		return
		
	# Обновляем текст уровня и опыта
	exp_label.text = "%d/%sxp" % [GL.level["exp"][1], GL.level["exp"][0]]
	level_label.text = str(GL.level["level"])
	
	# Защита от деления на ноль: проверяем, что earn[0] больше нуля
	var max_value = GL.level["earn"][0]
	if max_value > 0:
		exp_fill_bar.value = floori((float(GL.level["clicks"]) / max_value) * 100)
	else:
		exp_fill_bar.value = 0
