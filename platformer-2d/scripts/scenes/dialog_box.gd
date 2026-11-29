extends Node2D

@onready var dialog_label = $CanvasLayer/dialog/dialog_text
@onready var next_button_clicked_sound = $CanvasLayer/dialog/next_button_clicked

var speaker = "Personnage" # Nom du personnage parlant dans la boîte de dialogue

var dialog_text = "Du texte" # Texte du dialogue

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_speaker_name("Princesse Cheap")
	set_dialog_text("""Merci mon sauveur !\nVoici de quoi te remercier.""")


func set_speaker_name(speaker_name:String="Personnage") -> void: ## Définit le nom du personnage affiché en haut à gauche de la boîte de dialogue
	speaker = speaker_name
	dialog_label.push_paragraph(HORIZONTAL_ALIGNMENT_LEFT)
	dialog_label.append_text("[b]" + speaker + "[/b]")
	dialog_label.add_hr()

func set_dialog_text(text:String="Du texte") -> void: ## Définit le texte du dialogue, affiché en-dessous du nom du personnage.
	dialog_label.push_paragraph(HORIZONTAL_ALIGNMENT_LEFT)
	dialog_label.append_text("[i]" + text + "[/i]")


func _on_next_button_pressed() -> void:
	$CanvasLayer/dialog.visible = false
	next_button_clicked_sound.play()
	
