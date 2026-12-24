extends CharacterBody2D

@onready var LivSprite = $Sprite2D
@onready var Vision = $Vision
@onready var SoulBar = $UI/ProgressBar

@onready var ContactVision = $ContactVision
@onready var PointLight = $PointLight2D
@onready var WalkParticles = $GPUParticles2D

@onready var AttackArea = $Sprite2D/Pivot/AttackArea/CollisionShape2D
@onready var Pivot = $Sprite2D/Pivot
const SPEED = 500.0
const JUMP_VELOCITY = -400.0
var ParticleDelay = 0.0
var KB = Vector2.ZERO
var KB_Length = 25.0
var OnHook = false
var ContactVisionless = []

func _physics_process(delta: float) -> void:
	
	SoulBar.value = GameController.Soul
	position += KB * delta
	KB = KB.move_toward(Vector2.ZERO, KB_Length)
	if not is_on_floor() and not OnHook:
		#if LivSprite.animation != "FallStart" and LivSprite.animation != "Fall":
			#Falling()
		velocity += get_gravity() * delta
		
	if OnHook:
		velocity = Vector2.ZERO
		
	if OnHook:
		LivSprite.play("Idle")
	
	if Input.is_action_just_pressed("Fight") and not OnHook and LivSprite.animation != "Fight":
		velocity.x = 0
		LivSprite.play("Fight")
		$Sprite2D/AnimationTree.play("Light fight")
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
				#$Sprite2D/PointLight2D2.scale.x = 
			else:
				Pivot.scale.x = 1
				LivSprite.flip_h = false
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	
	var walking = LivSprite.animation == "Walk" and direction != 0 and is_on_floor()

	if walking:
		WalkParticles.emitting = true
		ParticleDelay = 0.15

		if direction > 0:
			WalkParticles.position.x = -22
			WalkParticles.scale.x = 1
			WalkParticles.rotation_degrees = -135.0
		else:
			WalkParticles.position.x = 22
			WalkParticles.scale.x = -1
			WalkParticles.rotation_degrees = 135.0
	elif WalkParticles.emitting:
		ParticleDelay -= delta
		if ParticleDelay <= 0.0:
			WalkParticles.emitting = false
	if LivSprite.animation == "Fight" and LivSprite.is_playing():
		pass
	else:
		if not is_on_floor() and not OnHook:
			if LivSprite.animation != "FallStart" and LivSprite.animation != "Fall":
				Falling()
		elif OnHook:
			LivSprite.play("Idle")
		elif direction:
			LivSprite.play("Walk")
			
		else:
			LivSprite.play("Idle")
			
	#if LivSprite.animation == "Walk":
		#ParticleDelay = 0.2
		#WalkParticles.emitting = true
		#if direction == 1:
			#WalkParticles.position.x = -22
			#WalkParticles.scale.x = 1
			#WalkParticles.rotation_degrees = -135.0
		#if direction == -1:
			#WalkParticles.position.x = 22
			#WalkParticles.scale.x = -1
			#WalkParticles.rotation_degrees = 135.0
	#else:
		#await get_tree().create_timer(0.2).timeout
		#WalkParticles.emitting = false
	for collision in get_slide_collision_count():
		var collider = get_slide_collision(collision).get_collider()
		if collider is RigidBody2D:
			collider.apply_central_impulse(-get_slide_collision(collision).get_normal() * 10)
	var WasOnFloor = is_on_floor()
	move_and_slide()
	if is_on_floor() and not WasOnFloor:
		var start_y = LivSprite.position.y
		var tween := create_tween()
		LivSprite.play("Land")
		tween.set_parallel(true)
		tween.tween_property(LivSprite, "scale", Vector2(8.5, 6.0), 0.05)
		tween.tween_property(LivSprite, "position:y", start_y + 15.0, 0.05)
		tween.set_parallel(false)
		tween.tween_property(LivSprite, "scale", Vector2(7.5, 7.5), 0.05)
		tween.tween_property(LivSprite, "position:y", start_y, 0.05)
		#LivSprite.play("Fight")
	ContactVision.contacts.clear()
	if PointLight.texture_scale < 1.75:
		for contact in get_slide_collision_count():
			var collision = get_slide_collision(contact)
			ContactVision.contacts.append({
				"pos": ContactVision.to_local(collision.get_position()),
				"normal": collision.get_normal()
			})
	ContactVision.queue_redraw()

	
func _process(delta: float) -> void:
	print(Vision.color.a)
	print(GameController.Soul)
	print(PointLight.texture_scale,"FD")
	if PointLight.texture_scale > 0:
		PointLight.texture_scale -= 0.1 * delta
	if Vision.color.a < 1:
		Vision.color.a = Vision.color.a + 0.05 * delta
		
		
func Falling():
	LivSprite.play("FallStart")
	await LivSprite.animation_finished
	if not is_on_floor() and not OnHook:
		LivSprite.play("Fall")
	
func Apply_Knockback(KB_Source, KB_Strength):
	var KB_dir = KB_Source.direction_to(global_position)
	KB = KB_dir * KB_Strength
	
func HookSnatch(HookPos):
	OnHook = true
	var tween = create_tween()
	tween.tween_property(self,"global_position",HookPos,0.1).set_trans(Tween.TRANS_SPRING)
	#global_position = HookPos
