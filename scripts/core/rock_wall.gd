extends Node2D

@export var duration: float = 2.0
@export var width: float = 5.0
@export var height: float = 1.5

func _ready() -> void:
    var timer := $Timer
    if timer:
        timer.wait_time = duration
        timer.start()
        timer.timeout.connect(queue_free)
    var shape := $StaticBody2D/CollisionShape2D
    if shape and shape.shape:
        shape.shape.size = Vector2(width, height)
