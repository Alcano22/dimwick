class_name StatModifier
extends Resource

enum Stat { SPEED, FIRE_RATE, DAMAGE, RANGE, SHOT_COST, MAX_LIGHT, LIGHT_RECHARGE, EMBER_DAMAGE, BOUNCES }
enum Operation { ADD, MULTIPLY }

@export var stat: Stat = Stat.SPEED
@export var operation: Operation = Operation.ADD
@export var value: float = 0.0
