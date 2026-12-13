extends Node

#--- chips ---#
signal update_ui
var chip_count: int = 0

#--- dealer stats ---#
var smash_wait_time = 0.8
var chase_speed = 300.0
var num_bugs_smash_spawns = 1
var dealer_throw_wait_time = 0.6
var dealer_throw_move_speed = 200.0
var dealer_throw_card_speed = 1000.0
var num_cards_thrown = 3
var dealer_idle_wait_time = 2.0
var phase = 1
var dealer_health = 15.0

#--- player stats ---#
var speed: float = 400.0
var attack: float = 1.0
var max_cool_down = 0.3
var bullet_speed = 700.0

var enemy_drop_value = 10

var player_died_yet = false

#--- upgrades ---#
var jack_upgrades: Dictionary = { # name : desc, icon, stat, value
	"Fast Play I" : ["Gotta go fast! Increases movement speed.", load("res://art/sprites/upgrade_player_speed.png"), "speed", 2], # percent
	"All In I" : ["Bigger payout! Enemies drop more chips.", load("res://art/sprites/upgrade_more_chips.png"), "enemy_drop_value", 2], # int
	"Live Cards I" : ["Ratatatat! Lowers weapon cooldown.", load("res://art/sprites/upgrade_cooldown.png"), "max_cool_down", 2], # percent
	"Raise I" : ["Whoosh! Increases bullet speed.", load("res://art/sprites/upgrade_bullet_speed.png"), "bullet_speed", 2] # percent
}
var queen_upgrades: Dictionary = { # name : desc, icon, stat, value
	"Fast Play II" : ["Gotta go fast! Increases movement speed.", load("res://art/sprites/upgrade_player_speed.png"), "speed", 5], # percent
	"All In II" : ["Bigger payout! Enemies drop more chips.", load("res://art/sprites/upgrade_more_chips.png"), "enemy_drop_value", 4], # int
	"Royal Flush I" : ["Pew! pew! Bullets deal more damage.", load("res://art/sprites/upgrade_bullet_damage.png"), "attack", 0.5], # float
	"Live Cards II" : ["Ratatatat! Lowers weapon cooldown.", load("res://art/sprites/upgrade_cooldown.png"), "max_cool_down", 5], # percent
	"Raise II" : ["Whoosh! Increases bullet speed.", load("res://art/sprites/upgrade_bullet_speed.png"), "bullet_speed", 5] # percent
}
var king_upgrades: Dictionary = { # name : desc, icon, stat, value
	"Fast Play III" : ["Gotta go fast! Increases movement speed.", load("res://art/sprites/upgrade_player_speed.png"), "speed", 15], # percent
	"All In III" : ["Bigger payout! Enemies drop more chips.", load("res://art/sprites/upgrade_more_chips.png"), "enemy_drop_value", 8], # int
	"Royal Flush II" : ["Pew! pew! Bullets deal more damage.", load("res://art/sprites/upgrade_bullet_damage.png"), "attack", 1.0], # float
	"Live Cards III" : ["Ratatatat! Lowers weapon cooldown.", load("res://art/sprites/upgrade_cooldown.png"), "max_cool_down", 10], # percent
	"Raise III" : ["Whoosh! Increases bullet speed.", load("res://art/sprites/upgrade_bullet_speed.png"), "bullet_speed", 10] # percent
}

var all_upgrades: Array[Dictionary]

var upgrade_pool: Array[int] = [
	0, 0, 0, 0, 0, 0, 1, 1, 1, 2
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_died_yet = false
	chip_count = 0
	set_dealer_phase(1)
	MessageBus.connect("collect_chips", change_chip_count)

func change_chip_count(amount: int):
	chip_count += amount
	update_ui.emit()

func select_upgrade() -> Array:
	var rarity = upgrade_pool.pick_random()
	var upgrade_name: String
	var data: Array = []
	match rarity:
		0:
			upgrade_name = jack_upgrades.keys().pick_random()
			data = [upgrade_name, jack_upgrades.get(upgrade_name)]
		1:
			upgrade_name = queen_upgrades.keys().pick_random()
			data = [upgrade_name, queen_upgrades.get(upgrade_name)]
		2:
			upgrade_name = king_upgrades.keys().pick_random()
			data = [upgrade_name, king_upgrades.get(upgrade_name)]
		_:
			data = ["Error", []]
	return data

func upgrade_stat(stat_name: String, value):
	match stat_name:
		"speed":
			speed += value / 100.0 * 400
		"enemy_drop_value":
			enemy_drop_value += value
		"attack":
			attack += value
		"max_cool_down":
			max_cool_down -= value / 100.0 * 0.3
		"bullet_speed":
			bullet_speed += value / 100.0 * 700.0

func format_upgrade(stat_name: String, new_value) -> String:
	print(new_value)
	var res: String
	if !(stat_name == "enemy_drop_value" or stat_name == "attack"):
		res = "\n\n{0}x --> [color=web_green]{1}x[/color]"
	else:
		res = "\n\n{0} --> [color=web_green]{1}[/color]"
	match stat_name:
		"speed":
			var v = speed + (new_value / 100.0) * 400.0
			return res.format([get_percentage(400.0, speed), get_percentage(400.0, v)])
		"enemy_drop_value":
			return res.format([enemy_drop_value, enemy_drop_value + new_value])
		"attack":
			return res.format([attack, attack + new_value])
		"max_cool_down":
			var v = max_cool_down - (new_value / 100.0) * 0.3
			return res.format([get_percentage(0.3, max_cool_down), get_percentage(0.3, v)])
		"bullet_speed":
			var v = bullet_speed + (new_value / 100.0) * 700.0
			return res.format([get_percentage(700.0, bullet_speed), get_percentage(700.0, v)])
		_:
			return res.format([-1, -1])

func get_percentage(base, value) -> float:
	var p = (value) / base
	return p

func set_dealer_phase(value: int):
	phase = value
	if (value == 2):
		smash_wait_time = 0.6
		chase_speed = 400.0
		num_bugs_smash_spawns = 2
		dealer_throw_wait_time = 0.3
		dealer_throw_move_speed = 2000.0
		dealer_throw_card_speed = 900.0
		num_cards_thrown = 5
		dealer_idle_wait_time = 1.0
	elif (value == 1):
		smash_wait_time = 0.8
		chase_speed = 300.0
		num_bugs_smash_spawns = 1
		dealer_throw_wait_time = 0.6
		dealer_throw_move_speed = 1000.0
		dealer_throw_card_speed = 800.0
		num_cards_thrown = 3
		dealer_idle_wait_time = 2.0

func get_dealer_phase() -> int:
	return phase
