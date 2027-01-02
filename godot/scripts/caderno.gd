extends ColorRect
## Caderno de Pistas: lista o que já foi achado. Pausa o jogo enquanto está aberto e,
## por isso, roda com process_mode = Always. Usado na busca e na escolha final.

const Dados := preload("res://scripts/dados.gd")
const ObjetoEscondido := preload("res://scripts/objeto_escondido.gd")
const COR_NOME: Color = Color(1.0, 0.8, 0.4)
const TAMANHO_IMAGEM: Vector2 = Vector2(200.0, 140.0)

@onready var _titulo: Label = %Titulo
@onready var _rolagem: ScrollContainer = %Rolagem
@onready var _lista: VBoxContainer = %Lista
@onready var _fechar: Button = %Fechar


func _ready() -> void:
	_titulo.text = Dados.texto("caderno_titulo")
	_fechar.text = Dados.texto("fechar")
	_fechar.pressed.connect(fechar)


## Cada pista é um objeto do JSON: usa "nome", "pista" e a imagem.
func abrir(pistas: Array[Dictionary]) -> void:
	for antiga: Node in _lista.get_children():
		_lista.remove_child(antiga)
		antiga.queue_free()
	if pistas.is_empty():
		_lista.add_child(_criar_texto(Dados.texto("caderno_vazio")))
	for pista: Dictionary in pistas:
		_lista.add_child(_criar_cartao(pista))
	_rolagem.scroll_vertical = 0
	show()
	get_tree().paused = true


func fechar() -> void:
	hide()
	get_tree().paused = false


func _criar_cartao(pista: Dictionary) -> HBoxContainer:
	var imagem: TextureRect = TextureRect.new()
	imagem.texture = ObjetoEscondido.carregar_icone(pista)
	imagem.custom_minimum_size = TAMANHO_IMAGEM
	imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var nome: Label = Label.new()
	nome.text = str(pista["nome"])
	nome.add_theme_color_override("font_color", COR_NOME)
	var coluna: VBoxContainer = VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.add_child(nome)
	coluna.add_child(_criar_texto(str(pista["pista"])))
	var cartao: HBoxContainer = HBoxContainer.new()
	cartao.add_theme_constant_override("separation", 24)
	cartao.add_child(imagem)
	cartao.add_child(coluna)
	return cartao


func _criar_texto(texto: String) -> Label:
	var rotulo: Label = Label.new()
	rotulo.text = texto
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return rotulo
