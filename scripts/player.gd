extends CharacterBody3D
@export var speed = 4.5
var gravity = 18.0
func _physics_process(delta):
    var axis = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var dir = Vector3(axis.x, 0, axis.y).normalized()
    velocity.x = dir.x * speed
    velocity.z = dir.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0
    move_and_slide()
