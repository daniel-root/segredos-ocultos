extends Node2D
## Círculo pulsante da dica. Mostra a região do objeto, nunca o centro exato dele.

const RAIO_MINIMO: float = 130.0
const COR: Color = Color(1.0, 0.82, 0.35)

var _raio: float = 0.0
var _restante: float = 0.0
var _duracao: float = 0.0


func _ready() -> void:
	esconder()


func mostrar(hitbox: Rect2, duracao: float) -> void:
	var meia_diagonal: float = hitbox.size.length() / 2.0
	_raio = maxf(RAIO_MINIMO, meia_diagonal + 40.0)
	# O desvio nunca passa da folga, então o objeto sempre cabe inteiro no círculo.
	var desvio: float = randf_range(0.0, _raio - meia_diagonal)
	position = hitbox.get_center() + Vector2.from_angle(randf() * TAU) * desvio
	_duracao = duracao
	_restante = duracao
	show()
	set_process(true)


func esconder() -> void:
	hide()
	set_process(false)


func _process(delta: float) -> void:
	_restante -= delta
	if _restante <= 0.0:
		esconder()
		return
	queue_redraw()


func _draw() -> void:
	var pulso: float = 0.5 + 0.5 * sin((_duracao - _restante) * TAU)
	draw_circle(Vector2.ZERO, _raio, Color(COR, 0.12 + 0.14 * pulso))
	draw_arc(Vector2.ZERO, _raio, 0.0, TAU, 64, Color(COR, 0.5 + 0.5 * pulso), 5.0, true)
