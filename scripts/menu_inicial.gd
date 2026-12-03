extends Control

@onready var btn_jogar: Button = $Centro/ColunaPrincipal/BotoesContainer/BtnJogar
@onready var btn_como_jogar: Button = $Centro/ColunaPrincipal/BotoesContainer/BtnComoJogar
@onready var btn_acessibilidade: Button = $Centro/ColunaPrincipal/BotoesContainer/BtnAcessibilidade
@onready var btn_sair: Button = $Centro/ColunaPrincipal/BotoesContainer/BtnSair
@onready var btn_github: Button = $MarginContainer2/HBoxContainer/BtnGithub

@onready var painel_como_jogar: PanelContainer = $PainelComoJogar
@onready var btn_fechar_como_jogar: Button = $PainelComoJogar/Margem/Conteudo/BtnFecharComoJogar

func _ready() -> void:
	painel_como_jogar.visible = false
	
	btn_jogar.pressed.connect(_on_jogar_pressed)
	btn_como_jogar.pressed.connect(_on_como_jogar_pressed)
	btn_acessibilidade.pressed.connect(_on_acessibilidade_pressed)
	btn_sair.pressed.connect(_on_sair_pressed)
	btn_fechar_como_jogar.pressed.connect(_on_fechar_como_jogar_pressed)
	btn_github.pressed.connect(func():
		OS.shell_open("https://github.com/saramonalisa/inboxplease/")
	)
	
	btn_jogar.grab_focus()

func _on_jogar_pressed() -> void:
	print("Iniciando Dia 1...")
	get_tree().change_scene_to_file("res://scenes/tela_jogo.tscn")

func _on_como_jogar_pressed() -> void:
	painel_como_jogar.visible = true
	btn_fechar_como_jogar.grab_focus()

func _on_fechar_como_jogar_pressed() -> void:
	painel_como_jogar.visible = false
	btn_como_jogar.grab_focus()

func _on_acessibilidade_pressed() -> void:
	print("Abrindo opções de acessibilidade...")

func _on_sair_pressed() -> void:
	get_tree().quit()
