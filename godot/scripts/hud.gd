extends CanvasLayer
## Interface da cena de busca. Mostra o que recebe e avisa a cena por sinais.
## Roda com process_mode = Always, para os botões funcionarem com o jogo pausado.

signal dica_pedida
signal pausa_pedida
signal caderno_pedido
signal zoom_pedido

const Dados := preload("res://scripts/dados.gd")
const ObjetoEscondido := preload("res://scripts/objeto_escondido.gd")
const Caderno := preload("res://scripts/caderno.gd")
const TAMANHO_MINIATURA: Vector2 = Vector2(104.0, 60.0)

var _miniaturas: Dictionary = {}

@onready var _area: Control = $Area
@onready var _tempo: Label = %Tempo
@onready var _pontos: Label = %Pontos
@onready var _botao_pausa: Button = %BotaoPausa
@onready var _botao_dica: Button = %BotaoDica
@onready var _botao_caderno: Button = %BotaoCaderno
@onready var _botao_zoom: Button = %BotaoZoom
@onready var _caderno: Caderno = %Caderno
@onready var _lista: HBoxContainer = %Lista
@onready var _aviso: ColorRect = %Aviso
@onready var _aviso_titulo: Label = %AvisoTitulo
@onready var _aviso_imagem: TextureRect = %AvisoImagem
@onready var _aviso_texto: Label = %AvisoTexto
@onready var _aviso_botoes: HBoxContainer = %AvisoBotoes
@onready var _pausa: ColorRect = %Pausa
@onready var _relaxado: CheckButton = %ModoRelaxado
@onready var _volume_musica: HSlider = %VolumeMusica
@onready var _volume_efeitos: HSlider = %VolumeEfeitos
@onready var _pausa_continuar: Button = %PausaContinuar
@onready var _pausa_menu: Button = %PausaMenu


func _ready() -> void:
	(%PausaTitulo as Label).text = Dados.texto("pausa")
	(%RotuloMusica as Label).text = Dados.texto("musica")
	(%RotuloEfeitos as Label).text = Dados.texto("efeitos")
	_relaxado.text = Dados.texto("modo_relaxado")
	_pausa_continuar.text = Dados.texto("continuar")
	_pausa_menu.text = Dados.texto("voltar_menu")
	_botao_dica.pressed.connect(dica_pedida.emit)
	_botao_pausa.pressed.connect(pausa_pedida.emit)
	_botao_caderno.text = Dados.texto("caderno")
	_botao_caderno.pressed.connect(caderno_pedido.emit)
	_botao_zoom.pressed.connect(zoom_pedido.emit)
	mostrar_zoom(false)
	_relaxado.toggled.connect(GameManager.definir_modo_relaxado)
	_volume_musica.value_changed.connect(GameManager.definir_volume_musica)
	_volume_efeitos.value_changed.connect(GameManager.definir_volume_efeitos)
	_pausa_continuar.pressed.connect(_fechar_pausa)
	_pausa_menu.pressed.connect(_sair_para_menu)
	get_viewport().size_changed.connect(_respeitar_area_segura)
	_respeitar_area_segura()


# --- Dados da partida ---

func mostrar_tempo(segundos: int) -> void:
	@warning_ignore("integer_division")
	_tempo.text = "%d:%02d" % [segundos / 60, segundos % 60]


func mostrar_pontos(total: int) -> void:
	_pontos.text = Dados.texto("pontos", {"valor": total})


func mostrar_recarga_dica(segundos: int) -> void:
	_botao_dica.disabled = segundos > 0
	_botao_dica.text = Dados.texto("dica")
	if segundos > 0:
		_botao_dica.text = Dados.texto("segundos", {"valor": segundos})


func mostrar_modo_relaxado(ativo: bool) -> void:
	_tempo.visible = not ativo


func mostrar_zoom(ampliado: bool) -> void:
	_botao_zoom.text = Dados.texto("zoom_menos" if ampliado else "zoom_mais")


func montar_lista(objetos: Array[ObjetoEscondido]) -> void:
	for antiga: Node in _lista.get_children():
		_lista.remove_child(antiga)
		antiga.queue_free()
	_miniaturas.clear()
	for objeto: ObjetoEscondido in objetos:
		var miniatura: TextureRect = TextureRect.new()
		miniatura.texture = objeto.textura
		miniatura.custom_minimum_size = TAMANHO_MINIATURA
		miniatura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		miniatura.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_lista.add_child(miniatura)
		_miniaturas[objeto.id] = miniatura


func marcar_achado(id: String) -> void:
	var miniatura: TextureRect = _miniaturas[id]
	miniatura.modulate = Color(1.0, 1.0, 1.0, 0.2)


# --- Aviso (abertura, pista, falha e vitória) ---

## Cada botão é {"texto": String, "acao": Callable}. O jogo fica pausado até o clique.
func mostrar_aviso(
	titulo: String, texto: String, botoes: Array[Dictionary], imagem: Texture2D = null
) -> void:
	_aviso_titulo.text = titulo
	_aviso_texto.text = texto
	_aviso_texto.visible = not texto.is_empty()
	_aviso_imagem.texture = imagem
	_aviso_imagem.visible = imagem != null
	for antigo: Node in _aviso_botoes.get_children():
		_aviso_botoes.remove_child(antigo)
		antigo.queue_free()
	for dados: Dictionary in botoes:
		var botao: Button = Button.new()
		botao.text = str(dados["texto"])
		botao.custom_minimum_size = Vector2(260.0, 88.0)
		# Adiado: a ação pode abrir outro aviso, que remove este mesmo botão.
		botao.pressed.connect(_ao_escolher.bind(dados["acao"]), CONNECT_DEFERRED)
		_aviso_botoes.add_child(botao)
	_aviso.show()
	get_tree().paused = true


func _ao_escolher(acao: Callable) -> void:
	_aviso.hide()
	get_tree().paused = false
	acao.call()


# --- Pausa ---

func abrir_pausa() -> void:
	if _aviso.visible or _pausa.visible or _caderno.visible:
		return
	_relaxado.set_pressed_no_signal(GameManager.modo_relaxado)
	_volume_musica.set_value_no_signal(GameManager.volume_musica)
	_volume_efeitos.set_value_no_signal(GameManager.volume_efeitos)
	_pausa.show()
	get_tree().paused = true


func _fechar_pausa() -> void:
	GameManager.salvar()
	_pausa.hide()
	get_tree().paused = false


func _sair_para_menu() -> void:
	GameManager.salvar()
	GameManager.abrir_titulo()


# --- Caderno de Pistas ---

func abrir_caderno(pistas: Array[Dictionary]) -> void:
	if not _aviso.visible and not _pausa.visible:
		_caderno.abrir(pistas)

## No celular, afasta os botões laterais do entalhe da câmera.
func _respeitar_area_segura() -> void:
	if not OS.has_feature("mobile"):
		return
	var janela: Vector2 = Vector2(DisplayServer.window_get_size())
	if janela.x <= 0.0:
		return
	var segura: Rect2 = Rect2(DisplayServer.get_display_safe_area())
	var escala: float = _area.get_viewport_rect().size.x / janela.x
	_area.offset_left = maxf(0.0, segura.position.x) * escala
	_area.offset_right = -maxf(0.0, janela.x - segura.end.x) * escala
