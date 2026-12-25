class_name Item
extends Resource

@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var modifiers: Array[StatModifier] = []
@export var companion_scene: PackedScene
