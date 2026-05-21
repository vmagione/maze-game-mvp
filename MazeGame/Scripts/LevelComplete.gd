class_name LevelComplete
extends CanvasLayer

@onready var _title_label: Label = $Panel/VBox/TitleLabel
@onready var _next_label: Label = $Panel/VBox/NextLabel
@onready var _continue_btn: Button = $Panel/VBox/ContinueBtn

func show_complete(completed_level: int) -> void:
	visible = true
	_title_label.text = "LEVEL COMPLETE!"
	if completed_level >= GameManager.TOTAL_LEVELS:
		_next_label.text = "YOU BEAT ALL LEVELS!"
		_continue_btn.text = "Play Again"
	else:
		_next_label.text = "Next: Level %d" % (completed_level + 1)
		_continue_btn.text = "CONTINUE"

func _on_continue_btn_pressed() -> void:
	visible = false
	GameManager.load_next_level()
