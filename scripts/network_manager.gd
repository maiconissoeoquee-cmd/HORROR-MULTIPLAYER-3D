class_name HorrorNetworkManager
extends Node
signal status_changed(message: String)
signal session_ready
signal shared_fuse_count_changed(count: int)

const PORT := 24360
var player: Node3D
var monster: Node3D
var remote_root: Node3D
var world_root: Node3D
var remote_players: Dictionary = {}
var active_room_name := ""
var active_room_password := ""
var requested_room_name := ""
var requested_room_password := ""
var is_host := false
var is_online := false
var is_connected := false
var active_player_limit := 4
var shared_fuses: Array[String] = []
var _sync_timer := 0.0

func _ready() -> void:
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    multiplayer.connected_to_server.connect(_on_connected_to_server)
    multiplayer.connection_failed.connect(_on_connection_failed)
    multiplayer.server_disconnected.connect(_on_server_disconnected)

func configure(local_player: Node3D, local_monster: Node3D, actor_root: Node3D, level_root: Node3D) -> void:
    player = local_player
    monster = local_monster
    remote_root = actor_root
    world_root = level_root

func create_room(room_name: String, password: String, player_limit: int = 4) -> Error:
    var peer := ENetMultiplayerPeer.new()
    active_player_limit = clampi(player_limit, 2, 4)
    var result := peer.create_server(PORT, active_player_limit - 1)
    if result != OK:
        status_changed.emit("Não foi possível abrir a sala: " + str(result))
        return result
    active_room_name = room_name.strip_edges()
    active_room_password = password
    is_host = true
    is_online = true
    is_connected = true
    multiplayer.multiplayer_peer = peer
    status_changed.emit("Sala criada. Compartilhe seu IP e UDP " + str(PORT) + ".")
    session_ready.emit()
    return OK

func join_room(address: String, room_name: String, password: String) -> Error:
    var peer := ENetMultiplayerPeer.new()
    var result := peer.create_client(address.strip_edges(), PORT)
    if result != OK:
        status_changed.emit("Falha ao iniciar conexão: " + str(result))
        return result
    requested_room_name = room_name.strip_edges()
    requested_room_password = password
    is_host = false
    is_online = true
    is_connected = false
    multiplayer.multiplayer_peer = peer
    status_changed.emit("Conectando ao host " + address + "...")
    return OK

func _on_connected_to_server() -> void:
    status_changed.emit("Conectado ao host. Validando sala...")
    request_join.rpc_id(1, requested_room_name, requested_room_password)

func _on_connection_failed() -> void:
    status_changed.emit("Conexão falhou. Confira IP, senha e UDP 24360.")
    is_connected = false

func _on_server_disconnected() -> void:
    status_changed.emit("Host desconectado.")
    is_connected = false
    is_online = false

func _on_peer_connected(id: int) -> void:
    status_changed.emit("Jogador conectando: " + str(id))

func _on_peer_disconnected(id: int) -> void:
    if remote_players.has(id):
        remote_players[id].queue_free()
        remote_players.erase(id)
    status_changed.emit("Jogador saiu: " + str(id))

@rpc("any_peer", "reliable")
func request_join(room_name: String, password: String) -> void:
    if not multiplayer.is_server():
        return
    var sender := multiplayer.get_remote_sender_id()
    if room_name != active_room_name or password != active_room_password:
        rpc_id(sender, "join_reply", false, "Nome da sala ou senha incorretos.")
        return
    rpc_id(sender, "join_reply", true, "Entrada autorizada.")
    spawn_remote_actor(sender)
    rpc("spawn_remote_actor", sender)
    rpc_id(sender, "spawn_remote_actor", 1)
    for existing_id in remote_players.keys():
        rpc_id(sender, "spawn_remote_actor", int(existing_id))

@rpc("authority", "reliable")
func join_reply(accepted: bool, message: String) -> void:
    status_changed.emit(message)
    if accepted:
        is_connected = true
        session_ready.emit()
    else:
        is_connected = false

@rpc("authority", "reliable")
func spawn_remote_actor(peer_id: int) -> void:
    if peer_id == multiplayer.get_unique_id() or remote_players.has(peer_id):
        return
    var actor := Node3D.new()
    actor.name = str(peer_id)
    var capsule := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.32
    mesh.height = 1.75
    capsule.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.25, 0.37, 0.43)
    capsule.material_override = material
    capsule.position.y = 0.9
    actor.add_child(capsule)
    remote_root.add_child(actor)
    remote_players[peer_id] = actor

@rpc("any_peer", "unreliable_ordered")
func submit_player_state(position: Vector3, yaw: float) -> void:
    if not multiplayer.is_server():
        return
    var sender := multiplayer.get_remote_sender_id()
    apply_player_state(sender, position, yaw)
    rpc("apply_player_state", sender, position, yaw)

@rpc("authority", "unreliable_ordered")
func apply_player_state(peer_id: int, position: Vector3, yaw: float) -> void:
    if peer_id == multiplayer.get_unique_id():
        return
    if not remote_players.has(peer_id):
        spawn_remote_actor(peer_id)
    var actor: Node3D = remote_players[peer_id]
    actor.global_position = actor.global_position.lerp(position, 0.65)
    actor.rotation.y = lerp_angle(actor.rotation.y, yaw, 0.65)

@rpc("authority", "unreliable_ordered")
func apply_monster_state(position: Vector3, yaw: float) -> void:
    if is_instance_valid(monster) and not is_host:
        monster.global_position = monster.global_position.lerp(position, 0.75)
        monster.rotation.y = lerp_angle(monster.rotation.y, yaw, 0.75)

@rpc("authority", "reliable")
func deliver_damage(amount: float) -> void:
    if is_instance_valid(player) and player.has_method("take_damage"):
        player.call("take_damage", amount)

func request_fuse_collection(fuse_id: String) -> void:
    if not is_online:
        return
    if is_host:
        _register_shared_fuse(fuse_id)
    elif is_connected:
        register_fuse_collection.rpc_id(1, fuse_id)

@rpc("any_peer", "reliable")
func register_fuse_collection(fuse_id: String) -> void:
    if multiplayer.is_server():
        _register_shared_fuse(fuse_id)

func _register_shared_fuse(fuse_id: String) -> void:
    if shared_fuses.has(fuse_id):
        return
    shared_fuses.append(fuse_id)
    set_shared_fuse_count.rpc(shared_fuses.size())
    set_shared_fuse_count(shared_fuses.size())
    consume_fuse_pickup.rpc(fuse_id)
    _consume_local_pickup(fuse_id)

@rpc("authority", "reliable")
func set_shared_fuse_count(count: int) -> void:
    shared_fuse_count_changed.emit(count)

@rpc("authority", "reliable")
func consume_fuse_pickup(fuse_id: String) -> void:
    _consume_local_pickup(fuse_id)

func _consume_local_pickup(fuse_id: String) -> void:
    if not is_instance_valid(world_root):
        return
    var pickup := world_root.get_node_or_null(fuse_id)
    if pickup != null:
        pickup.queue_free()

func damage_remote(peer_id: int, amount: float) -> void:
    if is_host and multiplayer.has_multiplayer_peer():
        rpc_id(peer_id, "deliver_damage", amount)

func get_remote_players() -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    for peer_id in remote_players.keys():
        result.append({"id": int(peer_id), "node": remote_players[peer_id]})
    return result

func _process(delta: float) -> void:
    if not is_online or not is_connected or not multiplayer.has_multiplayer_peer():
        return
    _sync_timer += delta
    if _sync_timer < 0.06:
        return
    _sync_timer = 0.0
    if is_instance_valid(player):
        if is_host:
            rpc("apply_player_state", 1, player.global_position, player.rotation.y)
        else:
            submit_player_state.rpc_id(1, player.global_position, player.rotation.y)
    if is_host and is_instance_valid(monster):
        rpc("apply_monster_state", monster.global_position, monster.rotation.y)
