extends Node

const SONS := {
	"musica_fundo": "res://assets/audio/musica_fundo.ogg",
	"novo_dia": "res://assets/audio/novo_dia.ogg",
	"relatorio_positivo": "res://assets/audio/relatorio_positivo.ogg",
	"relatorio_negativo": "res://assets/audio/relatorio_negativo.ogg",
	"nova_mensagem": "res://assets/audio/nova_mensagem.ogg",
	"botao_selecao": "res://assets/audio/botao_selecao.ogg",
	"botao_troca": "res://assets/audio/botao_troca.ogg",
	"acerto": "res://assets/audio/acerto.ogg",
	"erro": "res://assets/audio/erro.ogg",
	"contagem_regressiva": "res://assets/audio/contagem_regressiva.ogg"
}

var musica_ativa: bool = true
var sfx_ativo: bool = true
var volume_musica_db: float = -30.0
var volume_sfx_db: float = -22.0

var _player_musica: AudioStreamPlayer
var _player_contagem: AudioStreamPlayer
var _pool_sfx: Array[AudioStreamPlayer] = []
var _streams_carregados: Dictionary = {}
var _ultimo_tick_troca_ms: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_configurar_limiter_master()

	_player_musica = AudioStreamPlayer.new()
	_player_musica.bus = "Master"
	_player_musica.volume_db = volume_musica_db
	add_child(_player_musica)

	_player_contagem = AudioStreamPlayer.new()
	_player_contagem.bus = "Master"
	_player_contagem.volume_db = volume_sfx_db - 4.0
	add_child(_player_contagem)

	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		p.volume_db = volume_sfx_db
		add_child(p)
		_pool_sfx.append(p)

	for chave in SONS.keys():
		var caminho: String = SONS[chave]
		if ResourceLoader.exists(caminho):
			_streams_carregados[chave] = load(caminho)

	get_tree().node_added.connect(_ao_adicionar_no)

func _configurar_limiter_master() -> void:
	var bus_idx := AudioServer.get_bus_index("Master")
	if bus_idx == -1:
		return
	for i in range(AudioServer.get_bus_effect_count(bus_idx)):
		if AudioServer.get_bus_effect(bus_idx, i) is AudioEffectLimiter:
			return
	var limiter := AudioEffectLimiter.new()
	limiter.ceiling_db = -1.0
	limiter.threshold_db = -3.0
	AudioServer.add_bus_effect(bus_idx, limiter)

func _ao_adicionar_no(no: Node) -> void:
	if no is BaseButton:
		var btn := no as BaseButton
		if not btn.pressed.is_connected(_on_botao_pressionado):
			btn.pressed.connect(_on_botao_pressionado)
		if not btn.focus_entered.is_connected(_on_botao_focado):
			btn.focus_entered.connect(_on_botao_focado)
		if not btn.mouse_entered.is_connected(_on_botao_focado):
			btn.mouse_entered.connect(_on_botao_focado)

func _on_botao_pressionado() -> void:
	tocar_selecao_botao()

func _on_botao_focado() -> void:
	var agora := Time.get_ticks_msec()
	if agora - _ultimo_tick_troca_ms < 45:
		return
	_ultimo_tick_troca_ms = agora
	tocar_troca_botao()

func definir_musica_ativa(ativa: bool) -> void:
	musica_ativa = ativa
	if _player_musica:
		_player_musica.stream_paused = not musica_ativa
		if musica_ativa and not _player_musica.playing:
			iniciar_musica()

func definir_sfx_ativo(ativo: bool) -> void:
	sfx_ativo = ativo
	if not sfx_ativo:
		for p in _pool_sfx:
			p.stop()
		parar_contagem_regressiva()

func alternar_musica() -> bool:
	definir_musica_ativa(not musica_ativa)
	return musica_ativa

func alternar_sfx() -> bool:
	definir_sfx_ativo(not sfx_ativo)
	return sfx_ativo

func iniciar_musica() -> void:
	if not _streams_carregados.has("musica_fundo"):
		return
	var stream: AudioStream = _streams_carregados["musica_fundo"]
	if _player_musica.stream != stream:
		_player_musica.stream = stream
	_player_musica.volume_db = volume_musica_db
	if not _player_musica.playing:
		_player_musica.play()
	_player_musica.stream_paused = not musica_ativa

func parar_musica() -> void:
	_player_musica.stop()

func tocar_sfx(chave: String, pitch_min: float = 1.0, pitch_max: float = 1.0, ajuste_db: float = 0.0) -> void:
	if not sfx_ativo or not _streams_carregados.has(chave):
		return

	var player := _obter_player_livre()
	player.stream = _streams_carregados[chave]
	player.volume_db = volume_sfx_db + ajuste_db
	player.pitch_scale = randf_range(pitch_min, pitch_max) if pitch_min != pitch_max else pitch_min
	player.play()

func _obter_player_livre() -> AudioStreamPlayer:
	for p in _pool_sfx:
		if not p.playing:
			return p
	return _pool_sfx[0]

func tocar_novo_dia() -> void:
	tocar_sfx("novo_dia", 1.0, 1.0, 0.0)

func tocar_relatorio(positivo: bool) -> void:
	tocar_sfx("relatorio_positivo" if positivo else "relatorio_negativo", 1.0, 1.0, 0.0)

func tocar_nova_mensagem() -> void:
	tocar_sfx("nova_mensagem", 0.98, 1.04, -2.0)

func tocar_selecao_botao() -> void:
	tocar_sfx("botao_selecao", 0.96, 1.04, -4.0)

func tocar_troca_botao() -> void:
	tocar_sfx("botao_troca", 0.97, 1.03, -10.0)

func tocar_acerto() -> void:
	tocar_sfx("acerto", 1.0, 1.0, -1.0)

func tocar_erro() -> void:
	tocar_sfx("erro", 0.88, 1.0, -6.0)

func tocar_contagem_regressiva(_segundos_restantes: int = 15) -> void:
	if not sfx_ativo or not _streams_carregados.has("contagem_regressiva"):
		return
	if _player_contagem.playing:
		return
	_player_contagem.stream = _streams_carregados["contagem_regressiva"]
	_player_contagem.volume_db = volume_sfx_db - 4.0
	_player_contagem.play()

func parar_contagem_regressiva() -> void:
	if _player_contagem and _player_contagem.playing:
		_player_contagem.stop()
