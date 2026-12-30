class_name DayManager
extends Node
## Controla o ciclo: ABERTO -> FECHANDO -> ENCERRADO -> próximo dia.

enum Phase { IDLE, OPEN, CLOSING, ENDED }

signal day_started(day: int)
## Fim do expediente: pare de gerar clientes, mas termine os atendimentos.
signal closing_started(day: int)
signal day_ended(day: int)

@export var clock: GameClock
## Índice 0 = dia 1. Depois do último item, ele se repete.
@export var schedule: Array[DayConfig] = []
@export var autostart: bool = true

var current_day: int = 1
var phase: Phase = Phase.IDLE

var _closing_holds: Dictionary = {}


func _ready() -> void:
	assert(clock != null, "DayManager precisa de um GameClock")
	clock.finished.connect(_on_clock_finished)
	if autostart:
		# Deferred: todos os nós conectam os sinais antes do dia começar.
		start_day.call_deferred()


func start_day() -> void:
	if phase == Phase.OPEN or phase == Phase.CLOSING:
		return
	_closing_holds.clear()
	phase = Phase.OPEN
	day_started.emit(current_day)
	clock.start(_config_for(current_day))


func advance_to_next_day() -> void:
	if phase != Phase.ENDED:
		return
	current_day += 1
	start_day()


## Impede o dia de encerrar enquanto `owner` estiver ocupado (ex.: um cliente).
func hold_closing(owner: Object) -> void:
	_closing_holds[owner.get_instance_id()] = true


func release_closing(owner: Object) -> void:
	_closing_holds.erase(owner.get_instance_id())
	_try_end_day()


func _config_for(day: int) -> DayConfig:
	if schedule.is_empty():
		return DayConfig.new()
	return schedule[mini(day, schedule.size()) - 1]


func _on_clock_finished() -> void:
	phase = Phase.CLOSING
	closing_started.emit(current_day)
	_try_end_day()


func _try_end_day() -> void:
	if phase != Phase.CLOSING or not _closing_holds.is_empty():
		return
	phase = Phase.ENDED
	day_ended.emit(current_day)
