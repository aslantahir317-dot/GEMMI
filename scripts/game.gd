extends Node3D
const PLAYER = preload("res://scripts/player.gd")
const GEMMI = preload("res://scripts/gemmi.gd")
var player
var gemmi
var status_label

func _ready():
    build_house()
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -25, 0)
    sun.light_energy = 0.45
    add_child(sun)
    var envnode = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.015, 0.012, 0.025)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.22, 0.22, 0.28)
    envnode.environment = env
    add_child(envnode)
    player = CharacterBody3D.new()
    player.set_script(PLAYER)
    player.position = Vector3(0, 1, 7)
    add_child(player)
    make_capsule(player, Color(0.12, 0.45, 0.8), 0.35, 1.4)
    var cam = Camera3D.new()
    cam.position = Vector3(0, 2.4, 5.2)
    cam.rotation_degrees.x = -14
    cam.current = true
    player.add_child(cam)
    gemmi = CharacterBody3D.new()
    gemmi.set_script(GEMMI)
    gemmi.position = Vector3(0, 1, -6)
    gemmi.target = player
    add_child(gemmi)
    make_capsule(gemmi, Color(0.62, 0.57, 0.50), 0.46, 1.65)
    var ui = CanvasLayer.new()
    add_child(ui)
    status_label = Label.new()
    status_label.text = "GEMMI  |  Evden kac!"
    status_label.position = Vector2(18, 18)
    status_label.add_theme_font_size_override("font_size", 24)
    ui.add_child(status_label)
    var speech = Label.new()
    speech.name = "GemmiSpeech"
    speech.text = "Gemmi'nin sesini duyacaksin..."
    speech.position = Vector2(18, 58)
    speech.add_theme_font_size_override("font_size", 20)
    speech.add_theme_color_override("font_color", Color(1.0, 0.82, 0.72))
    ui.add_child(speech)
    gemmi.spoke.connect(func(line): speech.text = "GEMMI: " + line)
    var help = Label.new()
    help.text = "WASD / oklar: hareket"
    help.position = Vector2(18, 680)
    ui.add_child(help)

func build_house():
    for floor_index in range(3):
        var y = float(floor_index) * 4.0
        add_box(Vector3(0,y-0.25,0), Vector3(22,0.5,22), Color(0.18,0.17,0.16))
        add_box(Vector3(0,y+1.5,-11), Vector3(22,3,0.4), Color(0.22,0.20,0.19))
        add_box(Vector3(0,y+1.5,11), Vector3(22,3,0.4), Color(0.22,0.20,0.19))
        add_box(Vector3(-11,y+1.5,0), Vector3(0.4,3,22), Color(0.22,0.20,0.19))
        add_box(Vector3(11,y+1.5,0), Vector3(0.4,3,22), Color(0.22,0.20,0.19))
        add_box(Vector3(-3.5,y+1.5,0), Vector3(0.22,3,13), Color(0.14,0.13,0.14))
        add_box(Vector3(4,y+1.5,3.5), Vector3(12,3,0.22), Color(0.14,0.13,0.14))
        if floor_index < 2:
            for step in range(8):
                add_box(Vector3(8.0,y+0.25+step*0.45,7.5-step*0.45),
                        Vector3(2.5,0.25,0.7), Color(0.3,0.24,0.19))

func add_box(pos, size, color):
    var body = StaticBody3D.new()
    body.position = pos
    var mesh = MeshInstance3D.new()
    var box = BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 1.0
    mesh.material_override = mat
    body.add_child(mesh)
    var collision = CollisionShape3D.new()
    var shape = BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func make_capsule(parent, color, radius, height):
    var shape_node = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    shape.radius = radius
    shape.height = height
    shape_node.shape = shape
    parent.add_child(shape_node)
    var visual = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    capsule.radius = radius
    capsule.height = height
    visual.mesh = capsule
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    visual.material_override = mat
    parent.add_child(visual)

func _process(_delta):
    if is_instance_valid(gemmi) and is_instance_valid(player):
        if gemmi.global_position.distance_to(player.global_position) < 1.25:
            status_label.text = "GEMMI seni yakaladi! Yeniden dene."
