extends "res://testes/base.gd"
## Capítulo inteiro. Fases: joga, relaxado, laudo, chamado e reabre.


func testar() -> void:
	var gm: Node = root.get_node("GameManager")
	var fase: String = args[0]
	if fase == "joga":
		await joga(gm)
	elif fase == "relaxado":
		await relaxado(gm)
	elif fase == "reabre":
		await reabre(gm)
	else:
		await final(gm, fase)


func joga(gm: Node) -> void:
	await botao(current_scene.get_node("%NovoJogo"))
	await quadros(8)
	var ordem: Array = []
	var falas: Array = []
	while current_scene.name == "CenaNarrativa" and ordem.size() < 9:
		ordem.append(gm.cena_atual)
		falas.append_array(await ler_ate_sair(gm))
		await quadros(6)
	conferir(
		"POW antes do BOOM",
		falas.find("POW!!") >= 0 and falas.find("POW!!") < falas.find("BOOM!!"),
		falas
	)
	for cena: String in ["cozinha", "corredor", "sala"]:
		while (
			current_scene.name == "CenaNarrativa"
			and gm.cena_atual != "escolha_final"
			and ordem.size() < 12
		):
			ordem.append(gm.cena_atual)
			if gm.cena_atual == "passagem_cozinha":
				await foto("passagem")
				var sv: Dictionary = save_no_disco()
				conferir(
					"save aponta para a passagem, com 8 pistas",
					sv.cena_atual == "passagem_cozinha" and sv.pistas.size() == 8
				)
			await ler_ate_sair(gm)
			await quadros(6)
		var c: Node = current_scene
		var hud: Node = c.get_node("HUD")
		ordem.append(gm.cena_atual)
		conferir("abre " + cena, gm.cena_atual == cena and c.name == "HiddenObjectScene")
		var antes: int = gm.pistas.size()
		await botao(aviso_botao(0))
		for o in c._objetos.slice(0, 2).duplicate():
			await clicar(na_cena(o.hitbox.get_center()))
			await botao(aviso_botao(0))
		c._partida.tempo = 0.01
		await quadros(4)
		conferir(
			"derrota em " + cena,
			(
				hud.get_node("%AvisoTitulo").text == "Tempo esgotado"
				and gm.pistas.size() == antes
				and gm.cena_atual == cena
			)
		)
		await foto(cena + "_derrota")
		await botao(aviso_botao(0))
		conferir(
			"tentar de novo em " + cena,
			(
				c._jogando
				and c._objetos.size() == 8
				and c._partida.pontos == 0
				and c._partida.tempo > 179.0
				and gm.pistas.size() == antes
			)
		)
		var n := 0
		for o in c._objetos.duplicate():
			n += 1
			await clicar(na_cena(o.hitbox.get_center()))
			var at: Label = hud.get_node("%AvisoTexto")
			conferir(
				"pista na tela %s/%s" % [cena, o.id],
				(
					at.text == o.pista
					and inteiro(at)
					and root.get_visible_rect().encloses(
						hud.get_node("Aviso/Centro/Painel").get_global_rect()
					)
					and hud.get_node("%AvisoImagem").texture == o.icone
				)
			)
			if n == 8:
				conferir(
					"%s: nada avanca antes de fechar a 8a pista" % cena,
					gm.cena_atual == cena and not gm.cenas_concluidas.has(cena)
				)
			await botao(aviso_botao(0))
			if n == 7:
				conferir(
					"%s: com 7 objetos nao avanca" % cena,
					gm.cena_atual == cena and not hud.get_node("%Aviso").visible and c._jogando
				)
		conferir(
			"%s: 900 pontos" % cena,
			c._partida.pontos == 900 and gm.pontos_por_cena[cena] == 900,
			c._partida.pontos
		)
		await botao(aviso_botao(0))
		await quadros(8)
	ordem.append(gm.cena_atual)
	print("ORDEM ", ordem)
	conferir(
		"ordem do capitulo",
		(
			ordem
			== [
				"rua",
				"banheiro",
				"varanda",
				"cozinha_chegada",
				"cozinha",
				"passagem_cozinha",
				"corredor",
				"sala",
				"escolha_final"
			]
		)
	)
	var unicas := {}
	for p: String in gm.pistas:
		unicas[p] = true
	conferir("24 pistas unicas", gm.pistas.size() == 24 and unicas.size() == 24)
	conferir("2700", gm.pontuacao_total() == 2700)


func final(gm: Node, fim: String) -> void:
	conferir(
		"processo novo: progresso",
		(
			gm.cena_atual == "escolha_final"
			and gm.pistas.size() == 24
			and gm.pontuacao_total() == 2700
			and gm.escolhas.is_empty()
		),
		[gm.cena_atual, gm.pistas.size()]
	)
	await botao(current_scene.get_node("%Continuar"))
	await quadros(8)
	await toque()
	await create_timer(0.7).timeout
	conferir("escolha com 3 opcoes", opcoes().get_child_count() == 3)
	await foto("escolha")
	await botao(opcoes().get_child(2))
	var cad: Control = current_scene.get_node("Caderno")
	conferir("rever abre caderno", cad.visible)
	var conteudo: Dictionary = gm.conteudo_do_caderno()
	conferir(
		"24 objetos, 13 anotações completas",
		gm.objetos_achados().size() == 24 and conteudo.completas == 13 and conteudo.total == 13
	)
	await conferir_cartoes(cad, conteudo, "caderno na escolha")
	await botao(cad.get_node("%Fechar"))
	conferir(
		"rever nao escolhe",
		(
			gm.cena_atual == "escolha_final"
			and gm.escolhas.is_empty()
			and opcoes().get_child_count() == 3
		)
	)
	await create_timer(0.7).timeout
	await botao(opcoes().get_child(0 if fim == "laudo" else 1))
	await quadros(8)
	conferir(
		"abre o final",
		gm.cena_atual == fim and gm.escolhas == {"escolha_final/final": fim},
		gm.escolhas
	)
	for i in 12:
		if texto_da_fala().begins_with("Fim do cap"):
			break
		conferir("final texto %d" % i, inteiro(caixa_dialogo().get_node("%Texto")))
		await foto("%s_%d" % [fim, i])
		await toque()
		await quadros(4)
	conferir("fim 2700", texto_da_fala().ends_with("2700"), texto_da_fala())
	await foto(fim + "_fim")
	await toque()
	await quadros(4)
	var mapa: Control = current_scene._mapa
	var j: Dictionary = ler_json("res://dados/mapa_jornada.json")
	conferir(
		"mapa destino certo",
		mapa.visible and mapa._destino.text == j.proximo_destino[fim] and inteiro(mapa._destino),
		mapa._destino.text
	)
	print("DESTINO ", mapa._destino.text)
	await foto(fim + "_mapa")


func reabre(gm: Node) -> void:
	print(
		"SAVE ",
		gm.cena_atual,
		" ",
		gm.escolhas,
		" pistas ",
		gm.pistas.size(),
		" pontos ",
		gm.pontuacao_total()
	)
	conferir(
		"escolha persiste",
		(
			gm.escolhas.get("escolha_final/final", "") == gm.cena_atual
			and gm.cena_atual in ["laudo", "chamado"]
			and gm.pistas.size() == 24
		)
	)
	await botao(current_scene.get_node("%Continuar"))
	await quadros(8)
	conferir(
		"continuar abre o final",
		current_scene.name == "CenaNarrativa" and not texto_da_fala().is_empty(),
		texto_da_fala()
	)


func relaxado(gm: Node) -> void:
	gm.novo_jogo()
	gm.definir_modo_relaxado(true)
	for cena: String in ["cozinha", "corredor", "sala"]:
		gm.cena_atual = cena
		gm.abrir_cena_atual()
		await quadros(8)
		var c: Node = current_scene
		var hud: Node = c.get_node("HUD")
		await botao(aviso_botao(0))
		var t0: float = c._partida.tempo
		await create_timer(1.1).timeout
		var vazio := Vector2(640, 90)
		for i in 3:
			await clicar(na_cena(vazio))
		conferir(
			"relaxado %s sem tempo nem penalidade" % cena,
			(
				c._partida.tempo == t0
				and not hud.get_node("%Tempo").visible
				and c._objeto_em(vazio) == null
			)
		)
		if cena == "cozinha":
			for o in c._objetos.slice(0, 3).duplicate():
				await clicar(na_cena(o.hitbox.get_center()))
				await botao(aviso_botao(0))
			await botao(hud.get_node("%BotaoPausa"))
			conferir("pausa", paused)
			gm.abrir_titulo()
			await quadros(8)
			conferir(
				"sair no meio: pistas da busca nao salvas",
				gm.pistas.is_empty() and gm.cena_atual == "cozinha"
			)
			await botao(current_scene.get_node("%Continuar"))
			await quadros(8)
			c = current_scene
			conferir(
				"retomar recomeca a busca com 8",
				c.name == "HiddenObjectScene" and c._objetos.size() == 8 and gm.modo_relaxado
			)
			await botao(aviso_botao(0))
		for o in c._objetos.duplicate():
			await clicar(na_cena(o.hitbox.get_center()))
			await botao(aviso_botao(0))
		conferir("relaxado %s 900" % cena, c._partida.pontos == 900, c._partida.pontos)
	conferir("relaxado 2700", gm.pontuacao_total() == 2700)
