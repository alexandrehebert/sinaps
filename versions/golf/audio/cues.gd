extends Node

# Short original sine envelopes. Cache PCM once, reuse a small voice pool.
const NOTES = {
	"eat":[523,784], "key":[659,830,988], "portal":[392,587,784,1175],
	"switch":[440,660], "door":[330,494], "plate":[294], "push":[110,82],
	"shield":[659,988,1319], "collapse":[165,110,82],
	"spikes":[247,247], "loss":[294,220,147,73], "win":[523,659,784,1047,1319]
}
const RATE := 22050
var clips := {}
var voices := []
var cursor := 0

func _ready() -> void:
	for i in 5:
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -14
		add_child(voice)
		voices.append(voice)
	for key in NOTES:
		clips[key] = synth(NOTES[key])

func synth(notes: Array) -> AudioStreamWAV:
	var pcm := PackedByteArray()
	var samples := int(RATE * .093)
	pcm.resize(samples * notes.size() * 2)
	for i in notes.size():
		for j in samples:
			var u := float(j) / samples
			var phase: float = TAU * notes[i] * j / RATE
			var env := minf(1.0, 24.0*u) * pow(1.0-u, 2)
			pcm.encode_s16((i*samples+j)*2, int(env*24000*(sin(phase)+.18*sin(phase*2))))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = pcm
	return clip

func play(events: Array, sound: bool, haptic: bool) -> void:
	var spikes_played := false
	for event in events:
		# All traps rise together. Play one cue regardless of the number of tiles.
		if event.type == "spikes":
			if spikes_played:
				continue
			spikes_played = true
		if haptic and event.type in ["loss","eat","win","key","push"]:
			Input.vibrate_handheld(65 if event.type == "loss" else 18)
		if sound and AudioServer.get_driver_name() != "Dummy" and clips.has(event.type):
			var voice = voices[cursor]
			cursor = (cursor + 1) % voices.size()
			voice.stream = clips[event.type]
			voice.play()

func silence() -> void:
	for voice in voices:
		voice.stop()
		voice.stream = null

func _exit_tree() -> void:
	silence()
