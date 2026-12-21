extends CharacterBody2D

@onready var LivSprite = $Sprite2D
@onready var Vision = $Vision
@onready var SoulBar = $UI/ProgressBar

@onready var PointLight = $PointLight2D

@onready var AttackArea = $Sprite2D/Pivot/AttackArea/CollisionShape2D
@onready var Pivot = $Sprite2D/Pivot
const SPEED = 500.0
const JUMP_VELOCITY = -400.0
var KB = Vector2.ZERO
var KB_Length = 25.0
var OnHook = false

func _physics_process(delta: float) -> void:
	SoulBar.value = GameController.Soul
	position += KB * delta
	KB = KB.move_toward(Vector2.ZERO, KB_Length)
	if not is_on_floor() and not OnHook:
		velocity += get_gravity() * delta
		
	if OnHook:
		velocity = Vector2.ZERO
		
	if Input.is_action_just_pressed("Fight") and not OnHook and LivSprite.animation != "Fight":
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
		PointLight.texture_scale += 0.85 * delta
	if GameController.Soul < 0:
		print("DEADD")
		queue_free()

	if Input.is_action_just_pressed("jump"):
		if OnHook or is_on_floor():
			velocity.y = JUMP_VELOCITY
			OnHook = false
		

	var direction := Input.get_axis("left", "right")
	if direction and not OnHook:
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
	print(PointLight.texture_scale,"FD")
	if PointLight.texture_scale > 0:
		PointLight.texture_scale -= 0.1 * delta
	if Vision.color.a < 1:
		Vision.color.a = Vision.color.a + 0.05 * delta
		
func Apply_Knockback(KB_Source, KB_Strength):
	var KB_dir = KB_Source.direction_to(global_position)
	KB = KB_dir * KB_Strength
	
func HookSnatch(HookPos):
	OnHook = true
	var tween = create_tween()
	tween.tween_property(self,"global_position",HookPos,0.1).set_trans(Tween.TRANS_SPRING)
	#global_position = HookPos
