extends Node2D
## Mostra a cena 16:9 no centro da tela e cuida de toque, zoom e arraste.
## Zoom: roda do mouse no PC, pinça no celular, ou o botão da HUD. Arrastar move a cena.

## Ponto em coordenadas da cena (base 1280x720), já descontados zoom e arraste.
signal tocou(ponto: Vector2)
signal zoom_mudou(ampliado: bool)

const TAMANHO_CENA: Vector2 = Vector2(1280.0, 720.0)
const ZOOM_MAXIMO: float = 2.0
## Quanto cada passo da roda do mouse amplia.
const PASSO_RODA: float = 1.15
## Até aqui o dedo pode escorregar e ainda conta como toque (cerca de 8 dp no Android).
const LIMIAR_ARRASTE: float = 16.0
const DURACAO_ANIMACAO: float = 0.25

var _zoom: float = 1.0
var _ampliado: bool = false
var _dedos: Dictionary[int, Vector2] = {}
var _apertado: bool = false
var _arrastando: bool = false
var _inicio_toque: Vector2 = Vector2.ZERO
var _animacao: Tween = null


func _ready() -> void:
	get_viewport().size_changed.connect(_ao_mudar_tela)
	_ao_mudar_tela()


func _notification(what: int) -> void:
	# Com o jogo pausado, os dedos podem sair da tela sem aviso.
	if what == NOTIFICATION_PAUSED:
		_dedos.clear()
		_apertado = false


## Canto da cena sem zoom. Em telas mais largas que 16:9, a moldura cobre o resto.
func origem() -> Vector2:
	return ((get_viewport_rect().size - TAMANHO_CENA) / 2.0).round()


## Lupa: alterna entre a cena inteira e o zoom máximo.
func alternar() -> void:
	_animar_ate(1.0 if _ampliado else ZOOM_MAXIMO)


func mostrar_tudo() -> void:
	if _zoom > 1.0:
		_animar_ate(1.0)


# --- Entrada ---

## O fim do toque é lido aqui porque pode acontecer em cima de um botão da HUD.
func _input(evento: InputEvent) -> void:
	var toque: InputEventScreenTouch = evento as InputEventScreenTouch
	if toque != null and not toque.pressed:
		_dedos.erase(toque.index)


## Um dedo chega como mouse (emulate_mouse_from_touch é o padrão do Godot).
## Cliques na interface são consumidos pela HUD e não chegam aqui.
func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton:
		_ao_clicar(evento as InputEventMouseButton)
	elif evento is InputEventMouseMotion:
		_ao_mover(evento as InputEventMouseMotion)
	elif evento is InputEventScreenTouch:
		_ao_encostar(evento as InputEventScreenTouch)
	elif evento is InputEventScreenDrag:
		_ao_pincar(evento as InputEventScreenDrag)


## O toque vale ao soltar, para não confundir com arraste ou pinça.
func _ao_clicar(clique: InputEventMouseButton) -> void:
	match clique.button_index:
		MOUSE_BUTTON_WHEEL_UP when clique.pressed:
			_rolar(PASSO_RODA, clique.position)
		MOUSE_BUTTON_WHEEL_DOWN when clique.pressed:
			_rolar(1.0 / PASSO_RODA, clique.position)
		MOUSE_BUTTON_LEFT when clique.pressed:
			_apertado = true
			_arrastando = false
			_inicio_toque = clique.position
		MOUSE_BUTTON_LEFT when _apertado:
			_apertado = false
			if not _arrastando:
				_avisar_toque()


## O ponto sob o cursor fica parado.
func _rolar(fator: float, cursor: Vector2) -> void:
	_parar_animacao()
	_ampliar(_zoom * fator, cursor, cursor)


func _avisar_toque() -> void:
	# A moldura lateral não faz parte da cena: não acerta nem erra.
	if Rect2(origem(), TAMANHO_CENA).has_point(_inicio_toque):
		tocou.emit((_inicio_toque - position) / _zoom)


func _ao_mover(movimento: InputEventMouseMotion) -> void:
	if not _apertado or _dedos.size() > 1:
		return
	if _arrastando:
		_parar_animacao()
		_aplicar(_zoom, position + movimento.relative)
	elif movimento.position.distance_to(_inicio_toque) > LIMIAR_ARRASTE:
		_arrastando = true


func _ao_encostar(toque: InputEventScreenTouch) -> void:
	if not toque.pressed:
		return
	_dedos[toque.index] = toque.position
	if _dedos.size() > 1:
		_arrastando = true


## O ponto da cena entre os dois dedos continua entre eles.
func _ao_pincar(movimento: InputEventScreenDrag) -> void:
	if not _dedos.has(movimento.index):
		return
	var antes: Array[Vector2] = _dedos.values()
	_dedos[movimento.index] = movimento.position
	if antes.size() != 2:
		return
	var depois: Array[Vector2] = _dedos.values()
	var distancia: float = maxf(antes[0].distance_to(antes[1]), 1.0)
	var fator: float = depois[0].distance_to(depois[1]) / distancia
	_parar_animacao()
	_ampliar(_zoom * fator, (antes[0] + antes[1]) / 2.0, (depois[0] + depois[1]) / 2.0)


# --- Posição ---

func _ao_mudar_tela() -> void:
	_parar_animacao()
	_aplicar(_zoom, position)


func _animar_ate(zoom: float) -> void:
	_parar_animacao()
	var meio: Vector2 = origem() + TAMANHO_CENA / 2.0
	_animacao = create_tween().set_trans(Tween.TRANS_SINE)
	_animacao.tween_method(_ampliar.bind(meio, meio), _zoom, zoom, DURACAO_ANIMACAO)


func _parar_animacao() -> void:
	if _animacao != null:
		_animacao.kill()


## Muda o zoom levando o que está em "de" para "para" (coordenadas da tela).
func _ampliar(zoom: float, de: Vector2, para: Vector2) -> void:
	var novo: float = clampf(zoom, 1.0, ZOOM_MAXIMO)
	_aplicar(novo, para - (de - position) / _zoom * novo)


## Nunca deixa aparecer o que está fora da arte.
func _aplicar(zoom: float, posicao: Vector2) -> void:
	_zoom = zoom
	scale = Vector2.ONE * zoom
	position = posicao.clamp(origem() + TAMANHO_CENA * (1.0 - zoom), origem())
	var ampliado: bool = zoom > 1.01
	if ampliado != _ampliado:
		_ampliado = ampliado
		zoom_mudou.emit(ampliado)
