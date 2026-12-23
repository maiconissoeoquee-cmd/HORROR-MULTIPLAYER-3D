class_name HorrorPlayer
extends CharacterBody3D
signal stats_changed(health: float, stamina: float, fuses: int)
signal interactable_changed(available: bool, label: String)
signal died

const WALK_SPEED := 3.2
const SPRINT_SPEED := 5.8
const CROUCH_SPEED := 1.65
const JUMP_VELOCITY := 5.4
const MAX_STAMINA := 100.0

var health := 100.0
var stamina := MAX_STAMINA
var fuse_count := 0
var movement_enabled := false
var is_crouching := false
var joystick_value := Vector2.ZERO
var active_interactable: Node = null
var camera_pivot: Node3D
var spring_arm: SpringArm3D
var body_visual: Node3D
var body_material: StandardMaterial3D
var _last_stat_emit := 0.0
var _dead := false

func _ready() -> void:
    _configure_input_map()
    collision_layer = 2
    collision_mask = 1
    floor_snap_length = 0.25
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.8
    var collision := CollisionShape3D.new()
    collision.shape = capsule
    collision.position.y = 0.9
    add_child(collision)
    body_visual = Node3D.new()
    body_visual.name = "SurvivorVisual"
    add_child(body_visual)
    body_material = StandardMaterial3D.new()
    body_material.albedo_color = Color(0.20, 0.25, 0.28)
    body_material.roughness = 0.92
    var torso := MeshInstance3D.new()
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.30
    torso_mesh.height = 1.05
    torso.mesh = torso_mesh
    torso.position.y = 1.02
    torso.material_override = body_material
    body_visual.add_child(torso)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.19
    head_mesh.height = 0.38
    head.mesh = head_mesh
    head.position.y = 1.67
    head.material_override = body_material
    body_visual.add_child(head)
    var camera_holder := Node3D.new()
    camera_holder.name = "CameraPivot"
    camera_holder.position = Vector3(0, 1.38, 0)
    add_child(camera_holder)
    camera_pivot = camera_holder
    spring_arm = SpringArm3D.new()
    spring_arm.spring_length = 4.15
    spring_arm.margin = 0.15
    spring_arm.collision_mask = 1
    spring_arm.rotation.x = deg_to_rad(-9.0)
    camera_pivot.add_child(spring_arm)
    var camera := Camera3D.new()
    camera.current = true
    camera.fov = 76.0
    spring_arm.add_child(camera)

func _physics_process(delta: float) -> void:
    if _dead:
        return
    if not is_on_floor():
        velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
    else:
        if velocity.y < 0.0:
            velocity.y = -0.2
        if movement_enabled and Input.is_action_just_pressed("jump") and not is_crouching:
            velocity.y = JUMP_VELOCITY
    if not movement_enabled:
        velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
        move_and_slide()
        return
    if Input.is_action_just_pressed("crouch"):
        set_crouching(not is_crouching)
    var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction_input := joystick_value if joystick_value.length() > 0.08 else keyboard
    var move_direction := Vector3.ZERO
    if direction_input.length() > 0.04:
        var local_dir := Vector3(direction_input.x, 0.0, direction_input.y)
        move_direction = (camera_pivot.global_basis * local_dir).normalized()
        move_direction.y = 0.0
        move_direction = move_direction.normalized()
    var wants_sprint := Input.is_action_pressed("sprint") and not is_crouching and direction_input.length() > 0.1 and stamina > 1.0
    var speed := CROUCH_SPEED if is_crouching else (SPRINT_SPEED if wants_sprint else WALK_SPEED)
    if wants_sprint:
        stamina = maxf(0.0, stamina - 26.0 * delta)
    else:
        stamina = minf(MAX_STAMINA, stamina + 17.0 * delta)
    velocity.x = move_direction.x * speed
    velocity.z = move_direction.z * speed
    if move_direction.length() > 0.1:
        var target_yaw := atan2(move_direction.x, move_direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * 9.0))
    body_visual.scale.y = move_toward(body_visual.scale.y, 0.72 if is_crouching else 1.0, delta * 5.0)
    camera_pivot.position.y = lerpf(camera_pivot.position.y, 1.02 if is_crouching else 1.38, delta * 7.0)
    move_and_slide()
    _last_stat_emit += delta
    if _last_stat_emit >= 0.08:
        _last_stat_emit = 0.0
        stats_changed.emit(health, stamina, fuse_count)

func _unhandled_input(event: InputEvent) -> void:
    if not movement_enabled or camera_pivot == null:
        return
    if event is InputEventScreenDrag:
        var screen_width := get_viewport().get_visible_rect().size.x
        if event.position.x > screen_width * 0.38:
            camera_pivot.rotate_y(-event.relative.x * 0.0045)
            spring_arm.rotation.x = clampf(spring_arm.rotation.x - event.relative.y * 0.0035, deg_to_rad(-42), deg_to_rad(22))
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        camera_pivot.rotate_y(-event.relative.x * 0.004)
        spring_arm.rotation.x = clampf(spring_arm.rotation.x - event.relative.y * 0.003, deg_to_rad(-42), deg_to_rad(22))

func set_joystick(value: Vector2) -> void:
    joystick_value = value

func set_interactable(target: Node) -> void:
    active_interactable = target
    var label := ""
    if is_instance_valid(target):
        label = str(target.get("interaction_label"))
        if label.is_empty():
            label = "INTERAGIR"
    interactable_changed.emit(is_instance_valid(target), label)

func try_interact() -> void:
    if is_instance_valid(active_interactable) and active_interactable.has_method("interact"):
        active_interactable.call("interact", self)

func add_fuse() -> void:
    fuse_count += 1
    stats_changed.emit(health, stamina, fuse_count)

func take_damage(amount: float) -> void:
    if _dead:
        return
    health = maxf(0.0, health - amount)
    stats_changed.emit(health, stamina, fuse_count)
    if health <= 0.0:
        _dead = true
        movement_enabled = false
        died.emit()

func set_crouching(value: bool) -> void:
    is_crouching = value
    var collision := get_child(0) as CollisionShape3D
    if collision and collision.shape is CapsuleShape3D:
        var capsule := collision.shape as CapsuleShape3D
        capsule.height = 1.25 if value else 1.8
        collision.position.y = capsule.height * 0.5

func set_floor_y(floor_y: float) -> void:
    global_position = Vector3(16.0, floor_y + 0.15, 12.0)
    velocity = Vector3.ZERO

func _configure_input_map() -> void:
    _add_key_action("move_forward", KEY_W)
    _add_key_action("move_back", KEY_S)
    _add_key_action("move_left", KEY_A)
    _add_key_action("move_right", KEY_D)
    _add_key_action("jump", KEY_SPACE)
    _add_key_action("sprint", KEY_SHIFT)
    _add_key_action("crouch", KEY_C)
    _add_key_action("interact", KEY_E)

func _add_key_action(action_name: String, key_code: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
        var key := InputEventKey.new()
        key.physical_keycode = key_code
        InputMap.action_add_event(action_name, key)
