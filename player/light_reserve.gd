class_name LightReserve
extends Node

@export var maximum: float = 100.0
@export var recharge_per_second: float = 10.0
@export var recharge_delay: float = 1.0

var _current: float = 0.0
var _delay_left: float = 0.0


func _ready() -> void:
	_current = maximum
	
	
func _physics_process(delta: float) -> void:
	_delay_left = maxf(_delay_left - delta, 0.0)
	if _delay_left == 0.0:
		restore(recharge_per_second * delta)
		
		
func try_spend(amount: float) -> bool:
	if _current < amount:
		return false
		
	_current -= amount
	_delay_left = recharge_delay
	return true
	

func restore(amount: float) -> void:
	_current = minf(_current + amount, maximum)
	
	
func refill() -> void:
	_current = maximum
	
	
func get_ratio() -> float:
	return _current / maximum
