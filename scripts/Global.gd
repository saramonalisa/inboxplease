extends Node

# Configurações de Acessibilidade
var alto_contraste: bool = false
var modo_sem_tempo: bool = false

# Resultados da Partida para o Relatório Final
var pontos_finais: int = 0
var seguranca_final: int = 80
var produtividade_final: int = 80
var motivo_fim: String = "concluido" # "concluido", "tempo_esgotado" ou "incidente_critico"
var historico_decisoes: Array[Dictionary] = []
var historico_inspecoes: Array[Dictionary] = []

func salvar_resultado(pontos: int, seg: int, prod: int, motivo: String, decisoes: Array[Dictionary], inspecoes: Array[Dictionary]) -> void:
	pontos_finais = pontos
	seguranca_final = seg
	produtividade_final = prod
	motivo_fim = motivo
	historico_decisoes = decisoes.duplicate(true)
	historico_inspecoes = inspecoes.duplicate(true)

func limpar() -> void:
	pontos_finais = 0
	seguranca_final = 80
	produtividade_final = 80
	motivo_fim = "concluido"
	historico_decisoes.clear()
	historico_inspecoes.clear()
