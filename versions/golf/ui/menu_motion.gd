extends RefCounted
## Fade the last composed frame over the incoming controls. No delayed
## navigation or input lock, even when Back interrupts an existing tween.
const Motion = preload("res://presentation/motion.gd")
const DEPTH := {"home":0, "":0, "pause":1, "modes":2, "levels":2, "settings":2, "language":3}
var offset := Vector2.ZERO
var _tween: Tween
var _view := Vector2.ZERO
var _outgoing: Sprite2D

func start(hud, source: String, target: String) -> void:
	if source == target or hud.bounds == Vector2.ZERO:
		return
	finish(hud)
	if not hud.game.motion_enabled():
		return
	var back: bool = DEPTH.get(target,0) < DEPTH.get(source,0)
	var direction := Vector2.LEFT if back else Vector2.RIGHT
	if source == "" or target == "":
		direction = Vector2.DOWN if target != "" else Vector2.ZERO
	elif source == "pause" and target == "home":
		direction = Vector2.UP
	_view = hud.bounds
	if DisplayServer.get_name() != "headless":
		var frame: Image = hud.get_viewport().get_texture().get_image()
		if frame and not frame.is_empty():
			_outgoing = Sprite2D.new()
			_outgoing.texture = ImageTexture.create_from_image(frame)
			_outgoing.centered = false
			_outgoing.position = hud.sky.position
			_outgoing.scale = hud.sky.size / Vector2(frame.get_size())
			_outgoing.material = ShaderMaterial.new()
			_outgoing.material.shader = preload("res://ui/menu_exit.gdshader")
			_outgoing.material.set_shader_parameter("travel",direction*.018)
			hud.add_child(_outgoing)
	_tween = hud.create_tween()
	var shift := direction * (18.0 if direction.x == 0 else 28.0)
	apply(0.0,hud,shift)
	_tween.tween_method(apply.bind(hud,shift),0.0,1.0,Motion.RETURN if target == "" else Motion.PAGE)
	_tween.tween_callback(finish.bind(hud))

func apply(progress: float, hud, shift: Vector2) -> void:
	if not hud.game.motion_enabled() or hud.bounds != _view:
		finish(hud)
		return
	var enter := clampf((progress-.2)/.8,0.0,1.0)
	offset = (shift * (1.0-Motion.settle(enter)) * hud.scale).round()/hud.scale
	if _outgoing:
		_outgoing.material.set_shader_parameter("progress",smoothstep(.0,.68,progress))
		hud.self_modulate.a = smoothstep(.16,.76,progress)
	hud.queue_redraw()

func finish(hud) -> void:
	if _tween:
		_tween.kill()
		_tween = null
	if _outgoing:
		_outgoing.hide()
		_outgoing.queue_free()
		_outgoing = null
	offset = Vector2.ZERO
	hud.self_modulate.a = 1.0
	hud.queue_redraw()
