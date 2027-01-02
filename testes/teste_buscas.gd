extends "res://testes/base.gd"
## As três buscas: áreas de toque livres da HUD, ícones, comentários e 900 pontos em cada.


func testar() -> void:
	var gm: Node = root.get_node("GameManager")
	gm.novo_jogo()
	gm.cena_atual = "cozinha_chegada"
	conferir("chegada -> cozinha", gm.concluir_narrativa({}) and gm.cena_atual == "cozinha")
	gm.abrir_cena_atual()
	await quadros(8)
	for cena: String in ["cozinha", "corredor", "sala"]:
		var c: Node = current_scene
		var hud: Node = c.get_node("HUD")
		var vr := root.get_visible_rect().size
		conferir(
			"abre " + cena,
			gm.cena_atual == cena and c.name == "HiddenObjectScene" and c._objetos.size() == 8,
			gm.cena_atual
		)
		await foto(cena + "_1_abertura")
		await botao(aviso_botao(0))
		await foto(cena + "_2_jogo")
		for n: String in [
			"Area/PainelTopo",
			"%BotaoPausa",
			"Area/PainelLista",
			"%BotaoDica",
			"%BotaoCaderno",
			"%BotaoZoom"
		]:
			for o in c._objetos:
				conferir(
					"%s: HUD %s x %s" % [cena, n, o.id],
					not hud.get_node(n).get_global_rect().intersects(
						Rect2(na_cena(o.hitbox.position), o.hitbox.size).grow(-0.1)
					)
				)
		for o in c._objetos:
			var s: Sprite2D = o.get_child(0)
			var im: Image = s.texture.get_image()
			if im.is_compressed():
				im.decompress()
			var total := 0
			var fora := 0
			var outro := 0
			for x in range(0, im.get_width(), 2):
				for y in range(0, im.get_height(), 2):
					if im.get_pixel(x, y).a < 0.5:
						continue
					total += 1
					var h: Node = c._objeto_em(
						o.position + s.transform * (Vector2(x, y) - Vector2(im.get_size()) / 2)
					)
					if h == null:
						fora += 1
					elif h != o:
						outro += 1
			conferir(
				"%s: %s visivel acerta a si mesmo" % [cena, o.id],
				total > 40 and fora == 0 and outro <= total * 0.02,
				[total, fora, outro]
			)
			if cena != "sala":
				conferir(
					"icone proprio " + o.id,
					(
						o.icone != s.texture and s.texture.has_mipmaps() == o.icone.has_mipmaps()
						if false
						else o.icone != s.texture
					)
				)
		await botao(hud.get_node("%BotaoDica"))
		conferir(cena + ": dica", c._area_dica.visible)
		await foto(cena + "_3_dica")
		c._area_dica.esconder()
		for o in c._objetos.duplicate():
			await clicar(na_cena(o.hitbox.get_center()))
			conferir("achou " + o.id, o.achado)
			conferir(
				"pista " + o.id,
				(
					hud.get_node("%AvisoTexto").text == o.pista
					and hud.get_node("%AvisoImagem").texture == o.icone
					and o.pista.begins_with("“")
				)
			)
			var pr: Rect2 = hud.get_node("Aviso/Centro/Painel").get_global_rect()
			conferir("aviso cabe " + o.id, Rect2(Vector2.ZERO, vr).encloses(pr), pr)
			if o == c._objetos[1]:
				await foto(cena + "_4_pista")
			await botao(aviso_botao(0))
		conferir(
			cena + ": 900 pontos",
			c._partida.pontos == 900 and hud.get_node("%AvisoTitulo").text == "Cena concluída",
			c._partida.pontos
		)
		if cena == "cozinha":
			conferir(
				"sem fala de encerramento e sem linha vazia",
				(
					hud.get_node("%AvisoTexto").text
					== load("res://scripts/dados.gd").texto("vitoria_texto", {"pontos": 900})
				),
				hud.get_node("%AvisoTexto").text
			)
		await foto(cena + "_5_fim")
		await botao(aviso_botao(0))
		await quadros(8)
		for passo in 15:
			if current_scene.name != "CenaNarrativa" or gm.cena_atual == "escolha_final":
				break
			await clicar(root.get_visible_rect().size / 2)
			await quadros(5)
	conferir(
		"sala -> escolha final",
		(
			gm.cena_atual == "escolha_final"
			and gm.pontuacao_total() == 2700
			and gm.pistas.size() == 24
		),
		[gm.cena_atual, gm.pontuacao_total()]
	)
	var cad: Control = current_scene.get_node("Caderno")
	cad.abrir(gm.conteudo_do_caderno())
	await quadros(3)
	conferir("24 objetos viram 13 anotações", cad.get_node("%Lista").get_child_count() == 13)
	await foto("z_caderno")
	cad.fechar()
	gm.cenas_concluidas.clear()
	gm.pistas.clear()
	gm.cena_atual = ""
	gm._carregar_save()
	conferir("save das tres buscas", gm.pistas.size() == 24 and gm.pontos_por_cena.size() == 3)
