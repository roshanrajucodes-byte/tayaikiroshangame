extends CanvasLayer

var stashednumber = 0

func _ready() -> void:
	$Label.text = "Cooked Taiyaki: "+str(GameState.cooked_taiyaki)
	stashednumber = GameState.taiyaki_caught


func _process(delta: float) -> void:
	if stashednumber != GameState.taiyaki_caught:
		$Label.text ="Cooked Taiyaki: " + str(GameState.cooked_taiyaki)
		stashednumber = GameState.taiyaki_caught
