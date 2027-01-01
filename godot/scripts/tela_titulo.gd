extends Control
## Tela inicial: Continuar, Novo Jogo e Modo Relaxado.

const Dados := preload("res://scripts/dados.gd")

var _confirmando: bool = false

@onready var _continuar: Button = %Continuar
@onready var _novo_jogo: Button = %NovoJogo
@onready var _relaxado: CheckButton = %ModoRelaxado
@onready var _mensagem: Label = %Mensagem


func _ready() -> void:
	(%Titulo as Label).text = Dados.texto("titulo_jogo")
	(%Subtitulo as Label).text = Dados.texto("subtitulo_jogo")
	_continuar.text = Dados.texto("continuar")
	_novo_jogo.text = Dados.texto("novo_jogo")
	_relaxado.text = Dados.texto("modo_relaxado")
	_mensagem.text = ""
	_continuar.visible = GameManager.tem_progresso()
	_relaxado.set_pressed_no_signal(GameManager.modo_relaxado)
	_continuar.pressed.connect(_ao_continuar)
	_novo_jogo.pressed.connect(_ao_novo_jogo)
	_relaxado.toggled.connect(_ao_mudar_relaxado)


func _ao_continuar() -> void:
	_abrir_cena()


func _abrir_cena() -> void:
	if not GameManager.abrir_cena_atual():
		_mensagem.text = Dados.texto("cena_em_producao")


## Com um jogo em andamento, pede um segundo clique antes de apagar o progresso.
func _ao_novo_jogo() -> void:
	if GameManager.tem_progresso() and not _confirmando:
		_confirmando = true
		_novo_jogo.text = Dados.texto("confirmar_novo_jogo")
		return
	GameManager.novo_jogo()
	_abrir_cena()


func _ao_mudar_relaxado(ativo: bool) -> void:
	GameManager.definir_modo_relaxado(ativo)
	GameManager.salvar()
