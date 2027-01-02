extends "res://testes/base.gd"
## Luz da Sala: uma camada por objeto, sem mexer em área de toque, ícones ou Exu, e sem
## deixar nada no piso depois da coleta. Com janela, compara os pixels e fotografa.

const ObjetoEscondido := preload("res://scripts/objeto_escondido.gd")
const LuzSala := preload("res://scripts/iluminacao_sala.gd")
const AREA_DO_EXU: Rect2i = Rect2i(560, 275, 65, 90)
const SEM_SOMBRA: Array[String] = ["simbolos", "velas"]

var c: Node
var m: Node2D
var hud: CanvasLayer


func testar() -> void:
	await outras_buscas()
	await abrir_sala()
	await montagem()
	if fotografar:
		await comparar_com_e_sem()
	await halo_nao_e_alvo()
	await zoom_e_dica()
	await coletar_e_conferir("velas", "_primeiro")
	await derrota()
	await coletar_tudo_com_velas_no_fim()
	await depois_da_sala()


func abrir_sala() -> void:
	await abrir_cena("sala")
	c = current_scene
	m = c.get_node("Mundo")
	hud = c.get_node("HUD")
	await botao(aviso_botao(0))


func luz(objeto: Node) -> Node2D:
	return objeto.get_child(0).get_node_or_null("LuzSala")


func luzes() -> Array:
	return c._camada_objetos.find_children("LuzSala*", "", true, false)


func objeto_de(id: String) -> Node:
	return c._objetos.filter(func(o: Node) -> bool: return o.id == id)[0]


func acesa(objeto: Node) -> bool:
	return (
		luz(objeto).is_visible_in_tree()
		and objeto.modulate.a == 1.0
		and objeto.scale == Vector2.ONE
	)


func imagem() -> Image:
	await quadros(3)
	await RenderingServer.frame_post_draw
	avisar_vivo()
	return root.get_texture().get_image()


## Quantos pixels mudam entre duas imagens, na área dada (ou em tudo).
func diferentes(a: Image, b: Image, area: Rect2i = Rect2i()) -> int:
	if area.has_area():
		area.position += Vector2i(m.origem())
		a = a.get_region(area)
		b = b.get_region(area)
	if a.get_data() == b.get_data():
		return 0
	var total: int = 0
	for x: int in a.get_width():
		for y: int in a.get_height():
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				total += 1
	avisar_vivo()
	return total


func acender(ligada: bool) -> void:
	for o: Node in c._objetos:
		luz(o).visible = ligada
		o.get_child(0).self_modulate = LuzSala.TONS[o.id] if ligada else Color.WHITE


# --- Fases ---


func outras_buscas() -> void:
	for id: String in ["cozinha", "corredor"]:
		await abrir_cena(id)
		c = current_scene
		conferir("sem luz em " + id, luzes().is_empty())
		conferir(
			"sem tom em " + id,
			c._objetos.all(
				func(o: Node) -> bool: return o.get_child(0).self_modulate == Color.WHITE
			)
		)
		await botao(aviso_botao(0))


func montagem() -> void:
	conferir("uma luz por objeto", luzes().size() == 8, luzes().size())
	var lista: Dictionary = {}
	for dados: Dictionary in c._dados["objetos"]:
		lista[dados["id"]] = dados
	for o: Node in c._objetos:
		# O mesmo objeto, montado sem a luz.
		var puro: ObjetoEscondido = ObjetoEscondido.new()
		puro.configurar(lista[o.id])
		var sprite: Sprite2D = o.get_child(0)
		conferir("area de " + o.id, o.hitbox == puro.hitbox and o.caixa == puro.caixa)
		conferir(
			"posicao de " + o.id,
			o.transform == puro.transform and sprite.transform == puro.get_child(0).transform
		)
		conferir(
			"arte e icone de " + o.id,
			sprite.texture == puro.get_child(0).texture and o.icone == puro.icone
		)
		conferir(
			"tom de " + o.id,
			sprite.self_modulate == LuzSala.TONS[o.id] and sprite.modulate == Color.WHITE
		)
		conferir(
			"luz atras de " + o.id, luz(o).show_behind_parent and sprite.get_child_count() == 1
		)
		conferir(
			"luz nas medidas da cena em " + o.id,
			(sprite.transform * luz(o).transform).is_equal_approx(Transform2D.IDENTITY)
		)
		conferir(
			"so os previstos tem sombra: " + o.id, LuzSala.SOMBRAS.has(o.id) != SEM_SOMBRA.has(o.id)
		)
		LuzSala.new().aplicar(o, o.id)
		puro.free()
	await quadros(2)
	conferir("segunda chamada nao duplica", luzes().size() == 8, luzes().size())
	var exu: Sprite2D = c._enfeites.get_child(0)
	conferir("exu sem luz", exu.get_child_count() == 0 and exu.self_modulate == Color.WHITE)
	conferir(
		"pontos medidos na arte atual das velas",
		objeto_de("velas").get_child(0).texture.get_size() == LuzSala.MEIO_VELAS * 2.0
	)
	for imagem_hud: TextureRect in hud.find_children("*", "TextureRect", true, false):
		conferir("icone da lista sem tom", imagem_hud.self_modulate == Color.WHITE)


func comparar_com_e_sem() -> void:
	var com: Image = await imagem()
	acender(false)
	var sem: Image = await imagem()
	conferir("a luz aparece", diferentes(com, sem) > 5000)
	conferir("exu com os mesmos pixels", diferentes(com, sem, AREA_DO_EXU) == 0)
	for ligada: bool in [false, true]:
		acender(ligada)
		var nome: String = "com_luz" if ligada else "sem_luz"
		hud.show()
		await foto(nome + "_hud")
		hud.hide()
		await foto(nome + "_1x")
		var k: int = 0
		for canto: Vector2 in [
			Vector2.ZERO, Vector2(-1280, 0), Vector2(0, -720), Vector2(-640, -720)
		]:
			k += 1
			m._aplicar(2.0, m.origem() + canto)
			await foto("%s_2x_%d" % [nome, k])
		m._aplicar(1.0, m.origem())
	hud.show()


## O halo passa da área das velas: tocar nele continua sendo um erro comum.
func halo_nao_e_alvo() -> void:
	var area: Rect2 = objeto_de("velas").hitbox
	for ponto: Vector2 in [
		Vector2(area.position.x - 4, 585), Vector2(335, 585), Vector2(415, area.end.y + 4)
	]:
		c._partida._erros_seguidos = 0
		await clicar(na_cena(ponto))
		conferir("halo fora das velas %s" % ponto, c._partida._erros_seguidos == 1)
	for ponto: Vector2 in [area.position + Vector2.ONE, area.end - Vector2.ONE]:
		conferir("canto das velas %s" % ponto, c._objeto_em(ponto) == objeto_de("velas"))
	c._partida._erros_seguidos = 0
	await create_timer(1.3).timeout


func zoom_e_dica() -> void:
	hud.hide()
	var antes: Image = await imagem() if fotografar else null
	hud.show()
	await botao(hud.get_node("%BotaoZoom"))
	await create_timer(0.5).timeout
	conferir("lupa em 2x", m.scale.is_equal_approx(Vector2(2, 2)))
	m._aplicar(2.0, m.position + Vector2(300, -250))
	for o: Node in c._objetos:
		var esperado: Transform2D = m.get_global_transform() * o.transform
		conferir("luz acompanha " + o.id, luz(o).global_transform.is_equal_approx(esperado))
	await botao(hud.get_node("%BotaoPausa"))
	await botao(hud.get_node("%PausaContinuar"))
	await foto("2x_depois_de_arrastar_e_pausar")
	await botao(hud.get_node("%BotaoDica"))
	conferir("dica aparece e volta a 1x", c._area_dica.visible)
	await create_timer(0.6).timeout
	conferir("voltou a 1x", m.scale == Vector2.ONE)
	await foto("dica")
	c._area_dica.esconder()
	if fotografar:
		hud.hide()
		conferir("1x igual depois do zoom", diferentes(antes, await imagem()) == 0)
		hud.show()


func coletar_e_conferir(id: String, sufixo: String = "") -> void:
	var o: Node = objeto_de(id)
	await clicar(na_cena(o.hitbox.get_center()))
	conferir("achou " + id, o.achado)
	# A pista pausa o jogo: a animação só corre depois de fechar.
	await foto("pista_" + id)
	await botao(aviso_botao(0))
	if c._partida.todos_achados():
		# Tira a vitória da frente para ver o fim da coleta.
		paused = false
		hud.get_node("%Aviso").hide()
	hud.hide()
	c._efeitos.hide()
	var meio: bool = false
	for i: int in 600:
		if o.modulate.a <= 0.0:
			break
		if not meio and o.modulate.a < 0.6:
			meio = true
			conferir("luz some junto com " + id, luz(o).is_visible_in_tree() and o.scale.x > 1.0)
			await foto("coleta_%s%s_meio" % [id, sufixo])
		await process_frame
	conferir(
		"coleta termina " + id, o.modulate.a == 0.0 and o.scale.is_equal_approx(Vector2(1.6, 1.6))
	)
	if fotografar:
		var depois: Image = await imagem()
		o.hide()
		conferir("nada no piso apos " + id, diferentes(depois, await imagem()) == 0)
		o.show()
		await foto("coleta_%s%s_fim" % [id, sufixo])
	hud.show()
	c._efeitos.show()


func derrota() -> void:
	for vez: int in 2:
		if vez == 1:
			await achar(3)
		c._partida.tempo = 0.05
		await create_timer(0.3).timeout
		conferir("derrota", hud.get_node("%AvisoTitulo").text == "Tempo esgotado")
		await botao(aviso_botao(0))
		await quadros(3)
		conferir("uma luz por objeto apos derrota", luzes().size() == 8, luzes().size())
		conferir("todas acesas apos derrota", c._objetos.all(acesa))
	await foto("apos_derrota")


func coletar_tudo_com_velas_no_fim() -> void:
	for id: String in ["cadaver", "simbolos", "papeis", "livro", "faca", "relogio", "vaso"]:
		await coletar_e_conferir(id)
	await botao(hud.get_node("%BotaoCaderno"))
	var caderno: Node = hud.get_node("%Caderno")
	conferir("caderno com 4 anotações", caderno.get_node("%Lista").get_child_count() == 4)
	conferir(
		"caderno sem tom nas imagens",
		caderno.find_children("*", "TextureRect", true, false).all(
			func(r: TextureRect) -> bool: return r.self_modulate == Color.WHITE
		)
	)
	await foto("caderno")
	await botao(caderno.get_node("%Fechar"))
	conferir("volta do caderno com as velas acesas", luz(objeto_de("velas")).is_visible_in_tree())
	await foto("so_velas")
	await coletar_e_conferir("velas", "_por_ultimo")
	if fotografar:
		hud.hide()
		c._efeitos.hide()
		var fim: Image = await imagem()
		c._camada_objetos.hide()
		conferir("sala vazia sem resto de luz", diferentes(fim, await imagem()) == 0)
		await foto("sala_vazia")
		c._efeitos.show()
		hud.show()
	conferir("900 pontos", c._partida.pontos == 900, c._partida.pontos)


func depois_da_sala() -> void:
	hud.get_node("%Aviso").show()
	paused = true
	await quadros(2)
	await botao(aviso_botao(0))
	await quadros(8)
	var gm: Node = root.get_node("GameManager")
	conferir(
		"abre o envelope",
		gm.cena_atual == "escolha_final" and current_scene.name == "CenaNarrativa"
	)
	conferir(
		"nenhuma luz fora da busca", root.find_children("LuzSala*", "", true, false).is_empty()
	)
	conferir(
		"nenhum no perdido", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) == 0
	)
	await foto("envelope")
