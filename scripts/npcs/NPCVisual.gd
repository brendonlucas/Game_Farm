extends AnimatedSprite2D
## Renderizador reutilizável, sem movimento, relógio ou alteração de save.
const DIRECTIONS := ["down", "left", "up", "right"]
@export var auto_frame_layout := false
@export_range(16.0, 128.0, 1.0) var display_frame_height := 64.0
var facing := "down"
var moving := false
var walk_speed_scale := 1.0
var _depth_shift := Vector2.ZERO
var _depth_compensation := Vector2.ZERO
var _align_auto_frame := true

## Move apenas a origem de desenho para os pés. Em layout manual, compensa
## o offset na textura para conservar exatamente o posicionamento desenhado.
func align_depth_origin(foot_position: Vector2, align_auto_frame: bool = true) -> void:
	_clear_depth_compensation()
	_depth_shift += foot_position - position
	position = foot_position
	_align_auto_frame = align_auto_frame
	_apply_depth_compensation()

func _clear_depth_compensation() -> void:
	if _depth_compensation != Vector2.ZERO:
		offset -= _depth_compensation
		_depth_compensation = Vector2.ZERO

func _apply_depth_compensation() -> void:
	if auto_frame_layout and _align_auto_frame: return
	if _depth_shift.is_zero_approx() or is_zero_approx(transform.determinant()): return
	var correction := -transform.affine_inverse().basis_xform(_depth_shift)
	# AnimatedSprite2D espelha também o offset quando flip está ativo.
	if flip_h: correction.x = -correction.x
	if flip_v: correction.y = -correction.y
	_depth_compensation = correction
	offset += correction

func configure(frames_path: String, keep_assigned: bool = false) -> bool:
	stop()
	_clear_depth_compensation()
	var assigned: SpriteFrames = sprite_frames if keep_assigned else null
	sprite_frames = null
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = false
	if not keep_assigned:
		offset = Vector2(-16, -32)
		scale = Vector2(2, 2)
	var frames: SpriteFrames = assigned
	if frames == null:
		if frames_path.is_empty() or not ResourceLoader.exists(frames_path, "SpriteFrames"): return false
		frames = load(frames_path) as SpriteFrames
	if not valid_frames(frames): return false
	sprite_frames = frames
	if not auto_frame_layout: _apply_depth_compensation()
	_apply_motion()
	return true

static func valid_frames(frames: SpriteFrames) -> bool:
	if frames == null: return false
	for direction in DIRECTIONS:
		for prefix in ["idle_", "walk_"]:
			var key := StringName(prefix + direction)
			if not frames.has_animation(key): return false
			for index in range(frames.get_frame_count(key)):
				var tex := frames.get_frame_texture(key, index)
				if tex == null or tex.get_size().x <= 0 or tex.get_size().y <= 0: return false
	return true

func set_facing(direction: String) -> void:
	if direction not in DIRECTIONS: return
	facing = direction
	_apply_motion()

## Called by the future navigator with actual velocity, not intended destination.
func set_motion(velocity: Vector2) -> void:
	moving = velocity.length_squared() > 0.01
	if moving:
		if absf(velocity.x) > absf(velocity.y):
			facing = "right" if velocity.x > 0.0 else "left"
		else:
			facing = "down" if velocity.y > 0.0 else "up"
	_apply_motion()

func _apply_motion() -> void:
	if sprite_frames == null: return
	var key := StringName(("walk_" if moving else "idle_") + facing)
	if not sprite_frames.has_animation(key): return
	if sprite_frames.get_frame_count(key) == 0:
		if is_playing(): stop()
		if animation != key: animation = key
		return
	if auto_frame_layout:
		var tex: Texture2D = sprite_frames.get_frame_texture(key, 0)
		if tex != null and tex.get_height() > 0:
			_clear_depth_compensation()
			var factor: float = display_frame_height / float(tex.get_height())
			scale = Vector2.ONE * factor
			offset = Vector2(-float(tex.get_width()) * 0.5, -float(tex.get_height()))
			_apply_depth_compensation()
	if animation != key or not is_playing(): play(key)
	speed_scale = walk_speed_scale if moving else 1.0

func has_drawable_frame() -> bool:
	return sprite_frames != null and sprite_frames.has_animation(animation) and sprite_frames.get_frame_count(animation) > 0
