extends Button

@onready var button = $"."
@onready var sprite = $"../Sprite"

var passive_earn_thread: Thread # Создание переменной потока для пассивного дохода

# Функция готовности для сетапа потока
func _ready() -> void:
	passive_earn_thread = Thread.new() # Создание ботока в заготовленной переменной
	passive_earn_thread.start(Callable(self, "_passive")) # Старт потока в самом себе и присваивание ему метода _passive

# Обработка нажатия на персонажа (Мелла)
func _on_pressed() -> void:
	GLOB.MONEY += GLOB.MULTIPLIER["CLICK"]
	print("Деньги после клика: ",str(GLOB.MONEY))

# Обработка потока пассивного дохода (passive_earn_thread)
func _passive() -> void:
	OS.delay_msec(1000) # Задержка при запуске для более эстетичного отображения денег при заходе
	
	# Создание бесконечного цикла потока
	while true:
		GLOB.MONEY += GLOB.MULTIPLIER["PASSIVE"] # Прибавление множителя к глобальным деньгам
		print("Деньги после прибавления пассив. дохода: ",str(GLOB.MONEY))
		GLOB.money_passive_tick.emit.call_deferred() # Вызов сигнала для обработки анимации и звука
		
		OS.delay_msec(1000) # Задержка 1 секунду (1000 милисекунд)
