@tool
class_name StealthArea extends Area2D

const DIM_COLOR = Color(0, 0, 0, 0.5)

@export var grace_time: float = 2.0 # Время форы ТОЛЬКО на входе, чтобы успеть остановиться

var color_rect: ColorRect

func _ready() -> void:
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
	_setup_visuals()

func _process(_delta: float) -> void:
	_update_visual_size()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		# Прячем игрока
		GL.player.set_meta("is_hidden", true)
		# Записываем точное время входа (в миллисекундах) для расчета форы
		GL.player.set_meta("stealth_entry_time", Time.get_ticks_msec())
		GL.player.modulate.a = 0.6 

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if GL.player.has_meta("is_hidden"):
			GL.player.remove_meta("is_hidden")
		if GL.player.has_meta("stealth_entry_time"):
			GL.player.remove_meta("stealth_entry_time")
		GL.player.modulate.a = 1.0

# --- Автогенерация визуала в редакторе (без изменений) ---
func _setup_visuals() -> void:
	color_rect = get_node_or_null("StealthVisualDim") as ColorRect
	if not color_rect:
		color_rect = ColorRect.new()
		color_rect.name = "StealthVisualDim"
		color_rect.color = DIM_COLOR
		color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		color_rect.show_behind_parent = true 
		add_child(color_rect)

func _update_visual_size() -> void:
	if not color_rect: return
	for child in get_children():
		if child is CollisionShape2D and child.shape:
			var shape = child.shape
			if shape is RectangleShape2D:
				var extents = shape.size
				color_rect.size = extents
				color_rect.position = child.position - (extents / 2)
			break
