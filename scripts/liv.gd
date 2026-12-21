extends CharacterBody2D

@onready var LivSprite = $Sprite2D
@onready var Vision = $Vision
@onready var SoulBar = $ProgressBar
var Soul = 25
const SPEED = 500.0
const JUMP_VELOCITY = -400.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	# Handle jump.
	SoulBar.value = Soul
	if Input.is_action_pressed("Vision") and Vision.color.a > 0:
		Vision.color.a -= 0.3 * delta
		Soul -= 10 * delta
	if Soul < 0:
		print("DEADD")
		queue_free()
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	if direction:
		LivSprite.play("Walk")
		velocity.x = direction * SPEED
		if direction < 1:
			LivSprite.flip_h = true
		else:
			LivSprite.flip_h = false
	else:
		LivSprite.play("Idle")
		velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()

func _process(delta: float) -> void:
	print(Vision.color.a)
	print(Soul)
	if Vision.color.a < 1:
		Vision.color.a = Vision.color.a + 0.05 * delta
