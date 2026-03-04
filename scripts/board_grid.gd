@tool
extends Control
class_name BoardGrid

@export var grid_size: int = 10:
	set(value):
		grid_size = max(1, value)
		_rebuild_deferred()

@export var cell_px: int = 56:
	set(value):
		cell_px = max(4, value)
		_rebuild_deferred()

@export var show_labels: bool = true:
	set(value):
		show_labels = value
		_rebuild_deferred()

@export var editor_preview: bool = true:
	set(value):
		editor_preview = value
		_rebuild_deferred()

# If true: generated nodes become part of the scene file (saved).
# If false: they exist for preview, but won't be saved.
@export var bake_children_to_scene: bool = false:
	set(value):
		bake_children_to_scene = value
		_rebuild_deferred()

signal cell_clicked(coord: Vector2i)

@onready var grid: GridContainer = $Grid


func _ready() -> void:
	_rebuild_deferred()


func _rebuild_deferred() -> void:
	# Avoid rebuilding multiple times per frame when editing multiple properties
	call_deferred("_build")


func _build() -> void:
	# In the editor, only build if preview is enabled
	if Engine.is_editor_hint() and not editor_preview:
		_clear()
		return

	if not is_instance_valid(grid):
		return

	_clear()

	var label_offset := (1 if show_labels else 0)
	var total_cols := grid_size + label_offset
	grid.columns = total_cols
	grid.add_theme_constant_override("h_separation", 0)
	grid.add_theme_constant_override("v_separation", 0)

	for row in range(total_cols):
		for col in range(total_cols):
			var node: Control

			if show_labels and row == 0 and col == 0:
				node = _make_corner()
			elif show_labels and row == 0:
				node = _make_col_label(col)
			elif show_labels and col == 0:
				node = _make_row_label(row)
			else:
				var coord := Vector2i(col - label_offset, row - label_offset)
				node = _make_cell(coord)

			grid.add_child(node)

			# This determines whether the generated nodes are SAVED into the .tscn
			if bake_children_to_scene:
				node.owner = get_tree().edited_scene_root if Engine.is_editor_hint() else self


func _clear() -> void:
	if not is_instance_valid(grid):
		return
	for child in grid.get_children():
		child.queue_free()


func _make_corner() -> Control:
	var panel := Panel.new()
	panel.custom_minimum_size = Vector2(cell_px, cell_px)
	return panel


func _make_col_label(col_index: int) -> Label:
	var label := Label.new()
	label.text = String.chr("A".unicode_at(0) + (col_index - 1))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(cell_px, cell_px)
	return label


func _make_row_label(row_index: int) -> Label:
	var label := Label.new()
	label.text = str(row_index)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(cell_px, cell_px)
	return label


func _make_cell(coord: Vector2i) -> Button:
	var button := Button.new()
	button.text = ""
	button.custom_minimum_size = Vector2(cell_px, cell_px)

	# Prevent accidental gameplay clicks while editing the scene.
	# (You can disable this if you want click-testing in-editor.)
	if Engine.is_editor_hint():
		button.disabled = true
	else:
		button.pressed.connect(func(): cell_clicked.emit(coord))

	return button
