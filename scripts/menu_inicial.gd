extends Control

@onready var btn_jogar: Button = $Centro/ColunaPrincipal/BotoesContainer/BtnJogar
@onready var btn_como_jogar: Button = $Centro/ColunaPrincipal/BotoesContainer/BtnComoJogar
@onready var btn_acessibilidade: Button = $Centro/ColunaPrincipal/BotoesContainer/BtnAcessibilidade
@onready var btn_sair: Button = $Centro/ColunaPrincipal/BotoesContainer/BtnSair
@onready var btn_github: Button = $MarginContainer2/HBoxContainer/BtnGithub
@onready var painel_como_jogar_antigo: PanelContainer = $PainelComoJogar

var overlay_como_jogar: ColorRect
var painel_como_jogar: PanelContainer
var btn_fechar_como_jogar: Button

var overlay_acessibilidade: ColorRect
var painel_acessibilidade: PanelContainer
var btn_toggle_contraste: Button
var btn_toggle_tempo: Button
var btn_toggle_musica: Button
var btn_toggle_sfx: Button
var btn_fechar_acessibilidade: Button

func _ready() -> void:
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").iniciar_musica()
		
	if painel_como_jogar_antigo:
		painel_como_jogar_antigo.visible = false
	
	btn_jogar.pressed.connect(_on_jogar_pressed)
	btn_como_jogar.pressed.connect(_on_como_jogar_pressed)
	btn_acessibilidade.pressed.connect(_on_acessibilidade_pressed)
	btn_sair.pressed.connect(_on_sair_pressed)
	btn_github.pressed.connect(func():
		OS.shell_open("https://github.com/saramonalisa/inboxplease/")
	)
	
	_configurar_acessibilidade_botoes_principais()
	_configurar_painel_como_jogar()
	_configurar_painel_acessibilidade()
	
	if has_node("/root/Global"):
		get_node("/root/Global").aplicar_alto_contraste_na_cena()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if overlay_como_jogar.visible:
			_on_fechar_como_jogar_pressed()
			get_viewport().set_input_as_handled()
			return
		elif overlay_acessibilidade.visible:
			_on_fechar_acessibilidade_pressed()
			get_viewport().set_input_as_handled()
			return

	if get_viewport().gui_get_focus_owner() == null:
		if (
			event.is_action_pressed("ui_focus_next")
			or event.is_action_pressed("ui_focus_prev")
			or event.is_action_pressed("ui_down")
			or event.is_action_pressed("ui_up")
			or event.is_action_pressed("ui_left")
			or event.is_action_pressed("ui_right")
		):
			if overlay_como_jogar.visible:
				btn_fechar_como_jogar.grab_focus()
			elif overlay_acessibilidade.visible:
				btn_toggle_contraste.grab_focus()
			else:
				btn_jogar.grab_focus()
			get_viewport().set_input_as_handled()

func _criar_estilo_foco() -> StyleBoxFlat:
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.set_border_width_all(3)
	foco.border_color = Color("#e36414")
	foco.set_corner_radius_all(10)
	return foco

func _configurar_acessibilidade_botoes_principais() -> void:
	for b in [btn_jogar, btn_como_jogar, btn_acessibilidade, btn_sair, btn_github]:
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_stylebox_override("focus", _criar_estilo_foco())

func _definir_botoes_fundo_ativos(ativos: bool) -> void:
	for b in [btn_jogar, btn_como_jogar, btn_acessibilidade, btn_sair, btn_github]:
		b.disabled = not ativos

func _configurar_painel_como_jogar() -> void:
	overlay_como_jogar = ColorRect.new()
	overlay_como_jogar.name = "OverlayComoJogar"
	overlay_como_jogar.color = Color(0.04, 0.12, 0.16, 0.65)
	overlay_como_jogar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_como_jogar.visible = false
	add_child(overlay_como_jogar)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_como_jogar.add_child(center)

	painel_como_jogar = PanelContainer.new()
	painel_como_jogar.name = "PainelComoJogarNovo"
	painel_como_jogar.add_theme_stylebox_override("panel", _criar_estilo_painel_modal())
	center.add_child(painel_como_jogar)

	painel_como_jogar.resized.connect(func():
		painel_como_jogar.pivot_offset = painel_como_jogar.size / 2.0
	)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	painel_como_jogar.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var titulo := Label.new()
	titulo.text = "COMO JOGAR"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_color", Color("#0f4c5c"))
	titulo.add_theme_font_size_override("font_size", 24)
	titulo.add_theme_font_override("font", preload("res://assets/fonts/OpenSans-Bold.ttf"))
	vbox.add_child(titulo)

	var subtitulo := Label.new()
	subtitulo.text = "Você é o analista responsável por filtrar os e-mails da Aurora Logística durante 3 dias de expediente:"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitulo.add_theme_color_override("font_color", Color("#475569"))
	subtitulo.add_theme_font_size_override("font_size", 16)
	vbox.add_child(subtitulo)

	vbox.add_child(HSeparator.new())

	vbox.add_child(_criar_card_instrucao(
		"1. Inspecione antes de agir",
		"Clique no Remetente, Link e Anexo para revelar o endereço real e encontrar sinais ocultos (+25 pts de bônus)."
	))
	vbox.add_child(_criar_card_instrucao(
		"2. Consulte o Manual do Dia",
		"Cada dia traz novas políticas de segurança na coluna direita. Siga-as à risca para não errar."
	))
	vbox.add_child(_criar_card_instrucao(
		"3. Escolha a ação adequada",
		"• DENUNCIAR: golpes claros, links falsos ou anexos suspeitos.\n• ENVIAR PARA ANÁLISE: pedidos urgentes/sigilosos que exigem confirmação.\n• LIBERAR: mensagens legítimas de trabalho."
	))
	vbox.add_child(_criar_card_instrucao(
		"4. Equilibre Segurança e Produtividade",
		"Se qualquer uma das duas barras chegar a 0%, o expediente é encerrado por incidente crítico."
	))

	btn_fechar_como_jogar = _criar_botao_primario("ENTENDI")
	btn_fechar_como_jogar.pressed.connect(_on_fechar_como_jogar_pressed)
	vbox.add_child(btn_fechar_como_jogar)

func _configurar_painel_acessibilidade() -> void:
	overlay_acessibilidade = ColorRect.new()
	overlay_acessibilidade.name = "OverlayAcessibilidade"
	overlay_acessibilidade.color = Color(0.04, 0.12, 0.16, 0.65)
	overlay_acessibilidade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_acessibilidade.visible = false
	add_child(overlay_acessibilidade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_acessibilidade.add_child(center)

	painel_acessibilidade = PanelContainer.new()
	painel_acessibilidade.name = "PainelAcessibilidade"
	painel_acessibilidade.add_theme_stylebox_override("panel", _criar_estilo_painel_modal())
	center.add_child(painel_acessibilidade)

	painel_acessibilidade.resized.connect(func():
		painel_acessibilidade.pivot_offset = painel_acessibilidade.size / 2.0
	)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	painel_acessibilidade.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var titulo := Label.new()
	titulo.text = "OPÇÕES DE ACESSIBILIDADE"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_color", Color("#0f4c5c"))
	titulo.add_theme_font_size_override("font_size", 24)
	titulo.add_theme_font_override("font", preload("res://assets/fonts/OpenSans-Bold.ttf"))
	vbox.add_child(titulo)

	var subtitulo := Label.new()
	subtitulo.text = "Personalize o contraste visual, o ritmo e o áudio conforme a sua preferência:"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitulo.add_theme_color_override("font_color", Color("#475569"))
	subtitulo.add_theme_font_size_override("font_size", 16)
	vbox.add_child(subtitulo)

	vbox.add_child(HSeparator.new())

	var g := get_node_or_null("/root/Global")
	var am := get_node_or_null("/root/AudioManager")
	var ativo_contraste: bool = g.alto_contraste if g else false
	var ativo_tempo: bool = g.modo_sem_tempo if g else false
	var ativo_musica: bool = am.musica_ativa if am else true
	var ativo_sfx: bool = am.sfx_ativo if am else true

	btn_toggle_contraste = _criar_botao_opcao_acessibilidade(
		"Modo Alto Contraste: %s\nFundo preto puro, bordas reforçadas e texto em amarelo/branco." % ("ATIVADO" if ativo_contraste else "DESATIVADO")
	)
	btn_toggle_contraste.pressed.connect(_on_toggle_alto_contraste)
	vbox.add_child(btn_toggle_contraste)

	btn_toggle_tempo = _criar_botao_opcao_acessibilidade(
		"Modo Sem Tempo: %s\nRemove o cronômetro do expediente para analisar cada e-mail sem pressa." % ("ATIVADO" if ativo_tempo else "DESATIVADO")
	)
	btn_toggle_tempo.pressed.connect(_on_toggle_tempo)
	vbox.add_child(btn_toggle_tempo)

	btn_toggle_musica = _criar_botao_opcao_acessibilidade(
		"Música de Fundo: %s\nAtiva ou silencia a trilha sonora ambiente durante a partida." % ("ATIVADA" if ativo_musica else "DESATIVADA")
	)
	btn_toggle_musica.pressed.connect(_on_toggle_musica)
	vbox.add_child(btn_toggle_musica)

	btn_toggle_sfx = _criar_botao_opcao_acessibilidade(
		"Efeitos Sonoros: %s\nAtiva ou silencia os alertas de mensagens, botões, acertos e erros." % ("ATIVADOS" if ativo_sfx else "DESATIVADOS")
	)
	btn_toggle_sfx.pressed.connect(_on_toggle_sfx)
	vbox.add_child(btn_toggle_sfx)

	btn_fechar_acessibilidade = _criar_botao_primario("CONCLUIR E FECHAR")
	btn_fechar_acessibilidade.pressed.connect(_on_fechar_acessibilidade_pressed)
	vbox.add_child(btn_fechar_acessibilidade)

func _criar_estilo_painel_modal() -> StyleBoxFlat:
	var estilo_painel := StyleBoxFlat.new()
	estilo_painel.bg_color = Color("#f8fafc")
	estilo_painel.set_border_width_all(3)
	estilo_painel.border_color = Color("#0f4c5c")
	estilo_painel.set_corner_radius_all(14)
	estilo_painel.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	estilo_painel.shadow_size = 16
	estilo_painel.shadow_offset = Vector2(0, 6)
	return estilo_painel

func _criar_card_instrucao(titulo_passo: String, descricao: String) -> PanelContainer:
	var card := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("#ffffff")
	estilo.set_border_width_all(1)
	estilo.border_width_left = 4
	estilo.border_color = Color("#e36414")
	estilo.set_corner_radius_all(8)
	estilo.content_margin_left = 14
	estilo.content_margin_right = 14
	estilo.content_margin_top = 8
	estilo.content_margin_bottom = 8
	card.add_theme_stylebox_override("panel", estilo)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	card.add_child(vbox)

	var lbl_t := Label.new()
	lbl_t.text = titulo_passo
	lbl_t.add_theme_color_override("font_color", Color("#0f4c5c"))
	lbl_t.add_theme_font_size_override("font_size", 15)
	lbl_t.add_theme_font_override("font", preload("res://assets/fonts/OpenSans-Bold.ttf"))
	vbox.add_child(lbl_t)

	var lbl_d := Label.new()
	lbl_d.text = descricao
	lbl_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_d.add_theme_color_override("font_color", Color("#334155"))
	lbl_d.add_theme_font_size_override("font_size", 14)
	vbox.add_child(lbl_d)

	return card

func _criar_botao_opcao_acessibilidade(texto: String) -> Button:
	var btn := Button.new()
	btn.text = texto
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.custom_minimum_size = Vector2(0, 60)
	btn.focus_mode = Control.FOCUS_ALL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var estilo_normal := StyleBoxFlat.new()
	estilo_normal.bg_color = Color("#ffffff")
	estilo_normal.set_border_width_all(2)
	estilo_normal.border_color = Color("#e36414")
	estilo_normal.set_corner_radius_all(10)
	estilo_normal.content_margin_left = 16
	estilo_normal.content_margin_right = 16
	estilo_normal.content_margin_top = 10
	estilo_normal.content_margin_bottom = 10

	var estilo_hover := estilo_normal.duplicate()
	estilo_hover.bg_color = Color("#fff7ed")
	estilo_hover.border_color = Color("#e36414")
	estilo_hover.border_width_left = 5

	var estilo_pressed := estilo_hover.duplicate()
	estilo_pressed.bg_color = Color("#ffedd5")

	btn.add_theme_stylebox_override("normal", estilo_normal)
	btn.add_theme_stylebox_override("hover", estilo_hover)
	btn.add_theme_stylebox_override("pressed", estilo_pressed)
	btn.add_theme_stylebox_override("focus", _criar_estilo_foco())

	btn.add_theme_color_override("font_color", Color("#1e293b"))
	btn.add_theme_color_override("font_hover_color", Color("#0f4c5c"))
	btn.add_theme_color_override("font_focus_color", Color("#0f4c5c"))
	btn.add_theme_color_override("font_pressed_color", Color("#0f4c5c"))
	btn.add_theme_font_size_override("font_size", 17)

	return btn

func _criar_botao_primario(texto: String) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 48)
	btn.text = texto
	btn.focus_mode = Control.FOCUS_ALL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var estilo_fechar := StyleBoxFlat.new()
	estilo_fechar.bg_color = Color("#0f4c5c")
	estilo_fechar.set_corner_radius_all(10)
	var estilo_fechar_hover := estilo_fechar.duplicate()
	estilo_fechar_hover.bg_color = Color("#16697a")

	btn.add_theme_stylebox_override("normal", estilo_fechar)
	btn.add_theme_stylebox_override("hover", estilo_fechar_hover)
	btn.add_theme_stylebox_override("pressed", estilo_fechar_hover)
	btn.add_theme_stylebox_override("focus", _criar_estilo_foco())
	btn.add_theme_color_override("font_color", Color("#ffffff"))
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_focus_color", Color("#ffffff"))
	btn.add_theme_font_size_override("font_size", 18)
	return btn

func _animar_abertura_modal(overlay: ColorRect, painel: PanelContainer, max_largura: float) -> void:
	_definir_botoes_fundo_ativos(false)
	var foco_atual := get_viewport().gui_get_focus_owner()
	if foco_atual:
		foco_atual.release_focus()

	var largura_tela := get_viewport_rect().size.x
	painel.custom_minimum_size = Vector2(clampf(largura_tela * 0.75, 320.0, max_largura), 0)

	overlay.visible = true
	overlay.modulate.a = 0.0
	painel.scale = Vector2(0.94, 0.94)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(overlay, "modulate:a", 1.0, 0.2)
	tween.tween_property(painel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_jogar_pressed() -> void:
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").iniciar_musica()
	if has_node("/root/Global"):
		get_node("/root/Global").resetar_partida(1)
	get_tree().change_scene_to_file("res://scenes/tela_jogo.tscn")

func _on_como_jogar_pressed() -> void:
	_animar_abertura_modal(overlay_como_jogar, painel_como_jogar, 640.0)

func _on_fechar_como_jogar_pressed() -> void:
	overlay_como_jogar.visible = false
	_definir_botoes_fundo_ativos(true)
	var foco_atual := get_viewport().gui_get_focus_owner()
	if foco_atual:
		foco_atual.release_focus()

func _on_acessibilidade_pressed() -> void:
	_animar_abertura_modal(overlay_acessibilidade, painel_acessibilidade, 580.0)

func _on_fechar_acessibilidade_pressed() -> void:
	overlay_acessibilidade.visible = false
	_definir_botoes_fundo_ativos(true)
	var foco_atual := get_viewport().gui_get_focus_owner()
	if foco_atual:
		foco_atual.release_focus()

func _on_toggle_alto_contraste() -> void:
	if has_node("/root/Global"):
		var g := get_node("/root/Global")
		g.alto_contraste = not g.alto_contraste
		g.aplicar_alto_contraste_na_cena()
		btn_toggle_contraste.text = "Modo Alto Contraste: %s\nFundo preto puro, bordas reforçadas e texto em amarelo/branco." % ("ATIVADO" if g.alto_contraste else "DESATIVADO")

func _on_toggle_tempo() -> void:
	if has_node("/root/Global"):
		var g := get_node("/root/Global")
		g.modo_sem_tempo = not g.modo_sem_tempo
		btn_toggle_tempo.text = "Modo Sem Tempo: %s\nRemove o cronômetro do expediente para analisar cada e-mail sem pressa." % ("ATIVADO" if g.modo_sem_tempo else "DESATIVADO")

func _on_toggle_musica() -> void:
	if has_node("/root/AudioManager"):
		var am := get_node("/root/AudioManager")
		var ativa: bool = am.alternar_musica()
		btn_toggle_musica.text = "Música de Fundo: %s\nAtiva ou silencia a trilha sonora ambiente durante a partida." % ("ATIVADA" if ativa else "DESATIVADA")

func _on_toggle_sfx() -> void:
	if has_node("/root/AudioManager"):
		var am := get_node("/root/AudioManager")
		var ativo: bool = am.alternar_sfx()
		if ativo:
			am.tocar_selecao_botao()
		btn_toggle_sfx.text = "Efeitos Sonoros: %s\nAtiva ou silencia os alertas de mensagens, botões, acertos e erros." % ("ATIVADOS" if ativo else "DESATIVADOS")

func _on_sair_pressed() -> void:
	get_tree().quit()
