extends Area2D


const BOB_HEIGHT = 4.0
const BOB_PERIOD = 2.2
const TURN_PERIOD = 1.85
# Let the face read before playing a quick turn.
const TURN_FRAMES: Array[int] = [0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5]

@onready var sprite: Sprite2D = $Sprite2D
@onready var rest_y: float = sprite.position.y

var motion_time: float
var collected := false


func _ready() -> void:
	# Stagger neighboring coins so their motion doesn't line up.
	motion_time = fposmod(position.x * 0.017 + position.y * 0.009, BOB_PERIOD)
	_update_visual()


func _process(delta: float) -> void:
	motion_time += delta
	_update_visual()


func _update_visual() -> void:
	sprite.position.y = rest_y + roundf(sin(motion_time * TAU / BOB_PERIOD) * BOB_HEIGHT)
	var turn_index := int(fposmod(motion_time, TURN_PERIOD) / TURN_PERIOD * TURN_FRAMES.size())
	sprite.frame = TURN_FRAMES[turn_index]


func _on_body_entered(_body: Node2D) -> void:
	if collected:
		return
	collected = true
	set_process(false)
	set_deferred("monitoring", false)

	var pickup := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pickup.tween_property(sprite, "position:y", sprite.position.y - 18.0, 0.24)
	pickup.tween_property(sprite, "scale", sprite.scale * 1.2, 0.24)
	pickup.tween_property(sprite, "modulate:a", 0.0, 0.24)
	pickup.chain().tween_callback(queue_free)
