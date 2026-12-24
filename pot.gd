extends RigidBody2D

const SoulPath = preload("res://soul.tscn")
const PFXPath = preload("res://pot_fx.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var PFX = PFXPath.instantiate()
	PFX.global_position = Vector2(0,0)
	get_parent().add_child.call_deferred(PFX)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_hitbox_area_entered(area: Area2D) -> void:
	var Soul = SoulPath.instantiate()
	Soul.global_position = global_position
	get_parent().add_child.call_deferred(Soul)
	var PFX = PFXPath.instantiate()
	PFX.global_position = global_position
	get_parent().add_child.call_deferred(PFX)
	queue_free()
	pass # Replace with function body.
