extends Node

# Emitted whenever run data changes, so the HUD can update
signal kibble_changed(kibble: int)
signal cat_count_changed(cat_count: int)
signal game_over

const START_CATS := 3

var kibble := 0
var cat_count := START_CATS
var distance := 0.0
var max_cat_count := START_CATS
var is_game_over := false

func add_kibble(amount: int) -> void:
	kibble += amount
	kibble_changed.emit(kibble)

func add_cats(amount: int) -> void:
	cat_count += amount
	max_cat_count = max(max_cat_count, cat_count)
	cat_count_changed.emit(cat_count)

func remove_cats(amount: int) -> void:
	cat_count = max(0, cat_count - amount)  # never below zero
	cat_count_changed.emit(cat_count)

	# Game over only fires once
	if cat_count == 0 and not is_game_over:
		is_game_over = true
		game_over.emit()

func reset() -> void:
	kibble = 0
	cat_count = START_CATS
	distance = 0.0
	max_cat_count = START_CATS
	is_game_over = false
	kibble_changed.emit(kibble)
	cat_count_changed.emit(cat_count)
