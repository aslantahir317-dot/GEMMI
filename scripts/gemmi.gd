extends CharacterBody3D

signal spoke(line: String)
@export var patrol_speed = 1.8
@export var chase_speed = 3.2
@export var detection_distance = 9.0
var target: Node3D
var gravity = 18.0
var patrol_dir = Vector3.FORWARD
var patrol_timer = 0.0
var speech_timer = 0.0
var was_chasing = false
var tts_voice := ""
var lines_idle = [
    "Burada kim var?",
    "Seni duyabiliyorum...",
    "Neredesin?",
    "Bu evden cikamazsin."
]
var lines_chase = [
    "Seni gordum!",
    "Kacma!",
    "Seni yakalayacagim!",
    "Orada oldugunu biliyorum!"
]
func _ready():
    _choose_turkish_voice()

func _choose_turkish_voice():
    # Cihazda Turkce TTS sesi varsa onu kullan; yoksa sistemin ilk sesini sec.
    var voices = DisplayServer.tts_get_voices()
    for voice in voices:
        var language = str(voice.get("language", "")).to_lower()
        if language.begins_with("tr"):
            tts_voice = str(voice.get("id", ""))
            return
    if voices.size() > 0:
        tts_voice = str(voices[0].get("id", ""))

func _say(line: String):
    spoke.emit(line)
    if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        DisplayServer.tts_speak(line, tts_voice, 55, 1.0, 0.92, 1, true)

func _physics_process(delta):
    if not is_instance_valid(target):
        return
    var offset = target.global_position - global_position
    var distance = offset.length()
    var direction = Vector3.ZERO
    var speed = patrol_speed
    if distance < detection_distance:
        direction = Vector3(offset.x, 0, offset.z).normalized()
        speed = chase_speed
        if not was_chasing:
            _say(lines_chase.pick_random())
            speech_timer = 5.0
        was_chasing = true
    else:
        if was_chasing:
            _say("Seni kaybettim... Ama bulacagim.")
            speech_timer = 3.0
        was_chasing = false
        patrol_timer -= delta
        if patrol_timer <= 0:
            patrol_timer = randf_range(2.0, 4.0)
            patrol_dir = Vector3(randf_range(-1,1), 0, randf_range(-1,1)).normalized()
        direction = patrol_dir
        speech_timer -= delta
        if speech_timer <= 0.0:
            speech_timer = randf_range(9.0, 15.0)
            _say(lines_idle.pick_random())
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0
    if direction.length() > 0.1:
        look_at(global_position + direction, Vector3.UP)
    move_and_slide()
