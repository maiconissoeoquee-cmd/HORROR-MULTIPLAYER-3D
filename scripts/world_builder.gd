class_name HorrorWorldBuilder
extends Node3D

const PICKUP_SCRIPT := preload("res://scripts/pickup.gd")
const ELEVATOR_SCRIPT := preload("res://scripts/elevator.gd")
const EXIT_SCRIPT := preload("res://scripts/exit_point.gd")
const FLOOR_LEVELS: Array[float] = [-3.6, 0.0, 3.6, 7.2]

var _wall_material: StandardMaterial3D
var _floor_material: StandardMaterial3D
var _metal_material: StandardMaterial3D
var _glass_material: StandardMaterial3D
var _light_material: StandardMaterial3D

func build(game_root: Node) -> void:
    _make_materials()
    _build_outdoor_ground()
    for i in range(FLOOR_LEVELS.size()):
        _build_floor(i, FLOOR_LEVELS[i])
    _build_interrogation_room()
    _build_outdoor_props()
    _place_pickups(game_root)
    _place_elevators()
    _place_exit(game_root)

func _make_materials() -> void:
    _wall_material = StandardMaterial3D.new()
    _wall_material.albedo_color = Color(0.58, 0.55, 0.49)
    _wall_material.roughness = 0.96
    var brick_path := "res://assets/textures/stacked_brick_wall_diff_1k.jpg"
    if ResourceLoader.exists(brick_path):
        var brick: Texture2D = load(brick_path) as Texture2D
        if brick != null:
            _wall_material.albedo_texture = brick
            _wall_material.uv1_scale = Vector3(2.5, 2.5, 1.0)
    _floor_material = StandardMaterial3D.new()
    _floor_material.albedo_color = Color(0.24, 0.26, 0.27)
    _floor_material.roughness = 0.94
    _metal_material = StandardMaterial3D.new()
    _metal_material.albedo_color = Color(0.13, 0.16, 0.17)
    _metal_material.metallic = 0.55
    _metal_material.roughness = 0.66
    _glass_material = StandardMaterial3D.new()
    _glass_material.albedo_color = Color(0.12, 0.21, 0.22, 0.32)
    _glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _light_material = StandardMaterial3D.new()
    _light_material.albedo_color = Color(0.75, 0.66, 0.43)
    _light_material.emission_enabled = true
    _light_material.emission = Color(0.25, 0.18, 0.07)

func _build_outdoor_ground() -> void:
    var ground := StandardMaterial3D.new()
    ground.albedo_color = Color(0.045, 0.055, 0.052)
    ground.roughness = 1.0
    _add_box("ExteriorGround", Vector3(0, -0.28, 0), Vector3(90, 0.5, 90), ground)
    _add_box("OuterNorthFence", Vector3(0, 1.25, -44.5), Vector3(90, 2.5, 0.3), _metal_material)
    _add_box("OuterSouthFence", Vector3(0, 1.25, 44.5), Vector3(90, 2.5, 0.3), _metal_material)
    _add_box("OuterEastFence", Vector3(44.5, 1.25, 0), Vector3(0.3, 2.5, 90), _metal_material)
    _add_box("OuterWestFence", Vector3(-44.5, 1.25, 0), Vector3(0.3, 2.5, 90), _metal_material)
    _add_box("HospitalExteriorFront", Vector3(0, 1.2, -18.8), Vector3(42, 2.4, 0.35), _wall_material)
    _add_box("HospitalExteriorBack", Vector3(0, 1.2, 18.8), Vector3(42, 2.4, 0.35), _wall_material)
    _add_box("HospitalExteriorLeft", Vector3(-21, 1.2, 0), Vector3(0.35, 2.4, 38), _wall_material)
    _add_box("HospitalExteriorRight", Vector3(21, 1.2, 0), Vector3(0.35, 2.4, 38), _wall_material)

func _build_floor(index: int, y: float) -> void:
    _add_box("Floor_%d" % index, Vector3(0, y - 0.16, 0), Vector3(41.5, 0.32, 37.0), _floor_material)
    var wall_h := 3.0
    _add_box("NorthWall_%d" % index, Vector3(0, y + wall_h * 0.5, -18.2), Vector3(41.5, wall_h, 0.32), _wall_material)
    _add_box("SouthWall_%d" % index, Vector3(0, y + wall_h * 0.5, 18.2), Vector3(41.5, wall_h, 0.32), _wall_material)
    _add_box("WestWall_%d" % index, Vector3(-20.6, y + wall_h * 0.5, 0), Vector3(0.32, wall_h, 36.4), _wall_material)
    _add_box("EastWall_%d" % index, Vector3(20.6, y + wall_h * 0.5, 0), Vector3(0.32, wall_h, 36.4), _wall_material)
    _add_box("PartitionWest_%d" % index, Vector3(-7.0, y + 1.4, -10.0), Vector3(0.22, 2.8, 13.0), _wall_material)
    _add_box("PartitionEast_%d" % index, Vector3(7.0, y + 1.4, 10.0), Vector3(0.22, 2.8, 13.0), _wall_material)
    _add_box("RoomDividerA_%d" % index, Vector3(-14.0, y + 1.4, 5.5), Vector3(12.0, 2.8, 0.22), _wall_material)
    _add_box("RoomDividerB_%d" % index, Vector3(14.0, y + 1.4, -5.5), Vector3(12.0, 2.8, 0.22), _wall_material)
    _add_box("NurseDesk_%d" % index, Vector3(-12.5, y + 0.55, -12.0), Vector3(3.2, 1.1, 1.0), _metal_material)
    _add_box("StorageCabinet_%d" % index, Vector3(12.5, y + 1.0, 12.0), Vector3(1.2, 2.0, 2.1), _metal_material)
    _add_box("BedFrame_%d" % index, Vector3(-13.0, y + 0.32, 11.0), Vector3(2.4, 0.45, 4.2), _metal_material)
    _add_box("BedMattress_%d" % index, Vector3(-13.0, y + 0.62, 11.0), Vector3(2.25, 0.28, 4.0), _wall_material)
    _add_light(Vector3(0, y + 2.65, 0), 2.8, Color(0.66, 0.58, 0.39))
    _add_light(Vector3(-13, y + 2.5, -11), 1.8, Color(0.47, 0.58, 0.6))
    _add_light(Vector3(13, y + 2.5, 11), 1.8, Color(0.5, 0.54, 0.45))

func _build_interrogation_room() -> void:
    if not ResourceLoader.exists("res://assets/interogation_room.glb"):
        return
    var room_scene := load("res://assets/interogation_room.glb") as PackedScene
    if room_scene == null:
        return
    var room := room_scene.instantiate()
    room.name = "ImportedInterrogationRoom"
    room.position = Vector3(-13.0, FLOOR_LEVELS[0], -4.5)
    add_child(room)
    _add_mesh_colliders(room)

func _add_mesh_colliders(node: Node) -> void:
    for child in node.get_children():
        if child is MeshInstance3D and child.mesh != null:
            (child as MeshInstance3D).create_trimesh_collision()
        _add_mesh_colliders(child)

func _build_outdoor_props() -> void:
    for i in range(7):
        var x := -34.0 + float(i) * 11.0
        var z := -30.0 if i % 2 == 0 else 30.0
        _add_box("ExteriorDebris_%d" % i, Vector3(x, 0.35, z), Vector3(2.3, 0.7, 1.4), _metal_material)
        _add_box("FloodlightPole_%d" % i, Vector3(x, 3.3, z), Vector3(0.16, 6.6, 0.16), _metal_material)
        _add_light(Vector3(x, 6.3, z), 2.2, Color(0.55, 0.63, 0.67))

func _place_pickups(game_root: Node) -> void:
    var positions := [Vector3(-15.0, FLOOR_LEVELS[1] + 0.1, -11.0), Vector3(14.0, FLOOR_LEVELS[2] + 0.1, -10.0), Vector3(-14.0, FLOOR_LEVELS[3] + 0.1, 11.0)]
    for i in range(positions.size()):
        var pickup = PICKUP_SCRIPT.new()
        pickup.name = "Fuse_%d" % (i + 1)
        pickup.position = positions[i]
        add_child(pickup)
        pickup.collected.connect(Callable(game_root, "_on_pickup_collected"))

func _place_elevators() -> void:
    for i in range(FLOOR_LEVELS.size()):
        var elevator = ELEVATOR_SCRIPT.new()
        elevator.name = "Elevator_Floor_%d" % i
        elevator.floor_values = FLOOR_LEVELS.duplicate()
        elevator.position = Vector3(16.0, FLOOR_LEVELS[i] + 1.05, 12.0)
        add_child(elevator)

func _place_exit(game_root: Node) -> void:
    var exit_point = EXIT_SCRIPT.new()
    exit_point.name = "EscapeExit"
    exit_point.position = Vector3(17.0, 1.0, -14.0)
    add_child(exit_point)
    exit_point.escape_requested.connect(Callable(game_root, "_on_escape_requested"))
    _add_box("ExitDoor", Vector3(17.0, 1.5, -18.0), Vector3(2.8, 3.0, 0.28), _metal_material)

func _add_box(box_name: String, position: Vector3, size: Vector3, material: Material) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = box_name
    body.position = position
    body.collision_layer = 1
    body.collision_mask = 0
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    var visual := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    visual.mesh = box
    visual.material_override = material
    body.add_child(visual)
    add_child(body)
    return body

func _add_light(position: Vector3, energy: float, color: Color) -> void:
    var light := OmniLight3D.new()
    light.position = position
    light.light_color = color
    light.light_energy = energy
    light.omni_range = 11.0
    light.shadow_enabled = false
    add_child(light)
