extends Control

@onready var label_dia: Label = $MarginContainer/LayoutPrincipal/BarraSuperior/MarginContainer/HBoxContainer/LabelDia
@onready var label_itens: Label = $MarginContainer/LayoutPrincipal/BarraSuperior/MarginContainer/HBoxContainer/LabelItems
@onready var label_tempo: Label = $MarginContainer/LayoutPrincipal/BarraSuperior/MarginContainer/HBoxContainer/LabelTempo

@onready var lista_emails: VBoxContainer = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaEsquerda/MarginContainer/VBoxContainer/ScrollFila/ListaEmails

@onready var btn_remetente: Button = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/HBoxContainer/BtnRemetente
@onready var label_assunto: Label = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/HBoxContainer2/LabelAssunto
@onready var texto_corpo: RichTextLabel = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/TextoCorpo
@onready var btn_link: Button = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/BtnLink
@onready var btn_anexo: Button = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/BtnAnexo

@onready var vbox_lupa: VBoxContainer = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/CaixaLupa/MarginContainer/VBoxLupa
@onready var resultado_lupa: Label = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/CaixaLupa/MarginContainer/VBoxLupa/ResultadoLupa
@onready var contador_sinais: Label = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/CaixaLupa/MarginContainer/VBoxLupa/ContadorSinais

@onready var barra_seguranca: ProgressBar = $MarginContainer/LayoutPrincipal/BarraSuperior/MarginContainer/HBoxContainer/BoxSeguranca/BarraSeguranca
@onready var barra_produtividade: ProgressBar = $MarginContainer/LayoutPrincipal/BarraSuperior/MarginContainer/HBoxContainer/BoxProdutividade/BarraProdutividade
@onready var label_pontos: Label = $MarginContainer/LayoutPrincipal/BarraInferior/MarginContainer/VBoxContainer/LabelPontos

@onready var titulo_manual: Label = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaDireita/MarginContainer/VBoxContainer/PainelManual/VBoxManual/TituloManual
@onready var texto_manual: Label = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaDireita/MarginContainer/VBoxContainer/PainelManual/VBoxManual/TextoManual
@onready var fala_mentora: Label = $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaDireita/MarginContainer/VBoxContainer/PainelMentora/MarginContainer/VBoxMentora/FalaMentora

@onready var btn_liberar: Button = $MarginContainer/LayoutPrincipal/BarraInferior/MarginContainer/VBoxContainer/BotoesDecisao/BtnLiberar
@onready var btn_analise: Button = $MarginContainer/LayoutPrincipal/BarraInferior/MarginContainer/VBoxContainer/BotoesDecisao/BtnAnalise
@onready var btn_denunciar: Button = $MarginContainer/LayoutPrincipal/BarraInferior/MarginContainer/VBoxContainer/BotoesDecisao/BtnDenunciar

var emails_do_dia: Array = []
var banco_reforco: Array = []
var indice_atual: int = 0
var email_atual: Dictionary = {}
var ultimo_segundo_alerta: int = -1

var inspecionados: Dictionary = {
	"remetente": false,
	"link": false,
	"anexo": false
}

var classificacao_jogador: Dictionary = {
	"remetente": "",
	"link": "",
	"anexo": ""
}
var campo_em_inspecao: String = ""

var box_classificacao_lupa: HBoxContainer
var btn_marcar_suspeito: Button
var btn_marcar_seguro: Button

var sinais_encontrados: int = 0
var total_sinais: int = 0

var historico_inspecoes: Array[Dictionary] = []

var seguranca: int = 80
var produtividade: int = 80
var pontos: int = 0

var respondidos: Array[bool] = []
var historico_decisoes: Array[Dictionary] = []

var erros_por_tipo: Dictionary = {}
var acertos_seguidos: int = 0
var dicas_reduzidas: bool = false
var reforcos_inseridos: Array[String] = []
var total_erros_dia: int = 0

var dia_atual: int = 1
const TOTAL_DIAS: int = 3

var tempo_restante: float = 180.0
var expediente_ativo: bool = true
var aguardando_transicao: bool = false

var tutorial_ativo: bool = false
var passo_tutorial: int = 0

var overlay_contexto: ColorRect
var painel_contexto: PanelContainer
var btn_iniciar_expediente: Button

var overlay_justificativa: ColorRect
var popup_justificativa: PanelContainer
var lista_opcoes_justificativa: VBoxContainer
var decisao_pendente: String = ""

var tween_mentora: Tween

const REGRAS_POR_DIA: Dictionary = {
	1: "1. Ninguém pede senha por e-mail.\n2. Confira cada letra do domínio após o '@'.\n3. Desconfie de links encurtados e anexos .exe.",
	2: "1. Regras do Dia 1 continuam valendo.\n2. NOVO: Alterações de conta bancária ou PIX urgente exigem ANÁLISE por outro canal.\n3. Órgãos públicos usam apenas .gov.br.",
	3: "1. Regras anteriores continuam valendo.\n2. NOVO: Acessos privilegiados ou sigilosos exigem chamado formal (envie para ANÁLISE).\n3. Nunca habilite macros (.xlsm) de terceiros."
}

const DICAS_POR_TIPO: Dictionary = {
	"phishing_link": "Fique de olho: ignore o nome exibido e confira cada letra do domínio após o '@' e links encurtados.",
	"anexo_malicioso": "Cuidado com anexos: extensões como .exe, .bat ou dupla extensão (.zip.exe) são perigosas.",
	"engenharia_social": "Pedidos urgentes de dinheiro ou sigilo vindo de chefes devem sempre ir para ANÁLISE.",
	"legitimo": "Nem tudo é ataque: se o domínio é oficial e o pedido é rotineiro, libere para não travar a empresa."
}

func _ready() -> void:
	btn_remetente.pressed.connect(func(): _inspecionar("remetente"))
	btn_link.pressed.connect(func(): _inspecionar("link"))
	btn_anexo.pressed.connect(func(): _inspecionar("anexo"))
	btn_liberar.pressed.connect(func(): _tomar_decisao("LIBERAR"))
	btn_analise.pressed.connect(func(): _tomar_decisao("ANALISE"))
	btn_denunciar.pressed.connect(func(): _tomar_decisao("DENUNCIAR"))

	_configurar_acessibilidade_botoes_fixos()
	_configurar_botoes_classificacao_lupa()
	_configurar_popup_contexto_dia1()
	_configurar_popup_justificativa()

	var dia_inicial: int = 1
	if has_node("/root/Global"):
		var g := get_node("/root/Global")
		dia_inicial = g.dia_para_iniciar
		if dia_inicial >= 1:
			pontos = g.pontos_finais
			seguranca = g.seguranca_final
			produtividade = g.produtividade_final
			historico_decisoes = g.historico_decisoes.duplicate(true)
			historico_inspecoes = g.historico_inspecoes.duplicate(true)
			barra_seguranca.value = seguranca
			barra_produtividade.value = produtividade
			label_pontos.text = "Pontos: %d" % pontos
			
	_iniciar_dia(dia_inicial)
	
	if has_node("/root/Global"):
		get_node("/root/Global").aplicar_alto_contraste_na_cena()
		
	_animar_entrada_interface.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	if overlay_contexto.visible:
		if get_viewport().gui_get_focus_owner() == null and (
			event.is_action_pressed("ui_focus_next")
			or event.is_action_pressed("ui_focus_prev")
			or event.is_action_pressed("ui_down")
			or event.is_action_pressed("ui_up")
		):
			btn_iniciar_expediente.grab_focus()
			get_viewport().set_input_as_handled()
		return

	if overlay_justificativa.visible or aguardando_transicao:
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
			btn_remetente.grab_focus()
			get_viewport().set_input_as_handled()

func _criar_estilo_foco() -> StyleBoxFlat:
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.set_border_width_all(3)
	foco.border_color = Color("#e36414")
	foco.set_corner_radius_all(8)
	return foco

func _configurar_acessibilidade_botoes_fixos() -> void:
	for b in [btn_remetente, btn_link, btn_anexo]:
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_stylebox_override("focus", _criar_estilo_foco())

	for b in [btn_liberar, btn_analise, btn_denunciar]:
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_stylebox_override("focus", _criar_estilo_foco())

func _configurar_popup_contexto_dia1() -> void:
	overlay_contexto = ColorRect.new()
	overlay_contexto.name = "OverlayContextoDia1"
	overlay_contexto.color = Color(0.04, 0.12, 0.16, 0.72)
	overlay_contexto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_contexto.visible = false
	add_child(overlay_contexto)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_contexto.add_child(center)

	painel_contexto = PanelContainer.new()
	painel_contexto.name = "PainelContextoDia1"

	var estilo_painel := StyleBoxFlat.new()
	estilo_painel.bg_color = Color("#f8fafc")
	estilo_painel.set_border_width_all(3)
	estilo_painel.border_color = Color("#0f4c5c")
	estilo_painel.set_corner_radius_all(14)
	estilo_painel.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	estilo_painel.shadow_size = 16
	estilo_painel.shadow_offset = Vector2(0, 6)
	painel_contexto.add_theme_stylebox_override("panel", estilo_painel)
	center.add_child(painel_contexto)

	painel_contexto.resized.connect(func():
		painel_contexto.pivot_offset = painel_contexto.size / 2.0
	)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	painel_contexto.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var tag := Label.new()
	tag.text = "INTEGRAÇÃO · AURORA LOGÍSTICA"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_color_override("font_color", Color("#e36414"))
	tag.add_theme_font_size_override("font_size", 13)
	vbox.add_child(tag)

	var titulo := Label.new()
	titulo.text = "SEU PRIMEIRO DIA NO PLANTÃO"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_color", Color("#0f4c5c"))
	titulo.add_theme_font_size_override("font_size", 23)
	titulo.add_theme_font_override("font", preload("res://assets/fonts/OpenSans-Bold.ttf"))
	vbox.add_child(titulo)

	var intro := Label.new()
	intro.text = "Você acaba de assumir o posto de Analista de Triagem Digital da Aurora Logística. Nos próximos 3 dias, sua missão é proteger a rede corporativa sem paralisar as entregas."
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_color_override("font_color", Color("#334155"))
	intro.add_theme_font_size_override("font_size", 15)
	vbox.add_child(intro)

	vbox.add_child(HSeparator.new())

	var blocos_info := [
		["Sua Rotina", "Inspecione remetentes, links e anexos antes de decidir entre LIBERAR, ENVIAR PARA ANÁLISE ou DENUNCIAR."],
		["Apoio da Mentora", "Helena, supervisora de Segurança da Informação, acompanhará seu primeiro caso e atualizará o Manual a cada dia."],
		["Responsabilidade", "Cada decisão impacta Segurança e Produtividade. Se qualquer indicador zerar ou o turno tiver 0% de acerto, seu contrato é encerrado."]
	]

	for b in blocos_info:
		var card := PanelContainer.new()
		var est_card := StyleBoxFlat.new()
		est_card.bg_color = Color("#ffffff")
		est_card.set_border_width_all(1)
		est_card.border_width_left = 4
		est_card.border_color = Color("#e36414")
		est_card.set_corner_radius_all(8)
		est_card.content_margin_left = 14
		est_card.content_margin_right = 14
		est_card.content_margin_top = 8
		est_card.content_margin_bottom = 8
		card.add_theme_stylebox_override("panel", est_card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 2)
		card.add_child(vb)

		var lt := Label.new()
		lt.text = b[0]
		lt.add_theme_color_override("font_color", Color("#0f4c5c"))
		lt.add_theme_font_size_override("font_size", 15)
		lt.add_theme_font_override("font", preload("res://assets/fonts/OpenSans-Bold.ttf"))
		vb.add_child(lt)

		var ld := Label.new()
		ld.text = b[1]
		ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ld.add_theme_color_override("font_color", Color("#334155"))
		ld.add_theme_font_size_override("font_size", 14)
		vb.add_child(ld)

		vbox.add_child(card)

	btn_iniciar_expediente = Button.new()
	btn_iniciar_expediente.custom_minimum_size = Vector2(0, 48)
	btn_iniciar_expediente.text = "INICIAR EXPEDIENTE"
	btn_iniciar_expediente.focus_mode = Control.FOCUS_ALL
	btn_iniciar_expediente.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var est_btn := StyleBoxFlat.new()
	est_btn.bg_color = Color("#0f4c5c")
	est_btn.set_corner_radius_all(10)
	var est_btn_hover := est_btn.duplicate()
	est_btn_hover.bg_color = Color("#16697a")

	btn_iniciar_expediente.add_theme_stylebox_override("normal", est_btn)
	btn_iniciar_expediente.add_theme_stylebox_override("hover", est_btn_hover)
	btn_iniciar_expediente.add_theme_stylebox_override("pressed", est_btn_hover)
	btn_iniciar_expediente.add_theme_stylebox_override("focus", _criar_estilo_foco())
	btn_iniciar_expediente.add_theme_color_override("font_color", Color("#ffffff"))
	btn_iniciar_expediente.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn_iniciar_expediente.add_theme_color_override("font_focus_color", Color("#ffffff"))
	btn_iniciar_expediente.add_theme_font_size_override("font_size", 17)
	btn_iniciar_expediente.pressed.connect(_on_fechar_contexto_dia1)
	vbox.add_child(btn_iniciar_expediente)

func _abrir_contexto_dia1() -> void:
	expediente_ativo = false
	var largura_tela := get_viewport_rect().size.x
	painel_contexto.custom_minimum_size = Vector2(clampf(largura_tela * 0.68, 320.0, 680.0), 0)

	overlay_contexto.visible = true
	overlay_contexto.modulate.a = 0.0
	painel_contexto.scale = Vector2(0.94, 0.94)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(overlay_contexto, "modulate:a", 1.0, 0.2)
	tween.tween_property(painel_contexto, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_fechar_contexto_dia1() -> void:
	overlay_contexto.visible = false
	expediente_ativo = true
	var foco_atual := get_viewport().gui_get_focus_owner()
	if foco_atual:
		foco_atual.release_focus()
	_atualizar_fala_mentora("[TUTORIAL 1/3] Bem-vindo! Clique nos elementos do e-mail para inspecionar e marque se são suspeitos.")

func _configurar_botoes_classificacao_lupa() -> void:
	box_classificacao_lupa = HBoxContainer.new()
	box_classificacao_lupa.name = "BoxClassificacaoLupa"
	box_classificacao_lupa.add_theme_constant_override("separation", 10)
	box_classificacao_lupa.visible = false

	btn_marcar_suspeito = Button.new()
	btn_marcar_suspeito.name = "BtnMarcarSuspeito"
	btn_marcar_suspeito.text = "Marcar como Suspeito"
	btn_marcar_suspeito.toggle_mode = true
	btn_marcar_suspeito.focus_mode = Control.FOCUS_ALL
	btn_marcar_suspeito.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_marcar_suspeito.custom_minimum_size = Vector2(0, 34)
	btn_marcar_suspeito.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var est_susp_norm := StyleBoxFlat.new()
	est_susp_norm.bg_color = Color("#fff1f2")
	est_susp_norm.set_border_width_all(2)
	est_susp_norm.border_color = Color("#be123c")
	est_susp_norm.set_corner_radius_all(6)

	var est_susp_press := est_susp_norm.duplicate()
	est_susp_press.bg_color = Color("#be123c")

	btn_marcar_suspeito.add_theme_stylebox_override("normal", est_susp_norm)
	btn_marcar_suspeito.add_theme_stylebox_override("hover", est_susp_norm)
	btn_marcar_suspeito.add_theme_stylebox_override("pressed", est_susp_press)
	btn_marcar_suspeito.add_theme_stylebox_override("hover_pressed", est_susp_press)
	btn_marcar_suspeito.add_theme_stylebox_override("focus", _criar_estilo_foco())
	btn_marcar_suspeito.add_theme_color_override("font_color", Color("#be123c"))
	btn_marcar_suspeito.add_theme_color_override("font_hover_color", Color("#9f1239"))
	btn_marcar_suspeito.add_theme_color_override("font_focus_color", Color("#be123c"))
	btn_marcar_suspeito.add_theme_color_override("font_pressed_color", Color("#ffffff"))
	btn_marcar_suspeito.add_theme_color_override("font_hover_pressed_color", Color("#ffffff"))

	btn_marcar_seguro = Button.new()
	btn_marcar_seguro.name = "BtnMarcarSeguro"
	btn_marcar_seguro.text = "Marcar como Seguro"
	btn_marcar_seguro.toggle_mode = true
	btn_marcar_seguro.focus_mode = Control.FOCUS_ALL
	btn_marcar_seguro.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_marcar_seguro.custom_minimum_size = Vector2(0, 34)
	btn_marcar_seguro.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var est_seg_norm := StyleBoxFlat.new()
	est_seg_norm.bg_color = Color("#f0fdf4")
	est_seg_norm.set_border_width_all(2)
	est_seg_norm.border_color = Color("#15803d")
	est_seg_norm.set_corner_radius_all(6)

	var est_seg_press := est_seg_norm.duplicate()
	est_seg_press.bg_color = Color("#15803d")

	btn_marcar_seguro.add_theme_stylebox_override("normal", est_seg_norm)
	btn_marcar_seguro.add_theme_stylebox_override("hover", est_seg_norm)
	btn_marcar_seguro.add_theme_stylebox_override("pressed", est_seg_press)
	btn_marcar_seguro.add_theme_stylebox_override("hover_pressed", est_seg_press)
	btn_marcar_seguro.add_theme_stylebox_override("focus", _criar_estilo_foco())
	btn_marcar_seguro.add_theme_color_override("font_color", Color("#15803d"))
	btn_marcar_seguro.add_theme_color_override("font_hover_color", Color("#166534"))
	btn_marcar_seguro.add_theme_color_override("font_focus_color", Color("#15803d"))
	btn_marcar_seguro.add_theme_color_override("font_pressed_color", Color("#ffffff"))
	btn_marcar_seguro.add_theme_color_override("font_hover_pressed_color", Color("#ffffff"))

	btn_marcar_suspeito.pressed.connect(func(): _classificar_campo_atual("suspeito"))
	btn_marcar_seguro.pressed.connect(func(): _classificar_campo_atual("seguro"))

	box_classificacao_lupa.add_child(btn_marcar_suspeito)
	box_classificacao_lupa.add_child(btn_marcar_seguro)

	vbox_lupa.add_child(box_classificacao_lupa)
	vbox_lupa.move_child(box_classificacao_lupa, contador_sinais.get_index())

func _tem_link_valido() -> bool:
	if email_atual.is_empty():
		return false
	var link_txt: String = str(email_atual.get("link", "")).strip_edges().to_lower()
	return link_txt != "" and link_txt != "nenhum" and link_txt != "-" and link_txt != "sem link"

func _tem_anexo_valido() -> bool:
	if email_atual.is_empty():
		return false
	var anexo_txt: String = str(email_atual.get("anexo", "")).strip_edges().to_lower()
	return anexo_txt != "" and anexo_txt != "nenhum" and anexo_txt != "-" and anexo_txt != "sem anexo"

func _campo_eh_classificavel(campo: String) -> bool:
	if campo == "link":
		return _tem_link_valido()
	if campo == "anexo":
		return _tem_anexo_valido()
	return campo == "remetente"

func _obter_feedback_campo(campo: String) -> String:
	var marcou: String = classificacao_jogador[campo]
	if marcou == "":
		return email_atual["lupa_" + campo]

	var eh_suspeito: bool = bool(email_atual.get("sinal_" + campo, false))
	var certo_str := "SUSPEITO" if eh_suspeito else "SEGURO"
	var acertou_campo := (eh_suspeito and marcou == "suspeito") or (not eh_suspeito and marcou == "seguro")

	if acertou_campo:
		return "Correto! Este item é %s.\n%s" % [certo_str, email_atual["lupa_" + campo]]
	else:
		return "Errado! Você marcou como %s, mas o correto é: %s.\n%s" % [marcou.to_upper(), certo_str, email_atual["lupa_" + campo]]

func _classificar_campo_atual(status: String) -> void:
	if aguardando_transicao or campo_em_inspecao == "" or not _campo_eh_classificavel(campo_em_inspecao):
		return

	classificacao_jogador[campo_em_inspecao] = status
	resultado_lupa.text = _obter_feedback_campo(campo_em_inspecao)

	_atualizar_ui_classificacao()

	if tutorial_ativo and dia_atual == 1 and indice_atual == 0 and passo_tutorial == 1:
		if classificacao_jogador["link"] == "suspeito" or classificacao_jogador["remetente"] == "suspeito":
			passo_tutorial = 2
			_atualizar_fala_mentora("[TUTORIAL 2/3] Boa! Você avaliou o indício. Leia as regras no Manual ao lado e clique em DENUNCIAR.")
			btn_denunciar.disabled = false

func _atualizar_ui_classificacao() -> void:
	if aguardando_transicao or campo_em_inspecao == "" or not _campo_eh_classificavel(campo_em_inspecao) or classificacao_jogador[campo_em_inspecao] != "":
		box_classificacao_lupa.visible = false
	else:
		box_classificacao_lupa.visible = true
		btn_marcar_suspeito.set_pressed_no_signal(false)
		btn_marcar_seguro.set_pressed_no_signal(false)

	var marcados_suspeitos := 0
	for k in classificacao_jogador.keys():
		if _campo_eh_classificavel(k) and classificacao_jogador[k] == "suspeito":
			marcados_suspeitos += 1

	sinais_encontrados = marcados_suspeitos
	contador_sinais.text = "Sinais marcados como suspeitos: %d" % sinais_encontrados

	_atualizar_textos_botoes_email()

func _atualizar_textos_botoes_email() -> void:
	if email_atual.is_empty():
		return

	var sufixo := func(campo: String) -> String:
		if not _campo_eh_classificavel(campo):
			return ""
		var marcou: String = classificacao_jogador[campo]
		if marcou == "":
			return ""
		var eh_suspeito: bool = bool(email_atual.get("sinal_" + campo, false))
		var certo_str := "SUSPEITO" if eh_suspeito else "SEGURO"
		return "  [%s]" % certo_str

	btn_remetente.text = " " + email_atual["remetente"] + sufixo.call("remetente")
	btn_link.text = " Link: " + email_atual["link"] + sufixo.call("link")
	btn_anexo.text = " Anexo: " + email_atual["anexo"] + sufixo.call("anexo")

func _exibir_gabarito_botoes_email() -> void:
	if email_atual.is_empty():
		return

	var gabarito_campo := func(campo: String) -> String:
		if not _campo_eh_classificavel(campo):
			return ""
		var eh_suspeito: bool = bool(email_atual.get("sinal_" + campo, false))
		var certo_str := "SUSPEITO" if eh_suspeito else "SEGURO"
		var marcou: String = classificacao_jogador[campo]
		var acertou_campo := (eh_suspeito and marcou == "suspeito") or (not eh_suspeito and marcou == "seguro")

		if acertou_campo:
			return "  [%s]" % certo_str
		elif marcou == "":
			return "  [Não avaliado | Certo: %s]" % certo_str
		else:
			return "  [Você: %s | Certo: %s]" % [marcou.to_upper(), certo_str]

	btn_remetente.text = " " + email_atual["remetente"] + gabarito_campo.call("remetente")
	btn_link.text = " Link: " + email_atual["link"] + gabarito_campo.call("link")
	btn_anexo.text = " Anexo: " + email_atual["anexo"] + gabarito_campo.call("anexo")

func _gerar_feedback_erros_lupa() -> String:
	var nomes_campos := {"remetente": "Remetente", "link": "Link", "anexo": "Anexo"}
	var erros_lupa: Array[String] = []

	for campo in ["remetente", "link", "anexo"]:
		if not _campo_eh_classificavel(campo):
			continue
		var eh_suspeito: bool = bool(email_atual.get("sinal_" + campo, false))
		var marcou: String = classificacao_jogador[campo]
		var acertou_campo := (eh_suspeito and marcou == "suspeito") or (not eh_suspeito and marcou == "seguro")

		if not acertou_campo:
			var certo_str := "SUSPEITO" if eh_suspeito else "SEGURO"
			var sua_marcacao := "não avaliou" if marcou == "" else ("marcou como " + marcou.to_upper())
			erros_lupa.append("• %s: você %s (Certo: %s)." % [nomes_campos[campo], sua_marcacao, certo_str])

	if erros_lupa.is_empty():
		return ""

	return ''

func _animar_entrada_interface() -> void:
	var barra_sup := $MarginContainer/LayoutPrincipal/BarraSuperior
	var col_esq := $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaEsquerda
	var col_cen := $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaCentral
	var col_dir := $MarginContainer/LayoutPrincipal/CorpoColunas/ColunaDireita
	var barra_inf := $MarginContainer/LayoutPrincipal/BarraInferior

	var blocos := [barra_sup, col_esq, col_cen, col_dir, barra_inf]
	
	for i in range(blocos.size()):
		var bloco: Control = blocos[i]
		bloco.modulate.a = 0.0

		var tween := create_tween()
		var atraso := i * 0.07 
		tween.tween_property(bloco, "modulate:a", 1.0, 0.35).set_delay(atraso).set_trans(Tween.TRANS_SINE)

func _atualizar_fala_mentora(nova_mensagem: String) -> void:
	fala_mentora.text = nova_mensagem
	
	if has_node("/root/AudioManager") and expediente_ativo:
		get_node("/root/AudioManager").tocar_nova_mensagem()
	
	if tween_mentora and tween_mentora.is_valid():
		tween_mentora.kill()
	
	fala_mentora.visible_ratio = 0.0
	var duracao := clampf(nova_mensagem.length() * 0.012, 0.3, 0.9)
	
	tween_mentora = create_tween()
	tween_mentora.tween_property(fala_mentora, "visible_ratio", 1.0, duracao)

func _process(delta: float) -> void:
	if not expediente_ativo or aguardando_transicao:
		return

	if has_node("/root/Global") and get_node("/root/Global").modo_sem_tempo:
		label_tempo.text = "Tempo: ∞"
		return

	tempo_restante -= delta

	if tempo_restante <= 0.0:
		tempo_restante = 0.0
		label_tempo.text = "Tempo: 00:00"
		_finalizar_dia("tempo_esgotado")
		return

	var minutos := int(tempo_restante) / 60
	var segundos := int(tempo_restante) % 60

	label_tempo.text = "Tempo: %02d:%02d" % [minutos, segundos]
	
	var segundos_totais := int(ceil(tempo_restante))
	if segundos_totais <= 15 and segundos_totais > 0 and segundos_totais != ultimo_segundo_alerta:
		ultimo_segundo_alerta = segundos_totais
		label_tempo.add_theme_color_override("font_color", Color("#be123c"))
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").tocar_contagem_regressiva(segundos_totais)

func _iniciar_dia(numero_dia: int) -> void:
	label_tempo.remove_theme_color_override("font_color")
	dia_atual = numero_dia
	expediente_ativo = true
	aguardando_transicao = false
	tempo_restante = 180.0
	ultimo_segundo_alerta = -1
	
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").tocar_novo_dia()
		
	if has_node("/root/Global"):
		get_node("/root/Global").registrar_inicio_dia(pontos, seguranca, produtividade)

	reforcos_inseridos.clear()
	total_erros_dia = 0

	tutorial_ativo = (numero_dia == 1)
	passo_tutorial = 1 if tutorial_ativo else 0

	decisao_pendente = ""

	label_dia.text = "DIA %d · Aurora Logística" % dia_atual
	titulo_manual.text = "MANUAL DO DIA %d" % dia_atual
	texto_manual.text = REGRAS_POR_DIA.get(dia_atual, "")

	_atualizar_fala_mentora("Bem-vindo ao Dia %d! Confira as regras no Manual antes de começar." % dia_atual)

	_carregar_banco_emails("dia_%d" % dia_atual)

	if dia_atual == 1:
		_abrir_contexto_dia1()

func _carregar_banco_emails(chave_dia: String) -> void:
	var arquivo := FileAccess.open("res://data/emails.json", FileAccess.READ)

	if arquivo == null:
		push_error("Não foi possível abrir res://data/emails.json")
		return

	var dados = JSON.parse_string(arquivo.get_as_text())

	if typeof(dados) != TYPE_DICTIONARY:
		push_error("O arquivo emails.json possui formato inválido.")
		return

	if dados.has(chave_dia):
		emails_do_dia = dados[chave_dia].duplicate(true)
		banco_reforco = dados.get("reforco", []).duplicate(true)

		respondidos.clear()

		for i in range(emails_do_dia.size()):
			respondidos.append(false)

		_montar_fila_lateral()

		if emails_do_dia.size() > 0:
			_selecionar_email(0)

func _montar_fila_lateral() -> void:
	for filho in lista_emails.get_children():
		lista_emails.remove_child(filho)
		filho.queue_free()

	for i in range(emails_do_dia.size()):
		_criar_botao_fila(i, emails_do_dia[i])

	_atualizar_bloqueio_fila()

func _atualizar_bloqueio_fila() -> void:
	var bloqueado := (dia_atual == 1 and tutorial_ativo)
	for i in range(lista_emails.get_child_count()):
		var btn := lista_emails.get_child(i) as Button
		if respondidos[i]:
			btn.disabled = true
			btn.tooltip_text = ""
		elif bloqueado and i != 0:
			btn.disabled = true
			btn.tooltip_text = "Conclua o tutorial para alternar entre os casos."
		else:
			btn.disabled = false
			btn.tooltip_text = ""

func _criar_botao_fila(indice: int, item: Dictionary) -> void:
	var btn := Button.new()
	btn.text = "#%d · %s" % [indice + 1, item["assunto"]]
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn.toggle_mode = true
	btn.focus_mode = Control.FOCUS_ALL
	btn.custom_minimum_size = Vector2(0, 60)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_FILL

	if has_node("/root/Global") and get_node("/root/Global").alto_contraste:
		get_node("/root/Global")._aplicar_recursivo(btn)
	else:
		var estilo_normal := StyleBoxFlat.new()
		estilo_normal.bg_color = Color("#f4f6f8")
		estilo_normal.set_border_width_all(2)
		estilo_normal.border_color = Color("#0f4c5c")
		estilo_normal.set_corner_radius_all(10)
		estilo_normal.content_margin_left = 12
		estilo_normal.content_margin_right = 12

		var estilo_hover := estilo_normal.duplicate()
		estilo_hover.bg_color = Color("#e2e8f0")
		estilo_hover.border_color = Color("#1e7b93")

		var estilo_ativo := estilo_normal.duplicate()
		estilo_ativo.bg_color = Color("#fffbeb")
		estilo_ativo.border_width_left = 6
		estilo_ativo.border_color = Color("#e36414")

		btn.add_theme_stylebox_override("normal", estilo_normal)
		btn.add_theme_stylebox_override("hover", estilo_hover)
		btn.add_theme_stylebox_override("pressed", estilo_ativo)
		btn.add_theme_stylebox_override("hover_pressed", estilo_ativo)

		btn.add_theme_color_override("font_color", Color("#0f172a"))
		btn.add_theme_color_override("font_hover_color", Color("#0f4c5c"))
		btn.add_theme_color_override("font_pressed_color", Color("#0f172a"))
		btn.add_theme_color_override("font_hover_pressed_color", Color("#e36414"))
		btn.add_theme_color_override("font_disabled_color", Color("#ffffff"))

	btn.add_theme_stylebox_override("focus", _criar_estilo_foco())
	btn.pressed.connect(func(): _selecionar_email(indice))
	lista_emails.add_child(btn)

func _selecionar_email(indice: int) -> void:
	if aguardando_transicao:
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").parar_contagem_regressiva()
		return
	if dia_atual == 1 and tutorial_ativo and indice != 0:
		return

	var foco_atual := get_viewport().gui_get_focus_owner()
	if foco_atual:
		foco_atual.release_focus()

	indice_atual = indice
	email_atual = emails_do_dia[indice]
	
	if indice > 0 and has_node("/root/AudioManager"):
		get_node("/root/AudioManager").tocar_nova_mensagem()
	
	for i in range(lista_emails.get_child_count()):
		var btn := lista_emails.get_child(i) as Button
		btn.set_pressed_no_signal(i == indice)

	inspecionados = {
		"remetente": false,
		"link": false,
		"anexo": false
	}

	classificacao_jogador = {
		"remetente": "",
		"link": "",
		"anexo": ""
	}
	campo_em_inspecao = ""
	box_classificacao_lupa.visible = false

	sinais_encontrados = 0

	label_itens.text = "Itens: %d/%d" % [indice + 1, emails_do_dia.size()]

	total_sinais = (
		int(email_atual["sinal_remetente"])
		+ int(email_atual["sinal_link"])
		+ int(email_atual["sinal_anexo"])
	)

	label_assunto.text = email_atual["assunto"]
	texto_corpo.text = email_atual["corpo"]
	_atualizar_textos_botoes_email()

	resultado_lupa.text = "Clique no remetente, link ou anexo para inspecionar."
	contador_sinais.text = "Sinais marcados como suspeitos: 0"

	if tutorial_ativo and dia_atual == 1 and indice == 0 and passo_tutorial == 1:
		_atualizar_fala_mentora("[TUTORIAL 1/3] Bem-vindo! Clique nos elementos do e-mail para inspecionar e marque se são suspeitos.")
		btn_liberar.disabled = true
		btn_analise.disabled = true
		btn_denunciar.disabled = true
	else:
		btn_liberar.disabled = false
		btn_analise.disabled = false
		btn_denunciar.disabled = false

		var tipo_atual: String = email_atual.get("tipo", "geral")
		if erros_por_tipo.get(tipo_atual, 0) >= 2 and DICAS_POR_TIPO.has(tipo_atual):
			_atualizar_fala_mentora("Dica direcionada: " + DICAS_POR_TIPO[tipo_atual])
		elif acertos_seguidos >= 3:
			_atualizar_fala_mentora("Sequência de %d acertos! Bônus de especialista ativo (+25 pts por precisão)." % acertos_seguidos)
		else:
			_atualizar_fala_mentora("Analise com calma o remetente, o link e os anexos antes de decidir.")

func _inspecionar(campo: String) -> void:
	if aguardando_transicao:
		return

	campo_em_inspecao = campo
	resultado_lupa.text = _obter_feedback_campo(campo)

	if not inspecionados[campo]:
		inspecionados[campo] = true

		historico_inspecoes.append({
			"email_id": email_atual.get("id", indice_atual + 1),
			"assunto": email_atual["assunto"],
			"campo": campo,
			"tinha_sinal": email_atual["sinal_" + campo]
		})

	_atualizar_ui_classificacao()

	if tutorial_ativo and dia_atual == 1 and indice_atual == 0 and passo_tutorial == 1:
		if campo == "link" or campo == "remetente":
			_atualizar_fala_mentora("[TUTORIAL 1/3] Agora clique em 'Marcar como Suspeito' abaixo da lupa para registrar o indício.")

func _avaliar_classificacao_lupa() -> bool:
	for campo in ["remetente", "link", "anexo"]:
		if not _campo_eh_classificavel(campo):
			continue
		var eh_suspeito: bool = bool(email_atual.get("sinal_" + campo, false))
		var marcou: String = classificacao_jogador[campo]
		if eh_suspeito and marcou != "suspeito":
			return false
		if not eh_suspeito and marcou == "suspeito":
			return false
	return true

func _tomar_decisao(escolha: String) -> void:
	if aguardando_transicao or not expediente_ativo or emails_do_dia.is_empty() or respondidos[indice_atual]:
		return

	var concluiu_tutorial := false
	if tutorial_ativo and dia_atual == 1 and indice_atual == 0:
		tutorial_ativo = false
		passo_tutorial = 0
		concluiu_tutorial = true
		btn_liberar.disabled = false
		btn_analise.disabled = false
		btn_denunciar.disabled = false
		_atualizar_bloqueio_fila()

	if email_atual.get("ambiguo", false) and decisao_pendente == "":
		_abrir_justificativa(escolha)
		return
	decisao_pendente = ""

	campo_em_inspecao = ""
	box_classificacao_lupa.visible = false
	_exibir_gabarito_botoes_email()

	respondidos[indice_atual] = true
	var correta: String = email_atual["decisao_correta"]
	var acertou: bool = (escolha == correta)
	var acertou_lupa: bool = _avaliar_classificacao_lupa()
	var tipo: String = email_atual.get("tipo", "geral")
	var feedback_adaptativo := _gerar_feedback_erros_lupa()

	if concluiu_tutorial:
		feedback_adaptativo += "\n\n[TUTORIAL 3/3 CONCLUÍDO] Excelente! Agora o restante da fila está por sua conta."

	if acertou:
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").tocar_acerto()
		acertos_seguidos += 1
		var bonus_sequencia := 25 if acertos_seguidos >= 3 else 0
		if acertos_seguidos == 3:
			feedback_adaptativo += "\n\n[Mentora]: 3 acertos seguidos! Bônus de especialista ativo (+25 pts por precisão)."

		var bonus_lupa := 25 if acertou_lupa else 0
		pontos += 100 + bonus_lupa + bonus_sequencia

		seguranca = clampi(seguranca + 5, 0, 100)
		produtividade = clampi(produtividade + (2 if escolha == "ANALISE" else 5), 0, 100)
		_atualizar_fala_mentora("Boa! " + email_atual["explicacao"] + feedback_adaptativo)
	else:
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").tocar_erro()
		acertos_seguidos = 0
		dicas_reduzidas = false
		total_erros_dia += 1
		erros_por_tipo[tipo] = erros_por_tipo.get(tipo, 0) + 1

		var precisa_reforco: bool = (int(erros_por_tipo[tipo]) == 2) or (total_erros_dia >= 3 and reforcos_inseridos.is_empty())
		if precisa_reforco and not reforcos_inseridos.has(tipo):
			if _inserir_email_reforco(tipo):
				reforcos_inseridos.append(tipo)
				var dica_extra: String = DICAS_POR_TIPO.get(tipo, "")
				feedback_adaptativo += "\n\n%s Adicionei um caso extra na fila para treinarmos!" % dica_extra

		pontos = maxi(0, pontos - 50)
		if escolha == "LIBERAR" and correta == "DENUNCIAR":
			seguranca = clampi(seguranca - 20, 0, 100)
		else:
			produtividade = clampi(produtividade - 15, 0, 100)
		_atualizar_fala_mentora("Atenção! O ideal era %s. %s%s" % [correta, email_atual["explicacao"], feedback_adaptativo])

	barra_seguranca.value = seguranca
	barra_produtividade.value = produtividade
	label_pontos.text = "Pontos: %d" % pontos

	var btn_lateral := lista_emails.get_child(indice_atual) as Button
	btn_lateral.set_pressed_no_signal(false)
	btn_lateral.disabled = true
	
	var estilo_resp := StyleBoxFlat.new()
	if has_node("/root/Global") and get_node("/root/Global").alto_contraste:
		estilo_resp.bg_color = Color("#000000")
		estilo_resp.set_border_width_all(3)
		estilo_resp.border_color = Color("#00ff66") if acertou else Color("#ff4444")
	else:
		estilo_resp.bg_color = Color("#1a6536ae") if acertou else Color("#a01e3582")
	estilo_resp.set_corner_radius_all(10)
	estilo_resp.content_margin_left = 12
	estilo_resp.content_margin_right = 12
	btn_lateral.add_theme_stylebox_override("disabled", estilo_resp)

	var sinais_perdidos: Array[String] = []
	var labels_campos := {"remetente": "Remetente: ", "link": "Link: ", "anexo": "Anexo: "}

	for campo in ["remetente", "link", "anexo"]:
		if not _campo_eh_classificavel(campo):
			continue
		if email_atual.get("sinal_" + campo, false):
			if classificacao_jogador[campo] != "suspeito":
				sinais_perdidos.append(labels_campos[campo] + email_atual["lupa_" + campo])

	if not acertou and sinais_perdidos.is_empty():
		for campo in ["remetente", "link", "anexo"]:
			if not _campo_eh_classificavel(campo):
				continue
			if email_atual.get("sinal_" + campo, false):
				sinais_perdidos.append(labels_campos[campo] + email_atual["lupa_" + campo])

	historico_decisoes.append({
		"dia": dia_atual,
		"assunto": email_atual["assunto"],
		"remetente": email_atual["remetente"],
		"link": email_atual["link"],
		"anexo": email_atual["anexo"],
		"tipo": tipo,
		"escolha": escolha,
		"correta": correta,
		"acertou": acertou,
		"explicacao": email_atual["explicacao"],
		"sinais_perdidos": sinais_perdidos
	})

	aguardando_transicao = true
	btn_liberar.disabled = true
	btn_analise.disabled = true
	btn_denunciar.disabled = true

	var tempo_leitura := 2.4 if (not acertou or not acertou_lupa) else 1.2
	await get_tree().create_timer(tempo_leitura).timeout

	aguardando_transicao = false
	_avancar_proximo_email()

func _configurar_popup_justificativa() -> void:
	overlay_justificativa = ColorRect.new()
	overlay_justificativa.name = "OverlayJustificativa"
	overlay_justificativa.color = Color(0.04, 0.12, 0.16, 0.65)
	overlay_justificativa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_justificativa.visible = false
	add_child(overlay_justificativa)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_justificativa.add_child(center)

	var painel := PanelContainer.new()
	painel.name = "PainelJustificativa"

	var estilo_painel := StyleBoxFlat.new()
	estilo_painel.bg_color = Color("#f8fafc")
	estilo_painel.set_border_width_all(3)
	estilo_painel.border_color = Color("#0f4c5c")
	estilo_painel.set_corner_radius_all(14)
	estilo_painel.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	estilo_painel.shadow_size = 16
	estilo_painel.shadow_offset = Vector2(0, 6)
	painel.add_theme_stylebox_override("panel", estilo_painel)
	center.add_child(painel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	painel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	var tag := Label.new()
	tag.text = "ANÁLISE DE CRITÉRIO"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_color_override("font_color", Color("#e36414"))
	tag.add_theme_font_size_override("font_size", 13)
	vbox.add_child(tag)

	var titulo := Label.new()
	titulo.text = "JUSTIFIQUE SUA DECISÃO"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_color", Color("#0f4c5c"))
	titulo.add_theme_font_size_override("font_size", 22)
	titulo.add_theme_font_override("font", preload("res://assets/fonts/OpenSans-Bold.ttf"))
	vbox.add_child(titulo)

	var subtitulo := Label.new()
	subtitulo.text = "Mais de uma interpretação é defensável aqui. Escolha o argumento que melhor embasa sua escolha:"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitulo.add_theme_color_override("font_color", Color("#475569"))
	subtitulo.add_theme_font_size_override("font_size", 15)
	vbox.add_child(subtitulo)

	vbox.add_child(HSeparator.new())

	lista_opcoes_justificativa = VBoxContainer.new()
	lista_opcoes_justificativa.add_theme_constant_override("separation", 10)
	vbox.add_child(lista_opcoes_justificativa)

	popup_justificativa = painel
	popup_justificativa.resized.connect(func():
		popup_justificativa.pivot_offset = popup_justificativa.size / 2.0
	)

func _abrir_justificativa(escolha: String) -> void:
	decisao_pendente = escolha
	btn_liberar.disabled = true
	btn_analise.disabled = true
	btn_denunciar.disabled = true

	var largura_tela := get_viewport_rect().size.x
	popup_justificativa.custom_minimum_size = Vector2(clampf(largura_tela * 0.65, 320.0, 760.0), 0)

	for filho in lista_opcoes_justificativa.get_children():
		lista_opcoes_justificativa.remove_child(filho)
		filho.queue_free()

	var estilo_normal := StyleBoxFlat.new()
	estilo_normal.bg_color = Color("#ffffff")
	estilo_normal.set_border_width_all(2)
	estilo_normal.border_color = Color("#cbd5e1")
	estilo_normal.set_corner_radius_all(10)
	estilo_normal.content_margin_left = 16
	estilo_normal.content_margin_right = 16
	estilo_normal.content_margin_top = 12
	estilo_normal.content_margin_bottom = 12

	var estilo_hover := estilo_normal.duplicate()
	estilo_hover.bg_color = Color("#e0f2fe")
	estilo_hover.border_color = Color("#0f4c5c")
	estilo_hover.border_width_left = 5

	var estilo_pressed := estilo_hover.duplicate()
	estilo_pressed.bg_color = Color("#bae6fd")

	var lista_justificativas: Array = email_atual.get("justificativas", [])
	var idx_correto: int = int(email_atual.get("justificativa_correta_idx", 0))

	for i in range(lista_justificativas.size()):
		var btn := Button.new()
		btn.text = lista_justificativas[i]
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 52)
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		btn.add_theme_stylebox_override("normal", estilo_normal)
		btn.add_theme_stylebox_override("hover", estilo_hover)
		btn.add_theme_stylebox_override("pressed", estilo_pressed)
		btn.add_theme_stylebox_override("focus", _criar_estilo_foco())

		btn.add_theme_color_override("font_color", Color("#1e293b"))
		btn.add_theme_color_override("font_hover_color", Color("#0f4c5c"))
		btn.add_theme_color_override("font_focus_color", Color("#0f4c5c"))
		btn.add_theme_color_override("font_pressed_color", Color("#0f4c5c"))
		btn.add_theme_font_size_override("font_size", 15)

		btn.pressed.connect(func():
			overlay_justificativa.visible = false
			btn_liberar.disabled = false
			btn_analise.disabled = false
			btn_denunciar.disabled = false
			if i == idx_correto:
				pontos += 50
			_tomar_decisao(decisao_pendente)
		)
		lista_opcoes_justificativa.add_child(btn)

	if has_node("/root/Global"):
		get_node("/root/Global").aplicar_alto_contraste_na_cena()

	overlay_justificativa.visible = true
	overlay_justificativa.modulate.a = 0.0
	popup_justificativa.scale = Vector2(0.94, 0.94)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(overlay_justificativa, "modulate:a", 1.0, 0.2)
	tween.tween_property(popup_justificativa, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _inserir_email_reforco(tipo: String) -> bool:
	for item in banco_reforco:
		if item.get("tipo", "") == tipo:
			var novo_item: Dictionary = item.duplicate(true)
			emails_do_dia.append(novo_item)
			respondidos.append(false)
			_criar_botao_fila(emails_do_dia.size() - 1, novo_item)
			if has_node("/root/AudioManager"):
				get_node("/root/AudioManager").tocar_nova_mensagem()
			return true
	return false

func _avancar_proximo_email() -> void:
	if seguranca <= 0 or produtividade <= 0:
		_finalizar_dia("incidente_critico")
		return

	for i in range(emails_do_dia.size()):
		if not respondidos[i]:
			_selecionar_email(i)
			return

	_finalizar_dia("concluido")

func _finalizar_dia(motivo: String) -> void:
	expediente_ativo = false

	if motivo == "incidente_critico":
		_atualizar_fala_mentora("ALERTA CRÍTICO! Os indicadores da Aurora Logística chegaram a zero. Gerando relatório do turno...")
	elif motivo == "tempo_esgotado":
		_atualizar_fala_mentora("O tempo do expediente acabou! Gerando relatório do turno...")
	else:
		_atualizar_fala_mentora(fala_mentora.text + "\n\nFim do Dia %d! Abrindo relatório de desempenho do turno..." % dia_atual)

	_ir_para_relatorio(motivo)

func _ir_para_relatorio(motivo: String) -> void:
	if has_node("/root/Global"):
		get_node("/root/Global").salvar_resultado(
			dia_atual, pontos, seguranca, produtividade, motivo, historico_decisoes, historico_inspecoes
		)
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file("res://scenes/relatorio.tscn")
