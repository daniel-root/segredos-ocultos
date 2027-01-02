extends RefCounted
## Leitura dos JSON do jogo (cenas, regras e textos), com cache em memória.

const CAMINHO_TEXTOS: String = "res://dados/textos/pt_br.json"
const CAMINHO_REGRAS: String = "res://dados/regras.json"
const CAMINHO_PERSONAGENS: String = "res://dados/personagens.json"

static var _cache: Dictionary = {}


## Lê um JSON cuja raiz é um objeto. Em caso de erro, avisa e devolve {}.
static func carregar_json(caminho: String) -> Dictionary:
	if _cache.has(caminho):
		return _cache[caminho]
	var conteudo: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not (conteudo is Dictionary):
		push_error("JSON ausente ou inválido: %s" % caminho)
		return {}
	_cache[caminho] = conteudo
	return conteudo


## Texto de interface pela chave. "valores" preenche marcadores como {pontos}.
static func texto(chave: String, valores: Dictionary = {}) -> String:
	return str(carregar_json(CAMINHO_TEXTOS).get(chave, chave)).format(valores)


## Campo de texto opcional de um JSON: ausente ou nulo vira "".
static func texto_opcional(dados: Dictionary, campo: String) -> String:
	var valor: Variant = dados.get(campo)
	return "" if valor == null else str(valor)


## Nome, retrato e expressões de um personagem. Id vazio (narração) devolve {}.
static func personagem(id: String) -> Dictionary:
	if id.is_empty():
		return {}
	var personagens: Dictionary = carregar_json(CAMINHO_PERSONAGENS)
	if not personagens.has(id):
		push_error("Personagem ausente: %s" % id)
		return {}
	return personagens[id]


## Retrato de um personagem na expressão da fala. Sem expressão, ou se ela não puder ser
## carregada, vale o "retrato" padrão. Devolve null quando nem ele existe.
static func retrato(dados_personagem: Dictionary, expressao: String) -> Texture2D:
	if not expressao.is_empty():
		var expressoes: Variant = dados_personagem.get("expressoes")
		if expressoes is Dictionary:
			var textura: Texture2D = _carregar_textura((expressoes as Dictionary).get(expressao))
			if textura != null:
				return textura
		push_warning("Expressão indisponível, usando o retrato padrão: %s" % expressao)
	return _carregar_textura(dados_personagem.get("retrato"))


static func _carregar_textura(caminho: Variant) -> Texture2D:
	if not (caminho is String) or not ResourceLoader.exists(caminho):
		return null
	return load(caminho) as Texture2D


## Valor numérico de dados/regras.json.
static func regra(chave: String) -> float:
	var regras: Dictionary = carregar_json(CAMINHO_REGRAS)
	if not regras.has(chave):
		push_error("Regra ausente: %s" % chave)
		return 0.0
	return float(regras[chave])


## Converte [x, y, largura, altura] em Rect2.
static func ler_rect(valor: Variant) -> Rect2:
	if not (valor is Array) or (valor as Array).size() != 4:
		push_error("Esperado [x, y, largura, altura], recebido: %s" % str(valor))
		return Rect2()
	var v: Array = valor
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))
