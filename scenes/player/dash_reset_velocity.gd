extends Timer
class_name DashResetVelocity

func _cancel_lock() -> void:
	self.stop();
