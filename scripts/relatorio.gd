extends Control

@onready var label_titulo: Label = $MarginContainer/VBoxContainer/LabelTitulo
@onready var label_resumo: Label = $MarginContainer/VBoxContainer/LabelResumo
@onready var label_comparativo: Label = $MarginContainer/VBoxContainer/LabelComparativo
@onready var label_debriefing: Label = $MarginContainer/VBoxContainer/PainelDebriefing/LabelDebriefing
@onready var lista_historico: VBoxContainer = $MarginContainer/VBoxContainer/ScrollHistorico/ListaHistorico

@onready var btn_repetir_dia: Button = $MarginContainer/VBoxContainer/BotoesRodape/BtnRepetirDia
@onready var btn_proximo_dia: Button = $MarginContainer/VBoxContainer/BotoesRodape/BtnProximoDia
@onready var btn_menu_inicial: Button = $MarginContainer/VBoxContainer/BotoesRodape/BtnMenuInicial

const PERGUNTAS_DEBRIEFING: Dictionary = {
	1: "PARA REFLETIR (DIA 1):\n• Quais pistas visuais (domínio, link ou extensão de anexo) ajudaram você a identificar os golpes?\n• Por que a pressa ou o tom de urgência dificultam a verificação?",
	2: "PARA REFLETIR (DIA 2):\n• Quando um pedido financeiro parece vir de alguém interno, por que confirmar por outro canal evita prejuízos?\n• Como diferenciar domínios oficiais (.gov.br) de imitações?",
	3: "PARA REFLETIR (DIA 3):\n• Nos casos ambíguos, como equilibrar a segurança da empresa sem travar a produtividade da equipe?\n• Que hábito de verificação você vai levar para o seu dia a dia?"
}

func _ready() -> void:
	lista_historico.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	btn_repetir_dia.pressed.connect(_on_repetir_dia)
	btn_proximo_dia.pressed.connect(_on_proximo_dia)
	btn_menu_inicial.pressed.connect(func():
		if has_node("/root/Global"):
			get_node("/root/Global").resetar_partida(1)
		get_tree().change_scene_to_file("res://scenes/menu_inicial.tscn")
	)

	_preencher_relatorio()

func _preencher_relatorio() -> void:
	if not has_node("/root/Global"):
		return

	var g := get_node("/root/Global")
	var dia: int = g.dia_encerrado
	var eh_final_jogo: bool = (dia >= g.total_dias_jogo and g.motivo_fim == "concluido")

	var decisoes_turno: Array[Dictionary] = []
	for item in g.historico_decisoes:
		if int(item.get("dia", 1)) == dia:
			decisoes_turno.append(item)

	var total: int = decisoes_turno.size()
	var acertos: int = 0
	var golpes_bloqueados: int = 0
	var golpes_liberados: int = 0
	var falsos_alarmes: int = 0

	for item in decisoes_turno:
		var acertou: bool = bool(item.get("acertou", false))
		var tipo: String = str(item.get("tipo", ""))
		var escolha: String = str(item.get("escolha", ""))
		var eh_ameaca: bool = (tipo != "legitimo")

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

	if eh_final_jogo:
		var patente := "ANALISTA DE TRIAGEM EFETIVADO"
		if g.seguranca_final >= 85 and g.produtividade_final >= 85:
			patente = "ESPECIALISTA EM DEFESA CIBERNÉTICA (DESEMPENHO EXEMPLAR)"
		elif g.seguranca_final < 50 or g.produtividade_final < 50:
			patente = "ANALISTA EM OBSERVAÇÃO (REFORÇO RECOMENDADO)"

		label_titulo.text = "PLANTÃO DE 3 DIAS CONCLUÍDO · %s" % patente
		label_resumo.text = "Dia 3: %d%% (%d/%d)  |  Segurança Final: %d%%  |  Produtividade Final: %d%%  |  Pontuação Total: %d pts" % [
			precisao, acertos, total, g.seguranca_final, g.produtividade_final, g.pontos_finais
		]
		label_comparativo.visible = true
		label_comparativo.text = _gerar_comparativo_evolucao(g.historico_decisoes)
		label_debriefing.text = "ENCERRAMENTO DA MENTORA & REFLEXÃO FINAL:\nParabéns por concluir os 3 dias de triagem na Aurora Logística! Você enfrentou phishing, anexos maliciosos, engenharia social e casos ambíguos.\n• Nos casos ambíguos do Dia 3, o que pesou mais na sua decisão: segurança ou produtividade?\n• Qual hábito de verificação aprendido aqui você levará para sua rotina real?"
		
		btn_repetir_dia.visible = false
		btn_proximo_dia.text = "Iniciar Novo Plantão (Dia 1)"
	else:
		btn_repetir_dia.visible = true
		label_comparativo.visible = false
		match g.motivo_fim:
			"incidente_critico":
				label_titulo.text = "TURNO DO DIA %d ENCERRADO · INCIDENTE CRÍTICO" % dia
			"tempo_esgotado":
				label_titulo.text = "TURNO DO DIA %d ENCERRADO · TEMPO ESGOTADO" % dia
			_:
				label_titulo.text = "RELATÓRIO DE ENCERRAMENTO · DIA %d DE %d" % [dia, g.total_dias_jogo]

		label_resumo.text = "Precisão: %d%% (%d/%d)  |  Golpes Bloqueados: %d  |  Golpes Liberados: %d  |  Falsos Alarmes: %d  |  Pontos: %d" % [
			precisao, acertos, total, golpes_bloqueados, golpes_liberados, falsos_alarmes, g.pontos_finais
		]
		label_debriefing.text = PERGUNTAS_DEBRIEFING.get(dia, PERGUNTAS_DEBRIEFING)
		btn_proximo_dia.text = "Próximo Dia (Dia %d)" % (dia + 1)

	_montar_lista_revisao(decisoes_turno)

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

func _montar_lista_revisao(decisoes: Array[Dictionary]) -> void:
	for filho in lista_historico.get_children():
		filho.queue_free()

	for item in decisoes:
		var acertou: bool = bool(item.get("acertou", false))

		var painel := PanelContainer.new()
		painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 12)
		margin.add_theme_constant_override("margin_right", 12)
		margin.add_theme_constant_override("margin_top", 8)
		margin.add_theme_constant_override("margin_bottom", 8)
		painel.add_child(margin)

		var lbl := Label.new()
		var status := "✅ ACERTO" if acertou else "❌ ERRO"
		var texto := "%s · %s\nSua decisão: %s | Ideal: %s\nExplicação: %s" % [
			status,
			item.get("assunto", ""),
			item.get("escolha", ""),
			item.get("correta", ""),
			item.get("explicacao", "")
		]

		if not acertou:
			var perdidos: Array = item.get("sinais_perdidos", [])
			if not perdidos.is_empty():
				texto += "\n🔎 Sinais que passaram despercebidos:\n  • " + "\n  • ".join(perdidos)
			texto += "\nDetalhes do e-mail: De: %s | Link: %s | Anexo: %s" % [
				item.get("remetente", ""),
				item.get("link", ""),
				item.get("anexo", "")
			]

		lbl.text = texto
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		margin.add_child(lbl)
		lista_historico.add_child(painel)

func _on_repetir_dia() -> void:
	if has_node("/root/Global"):
		var g := get_node("/root/Global")
		var filtradas: Array[Dictionary] = []
		for item in g.historico_decisoes:
			if int(item.get("dia", 1)) != g.dia_encerrado:
				filtradas.append(item)
		g.historico_decisoes = filtradas
		g.dia_para_iniciar = g.dia_encerrado
	get_tree().change_scene_to_file("res://scenes/tela_jogo.tscn")

func _on_proximo_dia() -> void:
	if has_node("/root/Global"):
		var g := get_node("/root/Global")
		if g.dia_encerrado < g.total_dias_jogo and g.motivo_fim == "concluido":
			g.dia_para_iniciar = g.dia_encerrado + 1
		else:
			g.resetar_partida(1)
	get_tree().change_scene_to_file("res://scenes/tela_jogo.tscn")
