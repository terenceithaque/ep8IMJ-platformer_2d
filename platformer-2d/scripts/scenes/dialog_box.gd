extends Node2D

@onready var dialog_head_label = $CanvasLayer/dialog/dialog_head
@onready var dialog_text_label = $CanvasLayer/dialog/dialog_text
@onready var next_button_clicked_sound = $CanvasLayer/dialog/next_button_clicked

var next_button_clicked = false # Booléen permettant de savoir si le joueur a cliqué sur le bouton "Suivant"
var speaker = "" # Nom du personnage parlant dans la boîte de dialogue

var writting_enabled = false
var writting_completed = false

var dialog_text = "" # Texte du dialogue
var written_text = "" # Partie du texte écrite dans la boîte de dialogue
var current_letter_index = 0

var is_focused = false # Variable permettant de savoir si le curseur de la souris est dans la boîte de dialogue

@onready var next_button = $CanvasLayer/dialog/next_button
var can_click_next = false

var dialog_content := ""

var head_elements : PackedStringArray # Éléments de tête de la boîte de dialogue, qui ne sont pas affectés par l'écriture progressive des lettres

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$CanvasLayer/dialog.grab_click_focus()
	
	next_button.visible = false

func set_speaker_name(speaker_name:String="Personnage") -> void: ## Définit le nom du personnage affiché en haut à gauche de la boîte de dialogue
	
	#print("Nom du personnage parlant : ", speaker_name)
	speaker = speaker_name
	print("Personnage du dialogue : ", speaker)
	dialog_head_label.push_paragraph(HORIZONTAL_ALIGNMENT_LEFT)
	
	var displayed_name = "[b]" + speaker + "[/b]\n"
	dialog_head_label.text = displayed_name
	dialog_content = displayed_name
	dialog_head_label.add_hr()
	
	#print("Texte de la tête de boîte de dialogue : ", dialog_head_label.text)
	head_elements.append(displayed_name)

func set_dialog_text(text:String) -> void: ## Définit le texte du dialogue, affiché en-dessous du nom du personnage.
	dialog_text = text

func write_next_letter() -> void: ## Écrit la prochaine lettre du texte du dialogue dans la boîte.
	
	if writting_enabled and not writting_completed:
		var paragraphs = dialog_text_label.get_parsed_text().split("\n")
		
		if current_letter_index < len(dialog_text):
			dialog_text_label.push_paragraph(HORIZONTAL_ALIGNMENT_LEFT)
			var next_letter = dialog_text[current_letter_index]
			written_text += next_letter
			current_letter_index += 1
		
		else:
			if not written_text.begins_with("[i]") and not written_text.ends_with("[/i]"):
				written_text = "[i]" + written_text + "[/i]"
			
			writting_completed = true
			can_click_next = true
		
		#print("Dernier paragraphe : ", type_string(typeof(paragraphs[-1])))
		paragraphs[-1] = written_text
		dialog_text_label.text = "\n".join(paragraphs)


func _process(delta: float) -> void:
	#print(dialog_text_label.get_parsed_text())
	
	
	if Input.is_action_pressed("passer_dialogue") and is_focused:
		written_text = dialog_text
		if not written_text.begins_with("[i]") and not written_text.ends_with("[/i]"):
				written_text = "[i]" + written_text + "[/i]"
		
		dialog_text_label.text = written_text
		can_click_next = true
		writting_enabled = false
		writting_completed = true
		
	if can_click_next:
		next_button.visible = true

func _on_next_button_pressed() -> void:
	next_button_clicked = true
	$CanvasLayer/dialog.visible = false
	next_button_clicked_sound.play()
	


func _on_update_text_timer_timeout() -> void:
	write_next_letter()

func _on_dialog_mouse_entered() -> void:
	is_focused = true


func _on_dialog_mouse_exited() -> void:
	is_focused = false
