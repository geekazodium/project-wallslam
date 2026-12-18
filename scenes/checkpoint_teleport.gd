extends Node
class_name CheckpointTeleport

@onready var parent: CharacterBody2D = self.get_parent();

func _ready() -> void:
	if Checkpoint.checkpoint_reached:
		self.parent.global_position = Checkpoint.last_checkpoint_position;
