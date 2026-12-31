extends Node

signal match_state_changed(new_state: MatchState)
signal alive_count_changed(alive: int, total: int)
signal kill_registered(killer_name: String, victim_name: String, weapon_name: String)
signal match_ended(is_victory: bool, stats: Dictionary)

enum MatchState { LOBBY, AIR_DROP, ACTIVE, ENDED }
enum GameMode { SOLO, DUO, SQUAD }

var current_state: MatchState = MatchState.ACTIVE
var current_mode: GameMode = GameMode.SOLO
var max_players: int = 100
var alive_players: Array[Node3D] = []
var match_elapsed_time: float = 0.0
var local_player_kills: int = 0
var local_player_damage: float = 0.0

func _process(delta: float) -> void:
	if current_state == MatchState.ACTIVE or current_state == MatchState.AIR_DROP:
			match_elapsed_time += delta

func register_combatant(entity: Node3D) -> void:
	if not alive_players.has(entity):
			alive_players.append(entity)
		alive_count_changed.emit(alive_players.size(), max_players)

func report_elimination(killer: Node3D, victim: Node3D, weapon_name: String) -> void:
	if alive_players.has(victim):
			alive_players.erase(victim)
		alive_count_changed.emit(alive_players.size(), max_players)
		var killer_id: String = killer.name if is_instance_valid(killer) else "Safe Zone"
		var victim_id: String = victim.name if is_instance_valid(victim) else "Unknown"
		if is_instance_valid(killer) and killer.is_in_group("local_player"):
				local_player_kills += 1
			kill_registered.emit(killer_id, victim_id, weapon_name)
			_check_match_completion(victim)

func _check_match_completion(eliminated_victim: Node3D) -> void:
	if current_state == MatchState.ENDED:
			return
		if is_instance_valid(eliminated_victim) and eliminated_victim.is_in_group("local_player"):
				current_state = MatchState.ENDED
			match_ended.emit(false, _compile_stats(alive_players.size() + 1))
			return
			if alive_players.size() <= 1:
					current_state = MatchState.ENDED
				var won := alive_players.size() == 1 and alive_players[0].is_in_group("local_player")
				match_ended.emit(won, _compile_stats(1))

func _compile_stats(placement: int) -> Dictionary:
	return {
"placement": placement,
"kills": local_player_kills,
"damage": int(local_player_damage),
"survival_time": match_elapsed_time
}
