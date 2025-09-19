extends VisibleOnScreenNotifier2D
class_name KeepOnScreen2D

var screenLeeway: int = 20
var parent:
	get: return get_parent() as Node2D

var isOnScreen: bool:
	get: return is_on_screen()

func _init():
	Utils.add_signal(self, "screen_exited", self, "_on_screen_exited")
	Utils.add_signal(self, "screen_entered", self, "_on_screen_entered")

func _on_screen_exited() -> void:
	set_process(true)

func _on_screen_entered() -> void:
	set_process(false)

func _physics_process(_delta):
	if !isOnScreen: return_to_screen()

func return_to_screen() -> void:
	if isOnScreen: return
	var screenSize: Vector2 = get_viewport_rect().size
	parent.global_position = Vector2(
		clamp(parent.global_position.x, screenLeeway, screenSize.x - screenLeeway),
		clamp(parent.global_position.y, screenLeeway, screenSize.y - (screenLeeway*1.5))
	)
	parent.linear_velocity = Vector2.ZERO
