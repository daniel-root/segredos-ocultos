extends RefCounted
## Regras de uma partida de Hidden Objects. Não conhece nós nem interface:
## a cena chama os métodos e a HUD escuta os sinais.

signal tempo_mudou(segundos: int)
signal pontos_mudaram(total: int)
signal dica_mudou(segundos_restantes: int)
signal tempo_esgotado

const Dados := preload("res://scripts/dados.gd")

var tempo: float = Dados.regra("tempo_segundos")
var pontos: int = 0
var relaxado: bool = false
var encerrada: bool = false

var _pendentes: Array[String] = []
var _acertos_seguidos: int = 0
var _combo_acumulado: int = 0
var _erros_seguidos: int = 0
var _recarga_dica: float = 0.0


func _init(ids: Array[String], modo_relaxado: bool) -> void:
	_pendentes = ids.duplicate()
	relaxado = modo_relaxado


## Envia o estado atual, para a interface começar com os valores certos.
func emitir_estado() -> void:
	tempo_mudou.emit(ceili(tempo))
	pontos_mudaram.emit(pontos)
	dica_mudou.emit(ceili(_recarga_dica))


## Avança o cronômetro e a recarga da dica.
func avancar(delta: float) -> void:
	if encerrada:
		return
	if _recarga_dica > 0.0:
		var recarga_antes: int = ceili(_recarga_dica)
		_recarga_dica = maxf(0.0, _recarga_dica - delta)
		if ceili(_recarga_dica) != recarga_antes:
			dica_mudou.emit(ceili(_recarga_dica))
	if not relaxado:
		_descontar_tempo(delta)


## Registra um acerto e devolve os pontos ganhos (0 se o objeto já foi achado).
func acertar(id: String) -> int:
	if encerrada or not _pendentes.has(id):
		return 0
	_pendentes.erase(id)
	_erros_seguidos = 0
	_acertos_seguidos += 1
	var bonus: int = 0
	if _acertos_seguidos >= 2:
		var teto: int = int(Dados.regra("combo_teto_por_cena"))
		bonus = mini(int(Dados.regra("combo_por_acerto")), teto - _combo_acumulado)
	_combo_acumulado += bonus
	var ganho: int = int(Dados.regra("pontos_por_objeto")) + bonus
	pontos += ganho
	encerrada = _pendentes.is_empty()
	pontos_mudaram.emit(pontos)
	return ganho


## Registra um clique errado. Devolve true se ele custou tempo.
func errar() -> bool:
	if encerrada:
		return false
	_acertos_seguidos = 0
	_erros_seguidos += 1
	if _erros_seguidos < int(Dados.regra("erros_para_penalidade")):
		return false
	_erros_seguidos = 0
	if relaxado:
		return false
	_descontar_tempo(Dados.regra("penalidade_segundos"))
	return true


## Usa a dica e devolve o id do próximo pendente ("" se ela estiver recarregando).
func pedir_dica() -> String:
	if encerrada or _recarga_dica > 0.0:
		return ""
	_recarga_dica = Dados.regra("dica_recarga_segundos")
	dica_mudou.emit(ceili(_recarga_dica))
	return _pendentes[0]


func todos_achados() -> bool:
	return _pendentes.is_empty()


func _descontar_tempo(segundos: float) -> void:
	var antes: int = ceili(tempo)
	tempo = maxf(0.0, tempo - segundos)
	if ceili(tempo) != antes:
		tempo_mudou.emit(ceili(tempo))
	if tempo <= 0.0:
		encerrada = true
		tempo_esgotado.emit()
