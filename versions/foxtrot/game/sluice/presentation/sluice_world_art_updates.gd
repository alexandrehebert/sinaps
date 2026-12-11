extends RefCounted
## Per-frame current-art work, separate from the run clock and input.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")

var game


func _init(host) -> void:
	game = host


func begin_frame(delta: float, phase: Session.Phase, playing: bool) -> void:
	if not game._world_art_enabled:
		return
	if (playing and (not game._low_power or game.vortex_level)) \
			or (game.vortex_level and phase == Session.Phase.EXITING):
		game._mist_time += delta
		game._floor_material.set_shader_parameter(&"mist_time", game._mist_time)
		if game._forest_scenery != null and not game._low_power:
			(game._forest_scenery.material as ShaderMaterial).set_shader_parameter(&"wind_time", game._mist_time)
	if phase != Session.Phase.PAUSED:
		game._pickup_effects.advance(delta)
		game._forage_reactions.advance(delta)
		game._motion_effects.advance(delta)
	if phase == Session.Phase.LOST:
		game._loss_fade.advance(delta)
		if game._court_exit != null:
			game._animate_court_exit(delta)


func exiting(delta: float) -> void:
	if not game._world_art_enabled:
		return
	var session: Session = game.session
	game._refresh_exit_cues(delta)
	game._refresh_pressure_plates()
	if game._map_ambience != null:
		game._map_ambience.advance(delta, session.point_at(session.head_station()))
	if game._court_exit != null:
		game._animate_court_exit(delta)


func won(delta: float, defer_pose: bool) -> void:
	if game._world_art_enabled and game.snake.is_eating():
		game.snake.advance_face(delta)
		game._update_snake_pose(defer_pose)


func begin_playing(delta: float) -> void:
	if not game._world_art_enabled:
		return
	if not game._low_power and game._ambience.visible:
		game._ambience.advance(delta)
	game.snake.advance_face(delta)


func after_advance(delta: float, had_key: bool, was_door_open: bool, was_door_opening: bool) -> void:
	if not game._world_art_enabled:
		return
	var session: Session = game.session
	game._refresh_exit_cues(delta)
	game._refresh_pressure_plates()
	game._refresh_painted_exit()
	if not had_key and session.has_key:
		game.snake.lift_key()
	if had_key != session.has_key or was_door_open != session.door_open \
			or was_door_opening != session.is_door_opening():
		game._refresh_court_exit(delta)
	elif game._court_exit != null:
		game._animate_court_exit(delta)


func after_apertures(previous_tail: float) -> void:
	if not game._world_art_enabled:
		return
	var session: Session = game.session
	game._motion_effects.track_tail(previous_tail)
	if session.phase in [Session.Phase.LOST, Session.Phase.EXITING]:
		game.snake.reset_face()


func loss() -> void:
	if not game._world_art_enabled:
		return
	var session: Session = game.session
	game._loss_fade.begin(game.snake.loss_focus_path(), game._board.position)
	game._motion_effects.impact(session.collision_point(), session.collision_direction(),
		session.collision != Session.Collision.TAIL)


func finish_playing(delta: float) -> void:
	if not game._world_art_enabled:
		return
	var session: Session = game.session
	if game._map_ambience != null:
		game._map_ambience.advance(delta, session.point_at(session.head_station()))
	if game._upright_art != null:
		game._upright_art.animate(PortalPose.contacts(session, true),
			PortalPose.upright_crossing_pulse(session), PortalPose.upright_reflection_progress(session))
	if game._glacier_portals != null:
		game._glacier_portals.animate(delta, PortalPose.contacts(session),
			PortalPose.approach_field(session), session.portal_outflow_is_blue())
	elif session.has_floor_vortices:
		game._portals.animate(delta, PortalPose.contacts(session),
			PortalPose.approach_field(session), session.portal_outflow_is_blue())


func refresh_forage() -> void:
	if game._world_art_enabled:
		game._refresh_forage()
