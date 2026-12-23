extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const MONSTER_SCRIPT := preload("res://scripts/monster.gd")
const WORLD_SCRIPT := preload("res://scripts/world_builder.gd")
const HUD_SCRIPT := preload("res://scripts/hud.gd")
const NETWORK_SCRIPT := preload("res://scripts/network_manager.gd")

var player: HorrorPlayer
var monster: HorrorMonster
var world: HorrorWorldBuilder
var hud: HorrorHUD
var network: HorrorNetworkManager
var remote_root: Node3D
var _game_started := false
var _fuse_count := 0

func _ready() -> void:
    _setup_environment()
    world = WORLD_SCRIPT.new()
    world.name = "HospitalWorld"
    add_child(world)
    world.build(self)
    remote_root = Node3D.new()
    remote_root.name = "RemotePlayers"
    add_child(remote_root)
    player = PLAYER_SCRIPT.new()
    player.name = "LocalSurvivor"
    player.position = Vector3(0.0, 0.18, 10.5)
    add_child(player)
    monster = MONSTER_SCRIPT.new()
    monster.name = "CPU_Monster"
    monster.position = Vector3(0.0, 0.0, -12.0)
    add_child(monster)
    monster.set_target(player)
    network = NETWORK_SCRIPT.new()
    network.name = "NetworkManager"
    network.add_to_group("network_manager")
    add_child(network)
    network.configure(player, monster, remote_root, world)
    monster.network_manager = network
    hud = HUD_SCRIPT.new()
    hud.name = "HUD"
    add_child(hud)
    hud.start_offline.connect(_start_offline)
    hud.create_room.connect(_create_room)
    hud.join_room.connect(_join_room)
    hud.interact_requested.connect(player.try_interact)
    hud.joystick_changed.connect(player.set_joystick)
    network.status_changed.connect(hud.set_network_status)
    network.session_ready.connect(_on_network_ready)
    network.shared_fuse_count_changed.connect(_on_shared_fuse_count_changed)
    player.stats_changed.connect(_on_stats_changed)
    player.interactable_changed.connect(hud.set_interaction_available)
    player.died.connect(_on_player_died)
    player.movement_enabled = false
    monster.ai_enabled = false
    hud.set_stats(player.health, player.stamina, _fuse_count)
    hud.set_network_status("BETA 0.1 // MODO LOCAL DISPONÍVEL")

func _setup_environment() -> void:
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.012, 0.018, 0.024)
    sky_material.sky_horizon_color = Color(0.05, 0.06, 0.065)
    sky_material.ground_bottom_color = Color(0.012, 0.014, 0.016)
    sky_material.ground_horizon_color = Color(0.035, 0.04, 0.042)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.25, 0.28, 0.30)
    environment.ambient_light_energy = 0.22
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.06, 0.075, 0.08)
    environment.fog_density = 0.012
    var world_environment := WorldEnvironment.new()
    world_environment.environment = environment
    add_child(world_environment)
    var moonlight := DirectionalLight3D.new()
    moonlight.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
    moonlight.light_energy = 0.18
    moonlight.light_color = Color(0.48, 0.57, 0.68)
    moonlight.shadow_enabled = true
    add_child(moonlight)

func _process(_delta: float) -> void:
    if _game_started and Input.is_action_just_pressed("interact"):
        player.try_interact()

func _start_offline() -> void:
    _start_game(false)

func _create_room(room_name: String, password: String, player_limit: int) -> void:
    if room_name.strip_edges().is_empty() or password.is_empty():
        hud.set_network_status("Informe o nome e a senha da sala.")
        return
    network.create_room(room_name, password, player_limit)

func _join_room(address: String, room_name: String, password: String) -> void:
    if address.strip_edges().is_empty() or room_name.strip_edges().is_empty() or password.is_empty():
        hud.set_network_status("Informe IP, sala e senha.")
        return
    network.join_room(address, room_name, password)

func _on_network_ready() -> void:
    _start_game(true)

func _start_game(online: bool) -> void:
    if _game_started:
        return
    _game_started = true
    player.movement_enabled = true
    monster.ai_enabled = not online or network.is_host
    monster.network_driven = online and not network.is_host
    hud.start_game()
    hud.set_message("ENCONTRE 3 FUSÍVEIS E ESCAPE")

func _on_pickup_collected(item_name: String, pickup_id: String) -> void:
    if network.is_online:
        network.request_fuse_collection(pickup_id)
    else:
        _fuse_count += 1
        hud.set_stats(player.health, player.stamina, _fuse_count)
    hud.set_message("%s COLETADO" % item_name)

func _on_shared_fuse_count_changed(count: int) -> void:
    _fuse_count = count
    hud.set_stats(player.health, player.stamina, _fuse_count)
    hud.set_message("FUSÍVEIS COMPARTILHADOS: %d/3" % _fuse_count)

func _on_escape_requested() -> void:
    if _fuse_count >= 3:
        _end_game("VOCÊ ESCAPOU", "Você encontrou os três fusíveis e saiu do hospital.")
    else:
        hud.set_message("SAÍDA TRANCADA — FALTAM %d FUSÍVEIS" % (3 - _fuse_count))

func _on_stats_changed(health: float, stamina: float, _fuses: int) -> void:
    hud.set_stats(health, stamina, _fuse_count)

func _on_player_died() -> void:
    _end_game("VOCÊ FOI CAPTURADO", "O monstro alcançou você. Reinicie para tentar novamente.")

func _end_game(title_text: String, detail: String) -> void:
    player.movement_enabled = false
    monster.ai_enabled = false
    _game_started = false
    hud.show_end_screen(title_text, detail)
