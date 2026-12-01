extends Control

@onready var label_titulo: Label = $MarginContainer/VBoxContainer/LabelTitulo
@onready var label_resumo: Label = $MarginContainer/VBoxContainer/LabelResumo
@onready var label_diagnostico: Label = $MarginContainer/VBoxContainer/LabelDiagnostico
@onready var lista_historico: VBoxContainer = $MarginContainer/VBoxContainer/ScrollHistorico/ListaHistorico
@onready var btn_jogar_novamente: Button = $MarginContainer/VBoxContainer/BotoesRodape/BtnJogarNovamente
@onready var btn_menu_inicial: Button = $MarginContainer/VBoxContainer/BotoesRodape/BtnMenuInicial

const NOMES_CATEGORIAS: Dictionary = {
	"phishing_link": "Phishing e Links Suspeitos",
	"anexo_malicioso": "Anexos Maliciosos (.exe / .xlsm)",
	"engenharia_social": "Engenharia Social e Urgência",
	"legitimo": "E-mails Legítimos"
}

func _ready() -> void:
	lista_historico.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	btn_jogar_novamente.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/tela_jogo.tscn")
	)
	btn_menu_inicial.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/menu_inicial.tscn")
	)

	_preencher_relatorio()

func _preencher_relatorio() -> void:
	if not has_node("/root/Global"):
		return

	var g := get_node("/root/Global")

	match g.motivo_fim:
		"incidente_critico":
			label_titulo.text = "EXPEDIENTE ENCERRADO · INCIDENTE CRÍTICO"
		"tempo_esgotado":
			label_titulo.text = "EXPEDIENTE ENCERRADO · TEMPO ESGOTADO"
		_:
			label_titulo.text = "PLANTÃO CONCLUÍDO · RELATÓRIO DE DESEMPENHO"

	var total: int = g.historico_decisoes.size()
	var acertos: int = 0
	var erros_por_tipo: Dictionary = {}

	for item in g.historico_decisoes:
		if bool(item.get("acertou", false)):
			acertos += 1
		else:
			var tipo: String = item.get("tipo", "geral")
			erros_por_tipo[tipo] = erros_por_tipo.get(tipo, 0) + 1

	var taxa: int = int(round((float(acertos) / maxf(1.0, float(total))) * 100.0))

	label_resumo.text = "Pontuação Final: %d pts  |  Acertos: %d/%d (%d%%)  |  Segurança: %d%%  |  Produtividade: %d%%" % [
		g.pontos_finais, acertos, total, taxa, g.seguranca_final, g.produtividade_final
	]

	if erros_por_tipo.is_empty():
		label_diagnostico.text = "Diagnóstico Educativo: Excelente! Você não caiu em nenhuma armadilha e manteve a operação segura."
	else:
		var pontos_melhorar: Array[String] = []
		for tipo in erros_por_tipo.keys():
			pontos_melhorar.append("%s (%d erro(s))" % [NOMES_CATEGORIAS.get(tipo, tipo), erros_por_tipo[tipo]])
		label_diagnostico.text = "Pontos de Atenção para Treinar: " + ", ".join(pontos_melhorar) + "."

	_montar_lista_revisao(g.historico_decisoes)

func _montar_lista_revisao(decisoes: Array[Dictionary]) -> void:
	for filho in lista_historico.get_children():
		filho.queue_free()

	for item in decisoes:
		var painel := PanelContainer.new()
		painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 12)
		margin.add_theme_constant_override("margin_right", 12)
		margin.add_theme_constant_override("margin_top", 8)
		margin.add_theme_constant_override("margin_bottom", 8)
		painel.add_child(margin)

		var lbl := Label.new()
		var status := "✅ ACERTO" if item.get("acertou", false) else "❌ ERRO"
		lbl.text = "[Dia %d] %s · %s\nSua decisão: %s | Ideal: %s\nPor quê: %s" % [
			item.get("dia", 1),
			status,
			item.get("assunto", ""),
			item.get("escolha", ""),
			item.get("correta", ""),
			item.get("explicacao", "")
		]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		margin.add_child(lbl)
		lista_historico.add_child(painel)
