extends Node2D
## Luz da Sala: tom de cada objeto, sombra de contato e o halo das sete velas.
## Fica atrás do Sprite2D e dentro do objeto: some junto na coleta. Não muda a textura,
## o ícone nem a área de toque.

## Cor multiplicada no sprite da cena.
const TONS: Dictionary[String, Color] = {
	"cadaver": Color(0.76, 0.84, 0.94),
	"vaso": Color(0.79, 0.84, 0.91),
	"relogio": Color(0.72, 0.79, 0.91),
	"papeis": Color(0.94, 0.87, 0.77),
	"livro": Color(0.84, 0.82, 0.84),
	"faca": Color(0.82, 0.85, 0.91),
	"simbolos": Color(0.96, 0.96, 1.0),
	"velas": Color(1.0, 0.96, 0.89),
}
## Deslocamento x e y, opacidade por amostra e raio do borrão.
## Os Símbolos são um desenho na parede: recebem só o tom.
const SOMBRAS: Dictionary[String, Vector4] = {
	"cadaver": Vector4(-1.5, 4.0, 0.071, 3.6),
	"vaso": Vector4(-1.8, 3.0, 0.074, 2.4),
	"relogio": Vector4(-2.8, 3.2, 0.063, 2.5),
	"papeis": Vector4(-2.0, 2.5, 0.058, 1.7),
	"livro": Vector4(-1.0, 2.7, 0.066, 1.8),
	"faca": Vector4(-0.7, 1.4, 0.064, 1.0),
}
const COR_SOMBRA: Color = Color(0.055, 0.047, 0.086)
const AMOSTRAS: int = 9
## Pontos em pixels de velas.png (240 x 182). Trocar a arte exige medir de novo.
const MEIO_VELAS: Vector2 = Vector2(120, 91)
const BASES: Array[Vector2] = [
	Vector2(58, 97), Vector2(128, 83), Vector2(177, 96), Vector2(37, 130),
	Vector2(198, 128), Vector2(72, 157), Vector2(161, 156),
]
const CHAMAS: Array[Vector2] = [
	Vector2(58, 43), Vector2(128, 22), Vector2(177, 42), Vector2(37, 62),
	Vector2(198, 62), Vector2(72, 103), Vector2(161, 99),
]

static var _gradiente: GradientTexture2D = null

var _alvo: Sprite2D = null
var _id: String = ""


## Chamar depois de objeto.configurar(). Uma segunda chamada no mesmo objeto não faz nada.
func aplicar(objeto: Node2D, id: String) -> void:
	for filho: Node in objeto.get_children():
		if filho is Sprite2D:
			_alvo = filho as Sprite2D
			break
	if (
		not TONS.has(id) or _alvo == null or _alvo.texture == null
		or _alvo.has_node("LuzSala")
	):
		queue_free()
		return
	_id = id
	name = "LuzSala"
	_alvo.self_modulate = TONS[id]
	show_behind_parent = true
	_alvo.add_child(self)
	# Desenha nas medidas da cena, sem a escala e a perspectiva do sprite.
	transform = _alvo.transform.affine_inverse()


func _draw() -> void:
	if _id == "velas":
		_desenhar_velas()
	elif SOMBRAS.has(_id):
		_desenhar_sombra(SOMBRAS[_id])


func _desenhar_velas() -> void:
	var arte: Transform2D = _alvo.transform
	_mancha(Vector2(0, 13), Vector2(104, 51), Color(1.0, 0.56, 0.18, 0.36))
	_mancha(Vector2(1, 12), Vector2(66, 30), Color(1.0, 0.76, 0.39, 0.26))
	for base: Vector2 in BASES:
		var chao: Vector2 = arte * (base - MEIO_VELAS) + Vector2(0, 1.2)
		_mancha(chao, Vector2(16, 5.7), Color(0.14, 0.06, 0.03, 0.70))
	for chama: Vector2 in CHAMAS:
		_mancha(arte * (chama - MEIO_VELAS), Vector2(11, 14), Color(1.0, 0.64, 0.20, 0.46))


## Repete a silhueta do sprite em volta do ponto de contato, para suavizar a borda.
func _desenhar_sombra(medidas: Vector4) -> void:
	var textura: Texture2D = _alvo.texture
	var cor: Color = Color(COR_SOMBRA, medidas.z)
	for i: int in AMOSTRAS:
		var desvio: Vector2 = Vector2.ZERO
		if i > 0:
			var raio: float = medidas.w * (0.56 if i % 2 == 0 else 1.0)
			desvio = Vector2.from_angle(i * TAU / 8.0) * raio
		var sombra: Transform2D = _alvo.transform
		sombra.origin += Vector2(medidas.x, medidas.y) + desvio
		draw_set_transform_matrix(sombra)
		draw_texture(textura, -textura.get_size() * 0.5, cor)
	draw_set_transform_matrix(Transform2D.IDENTITY)


## Mancha oval que some nas bordas.
func _mancha(centro: Vector2, raio: Vector2, cor: Color) -> void:
	if _gradiente == null:
		_gradiente = _criar_gradiente()
	draw_texture_rect(_gradiente, Rect2(centro - raio, raio * 2.0), false, cor)


static func _criar_gradiente() -> GradientTexture2D:
	var cores: Gradient = Gradient.new()
	cores.offsets = PackedFloat32Array([0.0, 0.45, 0.78, 1.0])
	cores.colors = PackedColorArray([
		Color.WHITE, Color(1, 1, 1, 0.58), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0),
	])
	var textura: GradientTexture2D = GradientTexture2D.new()
	textura.width = 256
	textura.height = 256
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.gradient = cores
	return textura
