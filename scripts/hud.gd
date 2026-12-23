class_name HorrorHUD
extends CanvasLayer
signal start_offline
signal create_room(room_name: String, password: String, player_limit: int)
signal join_room(address: String, room_name: String, password: String)
signal interact_requested
signal joystick_changed(value: Vector2)

var menu_panel: PanelContainer
var objective_label: Label
var status_label: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var fuse_label: Label
var interact_button: Button
var joystick: Control
var room_field: LineEdit
var password_field: LineEdit
var address_field: LineEdit
var player_limit_option: OptionButton
var controls_root: Control
var end_panel: PanelContainer

func _ready() -> void:
    _build_hud()

func _build_hud() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    status_label = Label.new()
    status_label.position = Vector2(24, 18)
    status_label.text = "BETA 0.1 // HOSPITAL 01"
    status_label.add_theme_font_size_override("font_size", 20)
    status_label.add_theme_color_override("font_color", Color(0.85, 0.87, 0.82))
    root.add_child(status_label)
    objective_label = Label.new()
    objective_label.position = Vector2(24, 48)
    objective_label.text = "ENCONTRE 3 FUSÍVEIS E ESCAPE"
    objective_label.add_theme_font_size_override("font_size", 15)
    objective_label.add_theme_color_override("font_color", Color(0.78, 0.70, 0.54))
    root.add_child(objective_label)
    health_bar = _make_bar(root, Vector2(24, 82), Color(0.56, 0.14, 0.12))
    stamina_bar = _make_bar(root, Vector2(24, 108), Color(0.55, 0.68, 0.55))
    fuse_label = Label.new()
    fuse_label.position = Vector2(24, 137)
    fuse_label.text = "FUSÍVEIS: 0/3"
    fuse_label.add_theme_font_size_override("font_size", 15)
    root.add_child(fuse_label)
    controls_root = Control.new()
    controls_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    controls_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(controls_root)
    _build_mobile_controls()
    menu_panel = _build_menu(root)
    menu_panel.visible = true

func _make_bar(root: Control, pos: Vector2, fill_color: Color) -> ProgressBar:
    var bar := ProgressBar.new()
    bar.position = pos
    bar.size = Vector2(220, 18)
    bar.min_value = 0.0
    bar.max_value = 100.0
    bar.value = 100.0
    bar.show_percentage = false
    bar.add_theme_stylebox_override("background", _panel_style(Color(0.025, 0.03, 0.035, 0.8)))
    var fill := StyleBoxFlat.new()
    fill.bg_color = fill_color
    fill.set_corner_radius_all(4)
    bar.add_theme_stylebox_override("fill", fill)
    root.add_child(bar)
    return bar

func _build_mobile_controls() -> void:
    joystick = Control.new()
    joystick.set_script(preload("res://scripts/touch_joystick.gd"))
    joystick.position = Vector2(30, 470)
    joystick.size = Vector2(205, 205)
    joystick.connect("value_changed", _on_joystick_changed)
    controls_root.add_child(joystick)
    var jump_button := _make_action_button("PULAR", Vector2(-126, -215), Vector2(104, 88))
    jump_button.button_down.connect(func(): Input.action_press("jump"))
    jump_button.button_up.connect(func(): Input.action_release("jump"))
    var sprint_button := _make_action_button("CORRER", Vector2(-245, -120), Vector2(106, 82))
    sprint_button.button_down.connect(func(): Input.action_press("sprint"))
    sprint_button.button_up.connect(func(): Input.action_release("sprint"))
    var crouch_button := _make_action_button("AGACHAR", Vector2(-126, -113), Vector2(104, 82))
    crouch_button.toggle_mode = true
    crouch_button.toggled.connect(_on_crouch_toggled)
    interact_button = _make_action_button("PEGAR", Vector2(-245, -215), Vector2(106, 82))
    interact_button.visible = false
    interact_button.pressed.connect(func(): interact_requested.emit())

func _make_action_button(text_value: String, offset: Vector2, button_size: Vector2) -> Button:
    var button := Button.new()
    button.text = text_value
    button.anchor_left = 1.0
    button.anchor_top = 1.0
    button.anchor_right = 1.0
    button.anchor_bottom = 1.0
    button.offset_left = offset.x
    button.offset_top = offset.y
    button.offset_right = offset.x + button_size.x
    button.offset_bottom = offset.y + button_size.y
    button.add_theme_font_size_override("font_size", 16)
    button.add_theme_stylebox_override("normal", _panel_style(Color(0.08, 0.095, 0.10, 0.75)))
    button.add_theme_stylebox_override("pressed", _panel_style(Color(0.27, 0.23, 0.16, 0.88)))
    button.focus_mode = Control.FOCUS_NONE
    controls_root.add_child(button)
    return button

func _build_menu(root: Control) -> PanelContainer:
    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.position = Vector2(-235, -270)
    panel.custom_minimum_size = Vector2(470, 540)
    panel.add_theme_stylebox_override("panel", _panel_style(Color(0.018, 0.023, 0.026, 0.96)))
    root.add_child(panel)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 12)
    panel.add_child(box)
    var title := Label.new()
    title.text = "HORROR // OUTBREAK"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30)
    title.add_theme_color_override("font_color", Color(0.78, 0.76, 0.69))
    box.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "BETA 0.1  •  SOBREVIVÊNCIA COOPERATIVA"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 12)
    box.add_child(subtitle)
    var warning := Label.new()
    warning.text = "CONTEÚDO DE TERROR ADULTO 18+"
    warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    warning.add_theme_color_override("font_color", Color(0.75, 0.32, 0.27))
    box.add_child(warning)
    var solo := _make_menu_button("JOGAR SOLO", Color(0.26, 0.32, 0.29))
    solo.pressed.connect(func(): start_offline.emit())
    box.add_child(solo)
    room_field = LineEdit.new()
    room_field.placeholder_text = "Nome da sala"
    room_field.text = "QUARENTENA"
    box.add_child(room_field)
    password_field = LineEdit.new()
    password_field.placeholder_text = "Senha da sala"
    password_field.secret = true
    box.add_child(password_field)
    player_limit_option = OptionButton.new()
    player_limit_option.add_item("SALA PARA 2 JOGADORES", 2)
    player_limit_option.add_item("SALA PARA 3 JOGADORES", 3)
    player_limit_option.add_item("SALA PARA 4 JOGADORES", 4)
    player_limit_option.select(2)
    box.add_child(player_limit_option)
    var host_button := _make_menu_button("CRIAR SALA (HOST)", Color(0.30, 0.24, 0.18))
    host_button.pressed.connect(func(): create_room.emit(room_field.text, password_field.text, player_limit_option.get_selected_id()))
    box.add_child(host_button)
    address_field = LineEdit.new()
    address_field.placeholder_text = "IP do jogador host"
    box.add_child(address_field)
    var join_button := _make_menu_button("ENTRAR EM SALA", Color(0.16, 0.25, 0.32))
    join_button.pressed.connect(func(): join_room.emit(address_field.text, room_field.text, password_field.text))
    box.add_child(join_button)
    var note := Label.new()
    note.text = "Até 4 jogadores. Host usa UDP 24360.\nPela internet, o host precisa encaminhar a porta."
    note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    note.add_theme_font_size_override("font_size", 11)
    note.add_theme_color_override("font_color", Color(0.58, 0.62, 0.62))
    box.add_child(note)
    return panel

func _make_menu_button(text_value: String, color: Color) -> Button:
    var button := Button.new()
    button.text = text_value
    button.custom_minimum_size = Vector2(0, 48)
    button.add_theme_font_size_override("font_size", 16)
    button.add_theme_stylebox_override("normal", _panel_style(color))
    button.focus_mode = Control.FOCUS_NONE
    return button

func _panel_style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.border_color = Color(0.24, 0.27, 0.26, 0.9)
    style.set_border_width_all(1)
    style.set_corner_radius_all(7)
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    return style

func _on_joystick_changed(value: Vector2) -> void:
    joystick_changed.emit(value)

func _on_crouch_toggled(enabled: bool) -> void:
    if enabled:
        Input.action_press("crouch")
    else:
        Input.action_release("crouch")

func set_stats(health: float, stamina: float, fuses: int) -> void:
    if health_bar:
        health_bar.value = health
    if stamina_bar:
        stamina_bar.value = stamina
    if fuse_label:
        fuse_label.text = "FUSÍVEIS: %d/3" % fuses

func set_interaction_available(available: bool, label: String) -> void:
    if interact_button:
        interact_button.visible = available
        if available:
            interact_button.text = label

func set_network_status(message: String) -> void:
    if status_label:
        status_label.text = message

func start_game() -> void:
    if menu_panel:
        menu_panel.visible = false
    controls_root.visible = true

func set_message(message: String) -> void:
    if objective_label:
        objective_label.text = message

func show_end_screen(title_text: String, detail: String) -> void:
    if end_panel:
        end_panel.queue_free()
    end_panel = PanelContainer.new()
    end_panel.set_anchors_preset(Control.PRESET_CENTER)
    end_panel.position = Vector2(-210, -115)
    end_panel.custom_minimum_size = Vector2(420, 230)
    end_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.015, 0.02, 0.025, 0.96)))
    add_child(end_panel)
    var box := VBoxContainer.new()
    end_panel.add_child(box)
    var title := Label.new()
    title.text = title_text
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    box.add_child(title)
    var desc := Label.new()
    desc.text = detail
    desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(desc)
    var restart := _make_menu_button("RECOMEÇAR", Color(0.25, 0.30, 0.28))
    restart.pressed.connect(func(): get_tree().reload_current_scene())
    box.add_child(restart)
