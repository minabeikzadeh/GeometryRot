class_name EconomyManager
extends Node
## Edges (currency) and Core health. OWNER: Member 3.

@export var core_max_health: int = 20

var edges: int = 0
var core_health: int = 0
var _kill_reward_multiplier: float = 1.0
@onready var _balance: Dictionary = GameData.balance["economy"]


func _ready() -> void:
	edges = int(_balance["starting_edges"])
	core_health = core_max_health
	GameEvents.zombie_killed.connect(_on_zombie_killed)
	GameEvents.zombie_reached_core.connect(_on_zombie_reached_core)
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


func _on_wave_started(wave_index: int) -> void:
	var tapered_waves := maxi(0, wave_index + 1 - int(_balance["full_bounty_waves"]))
	var multiplier := 1.0 - float(_balance["bounty_step"]) * tapered_waves
	_kill_reward_multiplier = maxf(float(_balance["minimum_bounty_multiplier"]), multiplier)


func _on_wave_cleared(wave_index: int) -> void:
	var bonus := int(_balance["wave_bonus_base"]) + int(_balance["wave_bonus_step"]) * wave_index
	var amount := mini(int(_balance["wave_bonus_cap"]), bonus)
	add_edges(amount)
	GameEvents.wave_bonus.emit(amount)


func _on_zombie_killed(_zombie: Node2D, reward: int) -> void:
	add_edges(roundi(reward * _kill_reward_multiplier))


func _on_zombie_reached_core(_zombie: Node2D) -> void:
	core_health -= 1  # TODO: scale by zombie size
	GameEvents.core_health_changed.emit(core_health)
	if core_health <= 0:
		GameEvents.level_lost.emit()
