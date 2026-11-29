extends Node2D

@onready var dialog_label = $CanvasLayer/dialog/dialog_text
@onready var next_button_clicked_sound = $CanvasLayer/dialog/next_button_clicked

var speaker = "Personnage" # Nom du personnage parlant dans la boîte de dialogue

var dialog_text = """Merci mon sauveur ! Voici de quoi te remercier.""" # Texte du dialogue
var written_text = "" # Partie du texte écrite dans la boîte de dialogue
var current_letter_index = 0

var is_focused = false # Variable permettant de savoir si le curseur de la souris est dans la boîte de dialogue

@onready var next_button = $CanvasLayer/dialog/next_button
var can_click_next = false

var dialog_content := ""
var stop_writing = false

var head_elements : PackedStringArray # Éléments de tête de la boîte de dialogue, qui ne sont pas affectés par l'écriture progressive des lettres

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$CanvasLayer/dialog.grab_click_focus()
	set_speaker_name("Princesse Cheap")
	
	next_button.visible = false

func set_speaker_name(speaker_name:String="Personnage") -> void: ## Définit le nom du personnage affiché en haut à gauche de la boîte de dialogue
	speaker = speaker_name
	dialog_label.push_paragraph(HORIZONTAL_ALIGNMENT_LEFT)
	
	var displayed_name = "[b]" + speaker + "[/b]\n"
	dialog_label.append_text(displayed_name)
	dialog_content = displayed_name
	dialog_label.add_hr()
	
	print("Texte de la boîte de dialogue :", dialog_content)
	head_elements.append(displayed_name)

func set_dialog_text(text:String) -> void: ## Définit le texte du dialogue, affiché en-dessous du nom du personnage.
	dialog_text = text

func write_next_letter() -> void: ## Écrit la prochaine lettre du texte du dialogue dans la boîte.
	
	if not stop_writing:
		var paragraphs = dialog_label.get_parsed_text().split("\n")
		var speaker_paragraph = paragraphs[0]
		if not speaker_paragraph.begins_with("[b]") and not speaker_paragraph.ends_with("[/b]"):
			speaker_paragraph = "[b]" + speaker_paragraph + "[/b]"
			print("Paragraphe du personnage : ", speaker_paragraph)
			paragraphs[0] = speaker_paragraph
		#print(paragraphs)

		
		if current_letter_index < len(dialog_text) - 1:
			dialog_label.push_paragraph(HORIZONTAL_ALIGNMENT_LEFT)
			var next_letter = dialog_text[current_letter_index]
			written_text += next_letter
			current_letter_index += 1
		
		else:
			if not written_text.begins_with("[i]") and not written_text.ends_with("[/i]"):
				written_text = "[i]" + written_text + "[/i]"
				
			can_click_next = true
		
		#print("Dernier paragraphe : ", type_string(typeof(paragraphs[-1])))
		paragraphs[-1] = written_text
		dialog_label.text = "\n".join(paragraphs)


func _process(delta: float) -> void:
	#print(dialog_label.get_parsed_text())
	
	print("is_focused : ", is_focused)
	print("Action passer_dialogue pressée : ", Input.is_action_pressed("passer_dialogue"))
	if Input.is_action_pressed("passer_dialogue") and is_focused:
		print("Le joueur a cliqué dans la boîte de dialogue")
		written_text = dialog_text
		dialog_label.text = written_text
		can_click_next = true
		stop_writing = true
		
	if can_click_next:
		next_button.visible = true

func _on_next_button_pressed() -> void:
	$CanvasLayer/dialog.visible = false
	next_button_clicked_sound.play()
	


func _on_update_text_timer_timeout() -> void:
	write_next_letter()

func _on_dialog_mouse_entered() -> void:
	print("La souris est entrée dans le champ du dialogue")
	is_focused = true


func _on_dialog_mouse_exited() -> void:
	print("La souris est sortie du champ du dialogue")
	is_focused = false
