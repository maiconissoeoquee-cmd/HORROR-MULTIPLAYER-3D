class_name HorrorMonster
extends CharacterBody3D

var target: HorrorPlayer
var network_manager: Node
var ai_enabled := true
var network_driven := false
var attack_cooldown := 0.0
var visual_root: Node3D
var visual_model: Node3D
var _walk_time := 0.0

func _ready() -> void:
    collision_layer = 4
    collision_mask = 1
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.54
    capsule.height = 2.25
    var collision := CollisionShape3D.new()
    collision.shape = capsule
    collision.position.y = 1.1
    add_child(collision)
    visual_root = Node3D.new()
    visual_root.name = "CreatureVisual"
    add_child(visual_root)
    if ResourceLoader.exists("res://assets/lovecraftian_horror.glb"):
        var model_scene := load("res://assets/lovecraftian_horror.glb") as PackedScene
        if model_scene:
            visual_model = model_scene.instantiate()
            visual_model.scale = Vector3.ONE * 0.062
            visual_root.add_child(visual_model)
    if visual_model == null:
        _build_fallback_creature()

func _build_fallback_creature() -> void:
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.19, 0.105, 0.095)
    skin.roughness = 0.82
    var core := MeshInstance3D.new()
    var core_mesh := CapsuleMesh.new()
    core_mesh.radius = 0.52
    core_mesh.height = 2.35
    core.mesh = core_mesh
    core.position.y = 1.15
    core.material_override = skin
    visual_root.add_child(core)
    for i in range(5):
        var growth := MeshInstance3D.new()
        var growth_mesh := SphereMesh.new()
        growth_mesh.radius = 0.25 + float(i % 2) * 0.11
        growth_mesh.height = growth_mesh.radius * 2.0
        growth.mesh = growth_mesh
        growth.position = Vector3(sin(float(i) * 1.8) * 0.42, 0.65 + float(i % 3) * 0.58, cos(float(i) * 1.8) * 0.31)
        growth.material_override = skin
        visual_root.add_child(growth)
    for i in range(4):
        var tendril := MeshInstance3D.new()
        var tendril_mesh := CylinderMesh.new()
        tendril_mesh.top_radius = 0.045
        tendril_mesh.bottom_radius = 0.12
        tendril_mesh.height = 0.95
        tendril.mesh = tendril_mesh
        tendril.position = Vector3(-0.36 + float(i) * 0.24, 1.15, -0.42)
        tendril.rotation_degrees = Vector3(30.0, 0.0, -25.0 + float(i) * 15.0)
        tendril.material_override = skin
        visual_root.add_child(tendril)

func set_target(player: HorrorPlayer) -> void:
    target = player

func _physics_process(delta: float) -> void:
    if network_driven or not ai_enabled or not is_instance_valid(target):
        return
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    var chase_target: Node3D = target
    var best_distance := global_position.distance_to(target.global_position)
    if network_manager != null and network_manager.has_method("get_remote_players"):
        for entry in network_manager.call("get_remote_players") as Array:
            var remote: Node3D = entry["node"]
            var dist := global_position.distance_to(remote.global_position)
            if dist < best_distance:
                best_distance = dist
                chase_target = remote
    if absf(chase_target.global_position.y - global_position.y) > 2.8:
        global_position = Vector3(16.0, chase_target.global_position.y, 12.0)
    var flat_target := Vector3(chase_target.global_position.x, global_position.y, chase_target.global_position.z)
    var to_target := flat_target - global_position
    var distance := to_target.length()
    if distance > 1.55:
        var direction := to_target.normalized()
        velocity.x = direction.x * (4.25 if distance < 8.0 else 3.35)
        velocity.z = direction.z * (4.25 if distance < 8.0 else 3.35)
        if is_on_floor():
            velocity.y = -0.15
        else:
            velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
        rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 5.5)
        move_and_slide()
        _walk_time += delta * 9.0
        visual_root.position.y = 0.035 + absf(sin(_walk_time)) * 0.09
        visual_root.rotation.z = sin(_walk_time * 0.5) * 0.035
    else:
        velocity.x = move_toward(velocity.x, 0.0, delta * 8.0)
        velocity.z = move_toward(velocity.z, 0.0, delta * 8.0)
        move_and_slide()
        if attack_cooldown <= 0.0:
            if chase_target == target:
                target.take_damage(18.0)
            elif network_manager != null and network_manager.has_method("damage_remote"):
                var peer_id := int(str(chase_target.name))
                network_manager.call("damage_remote", peer_id, 18.0)
            attack_cooldown = 1.45
        visual_root.position.y = sin(Time.get_ticks_msec() * 0.002) * 0.025
