extends Area2D

signal gem_collected

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body: Node):
	if body is CharacterBody2D:
		emit_signal("gem_collected")
		queue_free() 
