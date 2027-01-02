"""Roda os testes do jogo em uma cópia temporária, sem tocar no projeto nem no save real.

    python testes/rodar.py                      tudo, sem janela
    python testes/rodar.py caderno zoom         só estes
    python testes/rodar.py --fotos <pasta>      com janela, gravando capturas
    python testes/rodar.py --gravar-areas       atualiza areas_de_toque.json

O Godot vem de --godot, da variável GODOT ou do PATH. Use a versão travada no projeto.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
LIMITE = 110  # segundos por teste

# nome -> etapas que dividem o mesmo save, na ordem. "<nome" parte do save deixado por outro.
SERIES: dict[str, list[str]] = {
    "areas": ["areas"],
    "sala": ["sala"],
    "luz": ["luz"],
    "buscas": ["buscas"],
    "dialogos": ["dialogos"],
    "expressoes": ["expressoes"],
    "zoom": ["zoom"],
    "caderno": ["caderno combinacoes"],
    "caderno_jogo": ["caderno jogo"],
    "passagem": ["passagem antes", "passagem depois"],
    "relaxado": ["capitulo relaxado"],
    "capitulo": ["capitulo joga"],
    "caderno_antigo": ["<capitulo", "caderno antigo"],
    "laudo": ["<capitulo", "capitulo laudo", "capitulo reabre"],
    "chamado": ["<capitulo", "capitulo chamado", "capitulo reabre"],
    "ponto": ["rotas ponto"],
    "toques": ["<ponto", "toques toques"],
    "regras": ["<ponto", "toques regras"],
    "rota_laudo": ["<ponto", "rotas laudo", "rotas recarrega laudo"],
    "rota_chamado": ["<ponto", "rotas chamado", "rotas recarrega chamado"],
}
# Só fazem sentido com janela.
SERIES_DE_FOTOS = {"sala_fotos": ["<ponto", "toques fotos"], "caderno_cheio": ["caderno cheio"]}

# Avisos do GDScript que viram erro na cópia: o jogo e os testes precisam rodar sem nenhum.
AVISOS = """unassigned_variable unassigned_variable_op_assign unused_variable unused_local_constant
unused_private_class_variable unused_parameter unused_signal shadowed_variable
shadowed_variable_base_class shadowed_global_identifier unreachable_code unreachable_pattern
standalone_expression standalone_ternary incompatible_ternary unsafe_void_return
static_called_on_instance missing_tool redundant_static_unload redundant_await assert_always_true
assert_always_false integer_division narrowing_conversion int_as_enum_without_cast
int_as_enum_without_match enum_variable_without_default empty_file deprecated_keyword
confusable_identifier confusable_local_declaration confusable_local_usage
confusable_capture_reassignment confusable_temporary_modification onready_with_cast
property_used_as_function constant_used_as_function function_used_as_property""".split()


def preparar(copia: Path, godot: str) -> None:
    ignorar = shutil.ignore_patterns("addons", ".godot")
    shutil.copytree(RAIZ / "godot", copia, ignore=ignorar)
    shutil.copytree(RAIZ / "testes", copia / "testes", ignore=shutil.ignore_patterns("*.py", "*.md"))
    projeto = copia / "project.godot"
    texto = projeto.read_text(encoding="utf-8")
    # Plugins do editor são de cada pessoa e não estão na cópia.
    texto = re.sub(r'(?m)^\w+="\*?res://addons/.*\n', "", texto)
    texto = re.sub(r"\[editor_plugins\]\n+enabled=.*\n", "", texto)
    texto += "\n[debug]\n\n" + "".join(f"gdscript/warnings/{aviso}=2\n" for aviso in AVISOS)
    projeto.write_text(texto, encoding="utf-8")
    saida = executar(godot, copia, copia.parent / "importar", ["--headless", "--import"])
    if "SCRIPT ERROR" in saida:
        sys.exit("Falha ao importar o projeto:\n" + "\n".join(linhas_de_erro(saida)))


def executar(godot: str, copia: Path, save: Path, argumentos: list[str]) -> str:
    save.mkdir(parents=True, exist_ok=True)
    # Cada teste tem o seu user://, separado do save de quem joga.
    ambiente = os.environ | {"APPDATA": str(save), "XDG_DATA_HOME": str(save), "HOME": str(save)}
    processo = subprocess.Popen(
        [godot, "--path", str(copia), *argumentos],
        env=ambiente, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
    )
    try:
        return processo.communicate(timeout=LIMITE)[0].decode("utf-8", "replace")
    except subprocess.TimeoutExpired:
        encerrar(processo)
        parcial = processo.communicate()[0].decode("utf-8", "replace")
        return parcial + "\nFALHOU: passou do tempo limite"


def encerrar(processo: subprocess.Popen) -> None:
    """No Windows, o Godot de console abre o jogo em um processo filho: encerra os dois."""
    if os.name == "nt":
        comando = ["taskkill", "/F", "/T", "/PID", str(processo.pid)]
        subprocess.run(comando, capture_output=True, check=False)
    else:
        processo.kill()


def linhas_de_erro(saida: str) -> list[str]:
    return [linha for linha in saida.splitlines() if re.match(r"FALHOU|TRAVOU|SCRIPT ERROR", linha)]


def rodar_serie(
    nome: str, etapas: list[str], opcoes: argparse.Namespace, temp: Path, largura: int
) -> tuple[int, int]:
    save = temp / f"{nome}_{largura}"
    certos = erros = 0
    for etapa in etapas:
        if etapa.startswith("<"):
            shutil.copytree(temp / f"{etapa[1:]}_{largura}", save, dirs_exist_ok=True)
            continue
        teste, *extras = etapa.split()
        com_janela = opcoes.fotos is not None
        pasta = (opcoes.fotos / str(largura) / nome) if com_janela else temp
        pasta.mkdir(parents=True, exist_ok=True)
        tela = ["--resolution", f"{largura}x720"] if com_janela else ["--headless"]
        modo = "fotos" if com_janela else "logica"
        inicio = time.monotonic()
        saida = executar(opcoes.godot, temp / "godot", save, [
            *tela, "--script", f"res://testes/teste_{teste}.gd",
            "--", modo, str(pasta), str(largura), *extras,
        ])
        resultado = re.search(r"RESULTADO (\d+) ok, (\d+) falhas", saida)
        problemas = linhas_de_erro(saida)
        certos += int(resultado[1]) if resultado else 0
        erros += max(len(problemas), int(resultado[2]) if resultado else 1)
        situacao = f"{resultado[1]} ok, {resultado[2]} falhas" if resultado else "SEM RESULTADO"
        duracao = time.monotonic() - inicio
        print(f"[{nome} {largura}] {etapa}: {situacao} ({duracao:.0f} s)", flush=True)
        for problema in problemas[:20]:
            print(f"    {problema}", flush=True)
    return certos, erros


def main() -> None:
    p = argparse.ArgumentParser(description="Testes de Segredos Ocultos")
    p.add_argument("nomes", nargs="*", help="séries a rodar (padrão: todas)")
    p.add_argument("--godot", default=os.environ.get("GODOT") or shutil.which("godot"))
    p.add_argument("--larguras", type=int, nargs="+", default=[1280, 1600], help="altura fixa de 720")
    p.add_argument("--fotos", type=Path, help="abre a janela e grava capturas nesta pasta")
    p.add_argument("--fundo-sala", type=Path, help="testa outro fundo da Sala, só na cópia")
    p.add_argument("--gravar-areas", action="store_true", help="aceita as áreas de toque atuais")
    opcoes = p.parse_args()
    if not opcoes.godot:
        p.error("Godot não encontrado: use --godot ou a variável GODOT")
    todas = SERIES | (SERIES_DE_FOTOS if opcoes.fotos else {})
    desconhecidas = set(opcoes.nomes) - set(todas)
    if desconhecidas:
        p.error(f"série desconhecida: {', '.join(desconhecidas)}. Há: {', '.join(todas)}")
    escolhidas = set(opcoes.nomes or todas)
    for nome in list(escolhidas):
        escolhidas |= {etapa[1:] for etapa in todas[nome] if etapa.startswith("<")}
    if opcoes.fotos:
        opcoes.fotos = opcoes.fotos.resolve()

    with tempfile.TemporaryDirectory(prefix="segredos_testes_", ignore_cleanup_errors=True) as t:
        temp = Path(t)
        preparar(temp / "godot", opcoes.godot)
        if opcoes.fundo_sala:
            destino = temp / "godot" / "assets" / "cenarios" / "fundo_investigacao.webp"
            shutil.copyfile(opcoes.fundo_sala, destino)
            executar(opcoes.godot, temp / "godot", temp / "importar", ["--headless", "--import"])
        if opcoes.gravar_areas:
            executar(opcoes.godot, temp / "godot", temp / "areas", [
                "--headless", "--script", "res://testes/teste_areas.gd",
                "--", "logica", str(temp), "1280", "gravar",
            ])
            shutil.copyfile(temp / "areas_de_toque.json", RAIZ / "testes" / "areas_de_toque.json")
            print("areas_de_toque.json atualizado.")
            return
        # Primeiro quem prepara saves para os outros. Com janela, um por vez: o foco é um só.
        bases = [n for n in todas if n in escolhidas and not todas[n][0].startswith("<")]
        derivadas = [n for n in todas if n in escolhidas and todas[n][0].startswith("<")]
        paralelos = 1 if opcoes.fotos else max(2, min(8, (os.cpu_count() or 4) // 2))
        certos = erros = 0
        with ThreadPoolExecutor(paralelos) as grupo:
            for lote in (bases, derivadas):
                tarefas = [
                    grupo.submit(rodar_serie, nome, todas[nome], opcoes, temp, largura)
                    for nome in lote
                    for largura in opcoes.larguras
                ]
                for tarefa in tarefas:
                    c, e = tarefa.result()
                    certos += c
                    erros += e
    print(f"\nTOTAL: {certos} ok, {erros} falhas")
    sys.exit(1 if erros else 0)


if __name__ == "__main__":
    main()
