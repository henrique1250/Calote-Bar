class_name DayConfig
extends Resource
## Regras de um dia. Crie arquivos .tres para variar o ritmo sem mexer no código.

@export_range(0, 23) var opening_hour: int = 8
@export_range(1, 24) var closing_hour: int = 18
## Duração real do expediente, em segundos (360 = 6 min, ou 36 s por hora do jogo).
@export_range(30.0, 1800.0, 10.0, "suffix:s") var real_duration: float = 360.0


func opening_minute() -> int:
	return opening_hour * 60


func closing_minute() -> int:
	return closing_hour * 60


func game_minutes_per_second() -> float:
	return (closing_minute() - opening_minute()) / real_duration


func is_valid() -> bool:
	return closing_hour > opening_hour and real_duration > 0.0
