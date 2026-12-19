extends RefCounted

const Classic = preload("res://levels/classic.gd")
const World = preload("res://simulation/world.gd")
const Turns = preload("res://input/turns.gd")
const PERIOD := 0.285
var world
var turns := Turns.new()
var started := false
var paused := false
var elapsed := 0.0
var speed := 1.0
var campaign_rate := 1.0
var relaxed := false
var classic_biome := "default"
var tape := ""
var playback := ""
var modified := false

func _init(level: Dictionary) -> void:
	world = World.new(level)

func steer(direction: Vector2i) -> void:
	if paused or world.status != "playing" or not playback.is_empty():
		return
	# Water owns the heading through each bend. Ice retains queued turns.
	if world.flows.has(world.body.front()):
		return
	if turns.offer(direction, world.dir) or direction == world.dir:
		if not started:
			# Start interpolating the first step on the very next frame.
			elapsed = PERIOD
		started = true

func pause(value: bool) -> void:
	paused = value
	turns.pending.clear()

func pace() -> float:
	if not world.classic:
		var current := World.FLOW_SPEED if world.flows.has(world.body.front()) else 1.0
		return campaign_rate * current * (.7 if relaxed else 1.0)
	return Classic.pace(classic_biome, world.body.size())

func advance(delta: float) -> bool:
	if not started or paused:
		return false
	# Keep elapsed in simulation seconds so growth never jumps the draw fraction.
	var rate := pace()
	var advance_by := minf(delta, 0.1) * speed * rate
	# Finish terminal movement without advancing the simulation again.
	if world.status != "playing":
		elapsed = minf(PERIOD, elapsed + advance_by)
		return false
	elapsed += advance_by
	if elapsed < PERIOD:
		return false
	elapsed -= PERIOD
	step()
	# The fraction of this frame after a current boundary uses the new pace.
	if not world.flows.is_empty():
		elapsed *= pace()/rate
	return true

func step() -> void:
	if world.status != "playing":
		return
	started = true
	if not playback.is_empty():
		turns.offer(Turns.decode(playback[world.tick]), world.dir)
	var command := Vector2i.ZERO
	if world.flows.has(world.body.front()):
		turns.pending.clear()
	elif not world.ice.has(world.body.front()):
		command = turns.take()
	tape += "." if command == Vector2i.ZERO else Turns.LETTERS.find_key(command)
	world.step(command)
	if not playback.is_empty() and world.tick >= playback.length():
		playback = ""
		if world.status == "playing":
			pause(true)

func fraction() -> float:
	if world.tick == 0:
		return 1.0
	return clampf(elapsed / PERIOD, 0.0, 1.0)
