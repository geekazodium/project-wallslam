extends CharacterBody2D
class_name PlatformerCharacterBody

@export var ground_accel_speed: float = 1500;
@export var air_accel_speed: float = 1000;
@export var max_walk_speed: float = 300;
@export var jump_y_vel: float = 500;
@export var reverse_boost: float = 10;
@export var air_reverse_boost: float = 4;
@export var air_friction: float = .1;
@export var ground_friction: float = .3;
@export var leading_jump_buffer: float = .125;
@export var trailing_jump_buffer: float = .1;

@export var lock_acceleration_timer: Timer;

signal cancel_lock();

var jump_timer: float;
var ground_timer: float;

var left_direction: Vector2: get = get_left;
var input_direction: Vector2 = Vector2.ZERO;
var instant_acceleration: Vector2 = Vector2.ZERO;

@export var bounce_amount: float = .5;
@export var bounce_vert_boost: float = 400;

@export var max_dashes: int = 1;
@export var bounce_angle_tolerance: float = 1;

@export var timed_jump_boost_percent: float = 1.5;


var dashes_left: int = 0;

signal jumped();

func set_input_direction(direction: Vector2) -> void:
    self.input_direction = direction;

func jump() -> void:
    self.jump_timer = self.leading_jump_buffer;

func add_instant_acceleration(acceleration: Vector2) -> void:
    self.instant_acceleration += acceleration;

func _check_dash_wallhit(delta: float) -> bool:
    var collision: KinematicCollision2D = self.move_and_collide(self.velocity * delta, true);
    if collision == null:
        return false;
    if absf(collision.get_normal().dot(self.left_direction)) > cos(self.bounce_angle_tolerance):
        self.move_and_collide(self.velocity * delta);
        self._cancel_lock();
        var up_boost: Vector2 = self.up_direction * self.bounce_vert_boost;
        if self.jump_timer > 0.:
            self.jump_timer = 0;
            up_boost *= timed_jump_boost_percent;
        self.set_velocity(self.velocity * Vector2(-self.bounce_amount, 1) + up_boost);
        return true;
    return false;

func _cancel_lock() -> void:
    self.lock_acceleration_timer.stop();
    self.cancel_lock.emit();

func _physics_process(delta: float) -> void:
    if self.jump_timer > 0.:
        self.jump_timer -= delta;
        
    if self.ground_timer > 0.:
        self.ground_timer -= delta;
    
    if self.is_on_floor():
        self.dashes_left = self.max_dashes;
        self.ground_timer = self.trailing_jump_buffer;
    
    if !self.lock_acceleration_timer.is_stopped():
        if (self.jump_timer > 0.) && (self.ground_timer > 0.):
            self.apply_jump(self.velocity);
            self._cancel_lock();
        
        self.set_velocity(self.velocity + self.instant_acceleration);
        if !self._check_dash_wallhit(delta):
            self.move_and_slide();
        self.instant_acceleration = Vector2.ZERO;
        return;
    
    var temp_velocity: Vector2 = self.get_velocity();
    
    var delta_v: Vector2 = Vector2(0., 0.);
    var x_axis: float = self.input_direction.x;
    if x_axis != 0:
        delta_v += self.get_walk_force(temp_velocity, x_axis, delta);
    
    delta_v += self.get_reverse_boost(temp_velocity, x_axis);
    
    delta_v += self.get_gravity();
    delta_v += -temp_velocity * (self.ground_friction if self.is_on_floor() else self.air_friction);

    if (self.jump_timer > 0.) && (self.ground_timer > 0.):
        self.apply_jump(temp_velocity);
    
    self.set_velocity(temp_velocity + delta_v * delta + self.instant_acceleration);
    self.move_and_slide();
    self.instant_acceleration = Vector2.ZERO;

func get_walk_force(temp_velocity: Vector2, x_input: float, delta: float) -> Vector2:
    var delta_v: Vector2 = Vector2.ZERO;
    var distance_from_max_v: float = self.max_walk_speed * abs(x_input) 
    distance_from_max_v += self.left_direction.dot(temp_velocity) * sign(x_input);
    
    var acceleration: float = self.ground_accel_speed if self.is_on_floor() else self.air_accel_speed;
    
    if distance_from_max_v > 0.:
        if distance_from_max_v < acceleration * delta :
            delta_v += -sign(x_input) * (distance_from_max_v / delta) * self.left_direction;
        else:
            delta_v += -sign(x_input) * acceleration * self.left_direction;
    return delta_v;

func get_reverse_boost(temp_velocity: Vector2, x_input: float) -> Vector2:
    if x_input == 0 || self.left_direction.dot(temp_velocity) * sign(x_input) > 0.:
        var boost: float = self.reverse_boost if self.is_on_floor() else self.air_reverse_boost;
        return -temp_velocity.project(self.left_direction) * boost;
    return Vector2.ZERO;

func apply_jump(temp_velocity: Vector2) -> void:
    self.jumped.emit();
    self.jump_timer = 0.;
    self.ground_timer = 0.;
    self.add_instant_acceleration(
        up_direction * self.jump_y_vel 
        - temp_velocity.project(up_direction)
    );

func get_left() -> Vector2:
    return Vector2(self.up_direction.y, -self.up_direction.x);
