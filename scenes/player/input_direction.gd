extends Node
class_name PlayerInputDirection

@export var left_action:  String;
@export var right_action: String;
@export var up_action:    String;
@export var down_action:  String;
@export var dash_action:  String;
@export var jump_action:  String;

var _direction: Vector2 = Vector2(0,0);
var _facing_left: bool = false;

@export var _dash_velocity: float;

@export var _dash_reset_percent: float = .5;

@export var lock_accel: Timer;
@export var dash_reset: Timer;
@export var character_body: PlatformerCharacterBody;

func _ready() -> void:
	self._direction.x = Input.get_axis(self.left_action, self.right_action);
	self._direction.y = Input.get_axis(self.up_action, self.down_action);

func _update_input_dir() -> void:
	if Input.is_action_just_released(self.left_action):
		self._direction.x = (Input.is_action_pressed(self.right_action) as float);
	if Input.is_action_just_released(self.right_action):
		self._direction.x = -(Input.is_action_pressed(self.left_action) as float);
	
	if Input.is_action_just_released(self.up_action):
		self._direction.y = (Input.is_action_pressed(self.down_action) as float);
	if Input.is_action_just_released(self.down_action):
		self._direction.y = -(Input.is_action_pressed(self.up_action) as float);
		
	if Input.is_action_just_pressed(self.left_action):
		self._direction.x = -1;
	if Input.is_action_just_pressed(self.right_action):
		self._direction.x = 1;
	
	if Input.is_action_just_pressed(self.up_action):
		self._direction.y = -1;
	if Input.is_action_just_pressed(self.down_action):
		self._direction.y = 1;

func _physics_process(_delta: float) -> void:
	self._update_input_dir();
	
	if self._direction.x > 0:
		self._facing_left = false;
	elif self._direction.x < 0:
		self._facing_left = true;
	
	if Input.is_action_just_pressed(self.dash_action) && self.lock_accel.is_stopped() && self.character_body.dashes_left > 0:
		self.dash();
	
	self.character_body.set_input_direction(self._direction);

	if Input.is_action_just_pressed(self.jump_action):
		self.character_body.jump();

func dash() -> void:
	self.character_body.velocity = Vector2.RIGHT * (-1 if self._facing_left else 1) * self._dash_velocity;
	self.lock_accel.start();
	self.dash_reset.start();
	self.character_body.instant_acceleration = Vector2.LEFT * 100;
	self.character_body.dashes_left -= 1;

func get_direction() -> Vector2:
	return self._direction.normalized();

func _reset_dash_velocity() -> void:
	self.character_body.instant_acceleration -= self.character_body.velocity * self._dash_reset_percent;
