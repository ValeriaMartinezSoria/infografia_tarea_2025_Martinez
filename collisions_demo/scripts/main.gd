extends Node2D

@onready var door: Area2D = $Door
@onready var life_label: Label = $CanvasLayer/LifeLabel
@onready var time_label: Label = $CanvasLayer/TimeLabel
@onready var game_timer: Timer = $CanvasLayer/GameTimer
@onready var player = $Player
@onready var enemy2 = $EnemyA2
@onready var enemy3 = $EnemyA3
@onready var gem = $Gem
@onready var win_label: Label = $CanvasLayer/WinLabel
@onready var retry_button: Button = $CanvasLayer/RetryButton
@onready var invulnerable_label: Label = $CanvasLayer/InvulnerableLabel
var invulnerable_time_left: float = 0.0

const MAIN_SCENE_PATH = "res://scenes/main.tscn"

var life: int = 3
var time_left: int = 60  

var enemies = []  
var enemies_invulnerable: bool = false

func _ready() -> void:

	$Key.collected.connect(on_key_collected)

	
	if gem:
		gem.connect("gem_collected", Callable(self, "_on_gem_collected"))
	else:
		print("⚠️ Gem no encontrada, revisa la ruta")

	
	enemies = []
	if enemy2:
		enemies.append(enemy2)
		enemy2.connect("hit_player", Callable(self, "_on_enemy_hit_player"))
	if enemy3:
		enemies.append(enemy3)
		enemy3.connect("hit_player", Callable(self, "_on_enemy_hit_player"))

	
	life_label.text = "Vida: %d" % life
	time_label.text = "Tiempo: %d" % time_left
	game_timer.wait_time = 1.0
	game_timer.start()
	game_timer.timeout.connect(on_timer_tick)

	
	player.connect("hit", Callable(self, "_on_player_hit"))
	door.connect("player_entered_door", Callable(self, "_on_player_wins"))
	
	
	retry_button.visible = false
	retry_button.connect("pressed", Callable(self, "_on_retry_pressed"))
	retry_button.connect("pressed", Callable(self, "_on_retry_pressed"))
	

func _on_enemy_hit_player():
	if not enemies_invulnerable:
		life -= 1
		life_label.text = "Vida: %d" % life
		if life <= 0:
			game_over()

func on_key_collected():
	door.open()

# Cada segundo
func on_timer_tick():
	time_left -= 1
	time_label.text = "Tiempo: %d" % time_left
	if time_left <= 0:
		game_over()

func game_over():
	win_label.text = "GAME OVER"
	win_label.visible = true
	retry_button.visible = true
	retry_button.grab_focus()  
	game_timer.stop()           
	# No pausamos la escena, así el botón seguirá funcionando


func _on_retry_pressed():
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_gem_collected():
	enemies_invulnerable = true
	invulnerable_time_left = 5.0  
	invulnerable_label.text = "Invulnerable: %.1f s" % invulnerable_time_left

	print("¡Enemigos invulnerables por 5 segundos!")

	
	for enemy in enemies:
		if enemy: 
			enemy.invulnerable = true

	
	var t = Timer.new()
	t.wait_time = 5.0
	t.one_shot = true
	add_child(t)
	t.start()
	t.timeout.connect(Callable(self, "_end_invulnerable"))

func _end_invulnerable():
	enemies_invulnerable = false
	for enemy in enemies:
		if enemy:
			enemy.invulnerable = false
	print("¡Enemigos ya pueden hacer daño otra vez!")
	
func _on_player_hit():
	if not enemies_invulnerable:
		life -= 1
		life_label.text = "Vida: %d" % life
		print("Vida restante: %d" % life)
		if life <= 0:
			game_over()
			
func _on_player_wins():
	print("¡Ganaste!") 
	win_label.visible = true   
	get_tree().paused = true




func _process(delta: float) -> void:
	if enemies_invulnerable:
		invulnerable_time_left -= delta
		if invulnerable_time_left < 0:
			invulnerable_time_left = 0
		invulnerable_label.text = "Invulnerable: %.1f s" % invulnerable_time_left
	else:
		invulnerable_label.text = ""  
