extends Node

var alto_contraste: bool = false
var modo_sem_tempo: bool = false

var dia_para_iniciar: int = 1
var dia_encerrado: int = 1
var total_dias_jogo: int = 3

var pontos_finais: int = 0
var seguranca_final: int = 80
var produtividade_final: int = 80
var motivo_fim: String = "concluido" # "concluido", "tempo_esgotado" ou "incidente_critico"
var historico_decisoes: Array[Dictionary] = []
var historico_inspecoes: Array[Dictionary] = []

func salvar_resultado(dia: int, pontos: int, seg: int, prod: int, motivo: String, decisoes: Array[Dictionary], inspecoes: Array[Dictionary]) -> void:
	dia_encerrado = dia
	pontos_finais = pontos
	seguranca_final = seg
	produtividade_final = prod
	motivo_fim = motivo
	historico_decisoes = decisoes.duplicate(true)
	historico_inspecoes = inspecoes.duplicate(true)

func resetar_partida(dia_inicial: int = 1) -> void:
	dia_para_iniciar = dia_inicial
	if dia_inicial == 1:
		pontos_finais = 0
		seguranca_final = 80
		produtividade_final = 80
		historico_decisoes.clear()
		historico_inspecoes.clear()

func aplicar_alto_contraste_na_cena() -> void:
	if not alto_contraste:
		return
	_aplicar_recursivo(get_tree().current_scene)

func _aplicar_recursivo(no: Node) -> void:
	if no == null:
		return

	if no is ColorRect:
		no.color = Color("#000000")

	elif no is ScrollContainer:
		var estilo_scroll := StyleBoxFlat.new()
		estilo_scroll.bg_color = Color("#000000")
		no.add_theme_stylebox_override("panel", estilo_scroll)

	elif no is PanelContainer or no is Panel:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("#000000")
		if no.name != "BarraInferior":
			estilo.set_border_width_all(2)
			estilo.border_color = Color("#ffffff")
		estilo.set_corner_radius_all(8)
		no.add_theme_stylebox_override("panel", estilo)

	elif no is Label:
		no.add_theme_color_override("font_color", Color("#ffffff"))

	elif no is RichTextLabel:
		no.add_theme_color_override("default_color", Color("#ffffff"))
		if no.bbcode_enabled and "[color=" in no.text:
			var regex := RegEx.new()
			regex.compile("\\[color=[^\\]]+\\]")
			no.text = regex.sub(no.text, "[color=#ffeb3b]", true)

	elif no is Button:
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("#000000")
		normal.set_border_width_all(3)
		normal.border_color = Color("#ffeb3b")
		normal.set_corner_radius_all(8)
		normal.content_margin_left = 12
		normal.content_margin_right = 12

		var hover := normal.duplicate()
		hover.bg_color = Color("#ffeb3b")
		hover.border_color = Color("#ffffff")

		var ativo := StyleBoxFlat.new()
		ativo.bg_color = Color("#0a252b")
		ativo.set_border_width_all(3)
		ativo.border_color = Color("#00e5ff")
		ativo.set_corner_radius_all(8)
		ativo.content_margin_left = 12
		ativo.content_margin_right = 12

		var desabilitado := normal.duplicate()
		desabilitado.bg_color = Color("#111111")
		desabilitado.border_color = Color("#666666")

		no.add_theme_stylebox_override("normal", normal)
		no.add_theme_stylebox_override("hover", hover)
		no.add_theme_stylebox_override("focus", hover)
		no.add_theme_stylebox_override("pressed", ativo)
		no.add_theme_stylebox_override("hover_pressed", ativo)
		no.add_theme_stylebox_override("disabled", desabilitado)

		no.add_theme_color_override("font_color", Color("#ffeb3b"))
		no.add_theme_color_override("font_hover_color", Color("#000000"))
		no.add_theme_color_override("font_focus_color", Color("#000000"))
		no.add_theme_color_override("font_pressed_color", Color("#00e5ff"))
		no.add_theme_color_override("font_hover_pressed_color", Color("#00e5ff"))
		no.add_theme_color_override("font_disabled_color", Color("#aaaaaa"))

	elif no is ProgressBar:
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#000000")
		bg.set_border_width_all(2)
		bg.border_color = Color("#ffffff")

		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("#ffeb3b")

		no.add_theme_stylebox_override("background", bg)
		no.add_theme_stylebox_override("fill", fill)

	for filho in no.get_children():
		_aplicar_recursivo(filho)
