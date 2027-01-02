extends "res://testes/base.gd"
## Zoom e arraste: lupa, roda do mouse, pinça, limites e toque com a cena ampliada.

var c: Node
var m: Node2D


func dedo(i: int, p: Vector2, ap: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = root.get_final_transform() * p
	e.pressed = ap
	Input.parse_input_event(e)
	await quadros()


func mover(i: int, de: Vector2, para: Vector2, n := 8) -> void:
	for k in n:
		var e := InputEventScreenDrag.new()
		e.index = i
		var t := root.get_final_transform()
		var a: Vector2 = de.lerp(para, float(k) / n)
		var b: Vector2 = de.lerp(para, float(k + 1) / n)
		e.position = t * b
		e.relative = t.basis_xform(b - a)
		Input.parse_input_event(e)
		await quadros(1)
	await quadros()


func toque_em(p: Vector2) -> void:
	await dedo(0, p, true)
	await dedo(0, p, false)


func roda(p: Vector2, b: MouseButton, n: int) -> void:
	for k in n * 2:
		var e := InputEventMouseButton.new()
		e.button_index = b
		e.pressed = k % 2 == 0
		e.factor = 1.0
		e.position = root.get_final_transform() * p
		e.global_position = e.position
		Input.parse_input_event(e)
		await quadros(1)
	await quadros()


func arrastar_mouse(a: Vector2, b: Vector2) -> void:
	var t := root.get_final_transform()
	for k in 10:
		if k == 0 or k == 9:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = k == 0
			e.position = t * (a if k == 0 else b)
			e.global_position = e.position
			Input.parse_input_event(e)
		else:
			var e := InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
			e.position = t * a.lerp(b, k / 8.0)
			e.global_position = e.position
			e.relative = t.basis_xform((b - a) / 8.0)
			Input.parse_input_event(e)
		await quadros(1)
	await quadros()


func cobre() -> bool:
	var a := Rect2(m.position, Vector2(1280, 720) * m.scale)
	return a.grow(0.01).encloses(Rect2(m.origem(), Vector2(1280, 720)))


func testar() -> void:
	avisar_vivo()
	var gm: Node = root.get_node("GameManager")
	gm.cena_atual = "sala"
	change_scene_to_file("res://cenas/hidden_object_scene.tscn")
	await quadros(8)
	c = current_scene
	m = c.get_node("Mundo")
	var hud: Node = c.get_node("HUD")
	var o: Vector2 = m.origem()
	conferir("funciona sem a tag mobile", not OS.has_feature("mobile"))
	var bz: Button = hud.get_node("%BotaoZoom")
	conferir("lupa visivel", bz.visible and bz.text == "Zoom +")
	for n: String in [
		"%BotaoCaderno", "Area/PainelTopo", "%BotaoPausa", "Area/PainelLista", "%BotaoDica"
	]:
		conferir(
			"lupa x " + n, not bz.get_global_rect().intersects(hud.get_node(n).get_global_rect())
		)
	for ob in c._objetos:
		conferir(
			"lupa x " + ob.id,
			not bz.get_global_rect().intersects(Rect2(o + ob.hitbox.position, ob.hitbox.size))
		)
	await toque_em(hud.get_node("%AvisoBotoes").get_child(0).get_global_rect().get_center())
	conferir("comecou sem contar toque", c._jogando and c._partida._erros_seguidos == 0)
	var livro: Vector2 = c._objetos[4].hitbox.get_center()
	var vazio := Vector2(1000, 600)
	# sem zoom: vale ao soltar
	await dedo(0, o + vazio, true)
	conferir("nada ao encostar", c._partida._erros_seguidos == 0)
	await mover(0, o + vazio, o + vazio + Vector2(9, 0))
	await dedo(0, o + vazio + Vector2(9, 0), false)
	conferir("escorregar pouco ainda e toque", c._partida._erros_seguidos == 1)
	await dedo(0, o + vazio, true)
	await mover(0, o + vazio, o + vazio + Vector2(-200, 0))
	await dedo(0, o + vazio - Vector2(200, 0), false)
	conferir(
		"deslizar nao e toque nem move sem zoom",
		c._partida._erros_seguidos == 1 and m.position == o
	)
	# roda do mouse
	var cur := o + Vector2(300, 250)
	var sobc: Vector2 = m.transform.affine_inverse() * cur
	await roda(cur, MOUSE_BUTTON_WHEEL_UP, 2)
	conferir(
		"roda amplia no cursor",
		(
			absf(m.scale.x - 1.3225) < 0.001
			and (m.transform * sobc).distance_to(cur) < 1.0
			and bz.text == "Zoom −"
		),
		[m.scale, m.transform * sobc]
	)
	await roda(cur, MOUSE_BUTTON_WHEEL_UP, 10)
	conferir("roda para em 2x", m.scale.x == 2.0 and cobre())
	var pan := m.position
	await arrastar_mouse(o + Vector2(640, 360), o + Vector2(560, 300))
	conferir(
		"mouse arrasta sem contar erro",
		m.position != pan and cobre() and c._partida._erros_seguidos == 1,
		m.position
	)
	await roda(
		hud.get_node("%BotaoPausa").get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_DOWN, 1
	)
	conferir("roda sobre botao nao quebra", not paused and cobre())
	await roda(cur, MOUSE_BUTTON_WHEEL_DOWN, 14)
	conferir(
		"roda volta a cena inteira",
		(
			m.scale.x == 1.0
			and m.position == o
			and bz.text == "Zoom +"
			and c._partida._erros_seguidos == 1
		),
		[m.scale, m.position]
	)
	# lupa
	await toque_em(bz.get_global_rect().get_center())
	await create_timer(0.35).timeout
	conferir(
		"lupa amplia 2x no centro",
		(
			m.scale == Vector2(2, 2)
			and m.position.is_equal_approx(o - Vector2(640, 360))
			and bz.text == "Zoom −"
		),
		[m.scale, m.position]
	)
	await foto("z1_lupa")
	conferir("lupa nao conta toque", c._partida._erros_seguidos == 1)
	# arraste com limites
	await dedo(0, o + Vector2(700, 300), true)
	await mover(0, o + Vector2(700, 300), o + Vector2(800, 350))
	await dedo(0, o + Vector2(800, 350), false)
	conferir(
		"arraste acompanha o dedo",
		(
			m.position.distance_to(o - Vector2(640, 360) + Vector2(100, 50)) <= 29.0
			and c._partida._erros_seguidos == 1
		),
		m.position
	)
	for d: Vector2 in [
		Vector2(900, 500),
		Vector2(-900, -500),
		Vector2(-900, -500),
		Vector2(900, 0),
		Vector2(900, 500),
		Vector2(900, 500)
	]:
		var ini := o + Vector2(640, 360)
		await dedo(0, ini, true)
		await mover(0, ini, ini + d)
		await dedo(0, ini + d, false)
		conferir("limite do arraste", cobre(), m.position)
	conferir("canto superior esquerdo", m.position == o, m.position)
	# toque com zoom acerta o objeto certo
	var mei := o + Vector2(640, 500)
	await dedo(0, mei, true)
	await mover(0, mei, mei - Vector2(0, 340), 20)
	await dedo(0, mei - Vector2(0, 340), false)
	var tela: Vector2 = m.transform * livro
	await dedo(0, tela, true)
	await dedo(0, tela, false)
	conferir("livro com zoom", c._objetos[4].achado and hud.get_node("%Aviso").visible, tela)
	await foto("z2_livro")
	conferir(
		"texto flutuante sem zoom e visivel",
		c._efeitos.get_child(0).get_global_rect().get_center().distance_to(tela) < 120
	)
	await toque_em(hud.get_node("%AvisoBotoes").get_child(0).get_global_rect().get_center())
	conferir("continua ampliado", m.scale.x == 2.0)
	# moldura nao conta mesmo com zoom
	if o.x > 0:
		await toque_em(Vector2(o.x / 2, 500))
		conferir("moldura neutra", c._partida._erros_seguidos == 0)
	# exu ampliado: fala inteira na cena
	tela = m.transform * Vector2(592, 322)
	await toque_em(tela)
	if tela.x < o.x + 1280:
		var fr: Rect2 = c._efeitos.get_child(-1).get_global_rect()
		conferir("fala do exu cabe", Rect2(o, Vector2(1280, 720)).encloses(fr), fr)
		await foto("z3_exu")
	# dica volta para a cena inteira
	await toque_em(hud.get_node("%BotaoDica").get_global_rect().get_center())
	await create_timer(0.35).timeout
	conferir(
		"dica mostra a cena inteira",
		m.scale == Vector2.ONE and m.position == o and c._area_dica.visible,
		[m.scale, m.position]
	)
	# pinca: o ponto entre os dedos fica no lugar
	var a := o + Vector2(400, 400)
	var b := o + Vector2(600, 400)
	var erros: int = c._partida._erros_seguidos
	await dedo(0, a, true)
	await dedo(1, b, true)
	var sob: Vector2 = m.transform.affine_inverse() * ((a + b) / 2)
	await mover(0, a, a - Vector2(50, 0))
	await mover(1, b, b + Vector2(50, 0))
	conferir("pinca 1,5x", absf(m.scale.x - 1.5) < 0.01, m.scale)
	conferir("foco da pinca", (m.transform * sob).distance_to((a + b) / 2) < 1.0, m.transform * sob)
	await foto("z4_pinca")
	await mover(1, b + Vector2(50, 0), b + Vector2(500, 0))
	conferir("pinca para em 2x", m.scale.x == 2.0 and cobre())
	await dedo(1, b + Vector2(500, 0), false)
	var antes := m.position
	await mover(0, a - Vector2(50, 0), a + Vector2(30, 0))
	conferir("dedo que fica arrasta", m.position != antes and cobre())
	await dedo(0, a, false)
	conferir("pinca nao conta toque", c._partida._erros_seguidos == erros and m._dedos.is_empty())
	# soltar em cima de um botao, e pausar com dedo na tela
	var bp: Vector2 = hud.get_node("%BotaoPausa").get_global_rect().get_center()
	await dedo(0, o + Vector2(640, 300), true)
	await mover(0, o + Vector2(640, 300), bp)
	await dedo(0, bp, false)
	conferir(
		"soltar no botao nao aperta nem prende",
		not paused and not m._apertado and m._dedos.is_empty(),
		[paused, m._apertado, m._dedos]
	)
	await dedo(0, o + vazio, true)
	hud.pausa_pedida.emit()
	await quadros()
	await dedo(0, o + vazio, false)
	conferir("pausa limpa os dedos", paused and not m._apertado and m._dedos.is_empty())
	await toque_em(hud.get_node("%PausaContinuar").get_global_rect().get_center())
	conferir("volta da pausa sem contar toque", not paused and c._partida._erros_seguidos == erros)
	# tres dedos nao quebram
	for i in 3:
		await dedo(i, o + Vector2(300 + 150 * i, 400), true)
	await mover(2, o + Vector2(600, 400), o + Vector2(700, 300))
	for i in 3:
		await dedo(i, o + Vector2(300, 400), false)
	conferir("tres dedos", cobre() and c._partida._erros_seguidos == erros and m._dedos.is_empty())
	# retry volta para a cena inteira; mudar a tela com zoom mantem os limites
	if m.scale.x < 1.9:
		m.alternar()
		await create_timer(0.35).timeout
	root.content_scale_size = Vector2i(1280, 800)
	await quadros(4)
	conferir("muda de tela com zoom", cobre() and m.scale.x == 2.0, m.position)
	root.content_scale_size = Vector2i(1280, 720)
	await quadros(4)
	c._partida.tempo = 0.05
	await create_timer(0.3).timeout
	await toque_em(hud.get_node("%AvisoBotoes").get_child(0).get_global_rect().get_center())
	await create_timer(0.35).timeout
	conferir(
		"tentar de novo mostra tudo",
		m.scale == Vector2.ONE and m.position == m.origem() and c._jogando and bz.text == "Zoom +"
	)
