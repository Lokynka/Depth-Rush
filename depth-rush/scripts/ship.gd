extends Area2D

@export var speed := 40.0           # rýchlosť lode
@export var waterline_y := 45.0     # výška hladiny
@export var min_wait := 2.0         # ako dlho čaká mimo obrazovky (od-do)
@export var max_wait := 5.0
@export var bomb_scene: PackedScene # sem neskôr Lukáš priradí bombu
@export var bomb_interval := 1.5    # ako často zhadzuje bomby

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var bomb_timer: Timer = $BombTimer

var direction := 1     # 1 = doprava, -1 = doľava
var waiting := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	bomb_timer.timeout.connect(_drop_bomb)
	position = Vector2(-40, waterline_y)   # začína vľavo za okrajom
	bomb_timer.start(bomb_interval)

func _process(delta: float) -> void:
	if waiting:
		return
	position.x += speed * direction * delta
	sprite.flip_h = direction < 0
	# keď vyjde z obrazovky, počká a otočí sa
	if (direction == 1 and position.x > 360) or (direction == -1 and position.x < -40):
		_wait_and_turn()

func _wait_and_turn() -> void:
	waiting = true
	bomb_timer.stop()
	await get_tree().create_timer(randf_range(min_wait, max_wait), false).timeout
	direction *= -1
	waiting = false
	bomb_timer.start(bomb_interval)

func _on_body_entered(body: Node2D) -> void:
	# náraz do lode zničí ponorku vždy, aj so štítom
	if body.has_method("die"):
		body.die()

func _drop_bomb() -> void:
	if bomb_scene == null:      # bomby ešte nie sú hotové
		return
	var bomb: Node2D = bomb_scene.instantiate()
	bomb.position = position + Vector2(0, 6)
	get_parent().add_child(bomb)
