extends "res://testes/base.gd"
## Busca da Sala do começo ao fim: HUD, Exu neutro, combo, erros, dica, pausa, modo
## relaxado, derrota, vitória e save.


func testar() -> void:
	var gm: Node = root.get_node("GameManager")
	conferir("titulo abre", current_scene.name == "TelaTitulo")
	conferir("sem Continuar", not current_scene.get_node("%Continuar").visible)
	await foto("1_titulo")
	await botao(current_scene.get_node("%NovoJogo"))
	for i in 200:
		if current_scene != null and current_scene.name == "CenaNarrativa":
			break
		await process_frame
	await quadros(5)
	conferir(
		"novo jogo abre a rua", current_scene.name == "CenaNarrativa" and gm.cena_atual == "rua"
	)
	gm.cena_atual = "sala"
	gm.abrir_cena_atual()
	await quadros(8)
	var c: Node = current_scene
	conferir("abre busca", c.name == "HiddenObjectScene")
	conferir("pausada na abertura", paused and c.get_node("HUD/%Aviso").visible)
	await foto("2_abertura")
	await botao(aviso_botao(0))
	conferir("comecou", c._jogando and not paused)
	await foto("3_jogando")
	var hud: Node = c.get_node("HUD")
	var vr: Vector2 = root.get_visible_rect().size
	# HUD x hitboxes, e HUD dentro da tela
	for n: String in [
		"Area/PainelTopo",
		"%BotaoPausa",
		"Area/PainelLista",
		"%BotaoDica",
		"%BotaoCaderno",
		"%BotaoZoom"
	]:
		var r: Rect2 = hud.get_node(n).get_global_rect()
		conferir("HUD na tela " + n, Rect2(Vector2.ZERO, vr).encloses(r), r)
		for o in c._objetos:
			conferir(
				"HUD x " + o.id,
				not r.intersects(Rect2(na_cena(o.hitbox.position), o.hitbox.size)),
				n
			)
	conferir(
		"cena centralizada",
		c.get_node("Mundo").position == ((vr - Vector2(1280, 720)) / 2).round(),
		c.get_node("Mundo").position
	)
	if vr.x > 1300:
		await clicar(Vector2(60, 400))
		await clicar(Vector2(vr.x - 60, 400))
		conferir("moldura neutra", c._partida._erros_seguidos == 0)
	var hb: Array = [
		"Area/PainelTopo",
		"%BotaoPausa",
		"Area/PainelLista",
		"%BotaoDica",
		"%BotaoCaderno",
		"%BotaoZoom"
	]
	for i in hb.size():
		for j in range(i + 1, hb.size()):
			conferir(
				"HUD sem sobrepor %s %s" % [hb[i], hb[j]],
				not hud.get_node(hb[i]).get_global_rect().intersects(
					hud.get_node(hb[j]).get_global_rect()
				)
			)
	conferir(
		"botao caderno >= 88",
		(
			hud.get_node("%BotaoCaderno").size.y >= 88
			and hud.get_node("%BotaoCaderno").size.x <= 160.5
		),
		hud.get_node("%BotaoCaderno").size
	)
	# --- caderno
	var cad: Control = hud.get_node("%Caderno")
	var tc: float
	await botao(hud.get_node("%BotaoCaderno"))
	tc = c._partida.tempo
	conferir(
		"caderno vazio",
		(
			cad.visible
			and paused
			and cad.get_node("%Lista").get_child_count() == 1
			and cad.get_node("%Lista").get_child(0).text.begins_with("Nenhuma")
		)
	)
	await foto("3c_caderno_vazio")
	hud.abrir_pausa()
	conferir("pausa nao abre sobre o caderno", not hud.get_node("%Pausa").visible)
	await clicar(na_cena(c._objetos[4].hitbox.get_center()))
	await quadros(15)
	conferir("caderno para tempo e cliques", c._partida.tempo == tc and c._partida.pontos == 0)
	await botao(cad.get_node("%Fechar"))
	conferir("caderno fecha", not cad.visible and not paused and c._jogando)
	# --- exu neutro
	var exu := na_cena(Vector2(592, 322))
	var vazio := na_cena(Vector2(1000, 600))
	await clicar(exu)
	conferir(
		"exu nao conta", c._partida._erros_seguidos == 0 and c._partida.pontos == 0 and not paused
	)
	await clicar(exu)
	await clicar(exu)
	conferir(
		"fala do exu, sem duplicar",
		(
			c._efeitos.get_child_count() == 1
			and c._efeitos.get_child(0).text == "“Isso é da fé da casa. Melhor não mexer.”"
		),
		c._efeitos.get_child_count()
	)
	var fr: Rect2 = Rect2(c._efeitos.get_child(0).position, c._efeitos.get_child(0).size)
	conferir("fala dentro da cena", Rect2(0, 0, 1280, 720).encloses(fr), fr)
	await foto("3b_fala_exu")
	await clicar(na_cena(c._objetos[4].hitbox.get_center()))  # livro
	conferir("1o acerto 100", c._partida.pontos == 100, c._partida.pontos)
	await foto("3d_pista_livro")
	await botao(aviso_botao(0))
	await clicar(exu)
	await tocar(na_cena(c._objetos[5].hitbox.get_center()))  # faca por toque
	await botao(aviso_botao(0))
	conferir("exu nao quebra combo; toque funciona", c._partida.pontos == 220, c._partida.pontos)
	await clicar(vazio)
	await clicar(vazio)
	for i in 3:
		await clicar(exu)
	conferir(
		"exu nao soma nem zera erros", c._partida._erros_seguidos == 2, c._partida._erros_seguidos
	)
	var t0: float = c._partida.tempo
	await clicar(vazio)
	conferir("3o erro tira 5 s", absf(t0 - c._partida.tempo - 5.0) < 0.6, t0 - c._partida.tempo)
	await foto("4_penalidade")
	# --- dica
	await botao(hud.get_node("%BotaoDica"))
	conferir(
		"dica visivel e recarregando",
		c._area_dica.visible and hud.get_node("%BotaoDica").disabled,
		hud.get_node("%BotaoDica").text
	)
	conferir(
		"dica cobre o objeto inteiro",
		(
			(
				c._area_dica.position.distance_to(c._objetos[0].hitbox.get_center())
				+ c._objetos[0].hitbox.size.length() / 2
			)
			<= c._area_dica._raio + 0.01
		)
	)
	await foto("5_dica")
	Engine.time_scale = 10.0
	await create_timer(3.2).timeout
	conferir("dica some em 3 s", not c._area_dica.visible)
	conferir("ainda recarrega", hud.get_node("%BotaoDica").disabled)
	await create_timer(28.0).timeout
	Engine.time_scale = 1.0
	conferir("dica volta em 30 s", not hud.get_node("%BotaoDica").disabled)
	# --- pausa e relaxado
	await botao(hud.get_node("%BotaoPausa"))
	conferir("pausa", paused and hud.get_node("%Pausa").visible)
	t0 = c._partida.tempo
	await quadros(20)
	conferir("tempo parado na pausa", c._partida.tempo == t0)
	await foto("6_pausa")
	await botao(hud.get_node("%ModoRelaxado"))
	conferir(
		"relaxado liga e esconde tempo", gm.modo_relaxado and not hud.get_node("%Tempo").visible
	)
	await botao(hud.get_node("%PausaContinuar"))
	await quadros(10)
	conferir("relaxado nao conta tempo", c._partida.tempo == t0 and not paused)
	for i in 3:
		await clicar(vazio)
	conferir("relaxado sem penalidade", c._partida.tempo == t0)
	await botao(hud.get_node("%BotaoPausa"))
	await botao(hud.get_node("%ModoRelaxado"))
	await botao(hud.get_node("%PausaContinuar"))
	conferir("relaxado desliga", not gm.modo_relaxado)
	# --- pista e falha
	await clicar(na_cena(c._objetos[0].hitbox.get_center()))
	conferir("pista pausa", paused and hud.get_node("%Aviso").visible)
	await foto("7_pista")
	await botao(aviso_botao(0))
	c._partida.tempo = 0.05
	await create_timer(0.3).timeout
	conferir(
		"falha",
		(
			hud.get_node("%Aviso").visible
			and hud.get_node("%AvisoTitulo").text == "Tempo esgotado"
			and hud.get_node("%Tempo").text == "0:00"
		)
	)
	await foto("8_falha")
	hud.abrir_caderno(gm.conteudo_do_caderno())
	conferir("caderno nao abre sobre a falha", not cad.visible)
	conferir("falha nao salva pista", gm.pistas.is_empty())
	await botao(aviso_botao(0))
	conferir(
		"retry zera",
		(
			c == current_scene
			and c._jogando
			and c._partida.pontos == 0
			and c._partida.tempo > 179.0
			and c._objetos.size() == 8
			and c.get_node("Mundo/Objetos").get_child_count() == 8
		)
	)
	# --- hitboxes: nenhum pixel pertence a duas
	var dup := 0
	for x in range(0, 1280, 2):
		for y in range(0, 720, 2):
			var n := 0
			for o in c._objetos:
				if o.hitbox.has_point(Vector2(x, y)):
					n += 1
			if n > 1:
				dup += 1
	conferir("sem pixel duplo", dup == 0, dup)
	# --- bordas cadaver x vaso x papeis
	for par: Array in [
		[701, 503, "vaso"],
		[600, 499, "cadaver"],
		[826, 560, "cadaver"],
		[701, 506, "cadaver"],
		[824, 520, "papeis"],
		[820, 520, "cadaver"],
		[700, 620, "cadaver"]
	]:
		var o: Node = c._objeto_em(Vector2(par[0], par[1]))
		conferir("borda %s" % str(par), o != null and o.id == par[2], "nada" if o == null else o.id)
	# pixels visiveis que nao acertam o proprio objeto
	for o in c._objetos:
		var s: Sprite2D = o.get_child(0)
		var im: Image = s.texture.get_image()
		if im.is_compressed():
			im.decompress()
		var total := 0
		var fora := 0
		var outro := 0
		for x in range(0, im.get_width(), 3):
			for y in range(0, im.get_height(), 3):
				if im.get_pixel(x, y).a < 0.5:
					continue
				total += 1
				var p: Vector2 = (
					o.position + s.transform * (Vector2(x, y) - Vector2(im.get_size()) / 2)
				)
				var h: Node = c._objeto_em(p)
				if h == null:
					fora += 1
				elif h != o:
					outro += 1
		conferir("visivel sempre acerta " + o.id, fora == 0, fora)
		print(
			(
				"  visivel %-9s sem acerto %.2f%%  outro objeto %.2f%%"
				% [o.id, 100.0 * fora / total, 100.0 * outro / total]
			)
		)
	if fotografar:
		var d := Node2D.new()
		c.get_node("Mundo").add_child(d)
		d.draw.connect(
			func() -> void:
				for o in c._objetos:
					d.draw_rect(o.hitbox, Color.YELLOW, false, 2.0)
				d.draw_rect(Rect2(592.65 - 44, 321.95 - 44, 88, 88), Color.CYAN, false, 2.0)
		)
		await foto("9_hitboxes")
		d.queue_free()
	# --- vitoria com todos em sequencia
	await botao(hud.get_node("%BotaoCaderno"))
	conferir("retry esvazia o caderno", cad.get_node("%Lista").get_child(0) is Label)
	await botao(cad.get_node("%Fechar"))
	for o in c._objetos.duplicate():
		if o.id == "vaso":
			await botao(hud.get_node("%BotaoCaderno"))
			conferir("7 objetos viram 4 anotações", cad.get_node("%Lista").get_child_count() == 4)
			var pr: Rect2 = cad.get_node("Centro/Painel").get_global_rect()
			conferir("caderno cabe", Rect2(Vector2.ZERO, vr).encloses(pr), pr)
			await foto("9b_caderno")
			var w := InputEventMouseButton.new()
			w.button_index = MOUSE_BUTTON_WHEEL_DOWN
			w.pressed = true
			w.factor = 1.0
			w.position = root.get_final_transform() * (vr / 2)
			w.global_position = w.position
			for k in 60:
				w.pressed = k % 2 == 0
				Input.parse_input_event(w.duplicate())
				await quadros(1)
			await quadros(3)
			var ult: Rect2 = cad.get_node("%Lista").get_child(3).get_global_rect()
			conferir(
				"rola ate a ultima",
				cad.get_node("%Rolagem").get_global_rect().grow(1).encloses(ult),
				ult
			)
			await foto("9c_caderno_fim")
			await botao(cad.get_node("%Fechar"))
		await clicar(na_cena(o.hitbox.position + Vector2(2, 2)))  # canto da hitbox
		conferir("achou " + o.id, o.achado)
		if not o.pista.is_empty():
			await botao(aviso_botao(0))
	conferir("900 pontos com teto do combo", c._partida.pontos == 900, c._partida.pontos)
	conferir("vitoria", hud.get_node("%AvisoTitulo").text == "Cena concluída" and paused)
	await foto("10_vitoria")
	var sv: Dictionary = save_no_disco()
	conferir(
		"save",
		(
			sv.cena_atual == "escolha_final"
			and sv.cenas_concluidas == ["sala"]
			and sv.pistas.size() == 8
			and sv.pontos_por_cena.sala == 900
		),
		sv
	)
	gm.pistas.clear()
	gm.pontos_por_cena.clear()
	gm.cena_atual = ""
	gm._carregar_save()
	conferir(
		"recarrega save",
		(
			gm.cena_atual == "escolha_final"
			and gm.pontos_por_cena == {"sala": 900}
			and gm.pistas.size() == 8
		)
	)
	await botao(aviso_botao(1))
	await quadros(5)
	conferir(
		"volta ao menu",
		(
			current_scene.name == "TelaTitulo"
			and not paused
			and current_scene.get_node("%Continuar").visible
		)
	)
	gm.cena_atual = "cozinha"  # save antigo, da ordem anterior
	await botao(current_scene.get_node("%Continuar"))
	await quadros(8)
	conferir(
		"save na cozinha abre a cozinha",
		current_scene.name == "HiddenObjectScene" and gm.cena_atual == "cozinha"
	)
	gm.abrir_titulo()
	await quadros(8)
	await botao(current_scene.get_node("%NovoJogo"))
	conferir(
		"novo jogo pede confirmacao",
		current_scene.name == "TelaTitulo" and gm.cenas_concluidas.size() == 1
	)
	await botao(current_scene.get_node("%NovoJogo"))
	await quadros(5)
	conferir(
		"novo jogo zera", current_scene.name == "CenaNarrativa" and gm.cenas_concluidas.is_empty()
	)
