extends Area3D
@export var floor_values: Array[float] = [-3.6, 0.0, 3.6, 7.2]
var interaction_label := "USAR ELEVADOR"

func _ready() -> void:
    collision_layer = 0
    collision_mask = 2
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.8, 2.2, 2.8)
    var collision := CollisionShape3D.new()
    collision.shape = shape
    add_child(collision)
    var pad := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 1.1
    mesh.bottom_radius = 1.1
    mesh.height = 0.12
    pad.mesh = mesh
    pad.position.y = -0.92
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.18, 0.32, 0.35)
    mat.emission_enabled = true
    mat.emission = Color(0.04, 0.18, 0.2)
    pad.material_override = mat
    add_child(pad)
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
    if body.has_method("set_interactable"):
        body.call("set_interactable", self)

func _on_body_exited(body: Node3D) -> void:
    if body.has_method("set_interactable"):
        body.call("set_interactable", null)

func interact(player: Node) -> void:
    var current_height: float = player.global_position.y
    var closest_index: int = 0
    var closest_distance: float = INF
    for i in range(floor_values.size()):
        var distance: float = absf(current_height - floor_values[i])
        if distance < closest_distance:
            closest_distance = distance
            closest_index = i
    var next_index: int = (closest_index + 1) % floor_values.size()
    player.call("set_floor_y", floor_values[next_index])
