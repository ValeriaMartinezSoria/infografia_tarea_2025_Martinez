extends CharacterBody2D

signal hit

@export var speed: float = 300.0
@export var jump_velocity: float = -400.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
@onready var state_machine = $AnimationTree.get("parameters/playback")

enum {
	WALK,
	DUCK,
	JUMP,
	IDLE
}

var state = IDLE

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity.y += gravity * delta
		state_machine.travel("Jump")
		
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity
		state_machine.travel("Jump")
		
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * speed
		state_machine.travel("Walk")
		if direction < 0:
			$Sprite2D.scale.x = abs($Sprite2D.scale.x) * -1
		elif direction > 0:
			$Sprite2D.scale.x = abs($Sprite2D.scale.x)
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		state_machine.travel("Idle")
		
	move_and_slide()


func _on_hurtbox_area_entered(area: Area2D) -> void:
	var enemy = area.get_parent()
	
	if enemy and enemy.has_method("invulnerable") and enemy.invulnerable:
		
		return
	
	print("OUCH!")
	emit_signal("hit")


func _on_FeetAttack_area_entered(area: Area2D) -> void:
	var enemy = area.get_parent()
	while enemy:
		if enemy.has_method("get"):  
			var inv = enemy.get("invulnerable")
			if inv != null and inv:  
				enemy.queue_free()
				print("¡Enemigo pisado y eliminado!")
				return
		enemy = enemy.get_parent()
