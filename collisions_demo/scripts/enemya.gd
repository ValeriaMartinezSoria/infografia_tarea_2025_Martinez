extends Node2D

signal hit_player

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Area2D = $Hitbox

var hit_cooldown: float = 1.0
var hit_timer: float = 0.0
var invulnerable: bool = false  # importante para la gema

func _ready() -> void:
	animation_player.play("Idle")
	if hitbox:
		hitbox.connect("body_entered", Callable(self, "_on_hitbox_body_entered"))
	else:
		print("⚠️ Hitbox no encontrado")

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not invulnerable:
		if hit_timer <= 0.0:
			emit_signal("hit_player")
			hit_timer = hit_cooldown

func _physics_process(delta: float) -> void:
	if hit_timer > 0.0:
		hit_timer -= delta


func _on_activate_zone_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		animation_player.play("Active")

func _on_activate_zone_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		animation_player.play("Idle")
