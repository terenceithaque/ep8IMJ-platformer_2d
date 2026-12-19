extends Node2D

const SAVE = preload("res://scripts/save.gd")
@onready var save_script = SAVE.new()

var before_final_fight_discussion_started = false
var after_final_fight_discussion_started = false
var final_fight_started = false
var final_fight_ended = false

var boss_zone_crossed = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$player/Camera2D.set_limits(-2000, -4000, 5000, 2000)
	$intro_text.add_dialog("", "Vous avez pénétré le palais royal ! Cependant, vous ressentez quelque chose de très inhabituel, qu'il n'y aura pas de retour en arrière... Suivez votre instinct, et faites vos preuves !")
	$player.set_pause(false)
	
	$before_final_fight_discussion.maintain_incomplete = true
	$after_final_fight_discussion.maintain_incomplete = true
	
	$final_boss.set_gui_visibility(false) # La barre de vie du boss est cachée tant que le joueur n'entre pas dans l'arène
	$final_boss.set_physics_process(false)
	
	save_script.save_player($player.serialize_data())
	
	var coins = get_tree().get_nodes_in_group("coins")
	var enemies = get_tree().get_nodes_in_group("enemies")
	
	for enemy in enemies:
		for coin in coins:
			enemy.add_collision_exception_with(coin)


func _process(delta:float) -> void:
	
	var enemies = get_tree().get_nodes_in_group("enemies")
	var food = get_tree().get_nodes_in_group("food")
	var coins = get_tree().get_nodes_in_group("coins")
	
	# Projectiles lancés par le joueur
	var projectiles = $player.get_active_projectiles()
		
	if has_node("intro_text"):
		if is_instance_valid($intro_text):
			if $intro_text.completed:
				$player.set_pause()
				$intro_text.completed = true
				$intro_text.queue_free()
	
	if has_node("before_final_fight_discussion"):
		if $before_final_fight_discussion.completed:
			$player.paused = false
			$before_final_fight_discussion.completed = true
			$before_final_fight_discussion.queue_free()
			$final_boss.set_process(true)
			$final_boss.set_physics_process(true)
			$music.stream = load("res://assets/music/final_boss.mp3")
			$music.finished.connect($music.play)
			$music.play()
			final_fight_started = true
	
	if $after_final_fight_discussion.completed:
		get_tree().change_scene_to_file("res://scenes/end_credits.tscn")
	
	
	if has_node("final_boss"):
		if is_instance_valid($final_boss):
			if $final_boss.beaten:
				$final_boss.queue_free()
				final_fight_ended = true
		
	if not $player.paused:
		if $player.is_out_of_screen():
			$player.dammage(1)
			$player.position = $player.latest_ground_position
		
		if has_node("final_boss"):
			if is_instance_valid($final_boss):
				if (not $final_boss.is_physics_processing()) and final_fight_started:
					$final_boss.set_process(true)
					$final_boss.set_physics_process(true)
		
		for enemy in enemies:
			if is_instance_valid(enemy):
				if not enemy.is_processing():
					enemy.set_process(true)
					
				if enemy.is_player_colliding() and enemy.attacking:
					$player.dammage(1)
				
				if enemy.is_player_colliding() and $player.attacking:
					enemy.dammage($player.attack_dammage)
				
				for projectile in projectiles:
					if projectile.get_collider_name() == enemy.name:
						enemy.dammage(10)
						projectile.queue_free()
		
		for feeding in food:
			if is_instance_valid(feeding):
				if $player.get_collision() == feeding.name:
					feeding.play_bite_sound()
					feeding.dissapear()
					$player.increase_life(4)
					feeding.remove_from_group("food")
					
		
		for coin in coins:
			if is_instance_valid(coin):
				if $player.get_collision() == coin.name:
					if not coin.collected:
						$player.increase_coin(5)
						coin.collect()
						coin.remove_from_group("coins")
		
		if final_fight_started and not final_fight_ended:
			if has_node("final_boss"):
				if is_instance_valid($final_boss):
					if $final_boss.is_player_colliding() and $player.attacking:
						$final_boss.dammage($player.attack_dammage)
			
			for projectile in projectiles:
				
				if has_node("final_boss"):
					if is_instance_valid($final_boss):
						if projectile.get_collider_name() == $final_boss.name:
							$final_boss.dammage(40)
							projectile.queue_free()
		
		elif final_fight_ended:
			
			if not after_final_fight_discussion_started:
				$after_final_fight_discussion.maintain_incomplete = false
				
				$princess.position.x -= 100 # La princesse sort de sa cellule
				$after_final_fight_discussion.add_dialog("Princesse Cheap", 
				"Merci " + Global.player_name + " !")
				$after_final_fight_discussion.add_dialog("Princesse Cheap", "Tu as éradiqué une menace qui planait sur le royaume.")
				$after_final_fight_discussion.add_dialog("Princesse Cheap", 
				"Tu mérites d'être promu pour tes actes de bravoure dignes des plus grands samuraïs de l'époque contemporaine. Je vais demander à mon père d'organiser la cérémonie dès ce soir. Bien joué, mon héros !")
				
				print("Discussion après combat final terminée : ", $after_final_fight_discussion.completed)
				after_final_fight_discussion_started = true
	
	
	else:
		
		# Mettre les ennemis en pause
		for enemy in enemies:
			if is_instance_valid(enemy):
				enemy.set_process(false)
		
		if not final_fight_ended:
			# Mettre le boss en pause
			$final_boss.set_process(false)
			$final_boss.set_physics_process(false)


func _on_boss_area_body_entered(body: Node2D) -> void:
	print(body.name, " est entré dans la zone du boss final")
	
	# Si le joueur est entré dans la zone du boss final
	if body.name == "player":
		
		if not boss_zone_crossed:
			$music.seek(200.0) # Terminer la musique du niveau
			$final_boss.set_gui_visibility(true) # Afficher la barre de vie du boss
			
			if has_node("before_final_fight_discussion"):
				$before_final_fight_discussion.add_dialog("Princesse Cheap",
				"Au secour, " + Global.player_name + " ! Ce monstre va me tuer si tu n'interviens pas tout de suite !")
					
				$before_final_fight_discussion.add_dialog("Rojj Le Noir",
				"Grâce à votre chère princesse, je vais pouvoir canaliser le pouvoir de l'économie, le royaume sera endetté à jamais. AHAHAHAH !")
				before_final_fight_discussion_started = true
				
				$before_final_fight_discussion.maintain_incomplete = false
			
			boss_zone_crossed = true
