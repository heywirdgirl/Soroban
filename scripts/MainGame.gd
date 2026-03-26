## MainGame.gd
## Controller cho Scene chính: res://scenes/MainGame.tscn
##
## Cấu trúc Scene:
##   Node2D (MainGame.gd)
##   ├── TextureRect          ← background.png
##   ├── Abacus               ← Abacus.tscn
##   ├── UI (CanvasLayer)
##   │   ├── NinePatchRect    ← Khung bài toán
##   │   │   └── Label        ← Hiển thị phép tính
##   │   ├── NinePatchRect    ← Khung Sóc
##   │   │   ├── TextureRect  ← squirrel_idle.png / squirrel_happy.png
##   │   │   └── Label        ← Lời thoại Sóc
##   │   ├── NinePatchRect    ← Khung điểm
##   │   │   └── Label        ← Score display
##   │   ├── Button           ← Nút "Kiểm Tra"
##   │   └── Button           ← Nút "Câu Tiếp"

extends Node2D

# ── Node refs ────────────────────────────────────────────────────────
@onready var abacus:        Abacus      = $Abacus
@onready var lbl_problem:   Label       = $UI/ProblemFrame/LblProblem
@onready var lbl_feedback:  Label       = $UI/SquirrelFrame/LblFeedback
@onready var lbl_score:     Label       = $UI/ScoreFrame/LblScore
@onready var tex_squirrel:  TextureRect = $UI/SquirrelFrame/TexSquirrel
@onready var btn_check:     Button      = $UI/BtnCheck
@onready var btn_next:      Button      = $UI/BtnNext

# Texture assets (gán trong Inspector hoặc load)
@export var tex_squirrel_idle:  Texture2D
@export var tex_squirrel_happy: Texture2D
@export var tex_squirrel_sad:   Texture2D

# ── State ────────────────────────────────────────────────────────────
var _waiting_for_next: bool = false   ## Đang chờ người chơi sang câu tiếp?


# ─────────────────────────────────────────────────────────────────────
func _ready() -> void:
	# Đăng ký Abacus với GameManager (Autoload)
	GameManager.register_abacus(abacus)

	# Kết nối signals từ GameManager
	GameManager.problem_generated.connect(_on_problem_generated)
	GameManager.answer_checked.connect(_on_answer_checked)
	GameManager.score_changed.connect(_on_score_changed)

	# Kết nối nút bấm
	btn_check.pressed.connect(_on_btn_check_pressed)
	btn_next.pressed.connect(_on_btn_next_pressed)

	# Trạng thái ban đầu
	btn_next.hide()
	_set_squirrel_idle()


# ─────────────────────────────────────────────────────────────────────
## Callback: GameManager đã sinh bài toán mới
func _on_problem_generated(problem: Dictionary) -> void:
	_waiting_for_next = false
	lbl_problem.text  = problem["expression"]
	lbl_feedback.text = "🌰 Gẩy hạt đi nào!"
	btn_check.show()
	btn_next.hide()
	_set_squirrel_idle()


# ─────────────────────────────────────────────────────────────────────
## Callback: GameManager đã kiểm tra xong đáp án
func _on_answer_checked(is_correct: bool, correct: int, user: int) -> void:
	_waiting_for_next = true
	btn_check.hide()
	btn_next.show()

	if is_correct:
		lbl_feedback.text = "🎉 Tuyệt vời! %d = %d ✅" % [correct, user]
		_set_squirrel_happy()
		_spawn_particles()   ## Hiệu ứng confetti (CPUParticles2D)
	else:
		lbl_feedback.text = "❌ Sai rồi! Đáp án là %d, bạn chọn %d" % [correct, user]
		_set_squirrel_sad()
		_shake_panel()        ## Hiệu ứng rung khung


# ─────────────────────────────────────────────────────────────────────
## Callback: điểm thay đổi
func _on_score_changed(new_score: int, new_wrong: int) -> void:
	lbl_score.text = "✅ %d  ❌ %d" % [new_score, new_wrong]


# ─────────────────────────────────────────────────────────────────────
## Nút Kiểm Tra
func _on_btn_check_pressed() -> void:
	if not _waiting_for_next:
		GameManager.check_answer()


# ─────────────────────────────────────────────────────────────────────
## Nút Câu Tiếp
func _on_btn_next_pressed() -> void:
	GameManager.generate_problem()


# ─────────────────────────────────────────────────────────────────────
## Đặt texture Sóc
func _set_squirrel_idle() -> void:
	if tex_squirrel_idle:
		tex_squirrel.texture = tex_squirrel_idle
	_animate_squirrel(Vector2(1.0, 1.0))

func _set_squirrel_happy() -> void:
	if tex_squirrel_happy:
		tex_squirrel.texture = tex_squirrel_happy
	_animate_squirrel(Vector2(1.15, 1.15))

func _set_squirrel_sad() -> void:
	if tex_squirrel_sad:
		tex_squirrel.texture = tex_squirrel_sad
	_animate_squirrel(Vector2(0.9, 0.9))

func _animate_squirrel(target_scale: Vector2) -> void:
	var tween: Tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.tween_property(tex_squirrel, "scale", target_scale, 0.25)


# ─────────────────────────────────────────────────────────────────────
## Hiệu ứng rung panel khi sai (dùng Tween)
func _shake_panel() -> void:
	var panel     = $UI/ProblemFrame
	var orig_pos: Vector2 = panel.position
	var tween:    Tween   = create_tween()

	tween.tween_property(panel, "position", orig_pos + Vector2(10, 0), 0.05)
	tween.tween_property(panel, "position", orig_pos - Vector2(10, 0), 0.05)
	tween.tween_property(panel, "position", orig_pos + Vector2(6, 0),  0.04)
	tween.tween_property(panel, "position", orig_pos - Vector2(6, 0),  0.04)
	tween.tween_property(panel, "position", orig_pos,                  0.04)


# ─────────────────────────────────────────────────────────────────────
## Kích hoạt CPUParticles2D khi trả lời đúng
func _spawn_particles() -> void:
	var particles: CPUParticles2D = $UI/CorrectParticles
	if particles:
		particles.restart()
		particles.emitting = true
