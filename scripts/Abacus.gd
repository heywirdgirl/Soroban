## Abacus.gd
## Quản lý toàn bộ bàn tính – một mảng các Column
## Node gốc: Node2D
## Scene: Abacus.tscn
##
## Cách dùng:
##   # Chế độ 1 cột (Basic Harvest)
##   abacus.setup(1)
##   # Sau này: Chế độ 2 cột (phép tính dưới 100)
##   abacus.setup(2)

class_name Abacus
extends Node2D

# ── Signals ──────────────────────────────────────────────────────────
## Phát mỗi khi tổng giá trị thay đổi. GameManager lắng nghe.
signal total_changed(new_total: int)

# ── Preloads ─────────────────────────────────────────────────────────
const COLUMN_SCENE: PackedScene = preload("res://scenes/Column.tscn")

# ── Config ───────────────────────────────────────────────────────────
@export var column_spacing: float = 70.0   ## Khoảng cách giữa các cột (pixel)

# ── State ────────────────────────────────────────────────────────────
var columns: Array[Column] = []   ## Danh sách tất cả cột
var _num_columns: int = 1         ## Số cột hiện tại


# ─────────────────────────────────────────────────────────────────────
func _ready() -> void:
	# Mặc định khởi động với 1 cột (Chế độ Basic Harvest)
	setup(1)


# ─────────────────────────────────────────────────────────────────────
## Thiết lập bàn tính với n cột
## Xoá các cột cũ rồi tạo cột mới
func setup(n: int) -> void:
	_num_columns = n
	_clear_columns()
	_create_columns(n)


# ─────────────────────────────────────────────────────────────────────
## Tính tổng giá trị của toàn bộ bàn tính
## Ví dụ: 2 cột [3][5] → 35 (hàng chục, hàng đơn vị)
func get_total_value() -> int:
	var total: int = 0
	for i in columns.size():
		# Cột bên trái = hàng cao hơn (nếu có nhiều cột)
		var place_value: int = 1
		# Tính lũy thừa 10 cho vị trí tương ứng
		for _p in range(columns.size() - 1 - i):
			place_value *= 10
		total += columns[i].get_value() * place_value
	return total


# ─────────────────────────────────────────────────────────────────────
## Reset toàn bộ bàn tính về 0
func reset_all() -> void:
	for col: Column in columns:
		col.reset_column()


# ─────────────────────────────────────────────────────────────────────
## Xoá tất cả Column con hiện có
func _clear_columns() -> void:
	for col in columns:
		col.queue_free()
	columns.clear()


# ─────────────────────────────────────────────────────────────────────
## Tạo n cột, căn giữa trên màn hình
func _create_columns(n: int) -> void:
	# Tổng chiều rộng để căn giữa
	var total_width: float = (n - 1) * column_spacing
	var start_x: float = -total_width / 2.0

	for i in n:
		var col: Column = COLUMN_SCENE.instantiate()
		add_child(col)
		col.position = Vector2(start_x + i * column_spacing, 0.0)
		col.column_changed.connect(_on_column_changed)
		columns.append(col)


# ─────────────────────────────────────────────────────────────────────
## Nhận signal từ Column → tính lại tổng → phát lên GameManager
func _on_column_changed(_column: Column, _value: int) -> void:
	total_changed.emit(get_total_value())
