extends Area2D
class_name Checkpoint

static var checkpoint_reached: bool = false;
static var last_checkpoint_position: Vector2;

func _ready() -> void:
	self.body_entered.connect(self._set_checkpoint);

func _set_checkpoint(_body: PhysicsBody2D) -> void:
	checkpoint_reached = true;
	last_checkpoint_position = self.global_position;
	print("[Checkpoint] checkpoint reached")
