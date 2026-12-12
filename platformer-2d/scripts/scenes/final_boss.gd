extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var direction = Vector2i.LEFT
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var life_bar = $gui/life_bar
var max_life = 200.0 # Vie maximale du boss
var life = 200.0

var beaten = false
var attacking = false

@onready var dammage_timer = $gui/life_bar/dammage_timer

func _ready():
	life_bar.init_health(life)

func update_life_bar(): ## Met à jour l'affichage de la barre de vie du boss, selon sa santé actuelle
	if is_instance_valid(life_bar):
		life_bar._set_health(life)


func set_gui_visibility(show_gui:bool=true) -> void: ## Affiche ou cache la barre de vie ainsi que le nom du boss
	$gui.visible = show_gui

func fall(delta:float) -> void: ## Fait tomber le boss
	velocity.y += gravity * delta
	

func move() -> void: ## Fait se déplacer le boss à gauche ou à droite selon sa direction actuelle
	velocity = Vector2(direction.x, 0.0) * SPEED


func dammage(points:int) -> void: ## Réduit la vie du boss d'autant de points que la valeur passée en paramètre
	life -= points
	
	if life <= 0:
		beaten = true

func _process(_delta):
	update_life_bar()

func _physics_process(delta: float) -> void:
	
	# Le boss chute s'il n'est pas sur le sol
	if not is_on_floor():
		print("Le boss n'est pas sur le sol")
		fall(delta)
	
	# Si le boss est sur le sol, il se déplace
	else:
		print("Le boss est sur le sol et se déplace")
		move()
		$sprite.play("walk")
	
	move_and_slide()

func _on_sprite_animation_finished() -> void:
	
	# Actualiser l'animation selon l'état du boss
	if attacking:
		$sprite.play("attack")
		$attack_1.play()
	
	
