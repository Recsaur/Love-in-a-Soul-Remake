extends Node2D

var contacts = []
var line_half_length = 25.0

func _draw() -> void:
	for c in contacts:
		var tangent = c.normal.orthogonal()
		var start = c.pos - tangent * line_half_length
		var end = c.pos + tangent * line_half_length
		draw_line(start, end, Color.AZURE, 2.0)
