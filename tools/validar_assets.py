import argparse
import json
import sys
from pathlib import Path

try:
    from PIL import Image
except ImportError:
    sys.exit("Instale o Pillow antes: python -m pip install pillow")

try:
    from jsonschema import Draft202012Validator
except ImportError:
    sys.exit("Instale o jsonschema antes: python -m pip install jsonschema")

CENARIO_ESPERADO = (1344, 756)
BASE_LOGICA = (1280, 720)
HITBOX_MIN = 88
TEXTO_MAX = 260  # acima disso a fala fica longa demais para a caixa de diálogo
SCHEMA = Path(__file__).resolve().parent.parent / "schemas" / "cena_schema.json"

Ret = tuple[float, float, float, float]  # esquerda, topo, direita, base


def checar_cenarios(pasta: Path) -> list[str]:
    avisos = []
    if not pasta.exists():
        return [f"[INFO] Pasta de cenários não encontrada: {pasta}"]
    for arq in sorted(pasta.iterdir()):
        if arq.suffix.lower() not in {".png", ".webp", ".jpg", ".jpeg"}:
            continue
        with Image.open(arq) as img:
            if img.size != CENARIO_ESPERADO:
                avisos.append(
                    f"[CENARIO] {arq.name}: {img.size[0]}x{img.size[1]} "
                    f"(esperado {CENARIO_ESPERADO[0]}x{CENARIO_ESPERADO[1]})"
                )
    return avisos


def checar_objetos(pasta: Path) -> list[str]:
    avisos = []
    if not pasta.exists():
        return [f"[INFO] Pasta de objetos não encontrada: {pasta}"]
    for arq in sorted(pasta.rglob("*")):
        if arq.suffix.lower() not in {".png", ".webp"}:
            continue
        with Image.open(arq) as img:
            tem_alfa = img.mode in ("RGBA", "LA") or "transparency" in img.info
            if not tem_alfa:
                avisos.append(f"[OBJETO] {arq.name}: sem canal alfa ({img.mode})")
                continue
            bbox = img.convert("RGBA").getbbox()
            if bbox:
                area_total = img.width * img.height
                area_util = (bbox[2] - bbox[0]) * (bbox[3] - bbox[1])
                if area_total > 0 and area_util / area_total < 0.5:
                    avisos.append(
                        f"[OBJETO] {arq.name}: >50% de margem transparente (considere recortar)"
                    )
    return avisos


def checar_imports(raiz: Path) -> list[str]:
    avisos = []
    if not raiz.exists():
        return avisos
    for imp in sorted(raiz.rglob("*.import")):
        if "addons" in imp.relative_to(raiz).parts:
            continue
        texto = imp.read_text(encoding="utf-8", errors="ignore")
        if 'type="CompressedTexture2D"' not in texto:
            continue
        if "mipmaps/generate=true" not in texto:
            avisos.append(f"[IMPORT] {imp.relative_to(raiz)}: sem mipmaps/generate=true")
    return avisos


def caminho_local(recurso: str, godot: Path) -> Path:
    return godot / recurso.removeprefix("res://")


def para_ret(valores: list[float]) -> Ret:
    x, y, w, h = valores
    return (x, y, x + w, y + h)


def sobrepoe(a: Ret, b: Ret) -> bool:
    return a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]


def calcular_hitbox(obj: dict, godot: Path) -> Ret:
    """Mesma conta de objeto_escondido.gd: a hitbox do JSON ou, sem ela, o contorno
    do sprite (com perspectiva) ampliado a partir do centro até 88x88."""
    if obj.get("hitbox"):
        return para_ret(obj["hitbox"])
    x, y, w, h = obj["caixa"]
    with Image.open(caminho_local(obj["sprite"], godot)) as img:
        lw, lh = img.size
    escala = min(w / lw, h / lh)
    a, b, c, d = obj.get("perspectiva") or (1, 0, 0, 1)
    larg = max(HITBOX_MIN, (abs(a) * lw + abs(c) * lh) * escala)
    alt = max(HITBOX_MIN, (abs(b) * lw + abs(d) * lh) * escala)
    cx, cy = x + w / 2, y + h / 2
    return (cx - larg / 2, cy - alt / 2, cx + larg / 2, cy + alt / 2)


def checar_falas(cena: str, falas: list[dict], godot: Path) -> list[str]:
    personagens = json.loads((godot / "dados" / "personagens.json").read_text(encoding="utf-8"))
    avisos = []
    for fala in falas:
        quem, som = fala.get("quem"), fala.get("som")
        if quem and quem not in personagens:
            avisos.append(f"[FALA] {cena}: personagem desconhecido: {quem}")
        if som and not (godot / "assets" / "audio" / f"{som}.wav").exists():
            avisos.append(f"[FALA] {cena}: som inexistente: {som}")
        if len(fala["texto"]) > TEXTO_MAX:
            avisos.append(
                f"[FALA] {cena}: {len(fala['texto'])} caracteres (máximo {TEXTO_MAX}, "
                f"divida em duas falas): {fala['texto'][:40]}..."
            )
        escolhas = fala.get("escolhas", [])
        if escolhas and all(e.get("volta") for e in escolhas):
            avisos.append(f"[FALA] {cena}/{fala['id']}: todas as escolhas voltam à pergunta")
        for escolha in escolhas:
            avisos += checar_falas(cena, escolha.get("falas", []), godot)
    return avisos


def checar_finais(caminho: Path, godot: Path) -> list[str]:
    try:
        dados = json.loads(caminho.read_text(encoding="utf-8"))
    except (OSError, ValueError) as erro:
        return [f"[JSON] {caminho.name}: {erro}"]
    avisos = []
    for cena in [dados["escolha"], *dados["finais"]]:
        avisos += checar_cena(cena, caminho.name, godot)
    if avisos:
        return avisos
    opcoes = {
        e["id"]
        for fala in dados["escolha"]["falas"]
        if fala.get("id") == "final"
        for e in fala.get("escolhas", [])
        if not e.get("volta")
    }
    finais = {cena["id"] for cena in dados["finais"]}
    if opcoes != finais:
        avisos.append(
            f"[FINAIS] as opções da fala 'final' {sorted(opcoes)} "
            f"não batem com os finais {sorted(finais)}"
        )
    return avisos


def checar_cena_json(caminho: Path, godot: Path) -> list[str]:
    try:
        dados = json.loads(caminho.read_text(encoding="utf-8"))
    except (OSError, ValueError) as erro:
        return [f"[JSON] {caminho.name}: {erro}"]
    return checar_cena(dados, caminho.name, godot)


def checar_cena(dados: dict, arquivo: str, godot: Path) -> list[str]:
    schema = json.loads(SCHEMA.read_text(encoding="utf-8"))
    avisos = [
        f"[SCHEMA] {arquivo}: {erro.json_path}: {erro.message}"
        for erro in Draft202012Validator(schema).iter_errors(dados)
    ]
    if avisos:
        return avisos  # sem o formato certo, as contas abaixo não fazem sentido

    cena = dados["id"]
    objetos, enfeites = dados.get("objetos", []), dados.get("enfeites", [])
    recursos = [dados["fundo"]] + [item["sprite"] for item in objetos + enfeites]
    recursos += [item["icone"] for item in objetos if "icone" in item]
    faltando = [r for r in recursos if not caminho_local(r, godot).exists()]
    if faltando:
        return [f"[ARQUIVO] {cena}: não existe {r}" for r in faltando]
    ids = [item["id"] for item in objetos + enfeites]
    avisos += [f"[ID] {cena}: id repetido: {i}" for i in sorted(set(ids)) if ids.count(i) > 1]

    avisos += checar_falas(cena, dados.get("falas", []), godot)

    hitboxes = [(obj["id"], calcular_hitbox(obj, godot)) for obj in objetos]
    for n, (id_obj, ret) in enumerate(hitboxes):
        larg, alt = ret[2] - ret[0], ret[3] - ret[1]
        if larg < HITBOX_MIN - 0.01 or alt < HITBOX_MIN - 0.01:
            avisos.append(f"[HITBOX] {cena}/{id_obj}: {larg:.1f}x{alt:.1f} px (mínimo {HITBOX_MIN})")
        if ret[0] < 0 or ret[1] < 0 or ret[2] > BASE_LOGICA[0] or ret[3] > BASE_LOGICA[1]:
            avisos.append(f"[HITBOX] {cena}/{id_obj}: sai da cena 1280x720")
        for outro, ret_outro in hitboxes[n + 1:]:
            if sobrepoe(ret, ret_outro):
                avisos.append(f"[HITBOX] {cena}: {id_obj} e {outro} se sobrepõem")
        for enfeite in enfeites:
            if sobrepoe(ret, para_ret(enfeite["caixa"])):
                avisos.append(f"[HITBOX] {cena}: {id_obj} invade o enfeite {enfeite['id']}")
    return avisos


def main() -> None:
    p = argparse.ArgumentParser(description="Valida assets e .import de Segredos Ocultos")
    p.add_argument("--cenarios", type=Path, default=Path("godot/assets/cenarios"))
    p.add_argument("--objetos", type=Path, default=Path("godot/assets/objetos"))
    p.add_argument("--godot", type=Path, default=Path("godot"))
    p.add_argument(
        "--json", type=Path, nargs="*", help="padrão: todas as cenas de <godot>/dados/cenas"
    )
    args = p.parse_args()

    avisos = (
        checar_cenarios(args.cenarios)
        + checar_objetos(args.objetos)
        + checar_imports(args.godot)
    )
    cenas = args.json
    if cenas is None:
        cenas = sorted((args.godot / "dados" / "cenas").glob("*.json"))
        avisos.extend(checar_finais(args.godot / "dados" / "finais.json", args.godot))
    for j in cenas:
        avisos.extend(checar_cena_json(j, args.godot))

    if not avisos:
        print("OK: nenhum problema encontrado.")
        return
    print("\n".join(avisos))
    print(f"\nTotal de alertas: {len(avisos)}")


if __name__ == "__main__":
    main()