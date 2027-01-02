extends "res://testes/base.gd"
## Passagem de tempo da Cozinha. Fases: antes (sai no meio) e depois (retoma).


func testar() -> void:
	var gm: Node = root.get_node("GameManager")
	if args[0] == "antes":
		await passagem1(gm)
	else:
		await passagem2(gm)


func passagem1(gm: Node) -> void:
	gm.novo_jogo()
	gm.cena_atual = "cozinha"
	gm.abrir_cena_atual()
	await quadros(8)
	await botao(aviso_botao(0))
	var c: Node = current_scene
	for o in c._objetos.duplicate():
		await clicar(na_cena(o.hitbox.get_center()))
		await botao(aviso_botao(0))
	await foto("cozinha_fim")
	await botao(aviso_botao(0))
	await quadros(8)
	conferir(
		"abre a passagem",
		(
			gm.cena_atual == "passagem_cozinha"
			and gm.pistas.size() == 8
			and gm.pontuacao_total() == 900
		)
	)
	await toque()
	await quadros(5)
	await toque()
	await quadros(5)
	conferir("no meio da passagem", texto_da_fala().contains("tempo todo"), texto_da_fala())


func passagem2(gm: Node) -> void:
	conferir(
		"save no meio",
		(
			gm.cena_atual == "passagem_cozinha"
			and gm.pistas.size() == 8
			and gm.pontuacao_total() == 900
		),
		gm.cena_atual
	)
	await botao(current_scene.get_node("%Continuar"))
	await quadros(8)
	conferir(
		"retoma na passagem",
		current_scene.name == "CenaNarrativa" and gm.cena_atual == "passagem_cozinha"
	)
	var l: Array = await ler_ate_sair(gm)
	await quadros(8)
	conferir(
		"6 falas, com a decisao no fim",
		l.size() == 6 and str(l[-1]) == "“Chega de esperar. Vou lá ver com meus próprios olhos.”",
		l
	)
	conferir(
		"segue para o corredor sem pontuar de novo",
		gm.cena_atual == "corredor" and gm.pontuacao_total() == 900 and gm.pistas.size() == 8,
		[gm.cena_atual, gm.pontuacao_total()]
	)
