extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var direction = Vector2i.LEFT
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var APPLE = preload("res://scenes/apple.tscn")
var can_apple_spawn = true


@onready var life_bar = $gui/life_bar
var max_life = 1000.0 # Vie maximale du boss
var life = 1000.0

var beaten = false
var attacking = false
var walking = false

@onready var dammage_timer = $gui/life_bar/dammage_timer
@onready var player = get_parent().get_node("player") # Joueur

var relative_to_player_position = Vector2i(0.0, 0.0) # Position du boss relative au joueur

func _ready():
	life_bar.init_health(life)

func update_life_bar(): ## Met à jour l'affichage de la barre de vie du boss, selon sa santé actuelle
	if is_instance_valid(life_bar):
		life_bar._set_health(life)

func is_player_close(): ## Renvoie true si le joueur est à proximité, false sinon
	var distance = abs(position.x - player.position.x)
	#print(distance)
	return distance <= 300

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
	
	$sprite.modulate = Color(1, 0, 0)
	$dammage_timer.start()
	
	$life_regeneration_timer.start()

func regenerate_life() -> void: ## Fait récupérer une partie de sa santé au boss
	if (max_life - life) > 30:
		life += 30
	
	else:
		life = max_life


func is_player_colliding() -> bool: ## Renvoie True si le joueur est en collision avec le boss
	for index in get_slide_collision_count():
		var collision = get_slide_collision(index)
		var body := collision.get_collider()
		return body.name == "player"
	
	return false

func _process(_delta):
	update_life_bar()
	
	print("Animation du boss : ", $sprite.animation)
	
	if is_player_colliding():
		player.dammage(1)
	
	elif is_player_close():
		attacking = true
		walking = false
	
	else:
		attacking = false
		walking = true
	
	update_animation()


func update_animation() -> void: ## Actualise l'animation du boss selon son état
	print("Animation du boss : ", $sprite.animation)
	if attacking and $sprite.animation != "attack":
		$sprite.play("attack")
		$attack_1.play()
	
	elif walking and $sprite.animation != "walk":
		$sprite.play("walk")
		

func update_direction() -> void: ## Met à jour la direction vers laquelle le boss se déplace en fonction sa position par rapport au joueur
	if relative_to_player_position.x < -500:
		direction = Vector2i.LEFT
		$sprite.flip_h = false
		
		if can_apple_spawn:
			# Faire apparaître une pomme à droite du boss
			var apple = APPLE.instantiate()
			apple.add_to_group("food")
			get_parent().add_child(apple)
			add_collision_exception_with(apple)
			apple.position.x = position.x + 300
			apple.position.y = position.y
			can_apple_spawn = false
			$apple_spawned.start()
		
	elif relative_to_player_position.x > 500:
		direction = Vector2i.RIGHT
		$sprite.flip_h = true
		
		
		if can_apple_spawn:
			# Faire apparatre une pomme à gauche du boss
			var apple = APPLE.instantiate()
			apple.add_to_group("food")
			get_parent().add_child(apple)
			add_collision_exception_with(apple)
			apple.position.x = position.x - 300
			apple.position.y = position.y
			can_apple_spawn = false
			$apple_spawned.start()



func _physics_process(delta: float) -> void:
	
	# Le boss chute s'il n'est pas sur le sol
	if not is_on_floor():
		print("Le boss n'est pas sur le sol")
		fall(delta)
	
	# Si le boss est sur le sol, il se déplace
	else:
		print("Le boss est sur le sol et se déplace")
		move()
	
	relative_to_player_position = Vector2i(player.position.x - position.x, player.position.y - position.y)
	print("Position du boss par rapport au joueur : ", relative_to_player_position)
	update_direction()
	move_and_slide()
	
	


func _on_apple_spawned_timeout() -> void:
	can_apple_spawn = true


func _on_dammage_timer_timeout() -> void:
	$sprite.modulate = Color(1, 1, 1)


func _on_life_regeneration_timer_timeout() -> void:
	#regenerate_life()
	pass
