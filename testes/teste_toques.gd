extends "res://testes/base.gd"
## Toques dentro e fora de cada área da Sala, em 1x e 2x. Fases: toques, regras e fotos.

var c: Node
var m: Node2D
var hud: Node
var jogo: Node
const EXU := Rect2(548.65, 277.95, 88, 88)


func testar() -> void:
	jogo = root.get_node("GameManager")
	conferir(
		"save isolado com 16 pistas na Sala", jogo.cena_atual == "sala" and jogo.pistas.size() == 16
	)
	await botao(current_scene.get_node("%Continuar"))
	await quadros(8)
	c = current_scene
	m = c.get_node("Mundo")
	hud = c.get_node("HUD")
	if args[0] == "fotos":
		await fotos()
	elif args[0] == "toques":
		await toques()
	else:
		await regras()


func contornos() -> Node2D:
	var n := Node2D.new()
	m.add_child(n)
	for o in c._objetos:
		n.add_child(caixa(o.hitbox, Color(0, 1, 0.3)))
		n.add_child(caixa(o.caixa, Color(1, 0.9, 0, 0.8), 1.0))
	n.add_child(caixa(EXU, Color(0, 0.8, 1)))
	return n


func caixa(r: Rect2, cor: Color, w := 2.0) -> Line2D:
	var l := Line2D.new()
	l.closed = true
	l.width = w
	l.default_color = cor
	l.points = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	return l


func fotos() -> void:
	await foto("1_abertura")
	await botao(aviso_botao(0))
	await create_timer(0.5).timeout
	await foto("2_busca")
	var h: CanvasLayer = hud as CanvasLayer
	h.visible = false
	await foto("2b_sem_hud")
	var n := contornos()
	await foto("3_contornos_sem_hud")
	h.visible = true
	await foto("3_contornos")
	n.queue_free()
	var k := 0
	for p: Vector2 in [
		Vector2(0, 0),
		Vector2(-1280, 0),
		Vector2(0, -720),
		Vector2(-1280, -720),
		Vector2(-640, -720)
	]:
		k += 1
		m._aplicar(2.0, m.origem() + p)
		h.visible = false
		await foto("4_zoom2x_%d" % k)
		h.visible = true
	m._aplicar(1.0, m.origem())
	for o in c._objetos.duplicate():
		await clicar(na_cena(o.hitbox.get_center()))
		conferir("achou " + o.id, o.achado)
		if o == c._objetos[-1]:
			break
		await botao(aviso_botao(0))
	conferir("7 acertos sem final; 8 so depois do aviso", jogo.cena_atual == "sala")
	await botao(aviso_botao(0))
	await create_timer(1.3).timeout
	conferir("900 na Sala", c._partida.pontos == 900, c._partida.pontos)
	await foto("5_vitoria")
	hud.get_node("%Aviso").hide()
	paused = false
	for i in 300:
		if (
			c._efeitos.get_child_count() == 0
			and c._objetos.all(func(x: Node) -> bool: return x.modulate.a < 0.01)
		):
			break
		await quadros(1)
	conferir(
		"objetos e textos sumiram",
		(
			c._efeitos.get_child_count() == 0
			and c._objetos.all(func(x: Node) -> bool: return x.modulate.a < 0.01)
		)
	)
	await foto("6_apos_coleta")
	conferir(
		"exu permanece", c._enfeites.get_child_count() == 1 and c._enfeites.get_child(0).visible
	)
	hud.get_node("%Aviso").show()
	paused = true
	await quadros(3)
	await botao(aviso_botao(0))
	await quadros(8)
	conferir(
		"envelope no fundo da Sala, 24 pistas",
		(
			jogo.cena_atual == "escolha_final"
			and jogo.pistas.size() == 24
			and current_scene._fundo.texture == c_fundo()
		)
	)
	await foto("7_envelope")
	await toque()
	await create_timer(0.7).timeout
	await foto("8_escolha")
	await botao(opcoes().get_child(0))
	await quadros(10)
	conferir("floresta", current_scene._fundo.texture.resource_path.ends_with("floresta.jpg"))
	await foto("9_floresta_laudo")


func c_fundo() -> Texture2D:
	return load("res://assets/cenarios/fundo_investigacao.webp")


func previsto(p: Vector2) -> String:
	var t: Vector2 = m.transform * p
	var o: Vector2 = m.origem()
	if not Rect2(o, Vector2(1280, 720)).has_point(t):
		return "moldura"
	for n: String in [
		"Area/PainelTopo",
		"%BotaoPausa",
		"Area/PainelLista",
		"%BotaoDica",
		"%BotaoCaderno",
		"%BotaoZoom"
	]:
		if hud.get_node(n).get_global_rect().has_point(t):
			return "HUD"
	for o2 in c._objetos:
		if Rect2(o2.hitbox).has_point(p):
			return o2.id
	for o2 in c._objetos:
		if Rect2(o2.caixa).has_point(p):
			return o2.id
	return "exu" if EXU.has_point(p) else "erro"


func sonda(p: Vector2, z: float) -> String:
	var trf: Transform2D = m.transform
	c._partida._erros_seguidos = 0
	var e := previsto(p)
	if e == "HUD" or e == "moldura":
		return e
	await clicar(trf * p)
	var r := "nada"
	for o in c._objetos:
		if o.achado:
			r = o.id
	if r == "nada" and c._partida._erros_seguidos == 1:
		r = "erro"
	elif r == "nada" and is_instance_valid(c._fala_na_tela):
		r = "exu"
	if hud.get_node("%Aviso").visible:
		await botao(aviso_botao(0))
	if r != "erro":
		c._preparar_partida()
		c._jogando = true
		c._fala_na_tela = null
		await quadros(1)
	else:
		c._partida._erros_seguidos = 0
	m._parar_animacao()
	m._aplicar(z, trf.origin)
	return r


func toques() -> void:
	await botao(aviso_botao(0))
	var alvos := {}
	for o in c._objetos:
		alvos[o.id] = o.hitbox
		print(
			(
				"RECT %s %.2f %.2f %.2f %.2f centro %.1f %.1f"
				% [
					o.id,
					o.hitbox.position.x,
					o.hitbox.position.y,
					o.hitbox.size.x,
					o.hitbox.size.y,
					o.caixa.get_center().x,
					o.caixa.get_center().y
				]
			)
		)
	alvos["exu"] = EXU
	var ids: Array = alvos.keys()
	for i in ids.size():
		conferir(
			"minimo 88 e dentro da cena " + ids[i],
			(
				alvos[ids[i]].size.x > 87.99
				and alvos[ids[i]].size.y > 87.99
				and Rect2(0, 0, 1280, 720).encloses(alvos[ids[i]])
			)
		)
		for j in range(i + 1, ids.size()):
			if alvos[ids[i]].intersects(alvos[ids[j]]):
				print(
					"SOBREPOE ",
					ids[i],
					" x ",
					ids[j],
					" ",
					alvos[ids[i]].intersection(alvos[ids[j]])
				)
	var pts := []
	for id: String in ids:
		var r: Rect2 = alvos[id]
		var g := r.get_center()
		pts.append([id + " centro", g, id])
		for d: Array in [
			["esq", Vector2(r.position.x, g.y), Vector2(1, 0)],
			["dir", Vector2(r.end.x, g.y), Vector2(-1, 0)],
			["cima", Vector2(g.x, r.position.y), Vector2(0, 1)],
			["baixo", Vector2(g.x, r.end.y), Vector2(0, -1)]
		]:
			pts.append([id + " dentro " + d[0], d[1] + d[2], id])
			pts.append([id + " fora " + d[0], d[1] - d[2], ""])
	for x: float in [821.0, 821.9, 822.1, 822.4, 822.7, 822.9, 823.0, 824.0]:
		pts.append(["folga corpo/papeis x=%.1f" % x, Vector2(x, 530), ""])
	for y: float in [504.0, 504.6, 504.8, 504.9, 505.0, 505.1, 506.0]:
		pts.append(["folga vaso/corpo y=%.1f" % y, Vector2(702, y), ""])
	for x: float in [468.0, 470.0, 470.4, 470.6, 472.0, 474.0, 476.0, 476.8, 477.0, 478.0]:
		pts.append(["folga velas/cabeca x=%.1f" % x, Vector2(x, 555), ""])
	for z: float in [1.0, 2.0]:
		var n := {}
		for p: Array in pts:
			m._aplicar(z, m.origem() + Vector2(640, 360) - p[1] * z)
			var e := previsto(p[1])
			var r: String = await sonda(p[1], z)
			n[r] = n.get(r, 0) + 1
			conferir(
				"%.0fx %s %s" % [z, p[0], p[1]],
				r == e and (p[2] == "" or r == p[2] or r == "HUD"),
				"esperado %s, obtido %s" % [e, r]
			)
			if (
				p[2] == "" and (p[0].begins_with("folga") or r not in ["erro", "HUD"]) and z == 1.0
				or r == "HUD"
			):
				print("SONDA %.0fx %s -> %s" % [z, p[0], r])
		print("SOMA %.0fx %s" % [z, n])
	m._aplicar(1.0, m.origem())
	var inv: Array = c._objetos.duplicate()
	inv.reverse()
	for o in inv:
		await clicar(na_cena(o.hitbox.get_center()))
		conferir("ordem inversa " + o.id, o.achado)
		await botao(aviso_botao(0))
	conferir("ordem inversa 900", c._partida.pontos == 900, c._partida.pontos)


func regras() -> void:
	await botao(aviso_botao(0))
	var p: Object = c._partida
	var ex := EXU.get_center()
	var au: Node = root.get_node("AudioManager")
	var livro: Node = c._objetos[4]
	await clicar(na_cena(livro.hitbox.get_center()))
	await botao(aviso_botao(0))
	au._efeitos["erro"].stop()
	var t0: float = p.tempo
	await clicar(na_cena(ex))
	conferir(
		"exu apos acerto: fala, sem erro, ponto ou pista",
		(
			is_instance_valid(c._fala_na_tela)
			and p._erros_seguidos == 0
			and p.pontos == 100
			and p._acertos_seguidos == 1
			and c._pistas_achadas.size() == 1
			and not au._efeitos["erro"].playing
		)
	)
	await quadros(20)
	conferir("cronometro segue", p.tempo < t0 and p.tempo > t0 - 3)
	await clicar(na_cena(c._objetos[5].hitbox.get_center()))
	await botao(aviso_botao(0))
	conferir("combo mantido", p.pontos == 220, p.pontos)
	var vz := Vector2(1000, 430)
	await clicar(na_cena(vz))
	await clicar(na_cena(vz))
	conferir("dois erros", p._erros_seguidos == 2 and au._efeitos["erro"].playing)
	await create_timer(3.2).timeout
	au._efeitos["erro"].stop()
	var t1: float = p.tempo
	await clicar(na_cena(ex))
	conferir(
		"exu apos dois erros",
		(
			p._erros_seguidos == 2
			and p.tempo > t1 - 1
			and not au._efeitos["erro"].playing
			and is_instance_valid(c._fala_na_tela)
		)
	)
	t1 = p.tempo
	await clicar(na_cena(vz))
	conferir(
		"proximo erro e o terceiro: -5 s",
		p._erros_seguidos == 0 and t1 - p.tempo > 4.9 and t1 - p.tempo < 6,
		t1 - p.tempo
	)
	await botao(hud.get_node("%BotaoPausa"))
	t1 = p.tempo
	conferir("pausa", paused)
	await create_timer(0.5).timeout
	conferir("tempo parado", p.tempo == t1)
	await botao(hud.get_node("%PausaContinuar"))
	conferir("retoma", not paused and c._jogando)
	await botao(hud.get_node("%BotaoDica"))
	conferir("dica aponta pendente", c._area_dica.visible and not c._id_da_dica.is_empty())
	await botao(hud.get_node("%BotaoCaderno"))
	var cad: Control = hud.find_child("Caderno", true, false)
	conferir(
		"caderno: 9 completas e 2 parciais (faca e livro)",
		cad.visible and cad.get_node("%Lista").get_child_count() == 11,
		cad.get_node("%Lista").get_child_count()
	)
	await botao(cad.get_node("%Fechar"))
	conferir("fecha caderno", not paused)
	p.tempo = 0.01
	await quadros(5)
	conferir(
		"derrota",
		hud.get_node("%AvisoTitulo").text == "Tempo esgotado" and jogo.pistas.size() == 16
	)
	await botao(aviso_botao(0))
	conferir(
		"tentar novamente",
		(
			c._jogando
			and c._objetos.size() == 8
			and c._partida.pontos == 0
			and c._partida.tempo > 179
			and jogo.pistas.size() == 16
			and jogo.cena_atual == "sala"
		)
	)
