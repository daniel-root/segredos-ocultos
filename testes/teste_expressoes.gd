extends "res://testes/base.gd"
## Retratos de Ana Paula: expressão por fala, padrão e dados inválidos.

const B := "res://assets/personagens/ana_paula_"
var DD: GDScript


func f(
	ex: Variant,
	quem: Variant = "ana_paula",
	t := "“Texto de teste da caixa de diálogo, com duas linhas para conferir o encaixe ao lado do retrato de Ana Paula.”"
) -> Dictionary:
	var d := {"texto": t}
	if quem != null:
		d.quem = quem
	if ex != null:
		d.expressao = ex
	return d


func qual() -> String:
	var r: TextureRect = caixa_dialogo().get_node("%Retrato")
	return "" if not r.visible or r.texture == null else r.texture.resource_path.get_file()


func testar() -> void:
	var gm: Node = root.get_node("GameManager")
	DD = load("res://scripts/dados.gd")
	gm.novo_jogo()
	await sequencia(gm, "rua")
	await sequencia(gm, "banheiro")
	await jogo(gm)


func abre(gm: Node, id: String) -> void:
	gm.cena_atual = id
	gm.abrir_cena_atual()
	await quadros(8)


func sequencia(gm: Node, onde: String) -> void:
	await abre(gm, onde)
	var p: Dictionary = DD.carregar_json(DD.CAMINHO_PERSONAGENS)
	p["outro"] = {"nome": "Outro", "retrato": B + "determinada.png"}
	p["sem_retrato"] = {"nome": "Sem Retrato", "retrato": "res://nao_existe.png"}
	p["mapa_ruim"] = {"nome": "Mapa", "retrato": B + "retrato.png", "expressoes": "texto"}
	p["so_nome"] = {"nome": "Só Nome"}
	p["ana_paula"]["expressoes"]["quebrada"] = "res://assets/personagens/nao_existe.png"
	p["ana_paula"]["expressoes"]["numero"] = 5
	var casos := [
		[f("neutra"), "ana_paula_retrato.png"],
		[f("atenta"), "ana_paula_atenta.png"],
		[f("preocupada"), "ana_paula_preocupada.png"],
		[f(null, null), ""],
		[f("determinada"), "ana_paula_determinada.png"],
		[f("abalada"), "ana_paula_abalada.png"],
		[f(null), "ana_paula_retrato.png"],
		[f("abalada"), "ana_paula_abalada.png"],
		[f("inventada"), "ana_paula_retrato.png"],
		[f("abalada"), "ana_paula_abalada.png"],
		[f("quebrada"), "ana_paula_retrato.png"],
		[f("numero"), "ana_paula_retrato.png"],
		[f(""), "ana_paula_retrato.png"],
		[f("abalada", "outro"), "ana_paula_determinada.png"],
		[f("atenta", "mapa_ruim"), "ana_paula_retrato.png"],
		[f("atenta", "sem_retrato"), ""],
		[f(null, "so_nome"), ""],
		[f("abalada", null), ""],
		[f("atenta"), "ana_paula_atenta.png"]
	]
	caixa_dialogo().tocar(casos.map(func(x: Array) -> Dictionary: return x[0]))
	var ret: Rect2
	var tx: Rect2
	var pn: Rect2
	for i in casos.size():
		await quadros(4)
		var d: Dictionary = casos[i][0]
		var nome: Label = caixa_dialogo().get_node("%Nome")
		conferir("caso %d %s" % [i, d.get("expressao", "-")], qual() == casos[i][1], qual())
		conferir(
			"texto %d" % i,
			texto_da_fala() == d.texto and inteiro(caixa_dialogo().get_node("%Texto"))
		)
		conferir(
			"nome %d" % i,
			nome.visible == d.has("quem") and (not d.has("quem") or nome.text == p[d.quem].nome)
		)
		var r: Rect2 = caixa_dialogo().get_node("%Retrato").get_global_rect()
		var t: Rect2 = caixa_dialogo().get_node("%Texto").get_global_rect()
		var g: Rect2 = caixa_dialogo().get_node("Pilha/Painel").get_global_rect()
		if i == 0:
			ret = r
			tx = t
			pn = g
			print("RETRATO ", r, " PAINEL ", g, " TEXTO ", t)
		conferir("painel igual %d" % i, g == pn, g)
		if casos[i][1] != "":
			conferir(
				"retrato e texto no mesmo lugar %d" % i,
				(
					r == ret
					and t == tx
					and r.size == Vector2(212, 216)
					and (
						caixa_dialogo().get_node("%Retrato").stretch_mode
						== TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					)
				),
				[r, t]
			)
		if i < 7:
			await foto(
				(
					"seq_%s_%d_%s"
					% [
						onde,
						i,
						d.get("expressao", "narracao" if not d.has("quem") else "sem_expressao")
					]
				)
			)
		await toque()
	for k: String in ["outro", "sem_retrato", "mapa_ruim", "so_nome"]:
		p.erase(k)
	p["ana_paula"]["expressoes"].erase("quebrada")
	p["ana_paula"]["expressoes"].erase("numero")


func jogo(gm: Node) -> void:
	var esp := {
		"rua": ["", "retrato", "retrato"],
		"banheiro": ["retrato"],
		"varanda": ["", "atenta"],
		"cozinha_chegada": ["atenta", "", "preocupada"],
		"passagem_cozinha": ["", "preocupada", "preocupada", "preocupada", "", "determinada"],
		"laudo": ["retrato", "abalada", "retrato", "atenta", "retrato", "retrato", "retrato", ""],
		"chamado":
		["retrato", "atenta", "determinada", "retrato", "retrato", "", "retrato", "retrato", ""]
	}
	for id: String in esp:
		await abre(gm, id)
		for i in esp[id].size():
			var e: String = esp[id][i]
			conferir(
				"%s fala %d" % [id, i + 1],
				(
					gm.cena_atual == id
					and qual() == ("" if e == "" else "ana_paula_%s.png" % e)
					and inteiro(caixa_dialogo().get_node("%Texto"))
				),
				[gm.cena_atual, qual()]
			)
			await foto(
				(
					"%s_%d_%s"
					% [id, i + 1, "narracao" if e == "" else ("neutra" if e == "retrato" else e)]
				)
			)
			await toque()
			await quadros(5)
	conferir(
		"expressao fora do save",
		not FileAccess.get_file_as_string("user://savegame.json").contains("express")
	)
