extends ColorRect
## Caderno: mostra as anotações montadas com o que já foi achado. Pausa o jogo enquanto
## está aberto e, por isso, roda com process_mode = Always. Usado na busca e na escolha final.

const Dados := preload("res://scripts/dados.gd")
const ObjetoEscondido := preload("res://scripts/objeto_escondido.gd")
const COR_TITULO: Color = Color(1.0, 0.8, 0.4)
const COR_COMPLETA: Color = Color(0.79, 0.54, 0.23)
const COR_PARCIAL: Color = Color(0.72, 0.72, 0.72)
const TAMANHO_IMAGEM: Vector2 = Vector2(200.0, 140.0)

@onready var _titulo: Label = %Titulo
@onready var _progresso: Label = %Progresso
@onready var _rolagem: ScrollContainer = %Rolagem
@onready var _lista: VBoxContainer = %Lista
@onready var _fechar: Button = %Fechar


func _ready() -> void:
	_titulo.text = Dados.texto("caderno_titulo")
	_fechar.text = Dados.texto("fechar")
	_fechar.pressed.connect(fechar)


## "conteudo" vem de GameManager.conteudo_do_caderno() (formato em anotacoes.gd).
func abrir(conteudo: Dictionary) -> void:
	for antigo: Node in _lista.get_children():
		_lista.remove_child(antigo)
		antigo.queue_free()
	var cartoes: Array = conteudo["cartoes"]
	if conteudo["erro"]:
		_lista.add_child(_criar_texto(Dados.texto("caderno_erro")))
	elif cartoes.is_empty():
		_lista.add_child(_criar_texto(Dados.texto("caderno_vazio")))
	for cartao: Dictionary in cartoes:
		_lista.add_child(_criar_cartao(cartao))
	_progresso.visible = conteudo["total"] > 0
	_progresso.text = Dados.texto("caderno_progresso", conteudo)
	_rolagem.scroll_vertical = 0
	show()
	get_tree().paused = true


func fechar() -> void:
	hide()
	get_tree().paused = false


func _criar_cartao(dados: Dictionary) -> PanelContainer:
	var imagens: VBoxContainer = VBoxContainer.new()
	imagens.alignment = BoxContainer.ALIGNMENT_CENTER
	for objeto: Dictionary in dados["objetos"]:
		imagens.add_child(_criar_imagem(objeto))
	var titulo: Label = _criar_texto(str(dados["titulo"]))
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.add_theme_color_override("font_color", COR_TITULO)
	var cabecalho: HBoxContainer = HBoxContainer.new()
	cabecalho.add_child(titulo)
	var cor: Color = COR_COMPLETA
	if dados.has("completa"):
		var estado: Label = Label.new()
		estado.text = Dados.texto("caderno_completa")
		if not dados["completa"]:
			cor = COR_PARCIAL
			estado.text = Dados.texto("caderno_parcial")
		estado.add_theme_color_override("font_color", cor)
		cabecalho.add_child(estado)
	var coluna: VBoxContainer = VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.add_child(cabecalho)
	coluna.add_child(_criar_texto(str(dados["texto"])))
	var linha: HBoxContainer = HBoxContainer.new()
	linha.add_theme_constant_override("separation", 24)
	linha.add_child(imagens)
	linha.add_child(coluna)
	var cartao: PanelContainer = PanelContainer.new()
	cartao.add_theme_stylebox_override("panel", _criar_borda(cor))
	cartao.add_child(linha)
	return cartao


func _criar_imagem(objeto: Dictionary) -> TextureRect:
	var imagem: TextureRect = TextureRect.new()
	imagem.texture = ObjetoEscondido.carregar_icone(objeto)
	imagem.custom_minimum_size = TAMANHO_IMAGEM
	imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return imagem


## Faixa à esquerda do cartão: a cor mostra se a anotação está completa.
func _criar_borda(cor: Color) -> StyleBoxFlat:
	var borda: StyleBoxFlat = StyleBoxFlat.new()
	borda.bg_color = Color(1.0, 1.0, 1.0, 0.05)
	borda.border_color = cor
	borda.border_width_left = 6
	borda.set_content_margin_all(12.0)
	return borda


func _criar_texto(texto: String) -> Label:
	var rotulo: Label = Label.new()
	rotulo.text = texto
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return rotulo
