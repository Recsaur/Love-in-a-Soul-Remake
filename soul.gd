extends Area2D

@onready var Sprite = $AnimatedSprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Sprite.play("Spawn")
	await Sprite.animation_finished
	Sprite.play("Stay")
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		print("GONE")
		GameController.Soul += 25
		var tween = create_tween().set_parallel()
		tween.tween_property(self,"position:y",position.y-100,0.35).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(self,"modulate:a",0,0.35).set_trans(Tween.TRANS_BOUNCE)
		await tween.finished
		queue_free()
	pass # Replace with function body.
