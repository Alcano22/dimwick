class_name PlayerStats
extends Node

signal changed

@export var base_values: Dictionary[StatModifier.Stat, float] = {
	StatModifier.Stat.SPEED: 	 	  90.0,
	StatModifier.Stat.FIRE_RATE: 	  2.5,
	StatModifier.Stat.DAMAGE: 		  1.0,
	StatModifier.Stat.RANGE: 	 	  120.0,
	StatModifier.Stat.SHOT_COST: 	  12.0,
	StatModifier.Stat.MAX_LIGHT: 	  100.0,
	StatModifier.Stat.LIGHT_RECHARGE: 10.0,
	StatModifier.Stat.EMBER_DAMAGE:	  0.0,
	StatModifier.Stat.BOUNCES:		  0.0
}

var _items: Array[Item] = []


func add_item(item: Item) -> void:
	_items.append(item)
	changed.emit()
	
	
func get_value(stat: StatModifier.Stat) -> float:
	var added: float = 0.0
	var factor: float = 1.0
	
	for item: Item in _items:
		for modifier: StatModifier in item.modifiers:
			if modifier.stat != stat:
				continue
			match modifier.operation:
				StatModifier.Operation.ADD: 	 added += modifier.value
				StatModifier.Operation.MULTIPLY: factor *= modifier.value
	
	return (base_values[stat] + added) * factor
