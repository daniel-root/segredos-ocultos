extends Node2D
## Objeto de busca: um sprite e uma área de acerto invisível de no mínimo 88x88 px.
## As coordenadas do JSON usam a base 1280x720.

const Dados := preload("res://scripts/dados.gd")
const HITBOX_MINIMA: Vector2 = Vector2(88.0, 88.0)

var id: String = ""
var nome: String = ""
var pista: String = ""
## Imagem limpa para a lista, a pista e o Caderno. O sprite da cena pode estar camuflado.
var icone: Texture2D = null
var hitbox: Rect2 = Rect2()
## Retângulo do desenho na cena (campo "caixa" do JSON).
var caixa: Rect2 = Rect2()
var achado: bool = false


func configurar(dados: Dictionary) -> void:
	id = str(dados["id"])
	nome = str(dados["nome"])
	pista = Dados.texto_opcional(dados, "pista")
	caixa = Dados.ler_rect(dados["caixa"])
	var sprite: Sprite2D = criar_sprite(dados)
	icone = carregar_icone(dados)
	position = sprite.position
	sprite.position = Vector2.ZERO
	add_child(sprite)
	hitbox = _calcular_hitbox(dados, sprite)


## Some com o objeto depois do acerto.
func coletar() -> void:
	achado = true
	var animacao: Tween = create_tween().set_parallel()
	animacao.tween_property(self, "scale", Vector2(1.6, 1.6), 0.6)
	animacao.tween_property(self, "modulate:a", 0.0, 0.6)


## "icone" é opcional no JSON: sem ele, vale o próprio sprite.
static func carregar_icone(dados: Dictionary) -> Texture2D:
	return load(str(dados.get("icone", dados["sprite"]))) as Texture2D


## Cria o sprite centralizado na "caixa", sem distorcer a proporção da arte.
## "perspectiva" é opcional: [a, b, c, d], igual ao matrix() do CSS do protótipo.
static func criar_sprite(dados: Dictionary) -> Sprite2D:
	var area: Rect2 = Dados.ler_rect(dados["caixa"])
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = load(str(dados["sprite"])) as Texture2D
	var eixo_x: Vector2 = Vector2.RIGHT
	var eixo_y: Vector2 = Vector2.DOWN
	if dados.get("perspectiva") != null:
		var p: Array = dados["perspectiva"]
		eixo_x = Vector2(float(p[0]), float(p[1]))
		eixo_y = Vector2(float(p[2]), float(p[3]))
	var escala: float = 1.0
	if sprite.texture != null:
		var tamanho: Vector2 = sprite.texture.get_size()
		escala = minf(area.size.x / tamanho.x, area.size.y / tamanho.y)
	sprite.transform = Transform2D(eixo_x * escala, eixo_y * escala, area.get_center())
	return sprite


## Usa a "hitbox" do JSON quando existe. Senão, usa o contorno visível do sprite,
## ampliado a partir do centro até o mínimo de 88x88.
func _calcular_hitbox(dados: Dictionary, sprite: Sprite2D) -> Rect2:
	if dados.get("hitbox") != null:
		return Dados.ler_rect(dados["hitbox"])
	var visivel: Rect2 = sprite.transform * sprite.get_rect()
	var tamanho: Vector2 = visivel.size.max(HITBOX_MINIMA)
	return Rect2(position - tamanho / 2.0, tamanho)
