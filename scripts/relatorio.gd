extends Control

@onready var moldura_principal: PanelContainer = $MarginExterna/MolduraPrincipal
@onready var label_titulo: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/Cabecalho/LabelTitulo
@onready var label_subtitulo: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/Cabecalho/LabelSubtitulo
@onready var label_comparativo: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/LabelComparativo

@onready var card_precisao: PanelContainer = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardPrecisao
@onready var valor_precisao: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardPrecisao/VBox/ValorPrecisao

@onready var card_bloqueados: PanelContainer = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardBloqueados
@onready var valor_bloqueados: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardBloqueados/VBox/ValorBloqueados
@onready var titulo_bloqueados: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardBloqueados/VBox/TituloBloqueados

@onready var card_liberados: PanelContainer = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardLiberados
@onready var valor_liberados: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardLiberados/VBox/ValorLiberados
@onready var titulo_liberados: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardLiberados/VBox/TituloLiberados

@onready var card_falsos: PanelContainer = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardFalsos
@onready var valor_falsos: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardFalsos/VBox/ValorFalsos
@onready var titulo_falsos: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CardsMetricas/CardFalsos/VBox/TituloFalsos

@onready var painel_esquerdo: PanelContainer = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CorpoDuasColunas/PainelEsquerdo
@onready var titulo_coluna_esq: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CorpoDuasColunas/PainelEsquerdo/Margin/VBox/TituloColunaEsq
@onready var lista_historico: VBoxContainer = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CorpoDuasColunas/PainelEsquerdo/Margin/VBox/ScrollHistorico/ListaHistorico

@onready var painel_debriefing: PanelContainer = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CorpoDuasColunas/PainelDebriefing
@onready var titulo_debriefing: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CorpoDuasColunas/PainelDebriefing/Margin/VBox/TituloDebriefing
@onready var label_debriefing: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/CorpoDuasColunas/PainelDebriefing/Margin/VBox/LabelDebriefing

@onready var btn_rever_casos: Button = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/BotoesRodape/BtnReverCasos
@onready var btn_repetir_dia: Button = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/BotoesRodape/BtnRepetirDia
@onready var btn_proximo_dia: Button = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/BotoesRodape/BtnProximoDia

@onready var lbl_rever_casos: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/BotoesRodape/BtnReverCasos/Conteudo/Texto
@onready var icone_rever_casos: TextureRect = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/BotoesRodape/BtnReverCasos/Conteudo/Icone
@onready var lbl_repetir_dia: Label = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/BotoesRodape/BtnRepetirDia/Conteudo/Texto
@onready var icone_repetir_dia: TextureRect = $MarginExterna/MolduraPrincipal/MarginInterna/VBoxPrincipal/BotoesRodape/BtnRepetirDia/Conteudo/Icone

const MINIMO_ACERTOS_DIA: int = 3

const PERGUNTAS_DEBRIEFING: Dictionary = {
	1: "• Quais pistas visuais (domínio, link ou extensão de anexo) ajudaram você a identificar os golpes?\n\n• O que a mensagem pedia que você fizesse com pressa?\n\n• Onde você já viu um golpe parecido na vida real?\n\n• Que sinal você vai checar primeiro a partir de agora?",
	2: "• Quando um pedido financeiro parece vir de alguém interno, por que confirmar por outro canal evita prejuízos?\n\n• Como diferenciar domínios oficiais (.gov.br) de imitações?\n\n• Que sinal você vai checar primeiro a partir de agora?",
	3: "• Nos casos ambíguos, como equilibrar a segurança da empresa sem travar a produtividade da equipe?\n\n• Qual hábito de verificação aprendido aqui você levará para o seu dia a dia?"
}

var decisoes_turno_atual: Array[Dictionary] = []
var mostrando_todos_casos: bool = false

func _ready() -> void:
	_aplicar_estilo_wireframe()

	var scroll := lista_historico.get_parent() as ScrollContainer
	if scroll:
		scroll.focus_mode = Control.FOCUS_ALL

	btn_rever_casos.pressed.connect(_on_alternar_visualizacao_casos)
	btn_repetir_dia.pressed.connect(_on_repetir_dia)
	btn_proximo_dia.pressed.connect(_on_proximo_dia)

	_preencher_relatorio()
	
	if has_node("/root/Global"):
		get_node("/root/Global").aplicar_alto_contraste_na_cena()

func _unhandled_input(event: InputEvent) -> void:
	if get_viewport().gui_get_focus_owner() == null:
		if (
			event.is_action_pressed("ui_focus_next")
			or event.is_action_pressed("ui_focus_prev")
			or event.is_action_pressed("ui_down")
			or event.is_action_pressed("ui_up")
			or event.is_action_pressed("ui_left")
			or event.is_action_pressed("ui_right")
		):
			if btn_proximo_dia.visible and not btn_proximo_dia.disabled:
				btn_proximo_dia.grab_focus()
			else:
				btn_repetir_dia.grab_focus()
			get_viewport().set_input_as_handled()

func _criar_estilo_foco() -> StyleBoxFlat:
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.set_border_width_all(3)
	foco.border_color = Color("#e36414")
	foco.set_corner_radius_all(8)
	return foco

func _aplicar_estilo_wireframe() -> void:
	var estilo_moldura := StyleBoxFlat.new()
	estilo_moldura.bg_color = Color("#f8fafc")
	estilo_moldura.set_border_width_all(2)
	estilo_moldura.border_color = Color("#1e293b")
	estilo_moldura.set_corner_radius_all(16)
	moldura_principal.add_theme_stylebox_override("panel", estilo_moldura)

	label_titulo.add_theme_color_override("font_color", Color("#164e63"))
	label_subtitulo.add_theme_color_override("font_color", Color("#64748b"))
	label_comparativo.add_theme_color_override("font_color", Color("#0f4c5c"))

	_estilizar_card_kpi(card_precisao, valor_precisao, Color("#15803d"))
	_estilizar_card_kpi(card_bloqueados, valor_bloqueados, Color("#15803d"))
	_estilizar_card_kpi(card_liberados, valor_liberados, Color("#b91c1c"))
	_estilizar_card_kpi(card_falsos, valor_falsos, Color("#d97706"))

	var estilo_esq := StyleBoxFlat.new()
	estilo_esq.bg_color = Color("#ffffff")
	estilo_esq.set_border_width_all(1)
	estilo_esq.border_color = Color("#94a3b8")
	estilo_esq.set_corner_radius_all(10)
	painel_esquerdo.add_theme_stylebox_override("panel", estilo_esq)
	titulo_coluna_esq.add_theme_color_override("font_color", Color("#b91c1c"))

	var estilo_dir := StyleBoxFlat.new()
	estilo_dir.bg_color = Color("#e0f2fe")
	estilo_dir.set_border_width_all(2)
	estilo_dir.border_color = Color("#164e63")
	estilo_dir.set_corner_radius_all(10)
	painel_debriefing.add_theme_stylebox_override("panel", estilo_dir)
	titulo_debriefing.add_theme_color_override("font_color", Color("#164e63"))
	label_debriefing.add_theme_color_override("font_color", Color("#334155"))

	_estilizar_botao_secundario(btn_rever_casos)
	_estilizar_botao_secundario(btn_repetir_dia)
	_estilizar_botao_primario(btn_proximo_dia)

func _aplicar_estilo_derrota_tempo() -> void:
	var estilo_moldura := StyleBoxFlat.new()
	estilo_moldura.bg_color = Color("#fffbeb")
	estilo_moldura.set_border_width_all(3)
	estilo_moldura.border_color = Color("#d97706")
	estilo_moldura.set_corner_radius_all(16)
	moldura_principal.add_theme_stylebox_override("panel", estilo_moldura)

	label_titulo.add_theme_color_override("font_color", Color("#b45309"))
	label_subtitulo.add_theme_color_override("font_color", Color("#92400e"))

	var estilo_dir := StyleBoxFlat.new()
	estilo_dir.bg_color = Color("#fef3c7")
	estilo_dir.set_border_width_all(2)
	estilo_dir.border_color = Color("#d97706")
	estilo_dir.set_corner_radius_all(10)
	painel_debriefing.add_theme_stylebox_override("panel", estilo_dir)
	titulo_debriefing.text = "EXPEDIENTE ENCERRADO POR TEMPO"
	titulo_debriefing.add_theme_color_override("font_color", Color("#b45309"))
	label_debriefing.add_theme_color_override("font_color", Color("#451a03"))

func _estilizar_card_kpi(painel: PanelContainer, label_valor: Label, cor: Color) -> void:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("#ffffff")
	estilo.set_border_width_all(2)
	estilo.border_color = cor
	estilo.set_corner_radius_all(8)
	estilo.content_margin_top = 12
	estilo.content_margin_bottom = 12
	painel.add_theme_stylebox_override("panel", estilo)
	label_valor.add_theme_color_override("font_color", cor)

	var vbox := painel.get_child(0)
	if vbox and vbox.get_child_count() > 1:
		var lbl_sub := vbox.get_child(1) as Label
		lbl_sub.add_theme_color_override("font_color", Color("#475569"))

func _estilizar_botao_secundario(btn: Button) -> void:
	btn.focus_mode = Control.FOCUS_ALL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#ffffff")
	normal.set_border_width_all(2)
	normal.border_color = Color("#334155")
	normal.set_corner_radius_all(8)

	var hover := normal.duplicate()
	hover.bg_color = Color("#e2e8f0")

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", _criar_estilo_foco())
	btn.add_theme_color_override("font_color", Color("#1e293b"))
	btn.add_theme_color_override("font_hover_color", Color("#0f172a"))
	btn.add_theme_color_override("font_focus_color", Color("#0f172a"))

	if btn.has_node("Conteudo/Texto"):
		btn.get_node("Conteudo/Texto").add_theme_color_override("font_color", Color("#1e293b"))
	if btn.has_node("Conteudo/Icone"):
		btn.get_node("Conteudo/Icone").modulate = Color("#1e293b")

func _estilizar_botao_primario(btn: Button, cor_normal: Color = Color("#0f4c5c"), cor_hover: Color = Color("#16697a")) -> void:
	btn.focus_mode = Control.FOCUS_ALL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := StyleBoxFlat.new()
	normal.bg_color = cor_normal
	normal.set_corner_radius_all(8)

	var hover := normal.duplicate()
	hover.bg_color = cor_hover

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", _criar_estilo_foco())
	btn.add_theme_color_override("font_color", Color("#ffffff"))
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_focus_color", Color("#ffffff"))

	if btn.has_node("Conteudo/Texto"):
		btn.get_node("Conteudo/Texto").add_theme_color_override("font_color", Color("#ffffff"))
	if btn.has_node("Conteudo/Icone"):
		btn.get_node("Conteudo/Icone").modulate = Color("#ffffff")

func _obter_consequencia_turno(g: Node, total: int, acertos: int) -> String:
	if g.seguranca_final <= 0:
		return "CONSEQUÊNCIA CRÍTICA (SEGURANÇA 0%): Ameaças graves passaram pela triagem e comprometeram os servidores da Aurora Logística. Seu acesso foi revogado — repita o dia para conter o incidente."
	if g.produtividade_final <= 0:
		return "CONSEQUÊNCIA CRÍTICA (PRODUTIVIDADE 0%): Mensagens legítimas em excesso foram bloqueadas ou retidas, paralisando as entregas da empresa. Repita o dia para reequilibrar a triagem."
	if g.motivo_fim == "tempo_esgotado":
		return "TEMPO ESGOTADO NA TRIAGEM: O expediente encerrou antes que você analisasse toda a fila de e-mails (%d analisados, %d acertos). Mensagens críticas ficaram sem resposta — repita o dia para concluir o turno no prazo." % [total, acertos]
	if acertos < MINIMO_ACERTOS_DIA:
		return "META MÍNIMA NÃO ATINGIDA (%d DE %d ACERTOS): É necessário acertar pelo menos %d casos para validar o expediente com segurança. Repita o dia para avançar." % [acertos, total, MINIMO_ACERTOS_DIA]

	var avisos: Array[String] = []
	if g.seguranca_final <= 40:
		avisos.append("Segurança em nível crítico (%d%%): a diretoria abriu auditoria preventiva sobre falhas na contenção de ameaças." % g.seguranca_final)
	if g.produtividade_final <= 40:
		avisos.append("Produtividade em nível crítico (%d%%): setores operacionais relataram atrasos por bloqueios indevidos." % g.produtividade_final)

	if not avisos.is_empty():
		return "ALERTA DE DESEMPENHO:\n" + "\n".join(avisos)
	return ""

func _turno_foi_aprovado(g: Node, acertos: int) -> bool:
	var zerou_barras: bool = (g.seguranca_final <= 0 or g.produtividade_final <= 0 or g.motivo_fim == "incidente_critico")
	var meta_atingida: bool = (acertos >= MINIMO_ACERTOS_DIA)
	return (g.motivo_fim == "concluido") and (not zerou_barras) and meta_atingida

func _preencher_relatorio() -> void:
	if not has_node("/root/Global"):
		return

	var g := get_node("/root/Global")
	var dia: int = g.dia_encerrado

	decisoes_turno_atual.clear()
	for item in g.historico_decisoes:
		if int(item.get("dia", 1)) == dia:
			decisoes_turno_atual.append(item)

	var total: int = decisoes_turno_atual.size()
	var acertos: int = 0
	var total_ameacas: int = 0
	var golpes_bloqueados: int = 0
	var golpes_liberados: int = 0
	var falsos_alarmes: int = 0

	for item in decisoes_turno_atual:
		var acertou: bool = bool(item.get("acertou", false))
		var tipo: String = str(item.get("tipo", ""))
		var escolha: String = str(item.get("escolha", ""))
		var eh_ameaca: bool = (tipo != "legitimo")

		if eh_ameaca:
			total_ameacas += 1

		if acertou:
			acertos += 1
			if eh_ameaca:
				golpes_bloqueados += 1
		else:
			if eh_ameaca and escolha == "LIBERAR":
				golpes_liberados += 1
			elif not eh_ameaca and escolha != "LIBERAR":
				falsos_alarmes += 1

	var precisao: int = int(round((float(acertos) / maxf(1.0, float(total))) * 100.0))

	valor_precisao.text = "%d%% (%d/%d)" % [precisao, acertos, total]
	if acertos < MINIMO_ACERTOS_DIA:
		_estilizar_card_kpi(card_precisao, valor_precisao, Color("#b91c1c"))

	valor_bloqueados.text = "%d de %d" % [golpes_bloqueados, total_ameacas]
	titulo_bloqueados.text = "Golpe bloqueado" if golpes_bloqueados == 1 else "Golpes bloqueados"

	valor_liberados.text = "%d" % golpes_liberados
	titulo_liberados.text = "Golpe liberado" if golpes_liberados == 1 else "Golpes liberados"

	valor_falsos.text = "%d" % falsos_alarmes
	titulo_falsos.text = "Falso alarme" if falsos_alarmes == 1 else "Falsos alarmes"

	var zerou_barras: bool = (g.seguranca_final <= 0 or g.produtividade_final <= 0 or g.motivo_fim == "incidente_critico")
	var perdeu_por_tempo: bool = (g.motivo_fim == "tempo_esgotado")
	var meta_nao_atingida: bool = (acertos < MINIMO_ACERTOS_DIA)
	var turno_aprovado: bool = _turno_foi_aprovado(g, acertos)
	var eh_final_jogo: bool = (dia >= g.total_dias_jogo and turno_aprovado)
	var texto_consequencia := _obter_consequencia_turno(g, total, acertos)

	if perdeu_por_tempo:
		_aplicar_estilo_derrota_tempo()
		label_subtitulo.text = "Tempo esgotado · %d de %d casos analisados (%d acertos) · Segurança: %d%% · Produtividade: %d%%" % [
			total, g.total_emails_dia if "total_emails_dia" in g else total, acertos, g.seguranca_final, g.produtividade_final
		]
	else:
		label_subtitulo.text = "Aurora Logística · %d itens analisados (%d acertos · mín. %d) · %d pts · Segurança: %d%% · Produtividade: %d%%" % [
			total, acertos, MINIMO_ACERTOS_DIA, g.pontos_finais, g.seguranca_final, g.produtividade_final
		]

	if eh_final_jogo:
		var patente := "ANALISTA EFETIVADO"
		if g.seguranca_final >= 85 and g.produtividade_final >= 85:
			patente = "ESPECIALISTA EM DEFESA CIBERNÉTICA"
		elif g.seguranca_final <= 40 or g.produtividade_final <= 40:
			patente = "ANALISTA EM OBSERVAÇÃO"

		label_titulo.text = "PLANTÃO CONCLUÍDO · %s" % patente
		label_comparativo.visible = true
		label_comparativo.text = _gerar_comparativo_evolucao(g.historico_decisoes)

		var corpo_final := "• Parabéns por concluir os 3 dias de triagem na Aurora Logística!\n\n• Nos casos ambíguos do Dia 3, o que pesou mais na sua decisão: segurança ou produtividade?\n\n• Qual hábito de verificação aprendido aqui você levará para sua rotina real?"
		if texto_consequencia != "":
			corpo_final = texto_consequencia + "\n\n" + corpo_final
		label_debriefing.text = corpo_final
		
		lbl_repetir_dia.text = "MENU INICIAL"
		icone_repetir_dia.visible = false
		btn_proximo_dia.visible = true
		btn_proximo_dia.disabled = false
		btn_proximo_dia.text = "REPETIR PLANTÃO ›"
	else:
		label_comparativo.visible = false
		if zerou_barras:
			label_titulo.text = "RELATÓRIO DO DIA %d · INCIDENTE CRÍTICO" % dia
		elif perdeu_por_tempo:
			label_titulo.text = "RELATÓRIO DO DIA %d · TEMPO ESGOTADO" % dia
		elif meta_nao_atingida:
			label_titulo.text = "RELATÓRIO DO DIA %d · REPROVADO (< %d ACERTOS)" % [dia, MINIMO_ACERTOS_DIA]
		else:
			label_titulo.text = "RELATÓRIO DO DIA %d · APROVADO" % dia

		var perguntas: String = PERGUNTAS_DEBRIEFING.get(dia, PERGUNTAS_DEBRIEFING[1])
		if perdeu_por_tempo:
			label_debriefing.text = texto_consequencia + "\n\nDICA PARA O PRÓXIMO TENTATIVA:\n• Inspecione rapidamente o domínio do remetente e os links antes de decidir.\n• Use o Manual do Dia na coluna direita para não perder tempo em dúvidas recorrentes."
		elif texto_consequencia != "":
			label_debriefing.text = texto_consequencia + "\n\n" + perguntas
		else:
			label_debriefing.text = perguntas

		lbl_repetir_dia.text = "REPETIR DIA %d" % dia
		icone_repetir_dia.visible = true

		if turno_aprovado and dia < g.total_dias_jogo:
			btn_proximo_dia.visible = true
			btn_proximo_dia.disabled = false
			btn_proximo_dia.text = "PRÓXIMO DIA  ›"
		else:
			btn_proximo_dia.visible = false
			btn_proximo_dia.disabled = true
			if perdeu_por_tempo:
				_estilizar_botao_primario(btn_repetir_dia, Color("#d97706"), Color("#b45309"))
			else:
				_estilizar_botao_primario(btn_repetir_dia)

	mostrando_todos_casos = false
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").tocar_relatorio(turno_aprovado)
	_atualizar_lista_esquerda()

func _on_alternar_visualizacao_casos() -> void:
	mostrando_todos_casos = not mostrando_todos_casos
	_atualizar_lista_esquerda()

func _atualizar_lista_esquerda() -> void:
	for filho in lista_historico.get_children():
		lista_historico.remove_child(filho)
		filho.queue_free()

	if mostrando_todos_casos:
		titulo_coluna_esq.text = "TODOS OS CASOS ANALISADOS (%d)" % decisoes_turno_atual.size()
		titulo_coluna_esq.add_theme_color_override("font_color", Color("#164e63"))
		lbl_rever_casos.text = "VER SINAIS PERDIDOS"
		_montar_todos_casos()
	else:
		titulo_coluna_esq.text = "SINAIS QUE PASSARAM DESPERCEBIDOS"
		titulo_coluna_esq.add_theme_color_override("font_color", Color("#b91c1c"))
		lbl_rever_casos.text = "REVER TODOS OS CASOS"
		_montar_sinais_despercebidos()

	if has_node("/root/Global") and get_node("/root/Global").alto_contraste:
		titulo_coluna_esq.add_theme_color_override("font_color", Color("#ffeb3b"))
		var scroll := lista_historico.get_parent()
		if scroll:
			get_node("/root/Global")._aplicar_recursivo(scroll)

func _montar_sinais_despercebidos() -> void:
	var encontrou_algum := false
	var alto_contraste: bool = has_node("/root/Global") and get_node("/root/Global").alto_contraste

	for i in range(decisoes_turno_atual.size()):
		var item := decisoes_turno_atual[i]
		var perdidos: Array = item.get("sinais_perdidos", [])
		
		for sinal_txt in perdidos:
			encontrou_algum = true
			_criar_card_sinal_perdido(i + 1, item.get("assunto", ""), str(sinal_txt))

	if not encontrou_algum:
		var lbl_vazio := Label.new()
		if decisoes_turno_atual.is_empty():
			lbl_vazio.text = "Nenhum e-mail chegou a ser concluído antes do encerramento do turno."
			lbl_vazio.add_theme_color_override("font_color", Color("#ffeb3b") if alto_contraste else Color("#b45309"))
		else:
			lbl_vazio.text = "Excelente! Nenhum sinal passou despercebido nos casos analisados."
			lbl_vazio.add_theme_color_override("font_color", Color("#00ff66") if alto_contraste else Color("#15803d"))
		lbl_vazio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lista_historico.add_child(lbl_vazio)

func _criar_card_sinal_perdido(num_item: int, assunto: String, texto_sinal: String) -> void:
	var painel := PanelContainer.new()
	painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var alto_contraste: bool = has_node("/root/Global") and get_node("/root/Global").alto_contraste

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("#000000") if alto_contraste else Color("#fef2f2")
	estilo.set_border_width_all(2 if alto_contraste else 1)
	estilo.border_color = Color("#ff4444") if alto_contraste else Color("#fca5a5")
	estilo.set_corner_radius_all(8)
	estilo.content_margin_left = 14
	estilo.content_margin_right = 14
	estilo.content_margin_top = 10
	estilo.content_margin_bottom = 10
	painel.add_theme_stylebox_override("panel", estilo)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	painel.add_child(vbox)

	var lbl_titulo := Label.new()
	lbl_titulo.text = "Item %d · %s" % [num_item, assunto]
	lbl_titulo.add_theme_color_override("font_color", Color("#ffeb3b") if alto_contraste else Color("#1e293b"))
	lbl_titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(lbl_titulo)

	var lbl_sinal := Label.new()
	lbl_sinal.text = "Sinal: %s" % texto_sinal
	lbl_sinal.add_theme_color_override("font_color", Color("#ffffff") if alto_contraste else Color("#475569"))
	lbl_sinal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(lbl_sinal)

	lista_historico.add_child(painel)

func _montar_todos_casos() -> void:
	var alto_contraste: bool = has_node("/root/Global") and get_node("/root/Global").alto_contraste

	for i in range(decisoes_turno_atual.size()):
		var item := decisoes_turno_atual[i]
		var acertou: bool = bool(item.get("acertou", false))

		var painel := PanelContainer.new()
		painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var estilo := StyleBoxFlat.new()
		if alto_contraste:
			estilo.bg_color = Color("#000000")
			estilo.set_border_width_all(2)
			estilo.border_color = Color("#00ff66") if acertou else Color("#ff4444")
		else:
			estilo.bg_color = Color("#f0fdf4") if acertou else Color("#fef2f2")
			estilo.set_border_width_all(1)
			estilo.border_color = Color("#86efac") if acertou else Color("#fca5a5")
		estilo.set_corner_radius_all(8)
		estilo.content_margin_left = 14
		estilo.content_margin_right = 14
		estilo.content_margin_top = 10
		estilo.content_margin_bottom = 10
		painel.add_theme_stylebox_override("panel", estilo)

		var lbl := Label.new()
		var status := "ACERTO" if acertou else "ERRO"
		lbl.text = "%s · Item %d: %s\nSua decisão: %s | Ideal: %s\n%s" % [
			status,
			i + 1,
			item.get("assunto", ""),
			item.get("escolha", ""),
			item.get("correta", ""),
			item.get("explicacao", "")
		]
		lbl.add_theme_color_override("font_color", Color("#ffffff") if alto_contraste else Color("#1e293b"))
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		painel.add_child(lbl)

		lista_historico.add_child(painel)

func _gerar_comparativo_evolucao(todas_decisoes: Array[Dictionary]) -> String:
	var d1_total := 0
	var d1_acertos := 0
	var d3_total := 0
	var d3_acertos := 0

	for item in todas_decisoes:
		var d := int(item.get("dia", 1))
		if d == 1:
			d1_total += 1
			if item.get("acertou", false):
				d1_acertos += 1
		elif d == 3:
			d3_total += 1
			if item.get("acertou", false):
				d3_acertos += 1

	var p1 := int(round((float(d1_acertos) / maxf(1.0, float(d1_total))) * 100.0))
	var p3 := int(round((float(d3_acertos) / maxf(1.0, float(d3_total))) * 100.0))
	var diff := p3 - p1
	var sinal := "+" if diff >= 0 else ""

	return "EVOLUÇÃO (DIA 1 -> DIA 3): Precisão Dia 1: %d%% (%d/%d)  →  Precisão Dia 3: %d%% (%d/%d)  [%s%d%%]" % [
		p1, d1_acertos, d1_total, p3, d3_acertos, d3_total, sinal, diff
	]

func _contar_acertos_dia(g: Node, dia: int) -> int:
	var acertos := 0
	for item in g.historico_decisoes:
		if int(item.get("dia", 1)) == dia and bool(item.get("acertou", false)):
			acertos += 1
	return acertos

func _on_repetir_dia() -> void:
	if not has_node("/root/Global"):
		return
	var g := get_node("/root/Global")
	var acertos_dia := _contar_acertos_dia(g, g.dia_encerrado)
	if g.dia_encerrado >= g.total_dias_jogo and _turno_foi_aprovado(g, acertos_dia):
		g.resetar_partida(1)
		get_tree().change_scene_to_file("res://scenes/menu_inicial.tscn")
		return

	var filtradas: Array[Dictionary] = []
	for item in g.historico_decisoes:
		if int(item.get("dia", 1)) != g.dia_encerrado:
			filtradas.append(item)
	g.historico_decisoes = filtradas

	g.restaurar_inicio_dia()
	g.dia_para_iniciar = g.dia_encerrado
	get_tree().change_scene_to_file("res://scenes/tela_jogo.tscn")

func _on_proximo_dia() -> void:
	if has_node("/root/Global"):
		var g := get_node("/root/Global")
		var acertos_dia := _contar_acertos_dia(g, g.dia_encerrado)
		if g.dia_encerrado < g.total_dias_jogo and _turno_foi_aprovado(g, acertos_dia):
			g.dia_para_iniciar = g.dia_encerrado + 1
		else:
			g.resetar_partida(1)
	get_tree().change_scene_to_file("res://scenes/tela_jogo.tscn")
