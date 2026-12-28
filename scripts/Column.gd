class_name Column
extends Node2D

signal column_changed(column: Column, new_value: int)

@onready var upper_bead: Bead = $UpperBead
@onready var lower_beads: Array[Bead] = [$LowerBead0, $LowerBead1, $LowerBead2, $LowerBead3]

const STEP: float = 90.0

func _ready() -> void:
	upper_bead.is_upper = true
	upper_bead.pos_inactive = Vector2(0, -145)
	upper_bead.pos_active = Vector2(0, -55)
	upper_bead.reset()
	upper_bead.bead_toggled.connect(_on_upper_toggled)

	for i in lower_beads.size():
		var bead: Bead = lower_beads[i]
		bead.bead_index = i
		bead.pos_active = Vector2(0, 55 + i * STEP)
		bead.pos_inactive = Vector2(0, 55 + (i + 1) * STEP)
		bead.reset()
		bead.bead_toggled.connect(_on_lower_toggled)

func _on_upper_toggled(_bead: Bead) -> void:
	_emit_change()

func _on_lower_toggled(toggled: Bead) -> void:
	var idx: int = toggled.bead_index
	if toggled.is_active:
		for i in range(0, idx + 1):
			lower_beads[i].set_active(true)
	else:
		for i in range(idx, lower_beads.size()):
			lower_beads[i].set_active(false)
	_emit_change()

func get_value() -> int:
	var val: int = 5 if upper_bead.is_active else 0
	for bead: Bead in lower_beads:
		if bead.is_active:
			val += 1
	return val

func reset_column() -> void:
	upper_bead.reset()
	for bead: Bead in lower_beads:
		bead.reset()
	_emit_change()

func _emit_change() -> void:
	column_changed.emit(self, get_value())