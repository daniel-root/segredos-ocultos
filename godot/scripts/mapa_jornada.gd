extends Control
## Mapa da jornada: mostra os capítulos, o progresso e para onde o jogador deve seguir.
## Aparece depois do fim do Capítulo 1. É um guia: não permite viajar.

signal continuar_pedido

const Dados := preload("res://scripts/dados.gd")

const COR_TITULO: Color = Color(1.0, 0.8, 0.4)
const COR_CONCLUIDO: Color = Color(0.6, 0.85, 0.6)
const COR_BLOQUEADO: Color = Color(0.5, 0.5, 0.5)

var _capitulos: VBoxContainer
var _bloco_destino: VBoxContainer
var _destino: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var fundo := ColorRect.new()
	fundo.color = Color(0.0, 0.0, 0.0, 0.85)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(640.0, 0.0)
	centro.add_child(painel)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 16)
	painel.add_child(coluna)

	var titulo := Label.new()
	titulo.text = Dados.texto("mapa_titulo")
	titulo.add_theme_font_size_override("font_size", 42)
	coluna.add_child(titulo)

	_capitulos = VBoxContainer.new()
	_capitulos.add_theme_constant_override("separation", 12)
	coluna.add_child(_capitulos)

	_bloco_destino = VBoxContainer.new()
	coluna.add_child(_bloco_destino)
	var rotulo := Label.new()
	rotulo.text = Dados.texto("mapa_seguir")
	rotulo.add_theme_font_size_override("font_size", 24)
	rotulo.add_theme_color_override("font_color", COR_TITULO)
	_bloco_destino.add_child(rotulo)
	_destino = Label.new()
	_destino.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_destino.add_theme_font_size_override("font_size", 28)
	_bloco_destino.add_child(_destino)

	var continuar := Button.new()
	continuar.text = Dados.texto("continuar")
	continuar.custom_minimum_size = Vector2(0.0, 88.0)
	continuar.focus_mode = Control.FOCUS_NONE
	continuar.pressed.connect(continuar_pedido.emit)
	coluna.add_child(continuar)

	hide()


## "dados" vem de GameManager.mapa_da_jornada(); "final" é o nome do final escolhido.
func abrir(dados: Dictionary, final: String) -> void:
	for antigo: Node in _capitulos.get_children():
		antigo.queue_free()
	for capitulo: Dictionary in dados.get("capitulos", []):
		_capitulos.add_child(_criar_cartao(capitulo, final))
	var destino: String = str(dados.get("destino", ""))
	_destino.text = destino
	_bloco_destino.visible = not destino.is_empty()
	show()


func _criar_cartao(capitulo: Dictionary, final: String) -> PanelContainer:
	var cartao := PanelContainer.new()
	var coluna := VBoxContainer.new()
	cartao.add_child(coluna)

	var titulo := Label.new()
	titulo.add_theme_font_size_override("font_size", 28)
	var detalhe := Label.new()
	detalhe.add_theme_font_size_override("font_size", 20)
	var situacao := Label.new()
	situacao.add_theme_font_size_override("font_size", 20)

	if bool(capitulo.get("em_breve", false)):
		titulo.text = Dados.texto("mapa_proximo")
		detalhe.text = Dados.texto("mapa_desconhecido")
		situacao.text = Dados.texto("mapa_em_breve")
		titulo.add_theme_color_override("font_color", COR_BLOQUEADO)
		situacao.add_theme_color_override("font_color", COR_BLOQUEADO)
	else:
		titulo.text = "%s: %s" % [capitulo["titulo"], capitulo["nome"]]
		detalhe.text = "%s  ·  %s" % [capitulo["regiao"], Dados.texto("mapa_final", {"final": final})]
		situacao.text = Dados.texto("mapa_concluido")
		titulo.add_theme_color_override("font_color", COR_CONCLUIDO)
		situacao.add_theme_color_override("font_color", COR_CONCLUIDO)

	coluna.add_child(titulo)
	coluna.add_child(detalhe)
	coluna.add_child(situacao)
	return cartao
