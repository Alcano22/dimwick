class_name ItemBar
extends HBoxContainer


func add_item(item: Item) -> void:
	var icon: TextureRect = TextureRect.new()
	icon.texture = item.icon
	add_child(icon)
