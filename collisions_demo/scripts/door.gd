extends Node2D  # cambiamos a Node2D porque ya no necesitamos Area2D

signal player_entered_door

@export var open_texture: Texture2D
@export var closed_texture: Texture2D
var is_open = false

@onready var player = get_node("/root/Main/Player")  
@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	sprite.texture = closed_texture

func open():
	sprite.texture = open_texture
	is_open = true

func _process(delta):
	if is_open and player:
		# Rectángulo basado en posición y tamaño del sprite de la puerta
		var door_rect = Rect2(global_position - sprite.texture.get_size()/2, sprite.texture.get_size())
		if door_rect.has_point(player.global_position):
			print("Jugador tocó la puerta abierta")
			emit_signal("player_entered_door")
