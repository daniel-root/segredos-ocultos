extends "res://testes/base.gd"
## Cenas narrativas: textos sem corte, escolhas, Caderno na decisão e os dois finais.


func cabe(nome: String) -> void:
	await quadros(3)
	var vr := root.get_visible_rect()
	var area := Rect2((vr.size - Vector2(1280, 720)) / 2, Vector2(1280, 720))
	for n: String in ["Pilha/Painel", "%Escolhas"]:
		var r: Rect2 = caixa_dialogo().get_node(n).get_global_rect()
		conferir(
			"cabe na tela: " + nome + " " + n,
			(
				vr.encloses(r)
				and r.position.x >= area.position.x
				and not r.intersects(current_scene.get_node("BotaoMenu").get_global_rect())
			),
			r
		)
	var t: Label = caixa_dialogo().get_node("%Texto")
	conferir(
		"texto inteiro: " + nome,
		(
			t.get_visible_line_count() >= t.get_line_count()
			and t.size.y + 0.5 >= t.get_minimum_size().y
		),
		[t.get_visible_line_count(), t.get_line_count()]
	)


func testar() -> void:
	var gm: Node = root.get_node("GameManager")
	await botao(current_scene.get_node("%NovoJogo"))
	await quadros(8)
	conferir("abre na rua", gm.cena_atual == "rua" and current_scene.name == "CenaNarrativa")
	conferir(
		"narracao sem retrato nem nome",
		(
			not caixa_dialogo().get_node("%Retrato").visible
			and not caixa_dialogo().get_node("%Nome").visible
			and texto_da_fala().begins_with("Aldeota")
		)
	)
	await cabe("narracao")
	await foto("d1_narracao")
	await toque()
	conferir(
		"Ana Paula com retrato",
		(
			caixa_dialogo().get_node("%Nome").text == "Ana Paula"
			and caixa_dialogo().get_node("%Retrato").visible
			and texto_da_fala().contains("dia longo")
		)
	)
	await cabe("fala")
	await foto("d2_fala")
	await clicar(caixa_dialogo().get_node("Pilha/Painel").get_global_rect().get_center())
	conferir(
		"toque na propria caixa avanca uma fala", texto_da_fala().contains("Babi"), texto_da_fala()
	)
	await tecla()
	await quadros(8)
	conferir(
		"Enter avanca; rua -> banheiro",
		gm.cena_atual == "banheiro" and gm.cenas_concluidas == ["rua"],
		gm.cena_atual
	)
	await foto("d3_banheiro")
	await botao(current_scene.get_node("BotaoMenu"))
	await quadros(8)
	conferir("menu volta ao titulo", current_scene.name == "TelaTitulo")
	gm.cena_atual = ""
	gm.cenas_concluidas.clear()
	gm._carregar_save()
	await botao(current_scene.get_node("%Continuar"))
	await quadros(8)
	conferir(
		"continuar retoma o banheiro do inicio",
		gm.cena_atual == "banheiro" and texto_da_fala().contains("Enfim em casa"),
		texto_da_fala()
	)
	await toque()
	await quadros(8)
	conferir(
		"varanda com POW",
		(
			gm.cena_atual == "varanda"
			and texto_da_fala() == "POW!!"
			and root.get_node("AudioManager")._efeitos["pow"].playing
		)
	)
	await foto("d4_varanda")
	await toque()
	await toque()
	await quadros(8)
	conferir(
		"varanda -> chegada na cozinha",
		gm.cena_atual == "cozinha_chegada" and texto_da_fala().contains("coisa da minha"),
		texto_da_fala()
	)
	await toque()
	conferir(
		"BOOM com som",
		texto_da_fala() == "BOOM!!" and root.get_node("AudioManager")._efeitos["boom"].playing
	)
	await foto("d4b_boom")
	await toque()
	conferir("Minha Oxum", texto_da_fala().contains("Minha Oxum"))
	await cabe("oxum")
	await toque()
	await quadros(8)
	conferir(
		"chegada -> cozinha",
		gm.cena_atual == "cozinha" and current_scene.name == "HiddenObjectScene",
		gm.cena_atual
	)
	conferir("nenhuma pontuacao nas narrativas", gm.pontos_por_cena.is_empty())
	for fim: String in ["laudo", "chamado"]:
		gm.cena_atual = "sala"
		gm.abrir_cena_atual()
		await quadros(8)
		await botao(aviso_botao(0))
		for o in current_scene._objetos.duplicate():
			await clicar(na_cena(o.hitbox.get_center()))
			if not o.pista.is_empty():
				await botao(aviso_botao(0))
		conferir(
			"vitoria leva a escolha final",
			(
				gm.cena_atual == "escolha_final"
				and current_scene.get_node("HUD/%AvisoBotoes").get_child_count() == 2
			)
		)
		await botao(aviso_botao(0))
		await quadros(8)
		conferir(
			"abre o envelope",
			texto_da_fala().contains("envelope") and opcoes().get_child_count() == 0
		)
		await toque()
		conferir(
			"bilhete e tres opcoes",
			(
				texto_da_fala().contains("Mãe Jandira")
				and opcoes().get_child_count() == 3
				and not caixa_dialogo().get_node("%Continuar").visible
			)
		)
		await cabe("escolha " + fim)
		await foto("d5_escolha")
		for i in 3:
			await clicar(opcoes().get_child(0).get_global_rect().get_center())
		conferir(
			"toques rapidos nao escolhem",
			gm.cena_atual == "escolha_final" and opcoes().get_child_count() == 3
		)
		await create_timer(0.7).timeout
		await clicar(no_quadro(Vector2(60, 60)))
		await tecla()
		conferir(
			"toque fora nao escolhe",
			gm.cena_atual == "escolha_final" and opcoes().get_child_count() == 3
		)
		var cad: Control = current_scene.get_node("Caderno")
		await botao(opcoes().get_child(2))  # rever_caderno
		conferir(
			"opcao 3 abre o caderno com as 4 anotações da Sala",
			cad.visible and paused and cad.get_node("%Lista").get_child_count() == 4
		)
		await foto("d5b_caderno")
		await create_timer(0.7).timeout
		await clicar(no_quadro(Vector2(60, 60)))
		await tecla()
		await clicar(opcoes().get_child(0).get_global_rect().get_center())
		conferir(
			"nada passa por baixo do caderno", gm.cena_atual == "escolha_final" and cad.visible
		)
		await botao(cad.get_node("%Fechar"))
		conferir(
			"fechar volta a decisao",
			(
				not cad.visible
				and not paused
				and opcoes().get_child_count() == 3
				and texto_da_fala().contains("Mãe Jandira")
				and current_scene._respostas.is_empty()
			)
		)
		await create_timer(0.7).timeout
		await botao(opcoes().get_child(0 if fim == "laudo" else 1))
		await quadros(8)
		conferir(
			"abre " + fim,
			gm.cena_atual == fim and not texto_da_fala().is_empty(),
			[gm.cena_atual, texto_da_fala()]
		)
		await cabe(fim)
		await foto("d6_" + fim)
		var lido := texto_da_fala()
		await toque()
		for passo in 20:
			if texto_da_fala().contains("a mata"):
				break
			lido += texto_da_fala()
			await cabe("%s %d" % [fim, passo])
			await toque()
		conferir(
			"trecho central do final " + fim,
			lido.contains("causa indeterminada" if fim == "laudo" else "Entra, minha filha")
		)
		conferir("gancho da mata", texto_da_fala().contains("a mata"))
		await toque()
		await quadros(4)
		conferir(
			"fim do capitulo",
			(
				texto_da_fala().begins_with("Fim do cap")
				and texto_da_fala().ends_with("900")
				and texto_da_fala().contains("O " + fim.capitalize())
			),
			texto_da_fala()
		)
		await cabe("fim")
		await foto("d7_fim")
		var sv: Dictionary = save_no_disco()
		conferir(
			"save guarda a escolha",
			sv.escolhas == {"escolha_final/final": fim} and sv.cena_atual == fim,
			sv.escolhas
		)
		gm.escolhas = {}
		gm.cena_atual = ""
		gm._carregar_save()
		conferir("recarrega escolha e final", gm.cena_atual == fim and gm.escolhas.size() == 1)
		await toque()
		await quadros(4)
		var mapa: Control = current_scene._mapa
		conferir(
			"mapa da jornada com destino",
			(
				mapa.visible
				and not mapa._destino.text.is_empty()
				and mapa._capitulos.get_child_count() == 2
			)
		)
		conferir(
			"mapa cabe",
			root.get_visible_rect().encloses(mapa.get_child(1).get_child(0).get_global_rect())
		)
		await foto("d7b_mapa")
		await botao(mapa.get_child(1).get_child(0).get_child(0).get_child(-1))
		await quadros(8)
		conferir("volta ao titulo", current_scene.name == "TelaTitulo")
	gm.novo_jogo()
	gm.pistas.assign(["sala/livro", "sala/nao_existe", "torto"])
	conferir(
		"pistas: salvas + extras, sem repetir nem quebrar",
		(
			gm.objetos_achados(["cozinha/celular", "sala/livro"] as Array[String]).keys()
			== ["sala/livro", "cozinha/celular"]
		)
	)
	gm.novo_jogo()
	# caixa isolada: 3 escolhas, ramo com falas, "volta", texto no limite
	gm.cena_atual = "rua"
	gm.abrir_cena_atual()
	await quadros(8)
	var feitas: Array = []
	caixa_dialogo().escolha_feita.connect(func(f: String, e: String) -> void: feitas.append([f, e]))
	var longo := "Mãe de santo, perícia e recortes, tudo junto na mesma mesa. ".repeat(5).left(260)
	(
		caixa_dialogo()
		. tocar(
			[
				{
					"id": "p",
					"quem": "ana_paula",
					"texto": longo,
					"escolhas":
					[
						{
							"id": "a",
							"texto":
							"Isso é prova, e prova a gente registra. Vou chamar a perícia agora mesmo e deixar tudo anotado."
						},
						{"id": "b", "texto": "Sigo o rastro.", "falas": [{"texto": "ramo b"}]},
						{
							"id": "c",
							"texto": "Calma, deixa eu pensar.",
							"volta": true,
							"falas": [{"texto": "pensando"}]
						}
					]
				},
				{"texto": "depois"}
			]
		)
	)
	await cabe("3 escolhas com texto no limite")
	await foto("d8_tres")
	await create_timer(0.7).timeout
	await botao(opcoes().get_child(2))
	conferir(
		"volta: fala",
		texto_da_fala() == "pensando" and opcoes().get_child_count() == 0,
		texto_da_fala()
	)
	await toque()
	conferir(
		"volta: pergunta de novo, sem gravar", opcoes().get_child_count() == 3 and feitas.is_empty()
	)
	await create_timer(0.7).timeout
	await botao(opcoes().get_child(1))
	conferir("ramo b", texto_da_fala() == "ramo b" and feitas == [["p", "b"]])
	await toque()
	conferir("segue o fluxo depois do ramo", texto_da_fala() == "depois")
	# F6 em cada tela com save em outra
	gm.cena_atual = "sala"
	change_scene_to_file("res://cenas/cena_narrativa.tscn")
	await quadros(8)
	conferir("F6 narrativa", gm.cena_atual == "rua")
	change_scene_to_file("res://cenas/hidden_object_scene.tscn")
	await quadros(8)
	conferir("F6 busca", gm.cena_atual == "cozinha")
