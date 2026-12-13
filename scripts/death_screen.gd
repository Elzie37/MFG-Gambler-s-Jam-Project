extends CanvasLayer

signal retry_current
signal retry_beginning

func _on_beginning_retry_pressed() -> void:
	retry_beginning.emit()


func _on_current_retry_pressed() -> void:
	retry_current.emit()
	
