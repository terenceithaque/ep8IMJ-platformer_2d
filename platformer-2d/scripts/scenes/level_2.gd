extends Node2D

const SAVE = preload("res://scripts/save.gd")
@onready var save_script = SAVE.new()

var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")
var screen_height = ProjectSettings.get_setting("display/window/size/viewport_height")
@onready var initial_player_position = $player.position
@onready var coins = get_tree().get_nodes_in_group("coins")
@onready var food = get_tree().get_nodes_in_group("food")

var tutorials = {
	"Ramasser des pièces" : "Ramassez les pièces et collectez-en jusqu'à ce que votre jauge soit remplie. Une fois cela fait, appuyez sur [b]Entrée[/b] pour lancer [b]un projectile[/b].",
	"Se battre" : "Appuyez sur [b]H[/b] pour vous battre contre le squelette. Votre jauge de vie est visible en haut à gauche, les ennemis pouvant également vous blesser.",
	"Se soigner" : "Vous pourrez ramasser des [b]pommes[/b] sur votre chemin. Consommez-les pour regagner de la vie"
}

func _ready() -> void:
	$music.play()
	"""var background_image = get_node("canvas/background_image")
	var background_image_scale = screen_width / background_image.texture.get_size().x"""
	
	for tutorial_title in tutorials:
		$tutorial.add_dialog(tutorial_title, tutorials.get(tutorial_title))
	
	$player.set_pause(false)
	var camera = get_node("player/Camera2D")
	camera.limit_left = -400.0
	camera.limit_top = -1500.0
	camera.limit_right = 1500.0
	camera.limit_bottom = 1200.0
	
	save_script.save_player($player.serialize_data())
	
	#background_image.set_scale(Vector2(background_image_scale, background_image_scale))
	
	for coin in coins:
		$skeleton.add_collision_exception_with(coin)
	
	for feeding in food:
		$skeleton.add_collision_exception_with(feeding)
	
	add_items_to_save()
	
	print(get_tree().get_nodes_in_group("save"))
	

func add_items_to_save() -> void: ## Ajoute tous les items du niveau dans le groupe "save"
	for coin in coins:
		coin.add_to_group("save")
	
	for feeding in food:
		feeding.add_to_group("save")


func serialize_nodes() -> Dictionary: ## Regroupe les données de tous les noeuds du groupe "save" dans un dictionnaire
	var data = {}
	
	for node in get_tree().get_nodes_in_group("save"):
		data[node.name] = node.serialize_data()
	
	return data

func load_state(save_dict:Dictionary) -> void: ## Charge et actualise l'état des objets du niveau selon les données de sauvegarde
	
	for item_node in save_dict:
		print(item_node)

func _process(delta:float) -> void:
	
	coins = get_tree().get_nodes_in_group("coins")
	
	var player_projectiles = $player.get_active_projectiles()
	
	if has_node("tutorial"):
		if is_instance_valid($tutorial):
			if $tutorial.completed:
				$player.set_pause()
				$tutorial.completed = false
				$tutorial.queue_free()
	
	
	if $player.is_out_of_screen():
		#print("Le joueur est sorti de l'écran")
		$player.position =  $player.latest_ground_position
		$player.dammage(1)
	
	
	
	
	# Ne mettre à jour l'état du niveau que si le jeu n'est pas en pause
	if not $player.paused:
		if has_node("skeleton"):
			
			$skeleton/change_direction_timer.paused = false
				
			if not $skeleton.is_processing():
				$skeleton.set_process(true)
				
				
			# Désactiver le squelette s'il sort de la fenetre
			if $skeleton.is_out_of_window():
				#$skeleton.set_process(false)
				$skeleton.queue_free()
				#print("Le squelette est sorti de l'écran et a été désactivé")
			
			
			if $skeleton.is_player_colliding() and $skeleton.attacking:
				$player.dammage(1)
			
			if $skeleton.is_player_colliding() and $player.attacking:
				$skeleton.dammage($player.attack_dammage)
		
		
		# Vérifier si le squelette entre en collision avec un projectile du joueur
		
		for projectile in player_projectiles:
			
			if is_instance_valid($skeleton):
				if projectile.get_collider_name() == $skeleton.name:
					$skeleton.dammage(5)
					projectile.queue_free()
			
		# Vérifier si le joueur récupère une pièce
		
		for coin in coins:
			
			if $player.get_collision() == coin.name:
				
				if is_instance_valid(coin):
					if not coin.collected:
						$player.increase_coin(5)
						coin.collect()
						coin.remove_from_group("coins")
						print(get_tree().get_nodes_in_group("save"))
		
		# Vérifier si le joueur mange de la nourriture
		for feeding in food:
			if $player.get_collision() == feeding.name:
				
				if not feeding.consumed:
					feeding.consumed = true
					feeding.play_bite_sound()
					feeding.dissapear()
					feeding.remove_from_group("food")
					$player.increase_life(4)
			
		if $level_ending_panel.reached:
			save_script.save_player($player.serialize_data())
			save_script.save_level(Global.player_name, serialize_nodes())
			print("Le joueur a atteint la fin du niveau")
			get_tree().change_scene_to_file("res://scenes/levels/level_3.tscn") # Passer au niveau 3
		
	else:
		if has_node("skeleton"):
			$skeleton.set_process(false)
			$skeleton/change_direction_timer.stop()
		
		for coin in coins:
			coin.set_process(false)
