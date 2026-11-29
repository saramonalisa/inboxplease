extends Control

@onready var label_dia: Label = $LayoutPrincipal/BarraSuperior/MarginContainer/HBoxContainer/LabelDia
@onready var label_itens: Label = $LayoutPrincipal/BarraSuperior/MarginContainer/HBoxContainer/LabelItems

@onready var lista_emails: VBoxContainer = $LayoutPrincipal/CorpoColunas/ColunaEsquerda/MarginContainer/VBoxContainer/ScrollFila/ListaEmails

@onready var btn_remetente: Button = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/HBoxContainer/BtnRemetente
@onready var label_assunto: Label = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/LabelAssunto
@onready var texto_corpo: RichTextLabel = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/TextoCorpo
@onready var btn_link: Button = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/BtnLink
@onready var btn_anexo: Button = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/BtnAnexo

@onready var resultado_lupa: Label = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/CaixaLupa/MarginContainer/VBoxLupa/ResultadoLupa
@onready var contador_sinais: Label = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/CaixaLupa/MarginContainer/VBoxLupa/ContadorSinais

var emails_do_dia: Array = []
var indice_atual: int = 0
var email_atual: Dictionary = {}

var inspecionados: Dictionary = {"remetente": false, "link": false, "anexo": false}
var sinais_encontrados: int = 0
var total_sinais: int = 0
var historico_inspecoes: Array[Dictionary] = []

func _ready() -> void:
	btn_remetente.pressed.connect(func(): _inspecionar("remetente"))
	btn_link.pressed.connect(func(): _inspecionar("link"))
	btn_anexo.pressed.connect(func(): _inspecionar("anexo"))
	
	_carregar_banco_emails("dia_1")

func _carregar_banco_emails(chave_dia: String) -> void:
	var arquivo := FileAccess.open("res://data/emails.json", FileAccess.READ)
	if arquivo == null:
		push_error("Não foi possível abrir res://data/emails.json")
		return
	
	var dados = JSON.parse_string(arquivo.get_as_text())
	if typeof(dados) == TYPE_DICTIONARY and dados.has(chave_dia):
		emails_do_dia = dados[chave_dia]
		_montar_fila_lateral()
		if emails_do_dia.size() > 0:
			_selecionar_email(0)

func _montar_fila_lateral() -> void:
	for filho in lista_emails.get_children():
		filho.queue_free()
	
	for i in range(emails_do_dia.size()):
		var item: Dictionary = emails_do_dia[i]
		var btn := Button.new()
		btn.text = "#%d · %s" % [i + 1, item["assunto"]]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.custom_minimum_size = Vector2(0, 40)
		btn.pressed.connect(func(): _selecionar_email(i))
		lista_emails.add_child(btn)

func _selecionar_email(indice: int) -> void:
	indice_atual = indice
	email_atual = emails_do_dia[indice]
	inspecionados = {"remetente": false, "link": false, "anexo": false}
	sinais_encontrados = 0
	
	label_itens.text = "Itens: %d/%d" % [indice + 1, emails_do_dia.size()]
	total_sinais = int(email_atual["sinal_remetente"]) + int(email_atual["sinal_link"]) + int(email_atual["sinal_anexo"])
	
	btn_remetente.text = email_atual["remetente"]
	label_assunto.text = "Assunto: " + email_atual["assunto"]
	texto_corpo.text = email_atual["corpo"]
	btn_link.text = "Link: " + email_atual["link"]
	btn_anexo.text = "Anexo: " + email_atual["anexo"]
	
	resultado_lupa.text = "Clique no remetente, link ou anexo para inspecionar."
	contador_sinais.text = "Sinais encontrados: 0 de %d" % total_sinais

func _inspecionar(campo: String) -> void:
	resultado_lupa.text = email_atual["lupa_" + campo]

	if not inspecionados[campo]:
		inspecionados[campo] = true

		historico_inspecoes.append({
			"email_id": email_atual.get("id", indice_atual + 1),
			"assunto": email_atual["assunto"],
			"campo": campo,
			"tinha_sinal": email_atual["sinal_" + campo]
		})

		if email_atual["sinal_" + campo]:
			sinais_encontrados += 1
			contador_sinais.text = "Sinais encontrados: %d de %d" % [sinais_encontrados, total_sinais]
