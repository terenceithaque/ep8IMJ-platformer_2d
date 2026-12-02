extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$player/Camera2D.set_limits(-2000, -4000, 5000, 2000)
	$intro_text.add_dialog("", "Vous avez pénétré le palais royal ! Cependant, vous ressentez quelque chose de très inhabituel, qu'il n'y aura pas de retour en arrière... Suivez votre instinct, et faites vos preuves !")
	$player.set_pause(false)

func _process(delta:float) -> void:
	
	if is_instance_valid($intro_text):
		if $intro_text.completed:
			$player.set_pause()
			$intro_text.completed = true
			$intro_text.queue_free()
		
	if not $player.paused:
		if $player.is_out_of_screen():
			$player.dammage(1)
			$player.position = $player.latest_ground_position
