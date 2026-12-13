extends CharacterBody3D

@export var speed: float = 4.2
@export var run_multiplier: float = 1.55
@export var gravity: float = 18.0

func _physics_process(delta: float) -> void:
    var input_axis := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var direction := Vector3(input_axis.x, 0.0, input_axis.y).normalized()
    var current_speed := speed
    if InputMap.has_action("run") and Input.is_action_pressed("run"):
        current_speed *= run_multiplier

    velocity.x = direction.x * current_speed
    velocity.z = direction.z * current_speed

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    move_and_slide()
