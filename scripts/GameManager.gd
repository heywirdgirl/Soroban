extends Node

enum GameMode { SEED, SPROUT, TREE }

signal score_changed(new_score: int, new_wrong: int)
signal problem_generated(problem: Dictionary)
signal answer_checked(is_correct: bool, correct_answer: int, user_answer: int)

@onready var sfx_correct: AudioStreamPlayer = $SFXCorrect
@onready var sfx_wrong: AudioStreamPlayer = $SFXWrong
@onready var sfx_bead: AudioStreamPlayer = $SFXBead

var current_mode: GameMode = GameMode.SEED
var score: int = 0
var wrong_count: int = 0
var current_problem: Dictionary = {}
var abacus_ref: Abacus = null

func register_abacus(abacus: Abacus) -> void:
	abacus_ref = abacus
	start_mode(GameMode.SEED)

func get_columns() -> int:
	return current_mode + 1

func start_mode(mode: GameMode) -> void:
	current_mode = mode
	score = 0
	wrong_count = 0
	abacus_ref.setup(get_columns())
	generate_problem()

func generate_problem() -> void:
	abacus_ref.reset_all()
	current_problem = _make_problem(get_columns())
	problem_generated.emit(current_problem)

func _make_problem(cols: int) -> Dictionary:
	var max_value: int = int(pow(10, cols)) - 1
	var min_big: int = 2 if cols == 1 else int(pow(10, cols - 1))
	var big: int = randi_range(min_big, max_value)
	var small: int = randi_range(1, big - 1)

	if randf() < 0.5:
		return {"expression": "%d + %d" % [big - small, small], "answer": big}
	return {"expression": "%d − %d" % [big, small], "answer": big - small}

func check_answer() -> void:
	if abacus_ref == null or current_problem.is_empty():
		return
	var user_answer: int = abacus_ref.get_total_value()
	var correct_answer: int = current_problem["answer"]
	var is_correct: bool = user_answer == correct_answer
	if is_correct:
		score += 1
		sfx_correct.play()
	else:
		wrong_count += 1
		sfx_wrong.play()
	score_changed.emit(score, wrong_count)
	answer_checked.emit(is_correct, correct_answer, user_answer)

func play_bead_sound() -> void:
	sfx_bead.play()