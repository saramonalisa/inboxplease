extends Control

@onready var btn_remetente: Button = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/HBoxContainer/BtnRemetente
@onready var label_assunto: Label = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/LabelAssunto
@onready var texto_corpo: RichTextLabel = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/TextoCorpo
@onready var btn_link: Button = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/BtnLink
@onready var btn_anexo: Button = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/BtnAnexo

@onready var resultado_lupa: Label = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/CaixaLupa/MarginContainer/VBoxLupa/ResultadoLupa
@onready var contador_sinais: Label = $LayoutPrincipal/CorpoColunas/ColunaCentral/MarginContainer/VBoxContainer/CaixaLupa/MarginContainer/VBoxLupa/ContadorSinais

var email_atual: Dictionary = {
	"remetente": "suporte@aurora-l0gistica.co",
	"lupa_remetente": "ALERTA: Domínio suspeito ('l0gistica' com zero e '.co' no lugar de '.com.br').",
	"sinal_remetente": true,
	
	"assunto": "URGENTE - confirme sua senha hoje!",
	"corpo": "Prezado colaborador,\n\nDetectamos um acesso não autorizado na sua conta corporativa. Clique no link abaixo em até 30 minutos para validar sua senha ou seu acesso será bloqueado.",
	
	"link": "https://bit.ly",
	"lupa_link": "ALERTA: Link encurtado (bit.ly) oculta o destino real e leva para fora da rede da empresa.",
	"sinal_link": true,
	
	"anexo": "nenhum",
	"lupa_anexo": "Nenhum arquivo anexado neste e-mail.",
	"sinal_anexo": false
}

var inspecionados: Dictionary = {"remetente": false, "link": false, "anexo": false}
var sinais_encontrados: int = 0
var total_sinais: int = 0
var historico_inspecoes: Array[Dictionary] = []

func _ready() -> void:
	btn_remetente.pressed.connect(func(): _inspecionar("remetente"))
	btn_link.pressed.connect(func(): _inspecionar("link"))
	btn_anexo.pressed.connect(func(): _inspecionar("anexo"))
	
	_carregar_email(email_atual)

func _carregar_email(dados: Dictionary) -> void:
	email_atual = dados
	inspecionados = {"remetente": false, "link": false, "anexo": false}
	sinais_encontrados = 0
	
	total_sinais = int(dados["sinal_remetente"]) + int(dados["sinal_link"]) + int(dados["sinal_anexo"])
	
	btn_remetente.text = "De: " + dados["remetente"]
	label_assunto.text = "Assunto: " + dados["assunto"]
	texto_corpo.text = dados["corpo"]
	btn_link.text = "Link: " + dados["link"]
	btn_anexo.text = "Anexo: " + dados["anexo"]
	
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
