extends Node3D

var vehicle_kind := "Tramvaj"
var speed := 0.0
var steering := 0.0
var throttle := false
var braking := false
var left_pressed := false
var right_pressed := false
var vehicle_root: Node3D
var vehicle_body: MeshInstance3D
var speed_label: Label
var type_label: Label
var status_label: Label
var camera_pivot: Node3D
var route_distance := 0.0

const MAX_SPEED := 65.0

func _ready() -> void:
    _build_world()
    _build_vehicle()
    _build_camera()
    _build_ui()
    _set_vehicle("Tramvaj")

func _process(delta: float) -> void:
    var target_accel := 18.0 if throttle else 0.0
    if braking:
        speed = move_toward(speed, 0.0, 38.0 * delta)
    else:
        speed = move_toward(speed, target_accel if throttle else 0.0, (22.0 if throttle else 5.0) * delta)
    speed = clamp(speed, 0.0, MAX_SPEED)
    var steer_input := float(right_pressed) - float(left_pressed)
    steering = move_toward(steering, steer_input, delta * 2.4)
    if vehicle_root:
        vehicle_root.rotate_y(-steering * delta * (0.65 + speed / 90.0))
        vehicle_root.translate(Vector3(0, 0, -speed * delta * 0.16))
        route_distance += speed * delta / 3600.0
    if camera_pivot and vehicle_root:
        camera_pivot.global_position = vehicle_root.global_position + Vector3(0, 4.4, 10.5)
        camera_pivot.look_at(vehicle_root.global_position + Vector3(0, 1.0, -5), Vector3.UP)
    if speed_label:
        speed_label.text = "%03d km/h" % int(speed)
    if status_label:
        status_label.text = "Linka  " + ("4" if vehicle_kind == "Tramvaj" else "37" if vehicle_kind == "Trolejbus" else " Ostrava") + "    •    Jízda: %.2f km" % route_distance

func _mat(color: Color, roughness := 0.8) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var inst := MeshInstance3D.new()
    inst.mesh = mesh
    inst.position = pos
    inst.material_override = _mat(color)
    parent.add_child(inst)
    return inst

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.75, 0.78, 0.82)
    e.ambient_light_energy = 0.8
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.2
    add_child(sun)
    _box(self, Vector3(22, 0.2, 260), Vector3(0, -0.15, -100), Color(0.17,0.18,0.19))
    _box(self, Vector3(7, 0.22, 260), Vector3(-7.3, -0.12, -100), Color(0.34,0.34,0.33))
    _box(self, Vector3(7, 0.22, 260), Vector3(7.3, -0.12, -100), Color(0.34,0.34,0.33))
    for z in range(-220, 20, 12):
        _box(self, Vector3(0.18,0.025,5), Vector3(0,0.0,z), Color(0.95,0.83,0.24))
    for side in [-1, 1]:
        _box(self, Vector3(0.7,0.3,260), Vector3(side*3.1,0.05,-100), Color(0.5,0.5,0.48))
        _box(self, Vector3(3,0.12,260), Vector3(side*12.5,-0.05,-100), Color(0.42,0.42,0.4))
        for i in range(12):
            var z := -i * 19.0 - 8.0
            var h := 8.0 + float((i*7)%9)
            var w := 7.0 + float((i*3)%5)
            var c := [Color(0.67,0.61,0.52),Color(0.72,0.72,0.68),Color(0.56,0.62,0.66)][i%3]
            _box(self, Vector3(w,h,12), Vector3(side*(18+w/2),h/2-0.1,z), c)
            for floor in range(1, int(h/2)):
                for win in range(2):
                    _box(self, Vector3(0.08,0.8,1.1), Vector3(side*(18+w/2+w/2+0.05), floor*2.0, z-2.5+win*5), Color(0.22,0.42,0.53))
    # A stop and street furniture
    _box(self, Vector3(3.2,0.08,8), Vector3(-8.2,0.12,-42), Color(0.55,0.55,0.52))
    _box(self, Vector3(0.12,2.4,0.12), Vector3(-9.4,1.3,-43), Color(0.22,0.22,0.22))
    _box(self, Vector3(1.6,0.9,0.12), Vector3(-9.4,2.8,-43), Color(0.08,0.35,0.55))
    var stop_text := Label3D.new()
    stop_text.text = "OSTRAVA  •  ZASTÁVKA"
    stop_text.position = Vector3(-9.4,3.5,-43)
    stop_text.pixel_size = 0.012
    stop_text.modulate = Color.WHITE
    add_child(stop_text)

func _build_vehicle() -> void:
    vehicle_root = Node3D.new()
    vehicle_root.position = Vector3(0,0.15,4)
    add_child(vehicle_root)
    vehicle_body = MeshInstance3D.new()
    vehicle_root.add_child(vehicle_body)
    _make_vehicle_mesh("Tramvaj")

func _make_vehicle_mesh(kind: String) -> void:
    for child in vehicle_root.get_children():
        child.queue_free()
    var length := 12.0 if kind == "Tramvaj" else 8.0
    var width := 2.45 if kind == "Tramvaj" else 2.35
    var body_color := Color(0.86,0.78,0.12) if kind == "Tramvaj" else Color(0.9,0.88,0.82)
    if kind == "Autobus":
        body_color = Color(0.9,0.88,0.82)
    if kind == "Trolejbus":
        body_color = Color(0.88,0.88,0.8)
    _box(vehicle_root, Vector3(width,2.5,length), Vector3(0,1.55,0), body_color)
    _box(vehicle_root, Vector3(width+0.02,0.48,length-0.5), Vector3(0,2.65,0), Color(0.13,0.28,0.36))
    _box(vehicle_root, Vector3(width+0.04,0.25,length-0.3), Vector3(0,0.38,0), Color(0.16,0.17,0.18))
    # Front windscreen
    _box(vehicle_root, Vector3(width-0.25,1.0,0.08), Vector3(0,2.0,-length/2-0.045), Color(0.09,0.16,0.2))
    # Headlights
    for x in [-0.82,0.82]:
        _box(vehicle_root, Vector3(0.34,0.22,0.08), Vector3(x,0.85,-length/2-0.06), Color(1.0,0.91,0.63))
    # Windows along sides
    for side in [-1,1]:
        var count := 5 if kind == "Tramvaj" else 3
        for i in range(count):
            var z := -length/2 + 1.5 + i*(length-3.0)/max(1,count-1)
            _box(vehicle_root, Vector3(0.06,0.82,1.35), Vector3(side*(width/2+0.04),2.0,z), Color(0.12,0.25,0.31))
    if kind == "Tramvaj":
        # Bogies and stylized rail wheels
        for z in [-3.8,3.8]:
            _box(vehicle_root, Vector3(2.2,0.22,1.0), Vector3(0,0.25,z), Color(0.12,0.12,0.13))
        _box(vehicle_root, Vector3(0.12,0.08,length+1.5), Vector3(-0.65,0.02,0), Color(0.5,0.5,0.48))
        _box(vehicle_root, Vector3(0.12,0.08,length+1.5), Vector3(0.65,0.02,0), Color(0.5,0.5,0.48))
    else:
        for side in [-1,1]:
            for z in [-2.5,2.5]:
                var wheel := MeshInstance3D.new()
                var cyl := CylinderMesh.new()
                cyl.top_radius = 0.48
                cyl.bottom_radius = 0.48
                cyl.height = 0.22
                wheel.mesh = cyl
                wheel.rotation_degrees.z = 90
                wheel.position = Vector3(side*1.18,0.48,z)
                wheel.material_override = _mat(Color(0.07,0.07,0.07))
                vehicle_root.add_child(wheel)
    if kind == "Trolejbus":
        _box(vehicle_root, Vector3(0.12,2.1,0.12), Vector3(-0.5,3.6,1.4), Color(0.12,0.12,0.12))
        _box(vehicle_root, Vector3(0.12,2.1,0.12), Vector3(0.5,3.6,1.4), Color(0.12,0.12,0.12))
        _box(vehicle_root, Vector3(1.2,0.12,0.12), Vector3(0,4.65,1.4), Color(0.12,0.12,0.12))

func _set_vehicle(kind: String) -> void:
    vehicle_kind = kind
    _make_vehicle_mesh(kind)
    if type_label:
        type_label.text = "VŮZ: " + kind.to_upper()
    speed = 0.0
    status_label.text = "Připraveno k jízdě • Ostrava"

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    add_child(camera_pivot)
    var cam := Camera3D.new()
    cam.position = Vector3(0,0,0)
    cam.fov = 72
    camera_pivot.add_child(cam)
    cam.current = true

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var root_ui := Control.new()
    root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(root_ui)

    var top := PanelContainer.new()
    top.position = Vector2(18,16)
    top.size = Vector2(440,92)
    root_ui.add_child(top)
    var v := VBoxContainer.new()
    top.add_child(v)
    type_label = Label.new()
    type_label.text = "VŮZ: TRAMVAJ"
    type_label.add_theme_font_size_override("font_size",22)
    v.add_child(type_label)
    speed_label = Label.new()
    speed_label.text = "000 km/h"
    speed_label.add_theme_font_size_override("font_size",30)
    v.add_child(speed_label)
    status_label = Label.new()
    status_label.position = Vector2(18,116)
    status_label.add_theme_font_size_override("font_size",17)
    root_ui.add_child(status_label)

    var selector := HBoxContainer.new()
    selector.position = Vector2(18,650)
    selector.add_theme_constant_override("separation",8)
    root_ui.add_child(selector)
    for name in ["Tramvaj","Autobus","Trolejbus"]:
        var b := Button.new()
        b.text = name
        b.custom_minimum_size = Vector2(145,52)
        b.pressed.connect(_set_vehicle.bind(name))
        selector.add_child(b)

    _add_hold_button(root_ui,"◀",Vector2(18,520),Vector2(86,86),"left")
    _add_hold_button(root_ui,"▶",Vector2(112,520),Vector2(86,86),"right")
    _add_hold_button(root_ui,"BRZDA",Vector2(1010,535),Vector2(112,70),"brake")
    _add_hold_button(root_ui,"PLYN",Vector2(1130,535),Vector2(112,70),"throttle")

    var hint := Label.new()
    hint.text = "Dotykové ovládání • Vyber vozidlo dole • Prototyp"
    hint.position = Vector2(18,610)
    hint.add_theme_font_size_override("font_size",14)
    root_ui.add_child(hint)

func _add_hold_button(parent: Control, caption: String, pos: Vector2, size: Vector2, action: String) -> void:
    var b := Button.new()
    b.text = caption
    b.position = pos
    b.size = size
    b.add_theme_font_size_override("font_size",20)
    parent.add_child(b)
    b.button_down.connect(_set_action.bind(action,true))
    b.button_up.connect(_set_action.bind(action,false))

func _set_action(action: String, pressed: bool) -> void:
    match action:
        "left": left_pressed = pressed
        "right": right_pressed = pressed
        "brake": braking = pressed
        "throttle": throttle = pressed
