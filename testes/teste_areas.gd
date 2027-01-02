extends "res://testes/base.gd"
## Compara as 24 áreas de toque com testes/areas_de_toque.json, para que nenhuma mude sem
## querer. Ao mover um objeto de propósito, rode "python testes/rodar.py --gravar-areas".

const CAMINHO := "res://testes/areas_de_toque.json"
const ObjetoEscondido := preload("res://scripts/objeto_escondido.gd")


func testar() -> void:
	var atuais: Dictionary = {}
	for cena: String in ["cozinha", "corredor", "sala"]:
		for dados: Dictionary in ler_json("res://dados/cenas/%s.json" % cena)["objetos"]:
			var objeto: ObjetoEscondido = ObjetoEscondido.new()
			objeto.configurar(dados)
			var area: Rect2 = objeto.hitbox
			atuais["%s/%s" % [cena, objeto.id]] = [
				snappedf(area.position.x, 0.1),
				snappedf(area.position.y, 0.1),
				snappedf(area.size.x, 0.1),
				snappedf(area.size.y, 0.1),
			]
			conferir("88x88 em " + objeto.id, area.size.x > 87.99 and area.size.y > 87.99)
			objeto.free()
	conferir("24 objetos", atuais.size() == 24, atuais.size())
	if args.has("gravar"):
		var arquivo: FileAccess = FileAccess.open(pasta + "/areas_de_toque.json", FileAccess.WRITE)
		var linhas: Array = atuais.keys().map(
			func(chave: String) -> String:
				return '  "%s": %s' % [chave, JSON.stringify(atuais[chave])]
		)
		arquivo.store_string("{\n%s\n}\n" % ",\n".join(linhas))
		return
	var esperadas: Dictionary = ler_json(CAMINHO)
	conferir("mesmos objetos", esperadas.keys() == atuais.keys())
	for chave: String in esperadas:
		var antes: Array = esperadas[chave]
		var agora: Array = atuais.get(chave, [0.0, 0.0, 0.0, 0.0])
		var igual: bool = range(4).all(
			func(i: int) -> bool: return absf(antes[i] - agora[i]) < 0.15
		)
		conferir("área de toque de " + chave, igual, [antes, agora])
