extends Node
## Progresso do jogador, configurações e troca de telas.

signal modo_relaxado_mudou(ativo: bool)

const Dados := preload("res://scripts/dados.gd")
const VERSAO_SAVE: int = 1
const CAMINHO_CAPITULO: String = "res://dados/%s.json"
const TELA_TITULO: String = "res://cenas/tela_titulo.tscn"
const TELA_BUSCA: String = "res://cenas/hidden_object_scene.tscn"

var capitulo_id: String = "capitulo_01"
## Cena a jogar. Vazia quando não há jogo em andamento.
var cena_atual: String = ""
var cenas_concluidas: Array[String] = []
var pontos_por_cena: Dictionary = {}
## Pistas coletadas, no formato "cena/objeto".
var pistas: Array[String] = []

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
	cena_atual = primeira_cena()
	cenas_concluidas.clear()
	pontos_por_cena.clear()
	pistas.clear()
	salvar()


## Registra o resultado da cena atual e aponta para a próxima.
## Devolve true se existe uma próxima cena no capítulo.
func concluir_cena(pontos: int, pistas_da_cena: Array[String]) -> bool:
	pontos_por_cena[cena_atual] = pontos
	if not cenas_concluidas.has(cena_atual):
		cenas_concluidas.append(cena_atual)
	for pista: String in pistas_da_cena:
		if not pistas.has(pista):
			pistas.append(pista)
	var ordem: Array[String] = _ids_das_cenas()
	var proxima: int = ordem.find(cena_atual) + 1
	var tem_proxima: bool = proxima < ordem.size()
	if tem_proxima:
		cena_atual = ordem[proxima]
	salvar()
	return tem_proxima


func salvar() -> void:
	SaveManager.salvar({
		"versao": VERSAO_SAVE,
		"capitulo": capitulo_id,
		"cena_atual": cena_atual,
		"cenas_concluidas": cenas_concluidas,
		"pontos_por_cena": pontos_por_cena,
		"pistas": pistas,
		"config": {
			"modo_relaxado": modo_relaxado,
			"volume_musica": volume_musica,
			"volume_efeitos": volume_efeitos,
		},
	})


# --- Cenas do capítulo ---

func primeira_cena() -> String:
	var ordem: Array[String] = _ids_das_cenas()
	return "" if ordem.is_empty() else ordem[0]


## Primeira cena do capítulo que já tem conteúdo ("" se nenhuma tiver).
func primeira_cena_pronta() -> String:
	for id: String in _ids_das_cenas():
		if cena_pronta(id):
			return id
	return ""


func dados_da_cena(id: String) -> Dictionary:
	for cena: Dictionary in _cenas_do_capitulo():
		if str(cena["id"]) == id:
			return Dados.carregar_json(str(cena["arquivo"]))
	return {}


## Uma cena de busca só pode ser aberta quando já tem objetos no JSON.
func cena_pronta(id: String) -> bool:
	var objetos: Array = dados_da_cena(id).get("objetos", [])
	return not objetos.is_empty()


# --- Navegação ---

## Devolve false se a cena atual ainda não tem conteúdo.
func abrir_cena_atual() -> bool:
	if not cena_pronta(cena_atual):
		return false
	salvar()
	_trocar_tela(TELA_BUSCA)
	return true


func abrir_titulo() -> void:
	AudioManager.parar_musica()
	_trocar_tela(TELA_TITULO)


func _trocar_tela(caminho: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(caminho)


func _cenas_do_capitulo() -> Array:
	return Dados.carregar_json(CAMINHO_CAPITULO % capitulo_id).get("cenas", [])


func _ids_das_cenas() -> Array[String]:
	var ids: Array[String] = []
	for cena: Dictionary in _cenas_do_capitulo():
		ids.append(str(cena["id"]))
	return ids


func _carregar_save() -> void:
	var save: Dictionary = SaveManager.carregar()
	var config: Variant = save.get("config")
	if config is Dictionary:
		modo_relaxado = config.get("modo_relaxado", false) == true
		volume_musica = _ler_numero(config.get("volume_musica"), volume_musica)
		volume_efeitos = _ler_numero(config.get("volume_efeitos"), volume_efeitos)
	# Save de outro capítulo ou com cena desconhecida: aproveita só as configurações.
	var cena: String = str(save.get("cena_atual", ""))
	if str(save.get("capitulo", "")) != capitulo_id or not _ids_das_cenas().has(cena):
		return
	cena_atual = cena
	cenas_concluidas = _ler_lista(save.get("cenas_concluidas"))
	pistas = _ler_lista(save.get("pistas"))
	var pontos: Variant = save.get("pontos_por_cena")
	if pontos is Dictionary:
		for id: String in pontos:
			pontos_por_cena[id] = int(_ler_numero(pontos[id], 0.0))


func _ler_numero(valor: Variant, padrao: float) -> float:
	return float(valor) if valor is float or valor is int else padrao


func _ler_lista(valor: Variant) -> Array[String]:
	var lista: Array[String] = []
	if valor is Array:
		for item: Variant in valor:
			lista.append(str(item))
	return lista
