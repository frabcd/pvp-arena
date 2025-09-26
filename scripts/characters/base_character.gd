extends CharacterBody2D

signal death_signal(character)
signal skill_used(skill_id: String)

@export var max_health: float = 1000.0
@export var max_energy: float = 100.0
@export var move_speed: float = 200.0
@export var basic_attack_damage: float = 40.0
@export var basic_attack_cooldown: float = 1.0
@export var basic_attack_range: float = 8.0
@export var team_index: int = 0

var health: float = max_health
var energy: float = max_energy
var _basic_attack_timer: float = 0.0
var _cooldowns := {}
var skills := {}
var _stun_timer := 0.0
var _shield_amount := 0.0
var _shield_timer := 0.0
var _silence_timer := 0.0
var _movement_lock_timer := 0.0
var _damage_reduction := 0.0
var _damage_reduction_timer := 0.0

func _ready() -> void:
    add_to_group("characters")
    health = max_health
    energy = max_energy
    _initialize_skills()

func _exit_tree() -> void:
    remove_from_group("characters")

func _physics_process(delta: float) -> void:
    _process_status_effects(delta)
    _process_movement(delta)
    _regenerate_energy(delta)
    _tick_cooldowns(delta)

func _process_status_effects(delta: float) -> void:
    if _stun_timer > 0.0:
        _stun_timer = max(_stun_timer - delta, 0.0)
    if _silence_timer > 0.0:
        _silence_timer = max(_silence_timer - delta, 0.0)
    if _movement_lock_timer > 0.0:
        _movement_lock_timer = max(_movement_lock_timer - delta, 0.0)
    if _damage_reduction_timer > 0.0:
        _damage_reduction_timer = max(_damage_reduction_timer - delta, 0.0)
        if _damage_reduction_timer == 0.0:
            _damage_reduction = 0.0
    if _shield_timer > 0.0:
        _shield_timer = max(_shield_timer - delta, 0.0)
        if _shield_timer == 0.0:
            _shield_amount = 0.0

func _process_movement(delta: float) -> void:
    if _stun_timer > 0.0 or _movement_lock_timer > 0.0:
        velocity = Vector2.ZERO
        move_and_slide()
        return
    var direction := Vector2.ZERO
    direction.y -= Input.get_action_strength("move_up")
    direction.y += Input.get_action_strength("move_down")
    direction.x -= Input.get_action_strength("move_left")
    direction.x += Input.get_action_strength("move_right")
    if direction.length_squared() > 0:
        direction = direction.normalized()
    velocity = direction * move_speed
    move_and_slide()

func _regenerate_energy(delta: float) -> void:
    energy = min(max_energy, energy + 5.0 * delta)

func _tick_cooldowns(delta: float) -> void:
    if _basic_attack_timer > 0.0:
        _basic_attack_timer = max(_basic_attack_timer - delta, 0.0)
    for skill_id in _cooldowns.keys():
        _cooldowns[skill_id] = max(_cooldowns[skill_id] - delta, 0.0)

func _input(event: InputEvent) -> void:
    if _stun_timer > 0.0:
        return
    if event.is_action_pressed("basic_attack"):
        basic_attack()
    elif event.is_action_pressed("skill_q"):
        activate_skill("Q")
    elif event.is_action_pressed("skill_e"):
        activate_skill("E")
    elif event.is_action_pressed("skill_r"):
        activate_skill("R")

func basic_attack() -> void:
    if _basic_attack_timer > 0.0:
        return
    _basic_attack_timer = basic_attack_cooldown
    _on_basic_attack()

func _on_basic_attack() -> void:
    pass

func activate_skill(skill_id: String) -> void:
    if _silence_timer > 0.0:
        return
    if not skills.has(skill_id):
        return
    var data: SkillData = skills[skill_id]
    if _cooldowns.get(skill_id, 0.0) > 0.0:
        return
    if energy < data.energy_cost:
        return
    energy -= data.energy_cost
    _cooldowns[skill_id] = data.cooldown
    emit_signal("skill_used", skill_id)
    _execute_skill(skill_id, data)

func _execute_skill(skill_id: String, data: SkillData) -> void:
    pass

func apply_damage(amount: float) -> void:
    amount *= 1.0 - _damage_reduction
    if _shield_amount > 0.0:
        var absorbed := min(_shield_amount, amount)
        _shield_amount -= absorbed
        amount -= absorbed
        if amount <= 0.0:
            return
    health -= amount
    if health <= 0.0:
        health = 0.0
        emit_signal("death_signal", self)

func reset_for_round() -> void:
    health = max_health
    energy = max_energy
    _basic_attack_timer = 0.0
    _cooldowns.clear()
    _stun_timer = 0.0
    _silence_timer = 0.0
    _movement_lock_timer = 0.0
    _damage_reduction = 0.0
    _damage_reduction_timer = 0.0
    _shield_amount = 0.0
    _shield_timer = 0.0

func _initialize_skills() -> void:
    skills.clear()

func get_enemies_in_range(range: float) -> Array:
    var enemies: Array = []
    for node in get_tree().get_nodes_in_group("characters"):
        if node == self:
            continue
        if node.team_index == team_index:
            continue
        if position.distance_to(node.position) <= range:
            enemies.append(node)
    return enemies

func apply_damage_in_area(center: Vector2, radius: float, amount: float) -> void:
    for node in get_tree().get_nodes_in_group("characters"):
        if node == self:
            continue
        if node.team_index == team_index:
            continue
        if center.distance_to(node.position) <= radius:
            node.apply_damage(amount)

func get_enemies_in_cone(direction: Vector2, angle_degrees: float, length: float) -> Array:
    var enemies: Array = []
    var forward := direction.normalized()
    var half_angle := deg_to_rad(angle_degrees) * 0.5
    for node in get_tree().get_nodes_in_group("characters"):
        if node == self or node.team_index == team_index:
            continue
        var to_target := node.position - position
        if to_target.length() > length:
            continue
        var to_dir := to_target.normalized()
        var dot := forward.dot(to_dir)
        var angle := acos(clamp(dot, -1.0, 1.0))
        if angle <= half_angle:
            enemies.append(node)
    return enemies

func apply_cone_damage(direction: Vector2, angle_degrees: float, length: float, damage: float) -> void:
    var forward := direction.normalized()
    var half_angle := deg_to_rad(angle_degrees) * 0.5
    for node in get_tree().get_nodes_in_group("characters"):
        if node == self or node.team_index == team_index:
            continue
        var to_target := (node.position - position)
        if to_target.length() > length:
            continue
        var to_dir := to_target.normalized()
        var dot := forward.dot(to_dir)
        var angle := acos(clamp(dot, -1.0, 1.0))
        if angle <= half_angle:
            node.apply_damage(damage)

func apply_knockback(target, distance: float) -> void:
    var direction := (target.position - position).normalized()
    target.position += direction * distance
    target._movement_lock_timer = 0.1

func apply_stun(target, duration: float) -> void:
    target._stun_timer = max(target._stun_timer, duration)

func apply_silence(target, duration: float) -> void:
    target._silence_timer = max(target._silence_timer, duration)

func apply_fear(target, duration: float) -> void:
    target._movement_lock_timer = max(target._movement_lock_timer, duration)
    target._silence_timer = max(target._silence_timer, duration)

func apply_damage_reduction(percent: float, duration: float) -> void:
    _damage_reduction = percent
    _damage_reduction_timer = duration

func apply_shield(amount: float, duration: float) -> void:
    _shield_amount = max(_shield_amount, amount)
    _shield_timer = duration

func apply_root(target, duration: float) -> void:
    target._movement_lock_timer = max(target._movement_lock_timer, duration)

func pull_target(target, distance: float) -> void:
    var direction := (position - target.position).normalized()
    target.position += direction * distance
    target._movement_lock_timer = max(target._movement_lock_timer, 0.1)

func get_aim_direction() -> Vector2:
    var viewport := get_viewport()
    if viewport:
        var mouse_position := viewport.get_mouse_position()
        return (mouse_position - global_position).normalized()
    return Vector2.RIGHT

class SkillData:
    var name: String
    var energy_cost: float
    var cooldown: float
    var description: String

    func _init(name: String, energy_cost: float, cooldown: float, description: String) -> void:
        self.name = name
        self.energy_cost = energy_cost
        self.cooldown = cooldown
        self.description = description
