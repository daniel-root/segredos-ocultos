extends Node
## Progresso do jogador, configurações e troca de telas.

signal modo_relaxado_mudou(ativo: bool)

const Dados := preload("res://scripts/dados.gd")
const Anotacoes := preload("res://scripts/anotacoes.gd")
const VERSAO_SAVE: int = 1
const CAMINHO_CAPITULO: String = "res://dados/%s.json"
const CAMINHO_MAPA_JORNADA: String = "res://dados/mapa_jornada.json"
const TELA_TITULO: String = "res://cenas/tela_titulo.tscn"
const TELA_BUSCA: String = "res://cenas/hidden_object_scene.tscn"
const TELA_NARRATIVA: String = "res://cenas/cena_narrativa.tscn"
## Cena da escolha dos finais. Cada opção dela tem o id do final que abre.
const ESCOLHA_FINAL: String = "escolha_final"

var capitulo_id: String = "capitulo_01"
## Cena a jogar. Vazia quando não há jogo em andamento.
var cena_atual: String = ""
var cenas_concluidas: Array[String] = []
var pontos_por_cena: Dictionary = {}
## Todos os objetos achados, no formato "cena/objeto", inclusive os que não geram anotação.
var pistas: Array[String] = []
## Respostas do jogador nos diálogos: "cena/fala" -> id da escolha.
var escolhas: Dictionary = {}

var modo_relaxado: bool = false
var volume_musica: float = 0.8
var volume_efeitos: float = 0.8


func _ready() -> void:
	_carregar_save()
	definir_volume_musica(volume_musica)
	definir_volume_efeitos(volume_efeitos)


# --- Configurações (quem altera chama salvar() ao terminar) ---

func definir_modo_relaxado(ativo: bool) -> void:
	if ativo == modo_relaxado:
		return
	modo_relaxado = ativo
	modo_relaxado_mudou.emit(ativo)


func definir_volume_musica(valor: float) -> void:
	volume_musica = clampf(valor, 0.0, 1.0)
	AudioManager.definir_volume(AudioManager.CANAL_MUSICA, volume_musica)


func definir_volume_efeitos(valor: float) -> void:
	volume_efeitos = clampf(valor, 0.0, 1.0)
	AudioManager.definir_volume(AudioManager.CANAL_EFEITOS, volume_efeitos)


# --- Progresso ---

func tem_progresso() -> bool:
	return not cena_atual.is_empty()


## Apaga o progresso e mantém as configurações.
func novo_jogo() -> void:
	cena_atual = primeira_cena_pronta()
	cenas_concluidas.clear()
	pontos_por_cena.clear()
	pistas.clear()
	escolhas.clear()
	salvar()


## Registra o resultado da busca atual e aponta para a próxima cena.
## Devolve false se não houver outra cena para jogar.
func concluir_cena(pontos: int, pistas_da_cena: Array[String]) -> bool:
	pontos_por_cena[cena_atual] = pontos
	for pista: String in pistas_da_cena:
		if not pistas.has(pista):
			pistas.append(pista)
	return _avancar()


## O mesmo para uma cena narrativa. "respostas" vai de id da fala para id da escolha.
func concluir_narrativa(respostas: Dictionary) -> bool:
	for fala: String in respostas:
		escolhas["%s/%s" % [cena_atual, fala]] = respostas[fala]
	return _avancar()


func pontuacao_total() -> int:
	var total: int = 0
	for cena: String in pontos_por_cena:
		total += int(pontos_por_cena[cena])
	return total


## Objetos achados, na ordem de descoberta: os já salvos e os "extras" da cena em
## andamento. Vai de "cena/objeto" para o objeto do JSON, sem repetir chave.
func objetos_achados(extras: Array[String] = []) -> Dictionary:
	var achados: Dictionary = {}
	for chave: String in pistas + extras:
		var objeto: Dictionary = _dados_da_pista(chave)
		if objeto.is_empty():
			push_warning("Objeto desconhecido no progresso, ignorado: %s" % chave)
		else:
			achados[chave] = objeto
	return achados


## O que o Caderno mostra (formato em anotacoes.gd). Todas as telas usam esta função.
func conteudo_do_caderno(extras: Array[String] = []) -> Dictionary:
	if not _capitulo().has("caderno"):
		return Anotacoes.por_objeto(objetos_achados(extras))
	return Anotacoes.por_anotacao(_dados_do_caderno(), objetos_achados(extras))


## Lanterna, distintivo, luvas e chave, por exemplo, pontuam sem virar anotação.
func gera_anotacao(chave: String) -> bool:
	return not Anotacoes.so_de_busca(_dados_do_caderno(), chave)


## {} quando o capítulo não tem anotações ou o arquivo não pôde ser lido.
func _dados_do_caderno() -> Dictionary:
	var caminho: String = Dados.texto_opcional(_capitulo(), "caderno")
	return {} if caminho.is_empty() else Dados.carregar_json(caminho)


## Chave no formato "cena/objeto". Devolve {} se o objeto não existir mais no JSON.
func _dados_da_pista(chave: String) -> Dictionary:
	var partes: PackedStringArray = chave.split("/")
	if partes.size() != 2:
		return {}
	var objetos: Array = dados_da_cena(partes[0]).get("objetos", [])
	for objeto: Dictionary in objetos:
		if str(objeto["id"]) == partes[1]:
			return objeto
	return {}


## Dados do mapa da jornada: os capítulos e o próximo destino, conforme o final escolhido.
## Depois do último texto do capítulo, cena_atual é o id do final.
func mapa_da_jornada() -> Dictionary:
	var dados: Dictionary = Dados.carregar_json(CAMINHO_MAPA_JORNADA)
	var destinos: Dictionary = dados.get("proximo_destino", {})
	return {
		"capitulos": dados.get("capitulos", []),
		"destino": str(destinos.get(cena_atual, "")),
	}


func _avancar() -> bool:
	if not cenas_concluidas.has(cena_atual):
		cenas_concluidas.append(cena_atual)
	var proxima: String = _proxima_cena()
	if not proxima.is_empty():
		cena_atual = proxima
	salvar()
	return not proxima.is_empty()


## Segue a ordem do capítulo, desviando para a escolha final onde o JSON mandar.
func _proxima_cena() -> String:
	if cena_atual == ESCOLHA_FINAL:
		return str(escolhas.get(ESCOLHA_FINAL + "/final", ""))
	if _capitulo().get("escolha_final_apos_cena") == cena_atual and cena_pronta(ESCOLHA_FINAL):
		return ESCOLHA_FINAL
	var indice: int = _ids_das_cenas().find(cena_atual)
	return "" if indice < 0 else _cena_pronta_a_partir(indice + 1)


func salvar() -> void:
	SaveManager.salvar({
		"versao": VERSAO_SAVE,
		"capitulo": capitulo_id,
		"cena_atual": cena_atual,
		"cenas_concluidas": cenas_concluidas,
		"pontos_por_cena": pontos_por_cena,
		"pistas": pistas,
		"escolhas": escolhas,
		"config": {
			"modo_relaxado": modo_relaxado,
			"volume_musica": volume_musica,
			"volume_efeitos": volume_efeitos,
		},
	})


# --- Cenas do capítulo ---

## Primeira cena do capítulo que já tem conteúdo ("" se nenhuma tiver).
func primeira_cena_pronta() -> String:
	return _cena_pronta_a_partir(0)


func dados_da_cena(id: String) -> Dictionary:
	for cena: Dictionary in _cenas_do_capitulo():
		if str(cena["id"]) == id:
			return Dados.carregar_json(str(cena["arquivo"]))
	var finais: Dictionary = Dados.carregar_json(str(_capitulo()["finais"]))
	if id == ESCOLHA_FINAL:
		return finais["escolha"]
	for final: Dictionary in finais["finais"]:
		if str(final["id"]) == id:
			return final
	return {}


## Dados da cena atual para a tela que toca "campo" ("objetos" ou "falas").
## Ao rodar a tela direto pelo editor (F6), usa a primeira cena com esse conteúdo.
func dados_para_tela(campo: String) -> Dictionary:
	if not _tem_conteudo(cena_atual, campo):
		for id: String in _ids_das_cenas():
			if _tem_conteudo(id, campo):
				cena_atual = id
				break
	return dados_da_cena(cena_atual)


## Uma cena só pode ser aberta quando já tem objetos ou falas no JSON.
func cena_pronta(id: String) -> bool:
	return _tem_conteudo(id, "objetos") or _tem_conteudo(id, "falas")


func _tem_conteudo(id: String, campo: String) -> bool:
	var itens: Array = dados_da_cena(id).get(campo, [])
	return not itens.is_empty()


# --- Navegação ---

## Se a cena atual ainda não tem conteúdo, abre a próxima que tiver.
## Devolve false se não houver nenhuma.
func abrir_cena_atual() -> bool:
	if not cena_pronta(cena_atual):
		cena_atual = _cena_pronta_a_partir(maxi(0, _ids_das_cenas().find(cena_atual)))
	if cena_atual.is_empty():
		return false
	salvar()
	_trocar_tela(TELA_NARRATIVA if _tem_conteudo(cena_atual, "falas") else TELA_BUSCA)
	return true


func abrir_titulo() -> void:
	AudioManager.parar_musica()
	_trocar_tela(TELA_TITULO)


func _trocar_tela(caminho: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(caminho)


func _capitulo() -> Dictionary:
	return Dados.carregar_json(CAMINHO_CAPITULO % capitulo_id)


func _cenas_do_capitulo() -> Array:
	return _capitulo().get("cenas", [])


func _ids_das_cenas() -> Array[String]:
	var ids: Array[String] = []
	for cena: Dictionary in _cenas_do_capitulo():
		ids.append(str(cena["id"]))
	return ids


## Cenas vazias no JSON são puladas enquanto o conteúdo delas não chega.
func _cena_pronta_a_partir(indice: int) -> String:
	for id: String in _ids_das_cenas().slice(indice):
		if cena_pronta(id):
			return id
	return ""


func _carregar_save() -> void:
	var save: Dictionary = SaveManager.carregar()
	var config: Variant = save.get("config")
	if config is Dictionary:
		modo_relaxado = config.get("modo_relaxado", false) == true
		volume_musica = _ler_numero(config.get("volume_musica"), volume_musica)
		volume_efeitos = _ler_numero(config.get("volume_efeitos"), volume_efeitos)
	# Save de outro capítulo ou com cena desconhecida: aproveita só as configurações.
	var cena: String = str(save.get("cena_atual", ""))
	if str(save.get("capitulo", "")) != capitulo_id or dados_da_cena(cena).is_empty():
		return
	cena_atual = cena
	cenas_concluidas = _ler_lista(save.get("cenas_concluidas"))
	pistas = _ler_lista(save.get("pistas"))
	var pontos: Variant = save.get("pontos_por_cena")
	if pontos is Dictionary:
		for id: String in pontos:
			pontos_por_cena[id] = int(_ler_numero(pontos[id], 0.0))
	var respostas: Variant = save.get("escolhas")
	if respostas is Dictionary:
		escolhas = respostas


func _ler_numero(valor: Variant, padrao: float) -> float:
	return float(valor) if valor is float or valor is int else padrao


func _ler_lista(valor: Variant) -> Array[String]:
	var lista: Array[String] = []
	if valor is Array:
		for item: Variant in valor:
			lista.append(str(item))
	return lista
