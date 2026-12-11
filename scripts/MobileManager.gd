extends Node

var aviso_girar: ColorRect
var _tentou_fullscreen := false

func _ready() -> void:
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	Input.set_use_accumulated_input(true)
	
	_criar_aviso_orientacao()
	get_viewport().size_changed.connect(_verificar_orientacao)
	_verificar_orientacao()

func _process(_delta: float) -> void:
	_verificar_orientacao()

func _input(event: InputEvent) -> void:
	if not _tentou_fullscreen and (event is InputEventScreenTouch or (event is InputEventMouseButton and event.pressed)):
		if OS.has_feature("web") and DisplayServer.is_touchscreen_available():
			_tentou_fullscreen = true
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			JavaScriptBridge.eval("if (screen.orientation && screen.orientation.lock) { screen.orientation.lock('landscape').catch(() => {}); }")

func _criar_aviso_orientacao() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 128
	add_child(canvas)
	
	aviso_girar = ColorRect.new()
	aviso_girar.color = Color("#16262e")
	aviso_girar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	aviso_girar.visible = false
	canvas.add_child(aviso_girar)
	
	var label := Label.new()
	label.text = "Gire o dispositivo\n\nPara jogar Inbox Please, utilize o celular na horizontal."
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color.WHITE)
	aviso_girar.add_child(label)

func _verificar_orientacao() -> void:
	if not is_instance_valid(aviso_girar):
		return
	var tamanho := get_viewport().get_visible_rect().size
	aviso_girar.visible = tamanho.y > tamanho.x

func alternar_tela_cheia() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
