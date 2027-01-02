# Decisões de pré-produção: Segredos Ocultos (MVP)

> **Parte A:** bloco para colar no `gdd_segredos_ocultos_v1_0_mvp.md` (v1.1). Substitui as regras de pixel art do GDD.
> **Parte B:** checklist de assets da pasta `assets/` para os agentes de Arte e de Código.
> Não há mais itens **[PENDENTE]** nesta versão. As decisões fechadas estão em B5.

---

# PARTE A: Bloco para o GDD

## A1. Estilo visual (substitui §3.1 "Nearest obrigatório" e §5.1)

- **Estilo:** ilustração pintada 2D. **Não é pixel art no MVP.**
- **Arte-base:** 1344×756 (16:9) para cenários e objetos de cena.
- **Filtro de textura:** Linear com mipmaps. No Godot 4, `rendering/textures/canvas_textures/default_texture_filter` = `LinearWithMipmaps` (confirmar no editor).
- **Filtro Nearest:** não usar em cenários nem em objetos.

## A2. Resolução e stretch (substitui §3.1)

| Parâmetro | Valor |
| :--- | :--- |
| Resolução base | 1280×720 |
| `display/window/stretch/mode` | `canvas_items` (texto e HUD nítidos em qualquer tela) |
| `display/window/stretch/aspect` | `expand` (telas 19,5:9 e 20:9 sem barras grandes) |
| `display/window/stretch/scale_mode` | `fractional` (integer scaling não se aplica à ilustração) |
| Zoom e pan | PC (roda do mouse e arraste) e Mobile (pinça e arraste), até 2× |

## A3. Escopo do Capítulo 1

**Cenas de busca (3 cenas, 8 objetos cada, 24 no total):**

| Busca | Fundo | Objetos |
| :--- | :--- | :--- |
| 1. Cozinha de Ana Paula | `cozinha` | 8 objetos: o que ela leva ao sair, o que o tremor derrubou e sinais estranhos. Sem evidência do crime |
| 2. Corredor | `corredor` | 8 objetos: vestígios entre os dois apartamentos, incluindo o envelope |
| 3. Sala de Lucas | `fundo_investigacao` | Cadáver, Símbolos, Velas, Papéis, Livro, Faca, Relógio, Vaso |

**Cenas narrativas (3, só diálogo, sem busca):** Rua (`rua`), Banheiro (`banheiro`), Varanda (`varanda`).

**Ordem das cenas:** Rua → Banheiro → Varanda → **Cozinha** → passagem de tempo → **Corredor** → **Sala de Lucas** → escolha final → `floresta`.

**Dona ou dono de cada cômodo:**

| Cena | De quem é |
| :--- | :--- |
| Rua | Espaço público |
| Banheiro, Varanda, Cozinha | Ana Paula |
| Corredor | Área comum entre os dois apartamentos |
| Sala (`fundo_investigacao`) | Lucas. É o único cômodo dele no MVP |

**Escolha dos 2 finais:** após o 8º objeto da Sala de Lucas. No `godot/dados/capitulo_01.json`, a ordem fica em `cenas` e `escolha_final_apos_cena` aponta para `sala`.

**Envelope:** Ana Paula o recolhe no Corredor (é um dos 8 objetos) e só o abre depois do 8º objeto da Sala, no momento da escolha final.

**Sequência:** cada cena de busca começa com uma fala sobre o fundo. Exemplo: "A porta do vizinho está aberta", antes do Corredor.

**Fora do MVP:** `casa.webp` (sala de Ana Paula) não entra no jogo, nem como cena nem como fundo de abertura. A fala de chegada em casa acontece no Banheiro.

## A4. Regras de Hidden Objects (valores oficiais)

- **Tempo:** 180 s por cena no Modo Padrão.
- **Modo Relaxado:** sem cronômetro e sem penalidade de tempo. Opção no menu.
- **Penalidade:** após **3 cliques errados seguidos**, -5 s no cronômetro. Clique fora de um objeto conta como erro, exceto em área neutra. O contador zera a cada acerto. Mostrar o aviso "-5 s" na tela.
- **Área neutra:** enfeites sagrados ou sensíveis (hoje, o `exu` da Sala) não punem o clique: sem som de erro, sem quebrar o combo e sem contar para a penalidade. O toque mostra uma fala curta de Ana Paula, sem pausar o jogo. No JSON da cena, o enfeite leva `"neutro": true` e `"fala"`. A área segue o mínimo de 88×88 px, e um objeto de busca próximo tem prioridade.
- **Pontuação:** +100 por objeto encontrado.
- **Combo:** a partir do 2º acerto seguido, +20 por acerto, com teto de +100 de combo por cena.
- **Dica:** cooldown de 30 s, contado a partir do toque. Ao tocar, destaca a **área** do próximo item pendente por 3 s, sem revelar o objeto exato.
- **Lista de itens:** faixa ou lista lateral com miniatura de cada objeto. Item achado fica riscado ou esmaecido.
- **Fim de cena:** todos os objetos encontrados.
- **Caderno (aprovado em 2027-01-02):** os 24 objetos do Capítulo 1 formam 13 anotações: 3 na Cozinha, 6 no Corredor e 4 na Sala. Sete delas juntam dois objetos: o primeiro cria uma anotação em aberto, e o segundo a completa no mesmo lugar, em qualquer ordem. Lanterna, distintivo, luvas e chave reserva pontuam e contam para a cena, mas não geram anotação. Completar anotações não encerra a busca. Textos e relações ficam em `godot/dados/caderno_01.json`.
- **Save:** guarda os 24 objetos (`cena/objeto`), nunca as anotações, que são recalculadas. Não renomear o `id` de um objeto já publicado: ele sumiria dos saves antigos.
- **Falha:** tempo esgotado. O botão "Tentar novamente" reinicia só a cena atual.
- **Bônus de tempo restante:** removido no MVP. Mantém a pontuação clara e não pune quem joga no Modo Relaxado.

## A5. Padrões de interface

- **Hitbox mínima:** 88×88 px na base 1280×720. Se o sprite for menor, a área de acerto é invisível e maior que ele.
- **Texto mínimo:** 28 px na base 1280×720 (cerca de 15 pt em celular na horizontal).
- **HUD:** em `CanvasLayer` separado, para que o zoom da câmera não afete os textos.

## A6. Arquivos mestres

- **Cenários (MVP técnico):** importar os `.webp` atuais, mesmo lossy, para não travar a programação. Quando as artes finais em 1344×756 (PNG ou WebP lossless) estiverem prontas, substituir os arquivos mantendo os mesmos nomes. Nada muda no código.
- **Objetos:** mestre em PNG com alfa (pasta `novos/`).
- **Regra de fechamento:** ao receber as artes finais, elas substituem os `.webp` atuais com os mesmos nomes.

---

# PARTE B: Checklist de assets (`assets/`)

**Legenda:**
- **MANTER:** entra no projeto Godot.
- **MESTRE:** fonte da arte no Godot (PNG lossless).
- **ARQUIVAR:** mover para uma pasta `_arquivo/` fora de `res://`. Não apagar.
- **DECIDIR:** depende de pendência do Daniel.

## B1. Cenários (raiz)

| Arquivo | Uso no protótipo | Ação |
| :--- | :--- | :--- |
| `fortaleza.webp` | Abertura (cidade) | MANTER |
| `inicio.webp` | Tela de título | MANTER |
| `fim.webp` | Fim do capítulo | MANTER |
| `rua.webp` | Narrativa | MANTER |
| `banheiro.webp` | Narrativa | MANTER |
| `varanda.webp` | Narrativa | MANTER |
| `cozinha.webp` | Busca 1 | MANTER |
| `corredor.webp` | Busca 2 | MANTER |
| `casa.webp` | Fora do MVP | ARQUIVAR |
| `floresta.jpg` | Tela final rápida: liga o caso de Fortaleza à primeira lenda | MANTER |
| `fundo_investigacao.webp` (raiz) | Não usado; o jogo usa `jogo/fundo_investigacao.webp` | ARQUIVAR (Arte entrega o mestre) |
| `fundo_investigacao.jpg` | Não usado | ARQUIVAR |
| `cadaver.webp` (cena) | Não usado | ARQUIVAR |
| `cadaver_novo.webp` | Não usado | ARQUIVAR (confirmar com o Daniel) |
| `cidade.jpg` | Fallback de `fortaleza.webp`; o Godot não precisa de fallback | ARQUIVAR |
| `sala.jpg` | Não usado | ARQUIVAR |
| `objetos1.webp`, `objetos2.webp` | Folhas de sprite, não usadas | ARQUIVAR |

## B2. Sprites e arquivos soltos (raiz)

| Arquivo | Situação | Ação |
| :--- | :--- | :--- |
| `cadaver.png` (900×319) | Mestre do cadáver (mesmo tamanho de `jogo/cadaver.webp`). Não existe em `novos/` | MESTRE |
| `paula_em_pe.png` (344×1036) | Mestre da Ana Paula (mesmo tamanho de `jogo/paula_em_pe.webp`, que é a versão em uso) | MESTRE |
| `paula_em_pe.webp` (864×1152) | Proporção diferente (0,75 contra 0,33 da versão em uso). Não usado | ARQUIVAR |
| `livro.webp`, `papeis.webp`, `livro.png`, `papeis.png` | Versões maiores que as de `novos/`. Não usadas | ARQUIVAR |
| `controle.png`, `faca.png`, `pato.png`, `relogio.png`, `meia.png`, `simbolos.png`, `travesseiro.png`, `vaso.png`, `velas.png` | Versões antigas de tamanho diferente do usado em `novos/`. Não usadas | ARQUIVAR |
| `paula.png` | Não usado | ARQUIVAR |
| `cachimbo.png`, `foto.png` | Itens do inventário da GDD §6.2, fora do MVP | DECIDIR (reserva, caso entrem nas cenas) |

## B3. Pastas

| Pasta | Conteúdo | Ação |
| :--- | :--- | :--- |
| `novos/` | 12 PNG com alfa, mesmo tamanho dos `.webp` de `jogo/`: controle, exu, faca, livro, meia, papéis, pato, relógio, símbolos, travesseiro, vaso, velas | MESTRE. O Godot importa daqui |
| `jogo/` | 14 `.webp` lossy usados pelo protótipo web | MANTER só no protótipo. **Fora** do projeto Godot |

## B4. Pendências de arte (o que falta produzir)

1. **Mestres lossless das cenas:** `fundo_investigacao`, `cozinha`, `corredor`, `rua`, `banheiro`, `varanda`, `fortaleza`, `inicio`, `fim`, `floresta`. Formato PNG ou WebP lossless, com resolução igual ou maior que 1344×756. Não bloqueia o MVP técnico: os `.webp` atuais são substituídos com os mesmos nomes.
2. **Itens da Cozinha e do Corredor (16 no total): PRONTOS.** São **16 PNG novos** com alfa, mais um ícone limpo de cada. Os 4 sobrantes da Sala (travesseiro, pato, controle, meia) não são usados. Lista aprovada em `ARTE_CAP1.md`.
3. **Escala única dos objetos:** hoje variam de 41 a 363 px de largura. Definir uma escala por cena e aplicar a todos os sprites.
4. **Ana Paula:** confirmar o `paula_em_pe.png` (344×1036) como versão oficial. Se ele for o único, o sprite de retrato de diálogo também precisa ser produzido.

## B5. Decisões fechadas

1. **`casa.webp`:** fora do MVP. A fala de chegada em casa acontece no Banheiro.
2. **Itens da Cozinha e do Corredor:** 8 por cena, todos novos, propostos pelo Agente de Arte.
3. **Combo:** +20 por acerto a partir do 2º seguido, com teto de +100 por cena.
4. **Bônus de tempo restante:** removido no MVP.
5. **Dica:** destaca só a área por 3 s, com cooldown de 30 s.
6. **`floresta.jpg`:** tela final rápida de gancho, conectando o caso de Fortaleza à primeira lenda.
7. **Toque no `exu`:** área neutra, sem penalidade, com a fala “Isso é da fé da casa. Melhor não mexer.” A regra vale para outros enfeites marcados com `"neutro": true`.
8. **Engine:** Godot 4.8 stable, versão travada do MVP.
9. **Originais lossless:** não bloqueiam o MVP técnico. Importar os `.webp` atuais e substituir depois, mantendo os nomes.
10. **Ordem das buscas:** Cozinha → Corredor → Sala de Lucas.
11. **Escolha dos 2 finais:** após o 8º objeto da Sala (`escolha_final_apos_cena`: `sala`).
12. **Envelope:** recolhido no Corredor, aberto após a Sala.
