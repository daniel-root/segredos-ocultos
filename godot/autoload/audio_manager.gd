extends Node
## Música em loop e efeitos sonoros, cada um no seu canal de volume.
## Para trocar um som, substitua o .wav mantendo o nome.

const CANAL_MUSICA: StringName = &"Musica"
const CANAL_EFEITOS: StringName = &"Efeitos"
const MUSICA_SUSPENSE: AudioStream = preload("res://assets/audio/suspense.wav")
const EFEITOS: Dictionary = {
	"acerto": preload("res://assets/audio/acerto.wav"),
	"erro": preload("res://assets/audio/erro.wav"),
	"dica": preload("res://assets/audio/dica.wav"),
	"vitoria": preload("res://assets/audio/vitoria.wav"),
	"derrota": preload("res://assets/audio/derrota.wav"),
	"pow": preload("res://assets/audio/pow.wav"),
	"boom": preload("res://assets/audio/boom.wav"),
}

var _musica: AudioStreamPlayer = null
var _efeitos: Dictionary = {}


func _ready() -> void:
	# O som continua nas telas de pausa, pista, falha e vitória.
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false # quem encerra é _notification()
	_criar_canal(CANAL_MUSICA)
	_criar_canal(CANAL_EFEITOS)
	_musica = _criar_tocador(MUSICA_SUSPENSE, CANAL_MUSICA)
	var onda: AudioStreamWAV = _musica.stream as AudioStreamWAV
	if onda != null:
		onda.loop_mode = AudioStreamWAV.LOOP_FORWARD
		onda.loop_end = int(onda.get_length() * onda.mix_rate)
	for nome: String in EFEITOS:
		_efeitos[nome] = _criar_tocador(EFEITOS[nome], CANAL_EFEITOS)


## Ao fechar a janela, para os sons e espera o servidor de áudio soltá-los. Sem isso,
## o Godot acusa recursos presos na memória se algo estiver tocando.
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_CLOSE_REQUEST:
		return
	for tocador: AudioStreamPlayer in get_children():
		tocador.stop()
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()


func tocar_musica() -> void:
	if not _musica.playing:
		_musica.play()


func parar_musica() -> void:
	_musica.stop()


func tocar_efeito(nome: String) -> void:
	var tocador: AudioStreamPlayer = _efeitos.get(nome)
	if tocador == null:
		push_error("Efeito sonoro desconhecido: %s" % nome)
		return
	tocador.play()


## valor vai de 0.0 (mudo) a 1.0.
func definir_volume(canal: StringName, valor: float) -> void:
	var indice: int = AudioServer.get_bus_index(canal)
	AudioServer.set_bus_mute(indice, valor <= 0.0)
	AudioServer.set_bus_volume_db(indice, linear_to_db(maxf(valor, 0.001)))


func _criar_canal(nome: StringName) -> void:
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, nome)


func _criar_tocador(som: AudioStream, canal: StringName) -> AudioStreamPlayer:
	var tocador: AudioStreamPlayer = AudioStreamPlayer.new()
	tocador.stream = som
	tocador.bus = canal
	tocador.max_polyphony = 3
	add_child(tocador)
	return tocador
