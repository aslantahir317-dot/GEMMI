extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const GEMMI_SCRIPT = preload("res://scripts/gemmi.gd")

var player: CharacterBody3D
var gemmi: CharacterBody3D
var door_body: StaticBody3D
var status_label: Label
var message_label: Label
var restart_button: Button
var keys_collected := 0
var total_keys := 3
var ended := false

func _ready() -> void:
    if not InputMap.has_action("run"):
        InputMap.add_action("run")
    _build_house()
    _build_expanded_wings()
    _add_room_details()
    _setup_lighting()
    _create_player()
    _create_ui()
    _create_gemmi()
    _create_pickups()
    _create_exit()
    _update_hud()

func _build_house() -> void:
    _add_box(Vector3(0, -0.25, 0), Vector3(22, 0.5, 22), Color(0.16, 0.15, 0.15))
    # Ana salon ile yan odalar arasinda gecis bosluklari birak.
    for z in [-7.5, 7.5]:
        _add_box(Vector3(-11, 1.5, z), Vector3(0.4, 3, 7), Color(0.20, 0.18, 0.18))
        _add_box(Vector3(11, 1.5, z), Vector3(0.4, 3, 7), Color(0.20, 0.18, 0.18))
    _add_box(Vector3(0, 1.5, 11), Vector3(22, 3, 0.4), Color(0.20, 0.18, 0.18))
    _add_box(Vector3(-6.5, 1.5, -11), Vector3(9, 3, 0.4), Color(0.20, 0.18, 0.18))
    _add_box(Vector3(6.5, 1.5, -11), Vector3(9, 3, 0.4), Color(0.20, 0.18, 0.18))
    door_body = _add_box(Vector3(0, 1.45, -10.8), Vector3(3.8, 2.9, 0.35), Color(0.24, 0.12, 0.08))

    # Eski evin icindeki dolaplar ve bolmeler.
    _add_box(Vector3(-6.5, 0.9, 2.0), Vector3(2.0, 1.8, 1.0), Color(0.23, 0.14, 0.09))
    _add_box(Vector3(6.3, 0.8, -3.5), Vector3(1.3, 1.6, 2.2), Color(0.19, 0.12, 0.08))
    _add_box(Vector3(-2.5, 0.65, -5.5), Vector3(2.5, 1.3, 1.0), Color(0.22, 0.16, 0.12))
    _add_box(Vector3(3.5, 0.6, 4.0), Vector3(2.0, 1.2, 1.4), Color(0.18, 0.13, 0.10))

func _build_expanded_wings() -> void:
    # Ana evin iki yanina kesfedilebilir yeni bolumler ekle.
    for x in [-20.0, 20.0]:
        _add_box(Vector3(x, -0.28, 0), Vector3(18, 0.5, 22), Color(0.105, 0.095, 0.105))
        _add_box(Vector3(x, 1.5, -11), Vector3(18, 3, 0.4), Color(0.17, 0.15, 0.16))
        _add_box(Vector3(x, 1.5, 11), Vector3(18, 3, 0.4), Color(0.17, 0.15, 0.16))
    _add_box(Vector3(-29, 1.5, 0), Vector3(0.4, 3, 22), Color(0.17, 0.15, 0.16))
    _add_box(Vector3(29, 1.5, 0), Vector3(0.4, 3, 22), Color(0.17, 0.15, 0.16))
    # Yan odalarin arka tarafinda dar servis koridorlari.
    _add_box(Vector3(-20, 1.5, -1.0), Vector3(0.35, 3, 7), Color(0.16, 0.14, 0.15))
    _add_box(Vector3(20, 1.5, 1.0), Vector3(0.35, 3, 7), Color(0.16, 0.14, 0.15))
    # Koridor gecitleri acik birakilir; oyuncu odalar arasinda dolasabilir.

func _add_room_details() -> void:
    var wood := Color(0.16, 0.085, 0.055)
    var dark_wood := Color(0.095, 0.055, 0.04)
    var metal := Color(0.12, 0.14, 0.16)
    # Sol kanat: terk edilmis yatak odasi ve dolap.
    _add_box(Vector3(-24, 0.42, -6), Vector3(5.0, 0.65, 2.8), wood)
    _add_box(Vector3(-24, 0.82, -6), Vector3(4.7, 0.18, 2.5), Color(0.28, 0.24, 0.25))
    _add_box(Vector3(-27, 1.25, 5), Vector3(1.5, 2.5, 2.0), dark_wood)
    _add_box(Vector3(-16, 1.1, 6), Vector3(2.4, 2.2, 1.2), wood)
    # Sag kanat: depo, raflar ve calisma masasi.
    _add_box(Vector3(24, 0.65, -6), Vector3(4.0, 1.3, 1.4), dark_wood)
    _add_box(Vector3(27, 1.4, 4), Vector3(1.0, 2.8, 5.0), metal)
    _add_box(Vector3(27, 0.6, 4), Vector3(1.25, 0.15, 5.2), Color(0.22, 0.19, 0.18))
    _add_box(Vector3(16, 0.8, -5), Vector3(2.5, 1.6, 1.2), wood)
    # Ana salonda kirik kolonlar ve dagilmis esyalar.
    for p in [Vector3(-4, 1.2, 1), Vector3(4, 1.2, 1), Vector3(-4, 1.2, -7), Vector3(4, 1.2, -7)]:
        _add_box(p, Vector3(0.45, 2.4, 0.45), Color(0.19, 0.17, 0.18))
    _add_box(Vector3(1.8, 0.22, 3.0), Vector3(3.2, 0.35, 0.8), dark_wood)
    _add_box(Vector3(-1.2, 0.18, -1.8), Vector3(1.6, 0.3, 2.4), Color(0.12, 0.10, 0.12))
    # Tavandan sarkan kirişler mekana derinlik verir.
    for x in [-8, -4, 0, 4, 8]:
        _add_box(Vector3(x, 2.85, 0), Vector3(0.18, 0.22, 21), dark_wood)

func _setup_lighting() -> void:
    var environment_node := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.012, 0.009, 0.018)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.20, 0.19, 0.23)
    environment.ambient_light_energy = 0.52
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.075, 0.065, 0.09)
    environment.fog_density = 0.018
    environment_node.environment = environment
    add_child(environment_node)

    var moon := DirectionalLight3D.new()
    moon.rotation_degrees = Vector3(-48, -28, 0)
    moon.light_energy = 0.28
    add_child(moon)

    for point in [Vector3(-7, 2.5, 6), Vector3(7, 2.5, -2), Vector3(0, 2.5, -8)]:
        var lamp := OmniLight3D.new()
        lamp.position = point
        lamp.light_color = Color(1.0, 0.72, 0.48)
        lamp.light_energy = 0.65
        lamp.omni_range = 7.0
        add_child(lamp)

func _create_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 0.78, 8)
    add_child(player)
    _make_capsule(player, Color(0.12, 0.42, 0.72), 0.32, 1.4)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 2.65, 5.0)
    camera.rotation_degrees.x = -17
    camera.fov = 82
    camera.current = true
    player.add_child(camera)

func _create_gemmi() -> void:
    gemmi = CharacterBody3D.new()
    gemmi.set_script(GEMMI_SCRIPT)
    gemmi.position = Vector3(0, 0.78, -4.5)
    gemmi.target = player
    add_child(gemmi)
    _make_capsule(gemmi, Color(0.58, 0.52, 0.45), 0.43, 1.65)

    var eyes := MeshInstance3D.new()
    var eye_mesh := SphereMesh.new()
    eye_mesh.radius = 0.075
    eye_mesh.height = 0.15
    eyes.mesh = eye_mesh
    eyes.position = Vector3(0.16, 0.35, -0.36)
    var second_eye := eyes.duplicate() as MeshInstance3D
    second_eye.position = Vector3(-0.16, 0.35, -0.36)
    var eye_material := StandardMaterial3D.new()
    eye_material.albedo_color = Color(0.9, 0.04, 0.025)
    eye_material.emission_enabled = true
    eye_material.emission = Color(0.65, 0.01, 0.005)
    eyes.material_override = eye_material
    second_eye.material_override = eye_material
    gemmi.add_child(eyes)
    gemmi.add_child(second_eye)

    var speech := Label.new()
    speech.name = "GemmiSpeech"
    speech.text = "Evde bir ses var..."
    speech.position = Vector2(18, 86)
    speech.add_theme_font_size_override("font_size", 18)
    speech.add_theme_color_override("font_color", Color(1.0, 0.72, 0.58))
    $UI.add_child(speech)
    gemmi.spoke.connect(func(line: String) -> void: speech.text = "GEMMI: " + line)

func _create_pickups() -> void:
    _create_key(Vector3(-24, 0.9, 6))
    _create_key(Vector3(24, 0.9, -6))
    _create_key(Vector3(0, 0.9, 6))

func _create_key(pos: Vector3) -> void:
    var key_area := Area3D.new()
    key_area.position = pos
    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 0.75
    collision.shape = sphere
    key_area.add_child(collision)

    var visual := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.22
    mesh.height = 0.44
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(1.0, 0.68, 0.08)
    material.metallic = 0.65
    material.emission_enabled = true
    material.emission = Color(0.45, 0.22, 0.01)
    visual.material_override = material
    key_area.add_child(visual)
    add_child(key_area)
    key_area.body_entered.connect(_on_key_body_entered.bind(key_area))

func _on_key_body_entered(body: Node3D, key_area: Area3D) -> void:
    if body != player or ended or not is_instance_valid(key_area):
        return
    key_area.queue_free()
    keys_collected += 1
    _update_hud()
    message_label.text = "Anahtar bulundu! (%d/%d)" % [keys_collected, total_keys]
    if keys_collected == total_keys:
        message_label.text = "Tum anahtarlar sende! Cikis kapisi acildi."
        if is_instance_valid(door_body):
            door_body.queue_free()

func _create_exit() -> void:
    var exit_area := Area3D.new()
    exit_area.position = Vector3(0, 1.0, -10.0)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(3.5, 2.5, 2.0)
    collision.shape = shape
    exit_area.add_child(collision)
    add_child(exit_area)
    exit_area.body_entered.connect(_on_exit_entered)

func _on_exit_entered(body: Node3D) -> void:
    if body != player or ended:
        return
    if keys_collected >= total_keys:
        _finish("KAZANDIN! Evden kurtuldun.")
    else:
        message_label.text = "Cikis kilitli. %d anahtar daha bulmalisin." % (total_keys - keys_collected)

func _create_ui() -> void:
    var ui := CanvasLayer.new()
    ui.name = "UI"
    add_child(ui)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(root)

    status_label = Label.new()
    status_label.position = Vector2(18, 18)
    status_label.add_theme_font_size_override("font_size", 24)
    status_label.add_theme_color_override("font_color", Color(1, 1, 1))
    root.add_child(status_label)

    message_label = Label.new()
    message_label.position = Vector2(18, 54)
    message_label.add_theme_font_size_override("font_size", 18)
    message_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.60))
    root.add_child(message_label)
    
    var screen := get_viewport().get_visible_rect().size
    _add_control_button(root, "▲", "ui_up", Vector2(94, screen.y - 226))
    _add_control_button(root, "◀", "ui_left", Vector2(20, screen.y - 152))
    _add_control_button(root, "▼", "ui_down", Vector2(94, screen.y - 152))
    _add_control_button(root, "▶", "ui_right", Vector2(168, screen.y - 152))
    _add_control_button(root, "KOŞ", "run", Vector2(screen.x - 112, screen.y - 154), Vector2(88, 88))
    var rotate_button := Button.new()
    rotate_button.text = "↻ EKRANI DÖNDÜR"
    rotate_button.position = Vector2(screen.x - 220, 18)
    rotate_button.size = Vector2(202, 52)
    rotate_button.focus_mode = Control.FOCUS_NONE
    rotate_button.add_theme_font_size_override("font_size", 17)
    var rotate_style := StyleBoxFlat.new()
    rotate_style.bg_color = Color(0.035, 0.045, 0.065, 0.88)
    rotate_style.border_color = Color(0.45, 0.68, 0.88, 0.9)
    rotate_style.set_border_width_all(2)
    rotate_style.set_corner_radius_all(14)
    rotate_button.add_theme_stylebox_override("normal", rotate_style)
    rotate_button.add_theme_stylebox_override("hover", rotate_style)
    rotate_button.add_theme_stylebox_override("pressed", rotate_style)
    rotate_button.add_theme_color_override("font_color", Color(0.9, 0.96, 1.0))
    rotate_button.pressed.connect(_toggle_orientation)
    root.add_child(rotate_button)

    restart_button = Button.new()
    restart_button.text = "YENIDEN DENE"
    restart_button.position = Vector2(screen.x * 0.5 - 105, screen.y * 0.5 + 40)
    restart_button.size = Vector2(210, 64)
    restart_button.add_theme_font_size_override("font_size", 20)
    restart_button.visible = false
    restart_button.pressed.connect(_restart_game)
    root.add_child(restart_button)

    message_label.text = "3 anahtari bul ve cikis kapisina ulas!"

func _toggle_orientation() -> void:
    var current := DisplayServer.screen_get_orientation()
    if current == DisplayServer.SCREEN_LANDSCAPE or current == DisplayServer.SCREEN_REVERSE_LANDSCAPE:
        DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
    else:
        DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
    await get_tree().create_timer(0.35).timeout
    get_tree().reload_current_scene()

func _add_control_button(root: Control, caption: String, action: String, pos: Vector2, button_size: Vector2 = Vector2(66, 66)) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = button_size
    button.focus_mode = Control.FOCUS_NONE
    button.modulate = Color(1, 1, 1, 0.96)
    button.add_theme_font_size_override("font_size", 22)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.035, 0.045, 0.065, 0.82)
    normal.border_color = Color(0.45, 0.68, 0.88, 0.85)
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(18)
    normal.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
    normal.shadow_size = 8
    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = Color(0.12, 0.24, 0.34, 0.95)
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", pressed)
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_color_override("font_color", Color(0.88, 0.95, 1.0))
    button.add_theme_color_override("font_hover_color", Color(1.0, 0.82, 0.42))
    button.button_down.connect(func() -> void: Input.action_press(action))
    button.button_up.connect(func() -> void: Input.action_release(action))
    root.add_child(button)

func _add_box(pos: Vector3, box_size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.position = pos
    var visual := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = box_size
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 1.0
    visual.material_override = material
    body.add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = box_size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    return body

func _make_capsule(parent: Node3D, color: Color, radius: float, height: float) -> void:
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = radius
    shape.height = height
    collision.shape = shape
    parent.add_child(collision)

    var skin := color.lightened(0.28)
    var dark := color.darkened(0.32)
    _add_character_part(parent, BoxMesh.new(), Vector3(0, 0.02, 0), Vector3(radius * 1.65, height * 0.39, radius * 1.05), color)
    _add_character_part(parent, SphereMesh.new(), Vector3(0, height * 0.36, 0), Vector3(radius * 1.55, radius * 1.55, radius * 1.45), skin)
    _add_character_part(parent, CapsuleMesh.new(), Vector3(-radius * 1.55, 0.0, 0), Vector3(radius * 0.48, height * 0.43, radius * 0.48), color)
    _add_character_part(parent, CapsuleMesh.new(), Vector3(radius * 1.55, 0.0, 0), Vector3(radius * 0.48, height * 0.43, radius * 0.48), color)
    _add_character_part(parent, CapsuleMesh.new(), Vector3(-radius * 0.48, -height * 0.36, 0), Vector3(radius * 0.53, height * 0.43, radius * 0.53), dark)
    _add_character_part(parent, CapsuleMesh.new(), Vector3(radius * 0.48, -height * 0.36, 0), Vector3(radius * 0.53, height * 0.43, radius * 0.53), dark)
    _add_character_part(parent, SphereMesh.new(), Vector3(0, height * 0.67, 0), Vector3(radius * 0.12, radius * 0.12, radius * 0.12), skin)

func _add_character_part(parent: Node3D, mesh: PrimitiveMesh, pos: Vector3, part_scale: Vector3, color: Color) -> void:
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    visual.position = pos
    visual.scale = part_scale
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    material.metallic = 0.0
    visual.material_override = material
    parent.add_child(visual)

func _update_hud() -> void:
    if is_instance_valid(status_label):
        status_label.text = "GEMMI  |  ANAHTAR: %d/%d" % [keys_collected, total_keys]

func _process(_delta: float) -> void:
    if not ended and is_instance_valid(gemmi) and is_instance_valid(player):
        if gemmi.global_position.distance_to(player.global_position) < 1.25:
            _finish("GEMMI SENI YAKALADI!")

func _finish(result: String) -> void:
    if ended:
        return
    ended = true
    message_label.text = result
    restart_button.visible = true
    Input.action_release("run")
    for action in ["ui_up", "ui_down", "ui_left", "ui_right"]:
        Input.action_release(action)

func _restart_game() -> void:
    get_tree().reload_current_scene()
