## Column.gd
## Quản lý một cột Soroban: 1 hạt trên (giá trị 5) + 4 hạt dưới (giá trị 1)
## Node gốc: Node2D
## Scene: Column.tscn
##
## Cấu trúc Scene:
##   Node2D (Column.gd)
##   ├── UpperBead      ← instance của Bead.tscn (is_upper=true)
##   ├── LowerBead0     ← instance của Bead.tscn (bead_index=0)
##   ├── LowerBead1     ← instance của Bead.tscn (bead_index=1)
##   ├── LowerBead2     ← instance của Bead.tscn (bead_index=2)
##   ├── LowerBead3     ← instance của Bead.tscn (bead_index=3)
##   ├── Beam           ← ColorRect / Sprite2D (thanh ngang phân cách)
##   └── Rod            ← ColorRect (thanh dọc)

class_name Column
extends Node2D

# ── Signals ──────────────────────────────────────────────────────────
## Phát khi giá trị cột thay đổi. Abacus lắng nghe.
signal column_changed(column: Column, new_value: int)

# ── Node refs (gán bằng @onready hoặc export) ────────────────────────
@onready var upper_bead:  Bead = $UpperBead
@onready var lower_beads: Array[Bead] = [
	$LowerBead0,
	$LowerBead1,
	$LowerBead2,
	$LowerBead3,
]

# ── Hằng số vị trí (pixel) ───────────────────────────────────────────
const BEAD_HEIGHT:     float = 28.0   ## Chiều cao 1 hạt
const BEAM_Y:          float = 0.0    ## Y của thanh ngang (điểm gốc)
const UPPER_INACTIVE_Y: float = -50.0 ## Vị trí hạt trên khi chưa kích hoạt
const UPPER_ACTIVE_Y:   float = -10.0 ## Vị trí hạt trên khi kích hoạt (áp vào beam)
const LOWER_ACTIVE_Y:   float =  10.0 ## Y hàng đầu tiên hạt dưới khi kích hoạt


# ─────────────────────────────────────────────────────────────────────
func _ready() -> void:
	_setup_bead_positions()
	_connect_signals()


# ─────────────────────────────────────────────────────────────────────
## Gán vị trí active/inactive cho từng hạt dựa vào BEAM_Y
func _setup_bead_positions() -> void:
	# Hạt trên
	upper_bead.is_upper     = true
	upper_bead.pos_inactive = Vector2(0, UPPER_INACTIVE_Y)
	upper_bead.pos_active   = Vector2(0, UPPER_ACTIVE_Y)
	upper_bead.set_active(false, false)

	# 4 hạt dưới – từ trên xuống (index 0 gần beam nhất)
	for i in lower_beads.size():
		var bead: Bead = lower_beads[i]
		bead.is_upper    = false
		bead.bead_index  = i
		# inactive: rải đều từ beam xuống dưới
		bead.pos_inactive = Vector2(0, LOWER_ACTIVE_Y + (i + 1) * BEAD_HEIGHT * 1.1)
		# active: áp sát beam (xếp chồng từ trên xuống)
		bead.pos_active   = Vector2(0, LOWER_ACTIVE_Y + i * BEAD_HEIGHT * 1.05)
		bead.set_active(false, false)


# ─────────────────────────────────────────────────────────────────────
## Kết nối signal từ tất cả Bead con
func _connect_signals() -> void:
	upper_bead.bead_toggled.connect(_on_upper_bead_toggled)
	for bead: Bead in lower_beads:
		bead.bead_toggled.connect(_on_lower_bead_toggled)


# ─────────────────────────────────────────────────────────────────────
## Khi hạt trên (5) được gẩy
func _on_upper_bead_toggled(_bead: Bead) -> void:
	_emit_change()


# ─────────────────────────────────────────────────────────────────────
## Khi một hạt dưới được gẩy
## Quy tắc Soroban: các hạt phải xếp liên tục (không có khoảng trống)
func _on_lower_bead_toggled(toggled_bead: Bead) -> void:
	var idx: int = toggled_bead.bead_index

	if toggled_bead.is_active:
		# Gẩy XUỐNG → kích hoạt tất cả hạt từ 0 đến idx
		for i in range(0, idx + 1):
			lower_beads[i].set_active(true)
	else:
		# Gẩy LÊN → hủy kích hoạt tất cả hạt từ idx đến 3
		for i in range(idx, lower_beads.size()):
			lower_beads[i].set_active(false)

	_emit_change()


# ─────────────────────────────────────────────────────────────────────
## Tính và trả về giá trị cột hiện tại (0..9)
func get_value() -> int:
	var val: int = 0
	if upper_bead.is_active:
		val += 5
	for bead: Bead in lower_beads:
		if bead.is_active:
			val += 1
	return val


# ─────────────────────────────────────────────────────────────────────
## Reset cột về 0
func reset_column() -> void:
	upper_bead.reset()
	for bead: Bead in lower_beads:
		bead.reset()
	_emit_change()


# ─────────────────────────────────────────────────────────────────────
## Phát signal lên Abacus
func _emit_change() -> void:
	column_changed.emit(self, get_value())
