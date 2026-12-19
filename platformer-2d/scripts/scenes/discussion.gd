extends Node2D
const DIALOG = preload("res://scenes/dialog_box.tscn")

var current_dialog_index = 0 # Indice du dialogue affiché actuellement
var completed = false
var maintain_incomplete = false # Si True, maintient le dialogue dans un état incomplet (non terminé).

func add_dialog(dialog_speaker:String, dialog_text:String) -> void: ## Crée une nouvelle boîte de dialogue, définie par le personnage qui le prononce (speaker) et son texte, et l'ajoute dans le groupe des dialogues de la discussion.
	var dialogs = get_tree().get_nodes_in_group("dialogs")
	var dialog = DIALOG.instantiate()
	dialog.connect("ready", func():dialog.set_speaker_name(dialog_speaker))
	dialog.dialog_text = dialog_text
	print("Texte du dialogue : ", dialog.dialog_text)
	add_child(dialog)
	dialog.add_to_group("dialogs")

func display_current_dialog() -> void: ## Affiche le dialogue actuel en masquant les autres
	var dialogs = get_tree().get_nodes_in_group("dialogs")
	
	
	for i in range(len(dialogs)):
		var dialog = dialogs[i]
		var dialog_panel = dialog.get_node("CanvasLayer/dialog")
		if i == current_dialog_index:
			print(i, " est l'indice du dialogue courant")
			if not dialog_panel.visible and not dialog.next_button_clicked:
				dialog_panel.visible = true
		
		else:
			dialog_panel.visible = false
			

func set_current_dialog_index(index:int=0) -> void: ## Redéfinit l'indice du dialogue actuel comme celui passé en paramètre.
	current_dialog_index = index

func next_dialog_exists() -> bool: ## Renvoie true si le dialogue suivant existe dans le groupe dialogs, false sinon
	var dialogs = get_tree().get_nodes_in_group("dialogs")
	var next_dialog_index = current_dialog_index + 1
	return next_dialog_index in range(len(dialogs))

func _ready():
	
	"""var dialogs = get_tree().get_nodes_in_group("dialogs")
	var current_dialog = dialogs[current_dialog_index]
	current_dialog.writting_enabled = true"""
	pass
	

func _process(delta: float) -> void:
	display_current_dialog()
	
	var dialogs = get_tree().get_nodes_in_group("dialogs")
	
	# Actualiser le dialogue
	
	if len(dialogs) > 0:
		var current_dialog = dialogs[current_dialog_index]
		print("Dialogue courant : ", current_dialog)
		print("Dialogue complété : ", current_dialog.writting_completed)
		if not current_dialog.writting_enabled:
			current_dialog.writting_enabled = true
		
		if current_dialog.next_button_clicked:
			if next_dialog_exists():
				set_current_dialog_index(current_dialog_index + 1)
				var next_dialog = dialogs[current_dialog_index]
				next_dialog.writting_enabled = true
			
			elif maintain_incomplete:
				completed = false
			
			else:
				completed = true
