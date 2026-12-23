extends Area3D
signal collected(item_name: String, pickup_id: String)
@export var item_name := "FUSÍVEL"
var interaction_label := "PEGAR FUSÍVEL"
var _consumed := false

func _ready() -> void:
    collision_layer = 0
    collision_mask = 2
    var shape := SphereShape3D.new()
    shape.radius = 1.25
    var collision := CollisionShape3D.new()
    collision.shape = shape
    add_child(collision)
    var visual := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.22, 0.42, 0.12)
    visual.mesh = mesh
    visual.position.y = 0.35
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.86, 0.66, 0.23)
    material.emission_enabled = true
    material.emission = Color(0.35, 0.2, 0.04)
    visual.material_override = material
    add_child(visual)
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
    rotation.y += delta * 1.1

func _on_body_entered(body: Node3D) -> void:
    if body.has_method("set_interactable"):
        body.call("set_interactable", self)

func _on_body_exited(body: Node3D) -> void:
    if body.has_method("set_interactable"):
        body.call("set_interactable", null)

func interact(player: Node) -> void:
    if _consumed:
        return
    _consumed = true
    player.call("add_fuse")
    collected.emit(item_name, str(name))
    queue_free()
