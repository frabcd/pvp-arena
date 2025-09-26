extends Node2D

@export var arena_size: Vector2 = Vector2(50, 50)
@export var pillar_positions: Array[Vector2] = [
    Vector2(-15, -15),
    Vector2(15, -15),
    Vector2(-15, 15),
    Vector2(15, 15)
]

func _ready() -> void:
    _generate_bounds()
    _spawn_pillars()

func _generate_bounds() -> void:
    var rect = Rect2(-arena_size * 0.5, arena_size)
    var debug_draw := get_node_or_null("DebugDraw")
    if debug_draw:
        debug_draw.queue_redraw()

func _spawn_pillars() -> void:
    for index in pillar_positions.size():
        var pillar := Node2D.new()
        pillar.name = "Pillar_%d" % index
        pillar.position = pillar_positions[index]
        add_child(pillar)
