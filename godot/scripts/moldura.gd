extends Control
## Cobre o que sobra em volta da cena 16:9 quando a tela tem outra proporção
## (160 px de cada lado em 20:9; faixas em cima e embaixo em tablets 4:3).

const TAMANHO_CENA: Vector2 = Vector2(1280.0, 720.0)
const COR_FORA: Color = Color(0.03, 0.02, 0.03)
const COR_DENTRO: Color = Color(0.13, 0.09, 0.07)
const COR_LINHA: Color = Color(0.79, 0.54, 0.23)


func _draw() -> void:
	var inicio: Vector2 = ((size - TAMANHO_CENA) / 2.0).round()
	var fim: Vector2 = inicio + TAMANHO_CENA
	if inicio.y > 0.0:
		_faixa(Vector2.ZERO, Vector2(size.x, 0.0), Vector2(size.x, inicio.y), Vector2(0.0, inicio.y))
		_faixa(Vector2(0.0, size.y), size, Vector2(size.x, fim.y), Vector2(0.0, fim.y))
	if inicio.x > 0.0:
		_faixa(Vector2.ZERO, Vector2(0.0, size.y), Vector2(inicio.x, size.y), Vector2(inicio.x, 0.0))
		_faixa(Vector2(size.x, 0.0), size, Vector2(fim.x, size.y), Vector2(fim.x, 0.0))


## a e b ficam na borda da tela; c e d, na borda da cena.
func _faixa(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	draw_polygon(
		PackedVector2Array([a, b, c, d]),
		PackedColorArray([COR_FORA, COR_FORA, COR_DENTRO, COR_DENTRO])
	)
	draw_line(c, d, COR_LINHA, 3.0)
