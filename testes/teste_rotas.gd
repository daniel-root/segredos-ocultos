extends "res://testes/base.gd"
## Rotas dos finais a partir da Sala. Fases: ponto, laudo, chamado e recarrega <final>.

const FLOR := "res://assets/cenarios/floresta.jpg"


func testar() -> void:
	var gm: Node = root.get_node("GameManager")
	var fase: String = args[0]
	if fase == "ponto":
		await ponto(gm)
	elif fase == "recarrega":
		await recarrega(gm, args[1])
	else:
		await rota(gm, fase)


func salvo() -> Dictionary:
	return save_no_disco()


func busca(n: int) -> void:
	var c: Node = current_scene
	for o in c._objetos.filter(func(x: Node) -> bool: return not x.achado).slice(0, n):
		await clicar(na_cena(o.hitbox.get_center()))
		await botao(aviso_botao(0))


func ponto(gm: Node) -> void:
	gm.novo_jogo()
	for cena: String in ["cozinha", "corredor"]:
		gm.cena_atual = cena
		gm.abrir_cena_atual()
		await quadros(8)
		await botao(aviso_botao(0))
		await busca(8)
		gm.cena_atual = "sala" if cena == "corredor" else gm.cena_atual
	gm.salvar()
	conferir(
		"checkpoint na Sala", salvo().cena_atual == "sala" and salvo().pistas.size() == 16, salvo()
	)


func na_tela(px: Vector2) -> Vector2:
	var f: TextureRect = current_scene.get_node("Fundo")
	var r := f.get_global_rect()
	var t := f.texture.get_size()
	var e: float = (
		maxf(r.size.x / t.x, r.size.y / t.y)
		if f.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED
		else minf(r.size.x / t.x, r.size.y / t.y)
	)
	return r.get_center() + (px - t / 2) * e


func floresta(quando: String) -> void:
	var f: TextureRect = current_scene.get_node("Fundo")
	conferir(
		"floresta nova " + quando,
		f.texture.resource_path == FLOR and f.texture.get_size() == Vector2(1344, 756),
		[f.texture.resource_path, f.texture.get_size()]
	)
	var tela := root.get_visible_rect()
	var ol := Rect2(na_tela(Vector2(893, 264)), Vector2.ZERO).expand(na_tela(Vector2(927, 284)))
	var la := Rect2(na_tela(Vector2(480, 325)), Vector2.ZERO).expand(na_tela(Vector2(555, 362)))
	for n: Control in [
		caixa_dialogo().get_node("Pilha/Painel"),
		caixa_dialogo().get_node("%Retrato"),
		current_scene.get_node("BotaoMenu")
	]:
		if n.is_visible_in_tree():
			conferir(
				"%s livre %s" % [n.name, quando],
				not n.get_global_rect().intersects(ol) and not n.get_global_rect().intersects(la),
				[n.get_global_rect(), ol, la]
			)
	conferir("olhos na tela " + quando, tela.encloses(ol) and tela.encloses(la))
	if fotografar:
		await RenderingServer.frame_post_draw
		var im := root.get_texture().get_image()
		var m := 0.0
		var k := float(im.get_width()) / tela.size.x
		for x in range(int(ol.position.x * k), int(ol.end.x * k)):
			for y in range(int(ol.position.y * k), int(ol.end.y * k)):
				var c := im.get_pixel(x, y)
				if c.r > c.b + 0.3:
					m = maxf(m, c.r)
		conferir("ambar visivel " + quando, m > 0.8, m)
		if quando.ends_with("_1"):
			print(
				"OLHOS em ",
				ol,
				" brilho ",
				m,
				" painel ",
				caixa_dialogo().get_node("Pilha/Painel").get_global_rect()
			)


func rota(gm: Node, fim: String) -> void:
	conferir(
		"checkpoint limpo",
		gm.cena_atual == "sala" and gm.pistas.size() == 16 and gm.escolhas.is_empty(),
		[gm.cena_atual, gm.escolhas]
	)
	await botao(current_scene.get_node("%Continuar"))
	await quadros(8)
	await botao(aviso_botao(0))
	await busca(7)
	conferir("7 objetos: ainda na Sala", gm.cena_atual == "sala" and salvo().cena_atual == "sala")
	await busca(1)
	await quadros(3)
	await botao(aviso_botao(0))
	await quadros(8)
	conferir(
		"envelope no fundo da Sala",
		(
			gm.cena_atual == "escolha_final"
			and current_scene.get_node("Fundo").texture.resource_path.ends_with(
				"fundo_investigacao.webp"
			)
			and texto_da_fala().contains("envelope")
		),
		texto_da_fala()
	)
	await toque()
	await create_timer(0.7).timeout
	conferir("pergunta", opcoes().get_child_count() == 3)
	await foto(fim + "_escolha")
	var cad: Control = current_scene.get_node("Caderno")
	await botao(opcoes().get_child(2))
	conferir("caderno abre", cad.visible and cad.get_node("%Lista").get_child_count() == 13)
	await botao(cad.get_node("%Fechar"))
	conferir(
		"rever nao grava",
		(
			gm.escolhas.is_empty()
			and salvo().get("escolhas", {}).is_empty()
			and salvo().cena_atual == "escolha_final"
			and opcoes().get_child_count() == 3
		)
	)
	await create_timer(0.7).timeout
	await botao(opcoes().get_child(0 if fim == "laudo" else 1))
	await quadros(8)
	var falas: Array = (
		ler_json("res://dados/finais.json")
		. finais
		. filter(func(x: Dictionary) -> bool: return x.id == fim)[0]
		. falas
	)
	conferir("quantidade de falas", falas.size() == (8 if fim == "laudo" else 9), falas.size())
	conferir(
		"salvo so esta rota",
		salvo().escolhas == {"escolha_final/final": fim} and salvo().cena_atual == fim,
		salvo().escolhas
	)
	for i in falas.size():
		conferir(
			"fala %d igual ao JSON e inteira" % (i + 1),
			texto_da_fala() == falas[i].texto and inteiro(caixa_dialogo().get_node("%Texto")),
			texto_da_fala()
		)
		await quadros(20)
		await floresta("%s_%d" % [fim, i + 1])
		await foto("%s_fala%d" % [fim, i + 1])
		await toque()
		await quadros(4)
	conferir(
		"ultima e a mata",
		falas[-1].texto == "Os recortes de Lucas apontavam todos para o mesmo lugar: a mata."
	)
	conferir(
		"resumo",
		(
			texto_da_fala().begins_with("Fim do cap")
			and texto_da_fala().ends_with("2700")
			and texto_da_fala().contains("Laudo" if fim == "laudo" else "Chamado")
		),
		texto_da_fala()
	)
	await floresta(fim + "_resumo")
	await foto(fim + "_resumo")
	await toque()
	await quadros(4)
	var mapa: Control = current_scene._mapa
	var d := (
		"Investigar por fora: descobrir o que aconteceu com o envelope e convencer Babi a entregar o título."
		if fim == "laudo"
		else "Ir à mata com Mãe Jandira."
	)
	conferir(
		"mapa",
		mapa.visible and mapa._destino.text == d and inteiro(mapa._destino),
		mapa._destino.text
	)
	await foto(fim + "_mapa")
	for b: Node in mapa.find_children("*", "Button", true, false):
		await botao(b)
	await quadros(8)
	conferir(
		"volta ao menu",
		current_scene.scene_file_path.ends_with("tela_titulo.tscn"),
		current_scene.scene_file_path
	)
	conferir(
		"save depois do menu",
		salvo().escolhas == {"escolha_final/final": fim} and salvo().cena_atual == fim
	)


func recarrega(gm: Node, fim: String) -> void:
	conferir(
		"recarrega a rota",
		(
			gm.escolhas == {"escolha_final/final": fim}
			and gm.cena_atual == fim
			and gm.pistas.size() == 24
			and gm.pontuacao_total() == 2700
		),
		[gm.escolhas, gm.cena_atual]
	)
	await botao(current_scene.get_node("%Continuar"))
	await quadros(8)
	conferir(
		"abre a floresta nova",
		(
			current_scene.get_node("Fundo").texture.resource_path == FLOR
			and current_scene._dados["id"] == fim
		)
	)
	await floresta("recarregada")
	gm.novo_jogo()
	conferir(
		"novo jogo nao herda a rota",
		gm.escolhas.is_empty() and gm.pistas.is_empty() and gm.cena_atual != fim,
		gm.escolhas
	)
