extends ProgressBar

@onready var timer = $dammage_timer
@onready var dammage_bar = $dammage_bar

var health = 0 : set = _set_health

func _set_health(new_health): ## Définit la valeur de la barre de santé du boss comme étant new_health
	var prev_health = health # On récupère la santé actuelle du boss
	print("Santé du boss avant les dégâts : ", prev_health)
	health = min(max_value, new_health)
	print("Santé du boss avec dégâts pris en compte : ", health)
	value = health
	
	# On libère la barre de santé du jeu si la vie du boss est inférieure ou égale à 0
	if health <= 0:
		queue_free()
	
	# Si le boss a pris des dégats, lancer le timer de la barre de dégats
	if health < prev_health:
		timer.start()
	
	# Si le boss a récupéré des points de vie
	else:
		dammage_bar.value = health
	

func init_health(_health): ## Initialise la barre de vie du boss, définissant la valeur maximale de la barre comme étant _health
	health = _health
	max_value = health
	value = health
	dammage_bar.max_value = health
	dammage_bar.value = health


func _on_dammage_timer_timeout() -> void:
	dammage_bar.value = health
