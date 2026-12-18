extends Area2D
class_name Hurtbox

func _ready() -> void:
	self.body_entered.connect(self._die);

func _die(_unused: Variant) -> void:
	self.get_tree().reload_current_scene.call_deferred();
