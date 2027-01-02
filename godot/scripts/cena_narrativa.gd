extends Control
## Cena só de diálogo: prólogo, escolha final e finais. O conteúdo vem do JSON da cena atual.

const Dados := preload("res://scripts/dados.gd")
const CaixaDialogo := preload("res://scripts/caixa_dialogo.gd")
const Caderno := preload("res://scripts/caderno.gd")
const MapaJornada := preload("res://scripts/mapa_jornada.gd")

var _dados: Dictionary = {}
var _respostas: Dictionary = {}
var _fim_do_capitulo: bool = false
var _mapa: MapaJornada

@onready var _fundo: TextureRect = $Fundo
@onready var _caixa: CaixaDialogo = $CaixaDialogo
@onready var _menu: Button = $BotaoMenu
@onready var _caderno: Caderno = $Caderno


func _ready() -> void:
	_dados = GameManager.dados_para_tela("falas")
	_fundo.texture = load(str(_dados["fundo"])) as Texture2D
	_menu.text = Dados.texto("menu")
	_menu.pressed.connect(GameManager.abrir_titulo)
	_caixa.fala_mostrada.connect(_ao_mostrar_fala)
	_caixa.escolha_feita.connect(_ao_escolher)
	_caixa.caderno_pedido.connect(_abrir_caderno)
	_caixa.terminou.connect(_ao_terminar)
	_mapa = MapaJornada.new()
	add_child(_mapa)
	_mapa.continuar_pedido.connect(GameManager.abrir_titulo)
	_caixa.tocar(_dados["falas"])


func _ao_mostrar_fala(fala: Dictionary) -> void:
	var som: String = Dados.texto_opcional(fala, "som")
	if not som.is_empty():
		AudioManager.tocar_efeito(som)


func _ao_escolher(id_fala: String, id_escolha: String) -> void:
	_respostas[id_fala] = id_escolha


func _abrir_caderno() -> void:
	_caderno.abrir(GameManager.conteudo_do_caderno())


## As respostas só são gravadas aqui: quem sai no meio recomeça a cena.
func _ao_terminar() -> void:
	if _fim_do_capitulo:
		_mapa.abrir(GameManager.mapa_da_jornada(), str(_dados["nome"]))
	elif GameManager.concluir_narrativa(_respostas):
		GameManager.abrir_cena_atual()
	else:
		_fim_do_capitulo = true
		var valores: Dictionary = {
			"final": str(_dados["nome"]), "pontos": GameManager.pontuacao_total()
		}
		_caixa.tocar([{"texto": Dados.texto("fim_capitulo", valores)}])
