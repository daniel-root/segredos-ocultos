extends "res://testes/base.gd"
## Caderno: 24 objetos, 13 anotações. Fases:
## - combinacoes: todos os conjuntos de objetos de cada busca, em ordem normal, inversa e
##   com repetição, mais dados inválidos;
## - jogo: o Caderno aberto durante a partida, na derrota, na vitória e na escolha;
## - antigo: save anterior às anotações, com as 24 chaves (o rodar.py o prepara).

const Anotacoes := preload("res://scripts/anotacoes.gd")
const CAMINHO_CONFIG := "res://dados/caderno_01.json"
const BUSCAS: Array[String] = ["cozinha", "corredor", "sala"]
const EQUIPAMENTOS: Array[String] = ["lanterna", "distintivo", "luvas", "chave"]
## Anotações completas somadas ao fim de cada busca.
const COMPLETAS: Dictionary = {"cozinha": 3, "corredor": 9, "sala": 13}

var _gm: Node
var _config: Dictionary


func testar() -> void:
	_gm = root.get_node("GameManager")
	_config = ler_json(CAMINHO_CONFIG)
	match args[0]:
		"combinacoes":
			_conferir_config()
			await _combinacoes()
			_dados_invalidos()
			await _capitulo_sem_anotacoes()
		"jogo":
			await _jogo()
		"antigo":
			await _save_antigo()
		"cheio":
			await _fotos_do_caderno()


# --- Combinações ---


func _conferir_config() -> void:
	var fontes: Array = []
	for anotacao: Dictionary in _config["anotacoes"]:
		fontes.append_array(anotacao["fontes"])
	var simples: Array = _config["anotacoes"].filter(
		func(a: Dictionary) -> bool: return a["fontes"].size() == 1
	)
	conferir("13 anotações, 6 simples", _config["anotacoes"].size() == 13 and simples.size() == 6)
	conferir(
		"20 fontes e 4 só de busca", fontes.size() == 20 and _config["somente_busca"].size() == 4
	)
	var exu: bool = (fontes + _config["somente_busca"]).any(
		func(chave: String) -> bool: return chave.ends_with("/exu")
	)
	conferir("Exu fora do Caderno", not exu)


func _combinacoes() -> void:
	for cena: String in BUSCAS:
		_gm.novo_jogo()
		var chaves: Array[String] = []
		for objeto: Dictionary in _gm.dados_da_cena(cena)["objetos"]:
			chaves.append("%s/%s" % [cena, objeto["id"]])
		for mascara: int in 256:
			var ordem: Array[String] = []
			for i: int in 8:
				if mascara & (1 << i):
					ordem.append(chaves[i])
			var inversa: Array[String] = ordem.duplicate()
			inversa.reverse()
			_conferir_projecao("%s %d normal" % [cena, mascara], ordem, ordem)
			_conferir_projecao("%s %d inversa" % [cena, mascara], inversa, inversa)
			_conferir_projecao("%s %d repetida" % [cena, mascara], ordem + inversa + ordem, ordem)
		await quadros(1)
		_estabilidade(cena, chaves)


## Recalcula o esperado de forma independente do jogo e compara cartão por cartão.
func _conferir_projecao(nome: String, achados: Array[String], unicos: Array[String]) -> void:
	# Metade vem do save e metade da busca em andamento: o resultado não pode mudar.
	@warning_ignore("integer_division")
	var meio: int = achados.size() / 2
	var salvos: Array[String] = achados.slice(0, meio)
	_gm.pistas = salvos
	var conteudo: Dictionary = _gm.conteudo_do_caderno(achados.slice(meio))
	var esperados: Array = _esperados(unicos)
	var completas: int = (
		esperados.filter(func(cartao: Dictionary) -> bool: return cartao["completa"]).size()
	)
	var certo: bool = (
		conteudo["cartoes"] == esperados
		and conteudo["completas"] == completas
		and conteudo["total"] == 13
		and not conteudo["erro"]
		and _gm.pistas == achados.slice(0, meio)
	)
	conferir(
		nome, certo, conteudo["cartoes"].map(func(c: Dictionary) -> String: return c["titulo"])
	)


func _esperados(unicos: Array[String]) -> Array:
	var cartoes: Array = []
	var feitas: Array = []
	for chave: String in unicos:
		for anotacao: Dictionary in _config["anotacoes"]:
			if not anotacao["fontes"].has(chave) or feitas.has(anotacao["id"]):
				continue
			feitas.append(anotacao["id"])
			var objetos: Array = []
			for fonte: String in anotacao["fontes"]:
				if unicos.has(fonte):
					objetos.append(_objeto(fonte))
			var completa: bool = objetos.size() == anotacao["fontes"].size()
			var textos: Dictionary = anotacao
			if not completa:
				textos = anotacao["parciais"][chave]
			(
				cartoes
				. append(
					{
						"titulo": textos["titulo"],
						"texto": textos["texto"],
						"objetos": objetos,
						"completa": completa,
					}
				)
			)
	return cartoes


func _objeto(chave: String) -> Dictionary:
	var partes: PackedStringArray = chave.split("/")
	for objeto: Dictionary in ler_json("res://dados/cenas/%s.json" % partes[0])["objetos"]:
		if objeto["id"] == partes[1]:
			return objeto
	return {}


## Achar mais um objeto nunca tira um cartão do lugar nem repete um já existente.
func _estabilidade(cena: String, chaves: Array[String]) -> void:
	for ordem: Array[String] in [chaves, _invertida(chaves)]:
		var achados: Array[String] = []
		var lugares: Array = []
		_gm.pistas = [] as Array[String]
		for chave: String in ordem:
			achados.append(chave)
			var agora: Array = _gm.conteudo_do_caderno(achados)["cartoes"].map(_id_da_anotacao)
			conferir(
				"%s: lugares estáveis até %s" % [cena, chave],
				agora.slice(0, lugares.size()) == lugares
			)
			lugares = agora


func _invertida(chaves: Array[String]) -> Array[String]:
	var copia: Array[String] = chaves.duplicate()
	copia.reverse()
	return copia


func _id_da_anotacao(cartao: Dictionary) -> String:
	for anotacao: Dictionary in _config["anotacoes"]:
		var textos: Array = [anotacao["texto"]]
		for parcial: Dictionary in anotacao.get("parciais", {}).values():
			textos.append(parcial["texto"])
		if textos.has(cartao["texto"]):
			return anotacao["id"]
	return ""


func _dados_invalidos() -> void:
	_gm.pistas = ["sala/nao_existe", "torto", "sala/exu", "sala/livro"] as Array[String]
	var conteudo: Dictionary = _gm.conteudo_do_caderno()
	conferir("chaves desconhecidas são ignoradas", conteudo["cartoes"].size() == 1)
	var objetos: Dictionary = {
		"cozinha/celular": _objeto("cozinha/celular"), "cozinha/radio": _objeto("cozinha/radio")
	}
	for vazio: Dictionary in [{}, {"anotacoes": "texto"}, {"anotacoes": []}]:
		conferir("arquivo ruim vira erro", Anotacoes.por_anotacao(vazio, objetos)["erro"])
	var ruim: Dictionary = _config.duplicate(true)
	ruim["anotacoes"][0].erase("texto")
	ruim["anotacoes"][1].erase("parciais")
	ruim["anotacoes"].append("torto")
	conteudo = Anotacoes.por_anotacao(ruim, objetos)
	conferir(
		"anotação ruim não derruba as outras",
		not conteudo["erro"] and conteudo["cartoes"].size() == 1 and conteudo["completas"] == 1
	)


## Sem "caderno" no capítulo, vale o comportamento antigo: um cartão por objeto.
func _capitulo_sem_anotacoes() -> void:
	var capitulo: Dictionary = _gm._capitulo()
	var caminho: String = capitulo["caderno"]
	capitulo.erase("caderno")
	_gm.pistas = ["cozinha/lanterna", "sala/livro"] as Array[String]
	var conteudo: Dictionary = _gm.conteudo_do_caderno()
	conferir(
		"sem anotações: um cartão por objeto",
		conteudo["cartoes"].size() == 2 and conteudo["total"] == 0
	)
	conferir("sem anotações: tudo é pista", _gm.gera_anotacao("cozinha/lanterna"))
	await abrir_cena("cozinha")
	var caderno: Control = current_scene.get_node("HUD/%Caderno")
	caderno.abrir(conteudo)
	await quadros()
	conferir("sem anotações: sem contador", not caderno.get_node("%Progresso").visible)
	conferir(
		"sem anotações: cartão sem estado",
		rotulos(caderno.get_node("%Lista").get_child(0)).size() == 2
	)
	capitulo["caderno"] = "res://dados/nao_existe.json"
	caderno.abrir(_gm.conteudo_do_caderno())
	await quadros()
	conferir(
		"arquivo ausente: mensagem própria, diferente de vazio",
		caderno.get_node("%Lista").get_child(0).text.begins_with("Não foi possível")
	)
	await foto("caderno_erro")
	caderno.fechar()
	await botao(aviso_botao(0))
	await achar(1)
	conferir("arquivo ausente: a busca continua", current_scene._partida.pontos == 100)
	capitulo["caderno"] = caminho
	_gm.novo_jogo()


# --- Durante o jogo ---


func _jogo() -> void:
	_gm.novo_jogo()
	await _so_equipamentos()
	await _uma_e_duas_fontes()
	await _derrota()
	for cena: String in BUSCAS:
		await _busca_completa(cena)
	await _escolha()


func _achar_id(id: String) -> void:
	for objeto: Node in current_scene._objetos:
		if objeto.id == id:
			await clicar(na_cena(objeto.hitbox.get_center()))


## Abre pelo botão da HUD, confere o cabeçalho e os cartões e fecha pelo botão.
func _conferir_aberto(nome: String, cartoes: int, completas: int) -> void:
	var cena: Node = current_scene
	var caderno: Control = cena.get_node("HUD/%Caderno")
	await botao(cena.get_node("HUD/%BotaoCaderno"))
	conferir(nome + ": abre e pausa", caderno.visible and paused)
	conferir(
		nome + ": contador",
		caderno.get_node("%Progresso").text == "%d de 13 anotações completas" % completas,
		caderno.get_node("%Progresso").text
	)
	conferir(
		nome + ": cabe na tela",
		root.get_visible_rect().encloses(caderno.get_node("Centro/Painel").get_global_rect())
	)
	var conteudo: Dictionary = _gm.conteudo_do_caderno(cena._pistas_achadas)
	conferir(nome + ": cartões", conteudo["cartoes"].size() == cartoes, conteudo["cartoes"].size())
	if cartoes > 0:
		await conferir_cartoes(caderno, conteudo, nome)
		caderno.get_node("%Rolagem").scroll_vertical = 0
	else:
		conferir(
			nome + ": vazio",
			caderno.get_node("%Lista").get_child(0).text == "Nenhuma pista encontrada ainda."
		)
	for rotulo: Label in rotulos(caderno):
		conferir(nome + ": texto de 28 px", rotulo.get_theme_font_size("font_size") >= 28)
	await foto(nome.replace(" ", "_"))
	await botao(caderno.get_node("%Fechar"))
	conferir(nome + ": fecha e volta à busca", not caderno.visible and not paused and cena._jogando)


func _so_equipamentos() -> void:
	await abrir_cena("cozinha")
	await botao(aviso_botao(0))
	var hud: Node = current_scene.get_node("HUD")
	for id: String in EQUIPAMENTOS:
		await _achar_id(id)
		var dados: Dictionary = _objeto("cozinha/" + id)
		conferir(
			"comentário de %s sem anunciar pista" % id,
			(
				hud.get_node("%AvisoTexto").text == dados["pista"]
				and hud.get_node("%AvisoTitulo").text == dados["nome"]
			)
		)
		if id == "lanterna":
			await foto("comentario_lanterna")
		await botao(aviso_botao(0))
	conferir(
		"equipamentos pontuam", current_scene._partida.pontos == 460, current_scene._partida.pontos
	)
	conferir("equipamentos registrados", current_scene._pistas_achadas.size() == 4)
	await _conferir_aberto("so equipamentos", 0, 0)


func _uma_e_duas_fontes() -> void:
	var hud: Node = current_scene.get_node("HUD")
	await _achar_id("azulejo")
	conferir("evidência anuncia pista", hud.get_node("%AvisoTitulo").text == "Nova Pista")
	await botao(aviso_botao(0))
	await _conferir_aberto("azulejo parcial", 1, 0)
	await botao(hud.get_node("%BotaoDica"))
	await _achar_id("azulejo")
	await _conferir_aberto("dica e repeticao nao criam", 1, 0)
	await _achar_id("caneca")
	await botao(aviso_botao(0))
	await _conferir_aberto("estrondo completo", 1, 1)
	await _achar_id("radio")
	await botao(aviso_botao(0))
	await _conferir_aberto("segunda anotacao", 2, 2)


func _derrota() -> void:
	current_scene._partida.tempo = 0.01
	await quadros(5)
	conferir("derrota não salva", _gm.pistas.is_empty() and save_no_disco()["pistas"].is_empty())
	await botao(aviso_botao(0))
	await _conferir_aberto("depois da derrota", 0, 0)


func _busca_completa(cena: String) -> void:
	if _gm.cena_atual != cena or current_scene.name != "HiddenObjectScene":
		await abrir_cena(cena)
	if current_scene.get_node("HUD/%Aviso").visible:
		await botao(aviso_botao(0))
	if cena == "cozinha":
		for id: String in ["celular", "caneca", "azulejo", "radio"]:
			await _achar_id(id)
			await botao(aviso_botao(0))
		await _conferir_aberto("cozinha sem equipamentos", 3, 3)
		conferir(
			"3 anotações prontas não encerram a busca", current_scene._partida.encerrada == false
		)
		await achar(3)
	elif cena == "corredor":
		await achar(6)
		await _conferir_aberto("corredor parcial", 8, 7)
		await achar(1)
	else:
		await achar(4)
		await _conferir_aberto("sala parcial", 12, 10)
		await achar(3)
	conferir("%s: 7 objetos não avançam" % cena, _gm.cena_atual == cena)
	await achar(1)
	var hud: Node = current_scene.get_node("HUD")
	conferir("%s: vitória com 900" % cena, current_scene._partida.pontos == 900)
	await botao(hud.get_node("%BotaoCaderno"))
	conferir("%s: o Caderno não abre sobre a vitória" % cena, not hud.get_node("%Caderno").visible)
	var objetos: int = 8 * (BUSCAS.find(cena) + 1)
	conferir(
		"%s: %d objetos no save" % [cena, objetos], save_no_disco()["pistas"].size() == objetos
	)
	var conteudo: Dictionary = _gm.conteudo_do_caderno()
	conferir(
		"%s: %d anotações completas" % [cena, COMPLETAS[cena]],
		conteudo["completas"] == COMPLETAS[cena] and conteudo["cartoes"].size() == COMPLETAS[cena]
	)
	await botao(aviso_botao(0))
	await quadros(8)
	if cena == "cozinha":
		_recarregar()
		conferir(
			"recarga na passagem: 8 objetos e 3 anotações",
			(
				_gm.cena_atual == "passagem_cozinha"
				and _gm.pistas.size() == 8
				and _gm.conteudo_do_caderno()["completas"] == 3
			)
		)


func _recarregar() -> void:
	_gm.pistas = [] as Array[String]
	_gm.cena_atual = ""
	_gm._carregar_save()


func _escolha() -> void:
	conferir("2.700 pontos", _gm.pontuacao_total() == 2700)
	conferir("escolha final", _gm.cena_atual == "escolha_final")
	await toque()
	await create_timer(0.7).timeout
	var save_antes: Dictionary = save_no_disco()
	await botao(opcoes().get_child(2))
	var caderno: Control = current_scene.get_node("Caderno")
	conferir("13 de 13", caderno.get_node("%Progresso").text == "13 de 13 anotações completas")
	await foto("escolha_caderno_cheio")
	await conferir_cartoes(caderno, _gm.conteudo_do_caderno(), "escolha")
	await botao(caderno.get_node("%Fechar"))
	conferir(
		"volta à escolha sem decidir", opcoes().get_child_count() == 3 and _gm.escolhas.is_empty()
	)
	conferir("o Caderno não mexe no save", save_no_disco() == save_antes)
	conferir("o save não guarda anotações", not JSON.stringify(save_antes).contains("anota"))
	_gm.novo_jogo()
	conferir("novo jogo começa vazio", _gm.conteudo_do_caderno()["cartoes"].is_empty())


# --- Save antigo e fotos ---


func _save_antigo() -> void:
	conferir("save antigo: 24 objetos", _gm.pistas.size() == 24, _gm.pistas.size())
	var antes: Dictionary = save_no_disco()
	var conteudo: Dictionary = _gm.conteudo_do_caderno()
	conferir(
		"save antigo: 13 completas",
		conteudo["completas"] == 13 and conteudo["cartoes"].size() == 13
	)
	await botao(current_scene.get_node("%Continuar"))
	await quadros(8)
	current_scene._abrir_caderno()
	await quadros()
	await conferir_cartoes(current_scene.get_node("Caderno"), conteudo, "save antigo")
	conferir("save antigo: mesma versão e mesmas chaves", save_no_disco() == antes)


## Só para fotos: o Caderno cheio, de ponta a ponta.
func _fotos_do_caderno() -> void:
	_gm.novo_jogo()
	for cena: String in BUSCAS:
		for objeto: Dictionary in _gm.dados_da_cena(cena)["objetos"]:
			_gm.pistas.append("%s/%s" % [cena, objeto["id"]])
	await abrir_cena("sala")
	await botao(aviso_botao(0))
	await botao(current_scene.get_node("HUD/%BotaoCaderno"))
	var rolagem: ScrollContainer = current_scene.get_node("HUD/%Caderno").get_node("%Rolagem")
	var parte: int = 1
	while true:
		await foto("cheio_%02d" % parte)
		var antes: int = rolagem.scroll_vertical
		rolagem.scroll_vertical += 380
		await quadros()
		if rolagem.scroll_vertical == antes:
			break
		parte += 1
	conferir("rola até o fim", parte > 3, parte)
