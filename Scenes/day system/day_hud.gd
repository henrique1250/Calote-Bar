class_name DayHud
extends CanvasLayer
## Exibe o estado do dia e faz a transição de início/fim (fade + pausa).

@export var day_manager: DayManager
## O relógio na tela avança de N em N minutos, para não ficar piscando.
@export_range(1, 30) var minute_step: int = 10
@export_range(0.0, 5.0, 0.1, "suffix:s") var fade_out_duration: float = 2.0
@export_range(0.0, 5.0, 0.1, "suffix:s") var fade_in_duration: float = 1.5


@onready var day_label: Label = $day_label
@onready var time_label: Label = $time_label

var _day_label := Label.new()
var _time_label := Label.new()
var _fade := ColorRect.new()
var _summary := CenterContainer.new()
var _summary_label := Label.new()
var _next_button := Button.new()
var _tween: Tween


func _ready() -> void:
	assert(day_manager != null, "DayHud precisa de um DayManager")
	# A HUD continua rodando com o jogo pausado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Fica por cima das outras interfaces.
	layer = 100
	_build_ui()
	day_manager.day_started.connect(_on_day_started)
	day_manager.closing_started.connect(_on_closing_started)
	day_manager.day_ended.connect(_on_day_ended)
	day_manager.clock.time_changed.connect(_on_time_changed)
	_next_button.pressed.connect(_on_next_pressed)


func _build_ui() -> void:
	# A ordem importa: texto do topo, película escura e, por cima, o resumo.
	var header := VBoxContainer.new()
	header.position = Vector2(24, 16)
	header.add_child(_day_label)
	header.add_child(_time_label)
	time_label.add_theme_font_size_override("font_size", 32)
	add_child(header)

	_fade.color = Color.BLACK
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var box := VBoxContainer.new()
	_summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_summary_label)
	box.add_child(_next_button)
	_summary.add_child(box)
	add_child(_summary)
	_summary.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_summary.hide()


## Anima a película até a opacidade desejada e chama `on_finished` ao terminar.
func _fade_to(alpha: float, duration: float, on_finished: Callable) -> void:
	if _tween:
		_tween.kill()
	# Bloqueia cliques no jogo durante a transição.
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	_tween = create_tween()
	_tween.tween_property(_fade, "modulate:a", alpha, duration).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(on_finished)


func _on_day_started(day: int) -> void:
	day_label.text = "Dia %d" % day
	_summary.hide()
	get_tree().paused = true
	_fade.modulate.a = 1.0
	_fade_to(0.0, fade_in_duration, _resume_game)


func _resume_game() -> void:
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_tree().paused = false


func _on_time_changed(hour: int, minute: int) -> void:
	time_label.text = "%02d:%02d" % [hour, minute - minute % minute_step]


func _on_closing_started(_day: int) -> void:
	day_label.text += " - Fechando..."


func _on_day_ended(day: int) -> void:
	get_tree().paused = true
	_summary_label.text = "Fim do dia %d" % day
	_next_button.text = "Começar dia %d" % (day + 1)
	_fade_to(1.0, fade_out_duration, _show_summary)


func _show_summary() -> void:
	_summary.show()
	_next_button.grab_focus()


func _on_next_pressed() -> void:
	_summary.hide()
	day_manager.advance_to_next_day()
