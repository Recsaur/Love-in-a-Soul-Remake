extends CharacterBody2D

@onready var LivSprite = $Sprite2D
@onready var Vision = $Vision
@onready var SoulBar = $ProgressBar

@onready var AttackArea = $Sprite2D/Pivot/AttackArea/CollisionShape2D
@onready var Pivot = $Sprite2D/Pivot
const SPEED = 500.0
const JUMP_VELOCITY = -400.0
var KB = Vector2.ZERO
var KB_Length = 25.0

func _physics_process(delta: float) -> void:
	position += KB * delta
	KB = KB.move_toward(Vector2.ZERO, KB_Length)
	if not is_on_floor():
		velocity += get_gravity() * delta
	SoulBar.value = GameController.Soul
	
	
	if Input.is_action_just_pressed("Fight"):
		velocity.x = 0
		LivSprite.play("Fight")
		Apply_Knockback(AttackArea.global_position,-500)
		await get_tree().create_timer(0.15).timeout 
		AttackArea.disabled = false
		await get_tree().create_timer(0.1).timeout 
		AttackArea.disabled = true
		
		
	if Input.is_action_pressed("Vision") and Vision.color.a > 0:
		Vision.color.a -= 0.3 * delta
		GameController.Soul -= 10 * delta
	if GameController.Soul < 0:
		print("DEADD")
		queue_free()

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("left", "right")
	if direction:
		if LivSprite.animation != "Fight":
			velocity.x = direction * SPEED
			if direction < 1:
				Pivot.scale.x = -1
				LivSprite.flip_h = true
			else:
				Pivot.scale.x = 1
				LivSprite.flip_h = false
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if LivSprite.animation != "Fight" or not LivSprite.is_playing():
		if direction:
			LivSprite.play("Walk")
		else:
			LivSprite.play("Idle")
			
	for collision in get_slide_collision_count():
		var collider = get_slide_collision(collision).get_collider()
		if collider is RigidBody2D:
			collider.apply_central_impulse(-get_slide_collision(collision).get_normal() * 10)
	move_and_slide()

func _process(delta: float) -> void:
	print(Vision.color.a)
	print(GameController.Soul)
	if Vision.color.a < 1:
		Vision.color.a = Vision.color.a + 0.05 * delta
		
func Apply_Knockback(KB_Source, KB_Strength):
	var KB_dir = KB_Source.direction_to(global_position)
	KB = KB_dir * KB_Strength
