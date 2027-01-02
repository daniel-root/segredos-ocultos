# Testes do jogo

Abrem o jogo de verdade, simulam cliques e toques e conferem o resultado. Rodam em uma cópia temporária: não mexem no projeto, no editor aberto nem no seu save.

**Precisa de:** Python 3.10 ou mais novo e o Godot 4.8 (a versão travada do projeto). Informe o Godot com `--godot <caminho>` ou pela variável de ambiente `GODOT`. No Windows, use o executável `_console`.

```
python testes/rodar.py                          tudo, sem janela, em 1280x720 e 1600x720 (cerca de 1 minuto)
python testes/rodar.py caderno caderno_jogo     só estas séries
python testes/rodar.py --fotos capturas zoom    com janela, gravando capturas na pasta
python testes/rodar.py --fundo-sala novo.webp sala_fotos --fotos capturas    experimenta outro fundo da Sala
```

Com janela, não use o mouse nem o teclado enquanto os testes rodam.

| Arquivo | O que confere |
|---|---|
| `teste_caderno.gd` | 24 objetos e 13 anotações: todas as combinações, ordem, derrota, save antigo e dados inválidos |
| `teste_capitulo.gd` | Capítulo inteiro, 900 por busca e 2.700 no total, Modo Relaxado |
| `teste_rotas.gd` | Os dois finais, a floresta, o mapa e a recarga do save |
| `teste_buscas.gd`, `teste_sala.gd` | Coleta, HUD, erros, combo, dica, pausa e vitória |
| `teste_toques.gd` | Bordas de cada área de toque da Sala em 1x e 2x, e Exu neutro |
| `teste_luz.gd` | Luz da Sala: sombras e halo somem na coleta, sem mudar área de toque, ícones ou Exu |
| `teste_areas.gd` | As 24 áreas de toque contra `areas_de_toque.json` |
| `teste_zoom.gd` | Lupa, roda do mouse, pinça e arraste |
| `teste_dialogos.gd`, `teste_passagem.gd`, `teste_expressoes.gd` | Falas, escolhas, passagem de tempo e retratos |

**Moveu um objeto de propósito?** Rode `python testes/rodar.py --gravar-areas` e confira o diff de `areas_de_toque.json`.

Os avisos do GDScript contam como erro nos testes. Dados e artes têm outra verificação: `python tools/validar_assets.py`.
