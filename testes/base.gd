extends SceneTree
## Base dos testes: abre o jogo, simula cliques e toques de verdade e conta os resultados.
## Cada teste herda daqui e escreve testar(). Quem executa é testes/rodar.py.

const CENA_BASE: Vector2 = Vector2(1280, 720)
const TEMPO_TRAVADO_MS: int = 15000

var ok: int = 0
var falhas: int = 0
var fotografar: bool = false
var pasta: String = ""
## Argumentos próprios de cada teste (ex.: a fase a executar).
var args: PackedStringArray = []

var _ultimo_sinal: int = 0
var _gravacoes: Array[int] = []


func _initialize() -> void:
	# <logica|fotos> <pasta das fotos> <largura> [argumentos do teste]
	var todos: PackedStringArray = OS.get_cmdline_user_args()
	fotografar = todos[0] == "fotos"
	pasta = todos[1]
	args = todos.slice(3)
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(int(todos[2]), 720)
	_executar.call_deferred()


func _process(_delta: float) -> bool:
	if Time.get_ticks_msec() - _ultimo_sinal > TEMPO_TRAVADO_MS:
		print("TRAVOU depois de %d ok, %d falhas" % [ok, falhas])
		quit(99)
	return false


## Cada teste escreve a sua. Pode usar await.
func testar() -> void:
	await quadros(1)
	conferir("o teste precisa de testar()", false)


func conferir(nome: String, certo: bool, detalhe: Variant = "") -> void:
	avisar_vivo()
	if certo:
		ok += 1
	else:
		falhas += 1
		print("FALHOU: ", nome, " ", detalhe)


func avisar_vivo() -> void:
	_ultimo_sinal = Time.get_ticks_msec()


# --- Entrada simulada (pontos em coordenadas da viewport) ---


func quadros(quantos: int = 3) -> void:
	for i: int in quantos:
		await process_frame


func clicar(ponto: Vector2) -> void:
	var na_janela: Vector2 = root.get_final_transform() * ponto
	for apertado: bool in [true, false]:
		var evento: InputEventMouseButton = InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.pressed = apertado
		evento.position = na_janela
		evento.global_position = na_janela
		Input.parse_input_event(evento)
		await quadros(2)
	await quadros(2)


func tocar(ponto: Vector2) -> void:
	for apertado: bool in [true, false]:
		var evento: InputEventScreenTouch = InputEventScreenTouch.new()
		evento.pressed = apertado
		evento.position = root.get_final_transform() * ponto
		Input.parse_input_event(evento)
		await quadros(2)
	await quadros(2)


func botao(alvo: Control) -> void:
	await clicar(alvo.get_global_rect().get_center())


## Toca no meio da tela, para avançar uma fala.
func toque() -> void:
	await clicar(root.get_visible_rect().size / 2)


func tecla() -> void:
	for apertado: bool in [true, false]:
		var evento: InputEventKey = InputEventKey.new()
		evento.keycode = KEY_ENTER
		evento.physical_keycode = KEY_ENTER
		evento.pressed = apertado
		Input.parse_input_event(evento)
		await quadros(2)


# --- Atalhos para as telas do jogo ---


## Ponto da cena de busca (base 1280x720) na tela, sem zoom.
func na_cena(ponto: Vector2) -> Vector2:
	return current_scene.get_node("Mundo").position + ponto


## O mesmo para telas que só centralizam a área de 1280x720.
func no_quadro(ponto: Vector2) -> Vector2:
	return (root.get_visible_rect().size - CENA_BASE) / 2 + ponto


func aviso_botao(indice: int) -> Button:
	return current_scene.get_node("HUD/%AvisoBotoes").get_child(indice)


## Acha até "quantos" objetos pendentes, fechando o comentário de cada um.
func achar(quantos: int) -> void:
	var pendentes: Array = current_scene._objetos.filter(
		func(objeto: Node) -> bool: return not objeto.achado
	)
	for objeto: Node in pendentes.slice(0, quantos):
		await clicar(na_cena(objeto.hitbox.get_center()))
		await botao(aviso_botao(0))


func abrir_cena(id: String) -> void:
	var gm: Node = root.get_node("GameManager")
	gm.cena_atual = id
	gm.abrir_cena_atual()
	await quadros(8)


func caixa_dialogo() -> Node:
	return current_scene.get_node("CaixaDialogo")


func texto_da_fala() -> String:
	return caixa_dialogo().get_node("%Texto").text


func opcoes() -> Node:
	return caixa_dialogo().get_node("%Escolhas")


## Nenhuma linha do rótulo ficou cortada.
func inteiro(rotulo: Label) -> bool:
	return (
		rotulo.get_line_count() > 0
		and rotulo.get_visible_line_count() >= rotulo.get_line_count()
		and rotulo.size.y + 0.5 >= rotulo.get_minimum_size().y
	)


## Lê a cena narrativa até ela acabar ou pedir uma escolha. Devolve as falas.
func ler_ate_sair(gm: Node) -> Array:
	var id: String = gm.cena_atual
	var lidas: Array = []
	for i: int in 20:
		if gm.cena_atual != id or current_scene.name != "CenaNarrativa":
			break
		if opcoes().get_child_count() > 0:
			break
		lidas.append(texto_da_fala())
		conferir("texto inteiro %s %d" % [id, i], inteiro(caixa_dialogo().get_node("%Texto")))
		await toque()
		await quadros(5)
	return lidas


func save_no_disco() -> Dictionary:
	return ler_json("user://savegame.json")


func ler_json(caminho: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(caminho))


# --- Caderno ---


func rotulos(no: Node) -> Array:
	return no.find_children("*", "Label", true, false)


func caminhos_das_imagens(cartao: Node) -> Array:
	return cartao.find_children("*", "TextureRect", true, false).map(
		func(imagem: TextureRect) -> String: return imagem.texture.resource_path
	)


## Confere cada cartão na tela contra o conteúdo esperado: textos, imagens e rolagem.
func conferir_cartoes(caderno: Control, conteudo: Dictionary, nome: String) -> void:
	var lista: Node = caderno.get_node("%Lista")
	var rolagem: ScrollContainer = caderno.get_node("%Rolagem")
	var cartoes: Array = conteudo["cartoes"]
	conferir(
		nome + ": quantidade", lista.get_child_count() == cartoes.size(), lista.get_child_count()
	)
	for i: int in mini(cartoes.size(), lista.get_child_count()):
		var cartao: Control = lista.get_child(i)
		var dados: Dictionary = cartoes[i]
		rolagem.ensure_control_visible(cartao)
		await quadros(2)
		var textos: Array = rotulos(cartao)
		conferir(
			"%s: textos de %s" % [nome, dados["titulo"]],
			textos[0].text == dados["titulo"] and textos[-1].text == dados["texto"]
		)
		conferir("%s: sem corte em %s" % [nome, dados["titulo"]], textos.all(inteiro))
		var icones: Array = dados["objetos"].map(
			func(objeto: Dictionary) -> String: return objeto.get("icone", objeto["sprite"])
		)
		conferir(
			"%s: imagens de %s" % [nome, dados["titulo"]], caminhos_das_imagens(cartao) == icones
		)
		conferir(
			"%s: rola até %s" % [nome, dados["titulo"]],
			rolagem.get_global_rect().grow(1).encloses(cartao.get_global_rect())
		)


# --- Fotos e encerramento ---


func foto(nome: String) -> void:
	if not fotografar:
		return
	await quadros(4)
	await RenderingServer.frame_post_draw
	var imagem: Image = root.get_texture().get_image()
	var caminho: String = "%s/%s.png" % [pasta, nome]
	# Gravar o PNG em outra linha de execução evita que o jogo engasgue.
	_gravacoes.append(WorkerThreadPool.add_task(func() -> void: imagem.save_png(caminho)))
	avisar_vivo()


func _executar() -> void:
	while current_scene == null:
		change_scene_to_file("res://cenas/tela_titulo.tscn")
		await quadros()
		avisar_vivo()
	# Com janela, os primeiros instantes perdem eventos de entrada.
	while Time.get_ticks_msec() < 1500:
		await process_frame
	avisar_vivo()
	await testar()
	for gravacao: int in _gravacoes:
		WorkerThreadPool.wait_for_task_completion(gravacao)
	print("RESULTADO %d ok, %d falhas" % [ok, falhas])
	if falhas > 0:
		quit(mini(falhas, 98))
	else:
		# Fecha como a janela do jogador: o AudioManager solta os sons antes de sair.
		root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
