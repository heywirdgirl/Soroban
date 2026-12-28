extends Node2D

const MODE_NAMES: Array[String] = ["Seed · 0–9", "Sprout · 0–99", "Tree · 0–999"]

@onready var abacus: Abacus = $Abacus
@onready var lbl_problem: Label = $UI/PromptStage/LblProblem
@onready var lbl_feedback: Label = $UI/PromptStage/LblFeedback
@onready var readout: Panel = $UI/Readout
@onready var lbl_readout: Label = $UI/Readout/LblReadout
@onready var btn_action: Button = $UI/BtnAction
@onready var btn_mode: Button = $UI/BtnMode
@onready var mode_menu: VBoxContainer = $UI/ModeMenu

var _waiting_for_next: bool = false

func _ready() -> void:
	abacus.total_changed.connect(_on_total_changed)
	GameManager.problem_generated.connect(_on_problem_generated)
	GameManager.answer_checked.connect(_on_answer_checked)
	btn_action.pressed.connect(_on_btn_pressed)
	btn_mode.pressed.connect(_on_btn_mode_pressed)
	for i in mode_menu.get_child_count():
		var item: Button = mode_menu.get_child(i)
		item.text = MODE_NAMES[i]
		item.pressed.connect(_select_mode.bind(i))
	GameManager.register_abacus(abacus)
	_update_mode_ui()

func _on_btn_mode_pressed() -> void:
	mode_menu.visible = not mode_menu.visible

func _select_mode(mode: int) -> void:
	mode_menu.hide()
	if mode == GameManager.current_mode:
		return
	GameManager.start_mode(mode)
	_update_mode_ui()

func _update_mode_ui() -> void:
	btn_mode.text = MODE_NAMES[GameManager.current_mode] + "  ▼"
	# Readout luôn nằm trên cột ngoài cùng bên phải
	readout.position.x = 180.0 + 100.0 * GameManager.get_columns()

func _on_total_changed(total: int) -> void:
	lbl_readout.text = str(total)

func _on_problem_generated(problem: Dictionary) -> void:
	_waiting_for_next = false
	lbl_problem.text = problem["expression"]
	lbl_feedback.text = "Gẩy hạt đi nào!"
	lbl_readout.text = "0"
	btn_action.text = "Kiểm tra"

func _on_answer_checked(is_correct: bool, correct: int, _user: int) -> void:
	_waiting_for_next = true
	btn_action.text = "Câu tiếp"
	lbl_feedback.text = "Tuyệt vời!" if is_correct else "Sai rồi, đáp án là %d" % correct

func _on_btn_pressed() -> void:
	mode_menu.hide()
	if _waiting_for_next:
		GameManager.generate_problem()
	else:
		GameManager.check_answer()