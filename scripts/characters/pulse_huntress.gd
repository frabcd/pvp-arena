extends "res://scripts/characters/base_character.gd"

const CHARGE_MIN_DAMAGE := 60.0
const CHARGE_MAX_DAMAGE := 140.0
const CHARGE_MAX_TIME := 1.5
const SNARE_RANGE := 10.0
const MULTISHOT_ANGLE := 35.0

var _is_charging := false
var _charge_time := 0.0
var _pending_charge_damage := CHARGE_MIN_DAMAGE

func _ready() -> void:
    max_health = 800.0
    basic_attack_damage = 40.0
    basic_attack_cooldown = 1.2
    basic_attack_range = 12.0
    move_speed = 260.0
    super._ready()

func _physics_process(delta: float) -> void:
    super._physics_process(delta)
    if _is_charging:
        _charge_time = min(_charge_time + delta, CHARGE_MAX_TIME)
        _pending_charge_damage = lerp(CHARGE_MIN_DAMAGE, CHARGE_MAX_DAMAGE, _charge_time / CHARGE_MAX_TIME)

func _initialize_skills() -> void:
    super._initialize_skills()
    skills["Q"] = SkillData.new("Charged Arrow", 20.0, 6.0, "Hold to charge a piercing arrow dealing 60-140 damage.")
    skills["E"] = SkillData.new("Snare Trap", 25.0, 10.0, "Deploys a trap that roots the first enemy for 1.5s dealing 30 damage.")
    skills["R"] = SkillData.new("Multishot", 30.0, 8.0, "Fire three arrows in a cone for 35 damage each.")

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("skill_q"):
        if skills.has("Q") and _cooldowns.get("Q", 0.0) == 0.0 and energy >= skills["Q"].energy_cost:
            _is_charging = true
            _charge_time = 0.0
        return
    elif event.is_action_released("skill_q") and _is_charging:
        _is_charging = false
        if skills.has("Q") and energy >= skills["Q"].energy_cost and _cooldowns.get("Q", 0.0) == 0.0:
            activate_skill("Q")
        _pending_charge_damage = CHARGE_MIN_DAMAGE
        return
    super._input(event)

func _on_basic_attack() -> void:
    var direction := get_aim_direction()
    apply_cone_damage(direction, 8.0, basic_attack_range, basic_attack_damage)

func _execute_skill(skill_id: String, data: SkillData) -> void:
    match skill_id:
        "Q":
            _fire_charged_arrow()
        "E":
            _deploy_snare_trap()
        "R":
            _fire_multishot()

func _fire_charged_arrow() -> void:
    var direction := get_aim_direction()
    apply_cone_damage(direction, 10.0, basic_attack_range * 2.0, _pending_charge_damage)
    _pending_charge_damage = CHARGE_MIN_DAMAGE

func _deploy_snare_trap() -> void:
    var enemies := get_enemies_in_range(SNARE_RANGE)
    if enemies.is_empty():
        return
    var closest := enemies[0]
    var closest_dist := position.distance_to(closest.position)
    for enemy in enemies:
        var dist := position.distance_to(enemy.position)
        if dist < closest_dist:
            closest = enemy
            closest_dist = dist
    closest.apply_damage(30.0)
    apply_root(closest, 1.5)

func _fire_multishot() -> void:
    var base_direction := get_aim_direction()
    for offset in [-0.5, 0.0, 0.5]:
        var angle_offset := deg_to_rad(MULTISHOT_ANGLE * offset)
        var direction := base_direction.rotated(angle_offset)
        apply_cone_damage(direction, 8.0, basic_attack_range, 35.0)
