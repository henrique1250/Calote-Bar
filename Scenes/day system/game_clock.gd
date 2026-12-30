class_name GameClock
extends Node
## Só conta o tempo. Não sabe o que é "dia", bar ou interface.

signal time_changed(hour: int, minute: int)
signal hour_changed(hour: int)
signal finished

## Útil para debug ou um botão de "acelerar".
@export_range(0.0, 20.0, 0.5) var speed: float = 1.0

var _config: DayConfig
var _minutes: float = 0.0


func _ready() -> void:
	set_process(false)


func start(config: DayConfig) -> void:
	assert(config != null and config.is_valid(), "DayConfig inválido")
	_config = config
	_minutes = config.opening_minute()
	set_process(true)
	hour_changed.emit(config.opening_hour)
	time_changed.emit(config.opening_hour, 0)


func stop() -> void:
	set_process(false)


func _process(delta: float) -> void:
	var previous := int(_minutes)
	_minutes = minf(
		_minutes + delta * speed * _config.game_minutes_per_second(),
		_config.closing_minute()
	)
	var current := int(_minutes)
	if current == previous:
		return

	# Laço para não pular horas em caso de travada ou velocidade alta.
	for hour in range(previous / 60 + 1, current / 60 + 1):
		hour_changed.emit(hour)
	time_changed.emit(current / 60, current % 60)

	if current >= _config.closing_minute():
		stop()
		finished.emit()
