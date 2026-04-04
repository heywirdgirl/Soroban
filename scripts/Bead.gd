## Bead.gd
## Đại diện cho một hạt trên bàn tính Soroban (quả óc chó)
## Node gốc: Area2D (để nhận click)
## Scene: Bead.tscn
##
## Cấu trúc Scene:
##   Area2D (Bead.gd)
##   ├── Sprite2D        ← walnut.png
##   ├── CollisionShape2D ← CapsuleShape2D
##   └── AnimationPlayer  (tuỳ chọn, hoặc dùng Tween)


class_name Bead
extends Area2D

# ── Signals ──────────────────────────────────────────────────────────
## Phát khi hạt bị gẩy. Column lắng nghe signal này.
signal bead_toggled(bead: Bead)

# ── Export vars (chỉnh được trong Inspector) ─────────────────────────
@export var is_upper: bool = false   ## true = hạt 5 (hàng trên), false = hạt 1 (hàng dưới)
@export var bead_index: int = 0      ## Vị trí hạt trong cột (hàng dưới: 0..3)

# ── Vị trí khi active / inactive ─────────────────────────────────────
@export var pos_active:   Vector2 = Vector2(0,  10)   ## Vị trí khi gẩy vào thanh ngang
@export var pos_inactive: Vector2 = Vector2(0, -10)   ## Vị trí resting

# ── Trạng thái ───────────────────────────────────────────────────────
var is_active: bool = false   ## Hạt đang được kích hoạt?

# ── Node refs ────────────────────────────────────────────────────────
@onready var sprite: Sprite2D = $Sprite2D


# ─────────────────────────────────────────────────────────────────────
func _ready() -> void:
	# Cho phép nhận input từ chuột / cảm ứng
	input_pickable = true
	_update_visual(false)  # Không tween khi khởi động


# ─────────────────────────────────────────────────────────────────────
## Nhận sự kiện click / tap
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			toggle()


# ─────────────────────────────────────────────────────────────────────
## Gẩy hạt: đổi trạng thái và phát signal
func toggle() -> void:
	set_active(!is_active)
	bead_toggled.emit(self)


# ─────────────────────────────────────────────────────────────────────
## Đặt trạng thái mà KHÔNG phát signal (dùng khi reset hoặc sync)
func set_active(state: bool, animate: bool = true) -> void:
	is_active = state
	_update_visual(animate)


# ─────────────────────────────────────────────────────────────────────
## Cập nhật vị trí hạt bằng Tween (mượt mà)
func _update_visual(animate: bool = true) -> void:
	var target_pos: Vector2 = pos_active if is_active else pos_inactive

	if animate:
		# Godot 4: create_tween() thay thế Tween node cũ
		var tween: Tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_BACK)  # Hiệu ứng nảy nhẹ
		tween.tween_property(self, "position", target_pos, 0.18)
	else:
		position = target_pos

	# Thay đổi modulate để phân biệt active/inactive
	var target_color: Color = Color(1.2, 1.0, 0.5) if is_active else Color(1.0, 1.0, 1.0)
	if animate:
		var tween2: Tween = create_tween()
		tween2.tween_property(sprite, "modulate", target_color, 0.15)
	else:
		sprite.modulate = target_color


# ─────────────────────────────────────────────────────────────────────
## Reset hạt về trạng thái ban đầu (không active, không animate)
func reset() -> void:
	set_active(false, false)
