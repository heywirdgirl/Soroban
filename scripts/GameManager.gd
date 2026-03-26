## GameManager.gd
## Singleton / Autoload – Trái tim của toàn bộ game
## Đăng ký trong Project → Project Settings → Autoload
##   Name: GameManager
##   Path: res://scripts/GameManager.gd
##
## Quản lý: điểm số, âm thanh, chế độ chơi, sinh bài toán

extends Node

# ── Enums ────────────────────────────────────────────────────────────
## Các chế độ chơi. Dễ mở rộng thêm sau.
enum GameMode {
	BASIC_HARVEST,   ## Chế độ 1: 1 cột, phạm vi 0-9
	TWO_COLUMN,      ## Chế độ 2 (tương lai): 2 cột, phạm vi 0-99
	ANZAN,           ## Chế độ 3 (tương lai): tính nhẩm nhanh
}

# ── Signals ──────────────────────────────────────────────────────────
signal score_changed(new_score: int, new_wrong: int)
signal problem_generated(problem: Dictionary)
signal answer_checked(is_correct: bool, correct_answer: int, user_answer: int)

# ── Âm thanh ─────────────────────────────────────────────────────────
@onready var sfx_correct: AudioStreamPlayer = $SFXCorrect   ## Âm thanh đúng
@onready var sfx_wrong:   AudioStreamPlayer = $SFXWrong     ## Âm thanh sai
@onready var sfx_bead:    AudioStreamPlayer = $SFXBead      ## Âm thanh gẩy hạt

# ── Trạng thái Game ───────────────────────────────────────────────────
var current_mode: GameMode = GameMode.BASIC_HARVEST
var score:        int = 0
var wrong_count:  int = 0

## Bài toán hiện tại: { "expression": String, "answer": int, "terms": Array }
var current_problem: Dictionary = {}

# ── Tham chiếu đến Abacus trong Scene chính ─────────────────────────
var abacus_ref: Abacus = null


# ─────────────────────────────────────────────────────────────────────
func _ready() -> void:
	# GameManager sẵn sàng. Scene chính sẽ gọi register_abacus()
	pass


# ─────────────────────────────────────────────────────────────────────
## Scene chính gọi hàm này để đăng ký Abacus
func register_abacus(abacus: Abacus) -> void:
	abacus_ref = abacus
	# Chạy chế độ mặc định
	start_mode(GameMode.BASIC_HARVEST)


# ─────────────────────────────────────────────────────────────────────
## Bắt đầu một chế độ chơi
func start_mode(mode: GameMode) -> void:
	current_mode = mode
	score       = 0
	wrong_count = 0

	match mode:
		GameMode.BASIC_HARVEST:
			abacus_ref.setup(1)   ## 1 cột
		GameMode.TWO_COLUMN:
			abacus_ref.setup(2)   ## 2 cột (mở rộng sau)
		GameMode.ANZAN:
			abacus_ref.setup(1)   ## Tính nhẩm (mở rộng sau)

	generate_problem()


# ─────────────────────────────────────────────────────────────────────
## Sinh bài toán mới dựa vào chế độ hiện tại
func generate_problem() -> void:
	abacus_ref.reset_all()

	match current_mode:
		GameMode.BASIC_HARVEST:
			current_problem = _generate_basic_problem()
		_:
			current_problem = _generate_basic_problem()  # Fallback

	problem_generated.emit(current_problem)


# ─────────────────────────────────────────────────────────────────────
## Sinh bài toán cơ bản: 2 số hạng, kết quả + trung gian trong [0, 9]
func _generate_basic_problem() -> Dictionary:
	var a: int
	var b: int
	var op: String
	var answer: int

	# Thử lại cho đến khi ra bài hợp lệ (bảo đảm trung gian không âm và ≤ 9)
	var attempts: int = 0
	while attempts < 50:
		attempts += 1
		a = randi_range(1, 8)

		# 50% cộng, 50% trừ
		if randf() > 0.45:
			op = "+"
			b  = randi_range(1, 9 - a)   ## Đảm bảo a + b ≤ 9
			answer = a + b
		else:
			op = "−"
			if a == 0:
				continue
			b      = randi_range(1, a)   ## Đảm bảo a - b ≥ 0
			answer = a - b

		# Kiểm tra hợp lệ
		if answer >= 0 and answer <= 9 and b > 0:
			break

	return {
		"expression": "%d %s %d" % [a, op, b],   ## Chuỗi hiển thị
		"answer":     answer,                      ## Đáp án đúng
		"a": a, "b": b, "op": op,                 ## Phân tách để dễ dùng sau
		"terms": [a, b],
	}


# ─────────────────────────────────────────────────────────────────────
## Kiểm tra đáp án người chơi
func check_answer() -> void:
	if abacus_ref == null or current_problem.is_empty():
		return

	var user_answer:    int  = abacus_ref.get_total_value()
	var correct_answer: int  = current_problem["answer"]
	var is_correct:     bool = (user_answer == correct_answer)

	if is_correct:
		score += 1
		sfx_correct.play()
	else:
		wrong_count += 1
		sfx_wrong.play()

	score_changed.emit(score, wrong_count)
	answer_checked.emit(is_correct, correct_answer, user_answer)


# ─────────────────────────────────────────────────────────────────────
## Phát âm thanh gẩy hạt (Column/Bead gọi hàm này qua Autoload)
func play_bead_sound() -> void:
	sfx_bead.play()


# ─────────────────────────────────────────────────────────────────────
## Getter tiện ích
func get_score()       -> int: return score
func get_wrong_count() -> int: return wrong_count
func get_mode()        -> GameMode: return current_mode
