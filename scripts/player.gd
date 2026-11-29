extends CharacterBody2D

@export var speed: float = 300.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

# Stores the last non-zero movement direction so idle animations face the right way
var _last_direction: Vector2 = Vector2.DOWN


func _physics_process(_delta: float) -> void:
	var direction := _get_input_direction()
	_apply_movement(direction)
	_update_animation(direction)


func _get_input_direction() -> Vector2:
	# Input.get_vector already returns a normalized vector for diagonal movement
	return Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")


func _apply_movement(direction: Vector2) -> void:
	velocity = direction * speed
	move_and_slide()


func _update_animation(direction: Vector2) -> void:
	var is_moving := direction != Vector2.ZERO
	
	# Only update the facing direction when the player is actively moving
	if is_moving:
		_last_direction = direction
	
	var state_prefix := "walk" if is_moving else "idle"
	var direction_suffix := _get_direction_suffix(_last_direction)
	
	# Flip horizontally only when facing left (negative X)
	if not is_zero_approx(_last_direction.x):
		animated_sprite.flip_h = _last_direction.x < 0.0
	else:
		animated_sprite.flip_h = false
	
	animated_sprite.play(state_prefix + direction_suffix)


func _get_direction_suffix(dir: Vector2) -> String:
	# Snap the direction vector to one of 8 compass slices (45 degrees / PI/4 each)
	# angle() returns radians from -PI to PI: 0 is Right, PI/2 is Down, -PI/2 is Up
	var octant := int(round(dir.angle() / (PI / 4.0)))
	
	match octant:
		0, 4, -4: # Right (0) or Left (4 / -4)
			return "R"
		1, 3:     # Down-Right (1) or Down-Left (3)
			return "DR"
		2:        # Down
			return ""
		-1, -3:   # Up-Right (-1) or Up-Left (-3)
			return "UR"
		-2:       # Up
			return "U"
		_:
			return ""
