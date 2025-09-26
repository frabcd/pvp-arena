extends Node

signal round_started(round_number: int)
signal round_ended(round_number: int, winners: Array)
signal match_finished(winner_team: int)

const HERO_LIBRARY := {
    "pulse_huntress": preload("res://scenes/characters/pulse_huntress.tscn"),
    "obsidian_colossus": preload("res://scenes/characters/obsidian_colossus.tscn"),
    "void_siren": preload("res://scenes/characters/void_siren.tscn"),
    "abyssal_hydra": preload("res://scenes/characters/abyssal_hydra.tscn"),
    "spirit_shaman": preload("res://scenes/characters/spirit_shaman.tscn"),
    "stone_weaver": preload("res://scenes/characters/stone_weaver.tscn")
}

@export var round_time: float = 180.0
@export var required_round_wins: int = 2
@export var team_spawn_points: Array[Vector2] = [Vector2(-18, 0), Vector2(18, 0)]
@export var spawn_spacing: float = 4.0
@export var teams: Array = [[], []]

var _round_number := 0
var _round_scores := [0, 0]
var _active_characters: Array = []
var _mode := "1v1"

func _ready() -> void:
    add_to_group("game_manager")
    var timer := $RoundTimer
    if timer:
        timer.wait_time = round_time
        timer.timeout.connect(_on_round_timeout)
    _ensure_team_structure()
    if teams[0].is_empty() and teams[1].is_empty():
        teams[0] = [HERO_LIBRARY["pulse_huntress"]]
        teams[1] = [HERO_LIBRARY["obsidian_colossus"]]
    start_match(_mode)

func _ensure_team_structure() -> void:
    if teams.size() < 2:
        teams.resize(2)
    for i in range(teams.size()):
        if teams[i] == null:
            teams[i] = []

func start_match(mode: String) -> void:
    _mode = mode
    _round_number = 0
    _round_scores = [0, 0]
    _prepare_round()

func _prepare_round() -> void:
    _detach_active_listeners()
    _round_number += 1
    emit_signal("round_started", _round_number)
    _reset_characters()
    _start_timer()

func _detach_active_listeners() -> void:
    for character in _active_characters:
        if character and character.death_signal.is_connected(_on_character_defeated):
            character.death_signal.disconnect(_on_character_defeated)
    _active_characters.clear()

func _reset_characters() -> void:
    _active_characters.clear()
    for team_index in range(teams.size()):
        var team_list = teams[team_index]
        if team_list == null:
            continue
        for member_index in range(team_list.size()):
            var entry = team_list[member_index]
            var character = _resolve_character(entry)
            if character == null:
                continue
            teams[team_index][member_index] = character
            _prepare_character_for_round(character, team_index, member_index, team_list.size())

func _resolve_character(entry) -> Node:
    if entry is PackedScene:
        return entry.instantiate()
    elif typeof(entry) == TYPE_STRING and HERO_LIBRARY.has(entry):
        return HERO_LIBRARY[entry].instantiate()
    elif entry is Node:
        return entry
    return null

func _prepare_character_for_round(character: Node, team_index: int, member_index: int, total_members: int) -> void:
    var parent := get_tree().current_scene
    if parent and character.get_parent() != parent:
        parent.add_child(character)
    if character.has_method("reset_for_round"):
        character.reset_for_round()
    if character is Node2D:
        character.global_position = _compute_spawn_position(team_index, member_index, total_members)
    if character.has_signal("death_signal") and not character.death_signal.is_connected(_on_character_defeated):
        character.death_signal.connect(_on_character_defeated)
    character.team_index = team_index
    _active_characters.append(character)

func _compute_spawn_position(team_index: int, member_index: int, total_members: int) -> Vector2:
    var base_index := clamp(team_index, 0, team_spawn_points.size() - 1)
    var base := team_spawn_points[base_index]
    var offset_index := member_index - (total_members - 1) / 2.0
    return base + Vector2(0, offset_index * spawn_spacing)

func _start_timer() -> void:
    var timer := $RoundTimer
    if timer:
        timer.stop()
        timer.start()

func _on_character_defeated(character) -> void:
    if not _active_characters.has(character):
        return
    _active_characters.erase(character)
    _check_round_end()

func _on_round_timeout() -> void:
    if _active_characters.is_empty():
        return
    var totals := [0.0, 0.0]
    for character in _active_characters:
        totals[character.team_index] += character.health
    var winning_team := totals[0] > totals[1] ? 0 : (totals[1] > totals[0] ? 1 : -1)
    if winning_team == -1:
        _end_round([0, 1])
    else:
        _end_round([winning_team])

func _check_round_end() -> bool:
    var alive_per_team := [0, 0]
    for character in _active_characters:
        alive_per_team[character.team_index] += 1
    if alive_per_team[0] == 0 and alive_per_team[1] == 0:
        _end_round([0, 1])
        return true
    elif alive_per_team[0] == 0:
        _end_round([1])
        return true
    elif alive_per_team[1] == 0:
        _end_round([0])
        return true
    return false

func _end_round(winning_teams: Array) -> void:
    $RoundTimer.stop()
    for team in winning_teams:
        _round_scores[team] += 1
    emit_signal("round_ended", _round_number, winning_teams)
    for team in winning_teams:
        if _round_scores[team] >= required_round_wins:
            emit_signal("match_finished", team)
            return
    _prepare_round()
