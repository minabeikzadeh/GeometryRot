class_name EconomyManager
extends Node
## Edges (currency) and Core health. OWNER: Member 3.

@export var starting_edges: int = 200
@export var core_max_health: int = 20
@export var wave_bonus_base: int = 40
@export var wave_bonus_step: int = 10
# Balance change: Stop the wave-clear bonus from growing past 60 Edges.
@export var wave_bonus_cap: int = 60

var edges: int = 0
var core_health: int = 0
# Balance change: Keep the current wave's bounty multiplier for every kill.
var _kill_reward_multiplier: float = 1.0


func _ready() -> void:
	edges = starting_edges
	core_health = core_max_health
	GameEvents.zombie_killed.connect(_on_zombie_killed)
	GameEvents.zombie_reached_core.connect(_on_zombie_reached_core)
	# Balance change: Recalculate the bounty multiplier when each wave starts
	GameEvents.wave_started.connect(_on_wave_started)
	GameEvents.wave_cleared.connect(_on_wave_cleared)
	_emit_initial_values.call_deferred()


func _emit_initial_values() -> void:
	GameEvents.edges_changed.emit(edges)
	GameEvents.core_health_changed.emit(core_health)


func can_afford(cost: int) -> bool:
	return edges >= cost


func spend(cost: int) -> bool:
	if not can_afford(cost):
		return false
	edges -= cost
	GameEvents.edges_changed.emit(edges)
	return true


func add_edges(amount: int) -> void:
	edges += amount
	GameEvents.edges_changed.emit(edges)


# Balance change: Keep full bounties for waves 1–3, then lower to half by wave 8
func _on_wave_started(wave_index: int) -> void:
	_kill_reward_multiplier = maxf(0.5, 1.0 - 0.1 * maxi(0, wave_index - 2))


func _on_wave_cleared(wave_index: int) -> void:
	# Balance change: Pay 40, 50, and 60 for the first three clears, then cap the payout
	var amount := mini(wave_bonus_cap, wave_bonus_base + wave_bonus_step * wave_index)
	add_edges(amount)
	GameEvents.wave_bonus.emit(amount)


func _on_zombie_killed(_zombie: Node2D, reward: int) -> void:
	# Balance change: Apply the wave multiplier
	add_edges(roundi(reward * _kill_reward_multiplier))


func _on_zombie_reached_core(_zombie: Node2D) -> void:
	core_health -= 1  # TODO: scale by zombie size
	GameEvents.core_health_changed.emit(core_health)
	if core_health <= 0:
		GameEvents.level_lost.emit()
