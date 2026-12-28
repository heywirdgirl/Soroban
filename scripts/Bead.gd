class_name Bead
extends Area2D

signal bead_toggled(bead: Bead)

var is_upper: bool = false
var bead_index: int = 0
var pos_active: Vector2
var pos_inactive: Vector2
var is_active: bool = false
var _tween: Tween

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	input_pickable = true
	input_event.connect(_on_input_event)

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		toggle()

func toggle() -> void:
	set_active(!is_active)
	bead_toggled.emit(self)

func set_active(state: bool, animate: bool = true) -> void:
	is_active = state
	var target: Vector2 = pos_active if is_active else pos_inactive
	sprite.modulate = Color(1.2, 1.0, 0.5) if is_active else Color.WHITE
	if _tween:
		_tween.kill()
	if animate:
		_tween = create_tween()
		_tween.tween_property(self, "position", target, 0.12)
	else:
		position = target

func reset() -> void:
	set_active(false, false)