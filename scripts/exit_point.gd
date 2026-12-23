extends Area3D
signal escape_requested
var interaction_label := "ABRIR SAÍDA"

func _ready() -> void:
    collision_layer = 0
    collision_mask = 2
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.5, 2.4, 2.5)
    var collision := CollisionShape3D.new()
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
    if body.has_method("set_interactable"):
        body.call("set_interactable", self)

func _on_body_exited(body: Node3D) -> void:
    if body.has_method("set_interactable"):
        body.call("set_interactable", null)

func interact(_player: Node) -> void:
    escape_requested.emit()
