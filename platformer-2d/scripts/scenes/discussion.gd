extends Node2D
const DIALOG = preload("res://scenes/dialog_box.tscn")

var current_dialog_index = 0 # Indice du dialogue affiché actuellement

func add_dialog(dialog_speaker:String, dialog_text:String) -> void: ## Crée une nouvelle boîte de dialogue, définie par le personnage qui le prononce (speaker) et son texte, et l'ajoute dans le groupe des dialogues de la discussion.
	var dialogs = get_tree().get_nodes_in_group("dialogs")
	var dialog = DIALOG.instantiate()
	dialog.connect("ready", func():dialog.set_speaker_name(dialog_speaker))
	dialog.dialog_text = dialog_text
	add_child(dialog)
	dialog.add_to_group("dialogs")

func display_current_dialog() -> void: ## Affiche le dialogue actuel en masquant les autres
	var dialogs = get_tree().get_nodes_in_group("dialogs")
	
	for i in range(len(dialogs)):
		var dialog = dialogs[i]
		if i == current_dialog_index and not dialog.visible:
			dialog.visible = true
		
		else:
			dialog.visible = false
			
		

func _ready():
	add_dialog("Princesse Cheap", "Bonjour !")
	add_dialog("Roi démon", "Tu ne gagneras jamais ! AHAHAHAHAH")

func _process(delta: float) -> void:
	display_current_dialog()
