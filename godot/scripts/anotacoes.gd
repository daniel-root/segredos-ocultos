extends RefCounted
## Monta os cartões do Caderno a partir dos objetos já achados. Nada daqui vai para o save:
## ele guarda só as chaves "cena/objeto", e as anotações são recalculadas a cada abertura.
##
## As funções recebem "objetos": chave -> objeto do JSON, na ordem de descoberta. Devolvem
## {"cartoes", "completas", "total", "erro"}. Cada cartão é {"titulo", "texto", "objetos"},
## mais "completa" quando o capítulo tem anotações.

const Dados := preload("res://scripts/dados.gd")


## Capítulo sem anotações: um cartão por objeto com "pista".
static func por_objeto(objetos: Dictionary) -> Dictionary:
	var cartoes: Array[Dictionary] = []
	for chave: String in objetos:
		var objeto: Dictionary = objetos[chave]
		var texto: String = Dados.texto_opcional(objeto, "pista")
		if not texto.is_empty():
			cartoes.append({"titulo": str(objeto["nome"]), "texto": texto, "objetos": [objeto]})
	return _conteudo(cartoes)


## Capítulo com anotações. Cada uma entra na posição da primeira fonte achada e é
## atualizada no mesmo lugar quando a segunda aparece, em qualquer ordem.
static func por_anotacao(config: Dictionary, objetos: Dictionary) -> Dictionary:
	var anotacoes: Array[Dictionary] = _anotacoes_validas(config)
	if anotacoes.is_empty():
		var vazio: Dictionary = _conteudo([])
		vazio["erro"] = true
		return vazio
	var por_fonte: Dictionary = {}
	for anotacao: Dictionary in anotacoes:
		for fonte: String in anotacao["fontes"]:
			por_fonte[fonte] = anotacao
	var cartoes: Array[Dictionary] = []
	var ja_criadas: Dictionary = {}
	for chave: String in objetos:
		if not por_fonte.has(chave):
			if so_de_busca(config, chave):
				continue
			push_warning("Objeto sem anotação no Caderno: %s" % chave)
			continue
		var anotacao: Dictionary = por_fonte[chave]
		if not ja_criadas.has(anotacao["id"]):
			ja_criadas[anotacao["id"]] = true
			cartoes.append(_criar_cartao(anotacao, objetos))
	return _conteudo(cartoes, anotacoes.size())


## Objetos que pontuam e contam para a cena, mas não geram anotação.
static func so_de_busca(config: Dictionary, chave: String) -> bool:
	var chaves: Variant = config.get("somente_busca")
	return chaves is Array and (chaves as Array).has(chave)


## Com uma fonte faltando, mostra só o que já foi achado e nada sobre a outra.
static func _criar_cartao(anotacao: Dictionary, objetos: Dictionary) -> Dictionary:
	var fontes: Array = anotacao["fontes"]
	var achadas: Array = fontes.filter(func(fonte: String) -> bool: return objetos.has(fonte))
	var completa: bool = achadas.size() == fontes.size()
	var textos: Dictionary = anotacao if completa else anotacao["parciais"][achadas[0]]
	return {
		"titulo": str(textos["titulo"]),
		"texto": str(textos["texto"]),
		"objetos": achadas.map(func(fonte: String) -> Dictionary: return objetos[fonte]),
		"completa": completa,
	}


static func _conteudo(cartoes: Array[Dictionary], total: int = 0) -> Dictionary:
	var completas: int = 0
	for cartao: Dictionary in cartoes:
		if cartao.get("completa") == true:
			completas += 1
	return {"cartoes": cartoes, "completas": completas, "total": total, "erro": false}


## Uma anotação com defeito é avisada e pulada, para não derrubar as outras nem a busca.
static func _anotacoes_validas(config: Dictionary) -> Array[Dictionary]:
	var validas: Array[Dictionary] = []
	var lista: Variant = config.get("anotacoes")
	if not (lista is Array):
		push_error("Caderno sem a lista de anotações.")
		return validas
	for item: Variant in lista:
		if item is Dictionary and _anotacao_valida(item):
			validas.append(item)
		else:
			push_error("Anotação inválida no Caderno: %s" % str(item).left(80))
	return validas


static func _anotacao_valida(anotacao: Dictionary) -> bool:
	var fontes: Variant = anotacao.get("fontes")
	if not anotacao.has("id") or not _tem_textos(anotacao) or not (fontes is Array):
		return false
	match (fontes as Array).size():
		1:
			return true
		2:
			var parciais: Variant = anotacao.get("parciais")
			return parciais is Dictionary and (fontes as Array).all(
				func(fonte: Variant) -> bool: return _tem_textos(parciais.get(fonte))
			)
	return false


static func _tem_textos(dados: Variant) -> bool:
	return dados is Dictionary and dados.get("titulo") is String and dados.get("texto") is String
