extends Node2D

const SAVE = preload("res://scripts/save.gd")
@onready var save_script = SAVE.new()

# Position d'apparition du joueur
var SPAWN_POSITION = Vector2(0.0, 508.0)

# Obtenir les dimensions de la fenetre de jeu
var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")
var screen_height = ProjectSettings.get_setting("display/window/size/viewport_height")
@onready var initial_player_position = $player.position

var tutorials = {
	"Se déplacer" : "Utilisez les touches [b]Q[/b] et [b]D[/b] (ou flèche gauche / flèche droite) pour déplacer votre samuraï à gauche et à droite.",
	"Sauter" : "Appuyez sur [b]Espace[/b] pour sauter afin d'atteindre d'autres plateformes. Attention aux chutes dans le vide !",
	"Courir" : "Maintenez [b]Ctrl[/b] tout en vous déplaçant pour courir. La course augmente la hauteur de vos sauts."
}

func _ready():
	$player/Camera2D.set_limits(-1400.0, -1500.0, 2000.0, 1200.0)
	
	$player.set_pause(false)
	
	for tutorial_title in tutorials:
		$tutorial.add_dialog(tutorial_title, tutorials.get(tutorial_title))



func _process(delta: float) -> void:
	
	# Vérifier si le joueur a atteint le panneau de fin de niveau
	
	#print("Objet entré en collision avec le joueur :", $player.get_collision())
	
	if is_instance_valid($tutorial):
		if $tutorial.completed:
			$player.set_pause()
			$tutorial.completed = false
			$tutorial.queue_free()
	
	if not $player.paused:
		if $player.is_out_of_screen():
			print("Le joueur est sorti de l'écran")
			$player.position = $player.latest_ground_position
			$player.dammage(1)
		
		if $level_ending_panel.reached:
			save_script.save_player($player.serialize_data())
			get_tree().change_scene_to_file("res://scenes/levels/level_2.tscn")
