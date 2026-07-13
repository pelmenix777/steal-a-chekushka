extends Control

@onready var coin_label = $CoinLabel
@onready var chekushka_name = $ChekushkaLabel
var color_tween: Tween

func _ready() -> void:
	GL.passive_ticked.connect(_on_passive_ticked)
	GL.data_loaded.connect(_on_data_loaded)

func _process(_delta: float) -> void:
	coin_label.text = "%s$" % compress_val(GL.money)
	chekushka_name.text = "%s" % compress_val(GL.chekushkas)

func _on_data_loaded() -> void:
	coin_label.text = "%s$" % compress_val(GL.money)
	chekushka_name.text = "%s" % compress_val(GL.chekushkas)

func _on_passive_ticked() -> void:
	# Сначала останавливаем прошлый твин, если он ещё работает
	if color_tween and color_tween.is_running():
		color_tween.kill()
	
	# Окрашиваем текст в зелёный перед началом анимации
	coin_label.modulate = Color.GREEN
		
	# Создаём и запускаем плавный возврат к белому цвету
	color_tween = create_tween()
	color_tween.tween_property(coin_label, "modulate", Color.WHITE, 0.5)
	# На случай, если доход стал равен 0, принудительно возвращаем белый цвет

func compress_val(val: int) -> String:
	if val >= 1_000_000_000_000_000:
		return String.num(val / 1000000000000000.0, 2) + " Q" 
	elif val >= 1_000_000_000_000:
		return String.num(val / 1000000000000.0, 2) + " T" 
	if val > 1_000_000_000:
		return String.num(val / 1000000000.0, 2) + " B" 
	return str(val)
