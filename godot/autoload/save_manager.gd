extends Node
## Leitura e gravação do save local. Não conhece as regras do jogo.

const CAMINHO: String = "user://savegame.json"
const CAMINHO_TEMPORARIO: String = "user://savegame.tmp"


## Grava em um arquivo temporário e só então troca, para que uma queda no meio
## da escrita não corrompa o save anterior.
func salvar(dados: Dictionary) -> bool:
	var arquivo: FileAccess = FileAccess.open(CAMINHO_TEMPORARIO, FileAccess.WRITE)
	if arquivo == null:
		push_error("Falha ao abrir o save: %s" % error_string(FileAccess.get_open_error()))
		return false
	arquivo.store_string(JSON.stringify(dados, "\t"))
	var erro: Error = arquivo.get_error()
	arquivo.close()
	if erro == OK:
		erro = DirAccess.rename_absolute(CAMINHO_TEMPORARIO, CAMINHO)
	if erro != OK:
		push_error("Falha ao gravar o save: %s" % error_string(erro))
	return erro == OK


## Devolve {} quando não há save ou quando ele está ilegível.
func carregar() -> Dictionary:
	if not FileAccess.file_exists(CAMINHO):
		return {}
	var conteudo: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
	if conteudo is Dictionary:
		return conteudo
	push_warning("Save ilegível, começando sem progresso: %s" % CAMINHO)
	return {}
