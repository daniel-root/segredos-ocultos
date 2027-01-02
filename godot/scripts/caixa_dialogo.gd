extends Control
## Caixa de diálogo com retrato, nome e até 3 escolhas. Toca uma lista de falas do JSON
## e avisa por sinais. Não conhece a cena nem o progresso do jogo.
##
## Fala: {"texto", "quem"?, "expressao"?, "som"?, "id"?, "escolhas"?}. Sem "quem", é
## narração. Sem "expressao", vale o retrato padrão do personagem.
## Escolha: {"id", "texto", "falas"?, "volta"?, "caderno"?}. As "falas" dela tocam em
## seguida, e "volta": true repete a pergunta depois delas. "caderno": true pede o Caderno.

signal fala_mostrada(fala: Dictionary)
signal escolha_feita(id_fala: String, id_escolha: String)
signal caderno_pedido
signal terminou

const Dados := preload("res://scripts/dados.gd")
const ALTURA_ESCOLHA: float = 88.0
## As opções surgem onde o jogador toca para avançar. A trava evita escolher sem querer.
const TRAVA_ESCOLHA: float = 0.5

var _fila: Array[Dictionary] = []
var _atual: Dictionary = {}

@onready var _escolhas: VBoxContainer = %Escolhas
@onready var _retrato: TextureRect = %Retrato
@onready var _nome: Label = %Nome
@onready var _texto: Label = %Texto
@onready var _continuar: Label = %Continuar


func tocar(falas: Array) -> void:
	_fila.assign(falas)
	_avancar()


## Toque em qualquer lugar, Enter ou Espaço avançam. Com escolhas na tela, só os botões.
func _unhandled_input(evento: InputEvent) -> void:
	if _atual.is_empty() or _escolhas.get_child_count() > 0:
		return
	var clique: InputEventMouseButton = evento as InputEventMouseButton
	var tocou: bool = (
		clique != null and clique.pressed and clique.button_index == MOUSE_BUTTON_LEFT
	)
	if tocou or evento.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_avancar()


func _avancar() -> void:
	if _fila.is_empty():
		_atual = {}
		terminou.emit()
		return
	_atual = _fila.pop_front()
	_mostrar()
	fala_mostrada.emit(_atual)


func _mostrar() -> void:
	var personagem: Dictionary = Dados.personagem(Dados.texto_opcional(_atual, "quem"))
	var narracao: bool = personagem.is_empty()
	_nome.visible = not narracao
	# Resolvido a cada fala, para a expressão anterior nunca continuar na tela.
	_retrato.texture = Dados.retrato(personagem, Dados.texto_opcional(_atual, "expressao"))
	_retrato.visible = _retrato.texture != null
	if not narracao:
		_nome.text = str(personagem["nome"])
	_texto.text = str(_atual["texto"])
	_texto.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER if narracao else HORIZONTAL_ALIGNMENT_LEFT
	)
	_montar_escolhas(_atual.get("escolhas", []))


func _montar_escolhas(escolhas: Array) -> void:
	for antiga: Node in _escolhas.get_children():
		_escolhas.remove_child(antiga)
		antiga.queue_free()
	for escolha: Dictionary in escolhas:
		var botao: Button = Button.new()
		botao.text = str(escolha["texto"])
		botao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		botao.custom_minimum_size.y = ALTURA_ESCOLHA
		botao.disabled = true
		botao.focus_mode = Control.FOCUS_NONE
		# Adiado: a escolha remonta a lista, que remove este mesmo botão.
		botao.pressed.connect(_escolher.bind(escolha), CONNECT_DEFERRED)
		_escolhas.add_child(botao)
	_continuar.visible = escolhas.is_empty()
	if not escolhas.is_empty():
		var trava: Tween = create_tween()
		trava.tween_interval(TRAVA_ESCOLHA)
		trava.tween_callback(_liberar_escolhas)


func _liberar_escolhas() -> void:
	for botao: Button in _escolhas.get_children():
		botao.disabled = false
		botao.focus_mode = Control.FOCUS_ALL


func _escolher(escolha: Dictionary) -> void:
	if escolha.get("caderno") == true:
		caderno_pedido.emit()
	var seguintes: Array[Dictionary] = []
	seguintes.assign(escolha.get("falas", []))
	if escolha.get("volta") == true:
		seguintes.append(_atual)
	else:
		escolha_feita.emit(str(_atual["id"]), str(escolha["id"]))
	seguintes.append_array(_fila)
	_fila = seguintes
	_avancar()
