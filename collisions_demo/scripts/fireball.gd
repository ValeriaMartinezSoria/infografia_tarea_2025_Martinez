extends Area2D

@export var direction: Vector2 = Vector2.ZERO
@export var speed: float = 0

func _physics_process(delta: float) -> void:
	position += direction * speed * delta


func _on_area_entered(area: Area2D) -> void:
	if area.get_parent().name == "Player" or area.get_parent() == get_node("/root/Main/Player"):
		area.get_parent().emit_signal("hit")
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.emit_signal("hit")
	queue_free()
