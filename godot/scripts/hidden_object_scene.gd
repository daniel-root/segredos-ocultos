extends Node2D
## Cena reutilizável de Hidden Objects. Todo o conteúdo vem do JSON da cena atual.

const Dados := preload("res://scripts/dados.gd")
const PartidaBusca := preload("res://scripts/partida_busca.gd")
const ObjetoEscondido := preload("res://scripts/objeto_escondido.gd")
const AreaDica := preload("res://scripts/area_dica.gd")
const Hud := preload("res://scripts/hud.gd")
const ZoomCena := preload("res://scripts/zoom_cena.gd")
const LuzSala := preload("res://scripts/iluminacao_sala.gd")

const TAMANHO_CENA: Vector2 = ZoomCena.TAMANHO_CENA
const COR_ACERTO: Color = Color(1.0, 0.89, 0.3)
const COR_ERRO: Color = Color(1.0, 0.42, 0.42)
const COR_FALA: Color = Color(1.0, 0.96, 0.88)
const DURACAO_FALA: float = 3.0

var _dados: Dictionary = {}
var _partida: PartidaBusca = null
var _objetos: Array[ObjetoEscondido] = []
var _pistas_achadas: Array[String] = []
var _id_da_dica: String = ""
var _fala_na_tela: Label = null
var _jogando: bool = false

@onready var _mundo: ZoomCena = $Mundo
@onready var _fundo: Sprite2D = $Mundo/Fundo
@onready var _enfeites: Node2D = $Mundo/Enfeites
@onready var _camada_objetos: Node2D = $Mundo/Objetos
@onready var _area_dica: AreaDica = $Mundo/AreaDica
@onready var _efeitos: Node2D = $Efeitos
@onready var _hud: Hud = $HUD


func _ready() -> void:
	_dados = GameManager.dados_para_tela("objetos")
	GameManager.modo_relaxado_mudou.connect(_ao_mudar_modo_relaxado)
	_hud.dica_pedida.connect(_ao_pedir_dica)
	_hud.pausa_pedida.connect(_pausar)
	_hud.caderno_pedido.connect(_abrir_caderno)
	_mundo.tocou.connect(_ao_tocar)
	_hud.zoom_pedido.connect(_mundo.alternar)
	_mundo.zoom_mudou.connect(_hud.mostrar_zoom)
	_montar_fundo()
	_preparar_partida()
	AudioManager.tocar_musica()
	var fala: String = Dados.texto_opcional(_dados, "fala_abertura")
	_hud.mostrar_aviso(str(_dados["nome"]), fala, [
		{"texto": Dados.texto("comecar"), "acao": _comecar},
	])


func _process(delta: float) -> void:
	if _jogando:
		_partida.avancar(delta)


func _notification(what: int) -> void:
	# No celular, sair do app durante a busca abre a pausa.
	if what == NOTIFICATION_APPLICATION_PAUSED and _jogando:
		_pausar()


## "ponto" já vem em coordenadas da cena, com ou sem zoom.
func _ao_tocar(ponto: Vector2) -> void:
	if not _jogando:
		return
	var objeto: ObjetoEscondido = _objeto_em(ponto)
	if objeto != null:
		_acertar(objeto)
		return
	var enfeite: Dictionary = _enfeite_neutro_em(ponto)
	if enfeite.is_empty():
		_errar(ponto)
	else:
		_comentar(enfeite)


# --- Montagem ---

func _montar_fundo() -> void:
	_fundo.texture = load(str(_dados["fundo"])) as Texture2D
	if _fundo.texture != null:
		_fundo.scale = TAMANHO_CENA / _fundo.texture.get_size()
	for dados: Dictionary in _dados.get("enfeites", []):
		_enfeites.add_child(ObjetoEscondido.criar_sprite(dados))


## Deixa a cena no estado inicial. Também é o que "Tentar Novamente" executa.
func _preparar_partida() -> void:
	for filho: Node in _camada_objetos.get_children() + _efeitos.get_children():
		filho.queue_free()
	_objetos.clear()
	_pistas_achadas.clear()
	_area_dica.esconder()
	_mundo.mostrar_tudo()
	var ids: Array[String] = []
	for dados: Dictionary in _dados["objetos"]:
		var objeto: ObjetoEscondido = ObjetoEscondido.new()
		objeto.configurar(dados)
		_camada_objetos.add_child(objeto)
		if str(_dados["id"]) == "sala":
			LuzSala.new().aplicar(objeto, objeto.id)
		_objetos.append(objeto)
		ids.append(objeto.id)
	if OS.is_debug_build():
		_conferir_hitboxes()
	_partida = PartidaBusca.new(ids, GameManager.modo_relaxado)
	_partida.tempo_mudou.connect(_hud.mostrar_tempo)
	_partida.pontos_mudaram.connect(_hud.mostrar_pontos)
	_partida.dica_mudou.connect(_hud.mostrar_recarga_dica)
	_partida.tempo_esgotado.connect(_ao_esgotar_tempo)
	_hud.montar_lista(_objetos)
	_hud.mostrar_modo_relaxado(GameManager.modo_relaxado)
	_partida.emitir_estado()


## Avisa no console quando o JSON tem áreas de acerto sobrepostas ou pequenas.
func _conferir_hitboxes() -> void:
	for i: int in _objetos.size():
		var objeto: ObjetoEscondido = _objetos[i]
		var minimo: Vector2 = ObjetoEscondido.HITBOX_MINIMA
		if objeto.hitbox.size.x < minimo.x or objeto.hitbox.size.y < minimo.y:
			push_warning("Hitbox menor que 88x88: %s" % objeto.id)
		for j: int in range(i + 1, _objetos.size()):
			if objeto.hitbox.intersects(_objetos[j].hitbox):
				push_warning("Hitbox sobreposta: %s e %s" % [objeto.id, _objetos[j].id])
		for enfeite: Dictionary in _dados.get("enfeites", []):
			if objeto.hitbox.intersects(Dados.ler_rect(enfeite["caixa"])):
				push_warning("Hitbox de %s invade o enfeite %s" % [objeto.id, str(enfeite["id"])])


# --- Jogo ---

func _comecar() -> void:
	_jogando = true


func _tentar_novamente() -> void:
	_preparar_partida()
	AudioManager.tocar_musica()
	_comecar()


func _pausar() -> void:
	if _jogando:
		_hud.abrir_pausa()


## Os achados da cena em andamento entram junto: ainda não foram salvos.
func _abrir_caderno() -> void:
	if _jogando:
		_hud.abrir_caderno(GameManager.conteudo_do_caderno(_pistas_achadas))


## As hitboxes têm prioridade. A caixa do desenho vale em seguida, para que clicar em
## uma parte visível fora de uma hitbox recortada (ex.: cadáver) não conte como erro.
func _objeto_em(ponto: Vector2) -> ObjetoEscondido:
	for objeto: ObjetoEscondido in _objetos:
		if not objeto.achado and objeto.hitbox.has_point(ponto):
			return objeto
	for objeto: ObjetoEscondido in _objetos:
		if not objeto.achado and objeto.caixa.has_point(ponto):
			return objeto
	return null


## Enfeites com "neutro": true no JSON (ex.: objetos de devoção) não punem o clique:
## sem som de erro, sem quebrar o combo e sem contar para a penalidade.
## Devolve {} quando o ponto não está em nenhum deles.
func _enfeite_neutro_em(ponto: Vector2) -> Dictionary:
	for enfeite: Dictionary in _dados.get("enfeites", []):
		if enfeite.get("neutro") != true:
			continue
		# Mesma folga de toque dos objetos, que já foram testados antes e têm prioridade.
		var caixa: Rect2 = Dados.ler_rect(enfeite["caixa"])
		var tamanho: Vector2 = caixa.size.max(ObjetoEscondido.HITBOX_MINIMA)
		if Rect2(caixa.get_center() - tamanho / 2.0, tamanho).has_point(ponto):
			return enfeite
	return {}


## Mostra a "fala" opcional do enfeite, sem pausar o jogo. Toques repetidos não a duplicam.
func _comentar(enfeite: Dictionary) -> void:
	var fala: String = Dados.texto_opcional(enfeite, "fala")
	if fala.is_empty() or is_instance_valid(_fala_na_tela):
		return
	# Acima do enfeite, para não cobrir nem ele nem os objetos ao lado.
	var caixa: Rect2 = Dados.ler_rect(enfeite["caixa"])
	var ponto: Vector2 = Vector2(caixa.get_center().x, caixa.position.y - 35.0)
	_fala_na_tela = _texto_flutuante(ponto, fala, COR_FALA, DURACAO_FALA)


func _acertar(objeto: ObjetoEscondido) -> void:
	var ganho: int = _partida.acertar(objeto.id)
	if ganho == 0:
		return
	objeto.coletar()
	AudioManager.tocar_efeito("acerto")
	_hud.marcar_achado(objeto.id)
	if objeto.id == _id_da_dica:
		_area_dica.esconder()
	var valores: Dictionary = {"nome": objeto.nome, "pontos": ganho}
	_texto_flutuante(objeto.position, Dados.texto("acerto", valores), COR_ACERTO)
	# Impede cliques enquanto a pista ou a vitória estão na tela.
	_jogando = not _partida.todos_achados()
	# Todo objeto fica registrado no progresso, mesmo sem comentário ou anotação.
	var chave: String = "%s/%s" % [GameManager.cena_atual, objeto.id]
	_pistas_achadas.append(chave)
	if objeto.pista.is_empty():
		_conferir_vitoria()
		return
	# O que não vai para o Caderno mostra o comentário sem se anunciar como pista.
	var titulo: String = objeto.nome
	if GameManager.gera_anotacao(chave):
		titulo = Dados.texto("nova_pista")
	_hud.mostrar_aviso(titulo, objeto.pista, [
		{"texto": Dados.texto("continuar"), "acao": _conferir_vitoria},
	], objeto.icone)


func _errar(ponto: Vector2) -> void:
	AudioManager.tocar_efeito("erro")
	var texto: String = Dados.texto("erro")
	if _partida.errar():
		var valor: int = int(Dados.regra("penalidade_segundos"))
		texto = Dados.texto("penalidade", {"valor": valor})
	_texto_flutuante(ponto, texto, COR_ERRO)


func _ao_pedir_dica() -> void:
	if not _jogando:
		return
	var id: String = _partida.pedir_dica()
	for objeto: ObjetoEscondido in _objetos:
		if objeto.id == id:
			_id_da_dica = id
			_area_dica.mostrar(objeto.hitbox, Dados.regra("dica_destaque_segundos"))
			AudioManager.tocar_efeito("dica")
			# Com zoom, o destaque poderia ficar fora da tela.
			_mundo.mostrar_tudo()


func _ao_mudar_modo_relaxado(ativo: bool) -> void:
	_partida.relaxado = ativo
	_hud.mostrar_modo_relaxado(ativo)


func _conferir_vitoria() -> void:
	if not _partida.todos_achados():
		return
	AudioManager.parar_musica()
	AudioManager.tocar_efeito("vitoria")
	var tem_proxima: bool = GameManager.concluir_cena(_partida.pontos, _pistas_achadas)
	var texto: String = Dados.texto("vitoria_texto", {"pontos": _partida.pontos})
	var fala: String = Dados.texto_opcional(_dados, "fala_encerramento")
	if not fala.is_empty():
		texto = "%s\n\n%s" % [fala, texto]
	var botoes: Array[Dictionary] = []
	if tem_proxima:
		botoes.append({"texto": Dados.texto("proxima_cena"), "acao": GameManager.abrir_cena_atual})
	botoes.append({"texto": Dados.texto("voltar_menu"), "acao": GameManager.abrir_titulo})
	_hud.mostrar_aviso(Dados.texto("vitoria_titulo"), texto, botoes)


func _ao_esgotar_tempo() -> void:
	_jogando = false
	AudioManager.parar_musica()
	AudioManager.tocar_efeito("derrota")
	_hud.mostrar_aviso(Dados.texto("falha_titulo"), Dados.texto("falha_texto"), [
		{"texto": Dados.texto("tentar_novamente"), "acao": _tentar_novamente},
		{"texto": Dados.texto("voltar_menu"), "acao": GameManager.abrir_titulo},
	])


## "ponto" é da cena, mas o texto fica fora do zoom: mesmo tamanho e sempre à vista.
func _texto_flutuante(
	ponto: Vector2, texto: String, cor: Color, duracao: float = 1.0
) -> Label:
	var rotulo: Label = Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size", 34)
	rotulo.add_theme_color_override("font_color", cor)
	rotulo.add_theme_color_override("font_outline_color", Color.BLACK)
	rotulo.add_theme_constant_override("outline_size", 10)
	_efeitos.add_child(rotulo)
	# Centraliza no ponto sem deixar o texto sair da cena.
	var limite: Vector2 = TAMANHO_CENA - rotulo.get_minimum_size()
	_efeitos.position = _mundo.origem()
	var na_tela: Vector2 = _mundo.transform * ponto - _efeitos.position
	var origem: Vector2 = na_tela - rotulo.get_minimum_size() / 2.0
	rotulo.position = origem.clamp(Vector2(0.0, 50.0), limite)
	var animacao: Tween = rotulo.create_tween()
	animacao.tween_property(rotulo, "position:y", rotulo.position.y - 50.0, duracao)
	var sumir: PropertyTweener = animacao.parallel().tween_property(rotulo, "modulate:a", 0.0, duracao)
	sumir.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	animacao.tween_callback(rotulo.queue_free)
	return rotulo
