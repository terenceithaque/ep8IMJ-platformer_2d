extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@onready var life_bar = $life_bar
var max_life = 200.0 # Vie maximale du boss
var life = 200.0

var attacking = true

@onready var dammage_timer = $life_bar/dammage_timer

func _ready():
	life_bar.init_health(life)
	$sprite.play("attack")

func update_life_bar(): ## Met à jour l'affichage de la barre de vie du boss, selon sa santé actuelle
	if is_instance_valid(life_bar):
		life_bar._set_health(life)


func _on_decrease_life_bar_timeout() -> void:
	life -= 20
	print("Vie du boss : ", life)

func _process(_delta):
	update_life_bar()


func _on_sprite_animation_finished() -> void:
	
	# Actualiser l'animation selon l'état du boss
	if attacking:
		$sprite.play("attack")
		$attack_1.play()
	
	
