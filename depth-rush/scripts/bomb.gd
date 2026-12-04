extends Area2D

@export var zrychlenie := 20.0		#ako rýchlo zrýchľuje pri klesaní
@export var max_fall := 35.0		# maximálna rýchlosť klesania
@export var odporVody := 2.5		# ako rýchlo voda zabrzdí pohyb do strany
@export var floor_y := 166.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var velocity := Vector2(0, 0)
var exploded := false

func _ready() -> void:
	add_to_group("floating")
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if exploded:
		return
	velocity.y = min(velocity.y + zrychlenie * delta, max_fall)
	velocity.x = lerp(velocity.x, 0.0, odporVody * delta)
	position += velocity * delta
	position.x -= GameManager.scroll_speed * delta
	sprite.rotation = velocity.x * 0.015
	if position.y >= floor_y:
		_explode()

func _on_body_entered(body: Node2D) -> void:
	if exploded or not body.has_method("hit"):
		return
	body.hit()
	_explode()

func _explode() -> void:
	exploded = true
	set_deferred("monitoring", false)
	sprite.rotation = 0.0
	sprite.play("explode")
	await sprite.animation_finished
	queue_free()
