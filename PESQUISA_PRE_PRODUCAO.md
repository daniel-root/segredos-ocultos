# Pesquisa de pré-produção — Segredos Ocultos: As Lendas do Brasil

> **Parcialmente superado por `DECISOES_PRE_PRODUCAO.md`.** A arte é ilustração pintada, não pixel art. Resolução base 1280×720 com `canvas_items`. Os itens de §3.1 (640×360, `viewport`, `Nearest`) e o Risco 1 opção A deixam de valer.

> **Base:** GDD v1.0 (MVP), protótipo web em `Segredos Ocultos/` (`jogo.js`, `cenarios.js`, `assets/`) e pesquisa de mercado pontual.
> **Uso:** anexar ao `gdd_segredos_ocultos_v1_0_mvp.md` como seção de decisões. Itens marcados **[DECISÃO]** precisam de aprovação do Daniel antes de a produção começar.

---

## 0. Resumo executivo

Três coisas mudam o plano antes de qualquer linha de código ou pixel:

1. **[DECISÃO] Os assets atuais não são pixel art.** Os cenários (`casa.webp`, `cozinha.webp`, etc.) são ilustrações pintadas de 1344×756, com dezenas de milhares de cores e gradientes suaves. O GDD exige pixel art com filtro `Nearest` obrigatório. Ou se refaz a arte em pixel art, ou se muda o GDD para "ilustração pintada" (e aí o filtro `Nearest` deixa de ser o padrão). Não dá para manter os dois.
2. **O protótipo cobre uma fração do escopo do Capítulo 1.** Existe **uma** cena de *Hidden Objects* (12 objetos). O GDD pede **6 cenas** com 8–12 objetos cada, ou seja, 48 a 72 objetos.
3. **As regras do protótipo contradizem o GDD** em 4 pontos (tempo, penalidade, dica, pontuação). Precisam ser unificadas antes de o Agente de Código começar.

---

## 1. Benchmarking de mercado

### 1.1. O que os jogadores elogiam e o que irrita

| Jogo | O que funciona | O que irrita (fonte) |
| :--- | :--- | :--- |
| **Hidden Through Time** (original) | Dicas por objeto que reduzem a área de busca, sutis e bem recebidas. | Na sequência (*Myths & Magic*): dicas vagas, sem filtro nem código de cor, e objetos "isca" que parecem o alvo mas são recusados. O último item vira caça frustrante. ([Pocket Gamer](https://www.pocketgamer.com/hidden-through-time-2-myths-magic/review), [Xbox Hub](https://www.thexboxhub.com/hidden-through-time-2-myths-magic-review/), [TheGamer](https://www.thegamer.com/hidden-through-time-review-find-seek/)) |
| **Criminal Case** | História, visual, casos longos. | Sistema de energia: cada tentativa de cena custa energia (relatos de 20 por tentativa), recarga lenta, anúncios frequentes, progresso que exige repetir tarefas. É a queixa mais recorrente. ([Kotaku](https://kotaku.com/the-dark-and-gritty-criminal-case-could-use-a-little-mo-5967749), [Gamezebo](https://www.gamezebo.com/reviews/criminal-case-review/), [GameBrain](https://gamebrain.co/game/criminal-case)) |
| **Murder by Choice** | Trama com escolhas, elenco, visual, cenas de busca "na medida" para exercitar observação. | Energia acaba rápido, gasto pesado em dicas, anúncios e bugs. Fãs experientes acham a história fraca. Nota de usuário 68% (3.392 avaliações). ([GameBrain](https://gamebrain.co/game/murder-by-choice-mystery-game), [App Store](https://apps.apple.com/app/id1483785220), [Common Sense Media](https://www.commonsensemedia.org/app-reviews/murder-by-choice-clue-mystery)) |
| **The Last NightMary** | Visual e som elogiados. | Crítica de HorrorBuzz: curto ("mais perto de uma demo"), pouca variedade de telas (~80% parecem iguais), história mínima. Não encontrei avaliação dele como *hidden object*; pode ser outro título. ([HorrorBuzz](https://horrorbuzz.com/last-nightmary-lenda-cabeca-de-cuia)) |

**Padrões que se repetem** (são o que você deve evitar no Cap. 1):

1. **Monetização por energia e anúncios.** O GDD já evita isso ("sem sistema abusivo de energia"). Isso é um diferencial real, então vale destacá-lo na página do itch.
2. **Dica vaga ou sem controle.** Dica que só aponta "a parede da direita" frustra; dica que cobre o alvo em 2 segundos também.
3. **Objeto-isca / ambiguidade.** Um item que parece o alvo mas não conta gera sensação de injustiça. Regra: nenhum objeto decorativo deve ter silhueta muito parecida com um item a encontrar.
4. **Último item escondido.** Na sequência de *Hidden Through Time*, o problema é o último item sem pista. Regra: a lista mostra a silhueta de cada item pendente.
5. **Cenas repetitivas.** A crítica de *The Last NightMary* mostra o efeito: pouca variedade visual cansa rápido. Cada cômodo do Cap. 1 precisa de uma identidade visual própria.

### 1.2. Como evitar isso no Capítulo 1

| Irritação | Regra para o GDD |
| :--- | :--- |
| Dica vaga ou inútil | A dica destaca **a área** do próximo item (pulso leve, ~2 s). Uma segunda dica, se usada antes do cooldown, mostra o contorno do item. |
| Dica que entrega tudo | Cooldown de 30 s (já previsto). Dica não conta para pontuação de "perfeito", mas também não muda o timer. |
| Objeto-isca | Objetos decorativos têm silhueta distinta dos itens a encontrar. Teste: mostrar a cena para alguém por 3 s e perguntar quais itens ele viu. |
| Último item sem pista | Lista lateral com miniatura da silhueta. Ao faltar 1 item, a dica fica disponível sem esperar o cooldown (opcional, decidir). |
| Clique "na borda" que não conta | Área de acerto generosa (ver §2.3). Clique fora da área conta como erro, mas o feedback visual deve mostrar onde foi o clique. |
| Timer que pune demais | Penalidade de -5 s após 3 erros **consecutivos** (o contador zera a cada acerto). Mostrar o aviso "-5 s" na tela. Modo Relaxado sempre visível no menu. |
| Cena repetitiva | Cada cômodo com paleta e iluminação próprias (GDD §5.1). Não reaproveitar layout entre cenas. |

---

## 2. UX Mobile vs. PC para Pixel Art Hidden Object

### 2.1. Legibilidade

- **Tamanho de texto mínimo:** 28 px na resolução base 1280×720. Em um celular 16:9 típico na horizontal, isso vira cerca de 15 pt (cálculo: escala ≈ 0,54 em tela de 844×390 pt). Abaixo disso, o texto dos diálogos fica ilegível.
- **Contraste:** a caixa de diálogo precisa de fundo opaco ou quase opaco (≥ 85%). O protótipo já usa faixa escura; manter.
- **Silhueta:** cada objeto clicável precisa ser reconhecível em miniatura (teste: reduzir a cena para 25% e ver se os itens ainda se distinguem).

### 2.2. Hitbox (área clicável)

Referências: Apple recomenda 44 pt; o Material Design do Android recomenda 48 dp (ambos como mínimo para controles). As fontes consultadas concordam nos números, mas divergem na unidade (pt, px e dp). Para o jogo, o que importa é a conversão para a resolução base:

- Em um celular horizontal, a escala é ≈ 0,54 a 0,57. Para dar 44–48 unidades de tela, a área clicável precisa ter **≈ 84 px na base 1280×720**.
- **Regra:** área de acerto **mínima de 88×88 px** (base), invisível se o objeto for menor. O sprite pode ser menor; a área de clique não.
- **Prova no protótipo:** convertendo as caixas de `OBJETOS` (escala 1719→1280 ≈ 0,745), **9 dos 12 objetos ficam abaixo de 88 px** na menor dimensão (pato ≈ 49×54; velas ≈ 51×57; controle, símbolos ≈ 69×69; livro ≈ 58 de altura; vaso, papéis ≈ 77–79). Esses são os primeiros a corrigir.

### 2.3. Zoom e pan

- **Regra do GDD (§3.1)** mantida: zoom e pan apenas para Mobile em cenas densas. No PC, a cena cabe inteira.
- **Limites:** zoom mínimo = cena inteira; zoom máximo = 2×. Pan com limites (não mostrar fora da arte).
- **Gesto:** pinça para zoom, arraste com um dedo para pan. Toque curto = clique (não confundir com arraste; usar limiar de ~10 px).
- **Botão de lupa** (canto, GDD §5.2) para alternar zoom sem gesto, para quem não quer pinçar.
- **Objetos com zoom:** a área de acerto escala com a câmera, mas o tamanho mínimo de 88 px se mantém na base.

### 2.4. Posicionamento do HUD

- **Topo:** cronômetro, pontuação, pausa. Mobile: deixar 64 px livres para não cobrir a cena.
- **Base:** lista de itens (com miniatura) e dica. Mobile: a lista vira faixa horizontal rolável ou gaveta; não ocupar mais que ~15% da altura.
- **Canto:** zoom e Caderno/Mala. Dentro da área segura do celular (evitar a região do entalhe/câmera).
- **Regra geral:** o HUD não cobre objetos. Se a cena tem objeto no topo ou na base, o HUD precisa ser recolhível ou transparente até o toque.

---

## 3. Padrões técnicos recomendados (Godot 4)

> **Aviso:** nas fontes consultadas, a maioria era de fóruns e guias de comunidade. Os nomes exatos de algumas configurações devem ser conferidos no Godot da versão instalada (4.3 ou superior, por causa do *integer scaling*).

### 3.1. Resolução base e stretch

| Parâmetro | Recomendação | Por quê |
| :--- | :--- | :--- |
| Resolução base (viewport) | **640×360** (escala 2× → 1280×720; 3× → 1920×1080) | Com 1280×720 como base, cada pixel da arte vira 1 px da tela, e a pixel art vira imagem de alta resolução sem o "grão" que a caracteriza. 640×360 mantém a cena densa legível. |
| `display/window/stretch/mode` | `viewport` | Mantém a resolução base e escala a janela inteira. |
| `display/window/stretch/aspect` | `expand` | Em telas 16:9 não cria barras; em 19,5:9 ou 20:9 (celulares altos) expande a área visível sem distorcer. |
| `display/window/stretch/scale_mode` | `integer` no PC; `fractional` no Mobile (testar) | Integer evita pixels desiguais no PC. No celular, a escala inteira sobra barras pretas grandes; o fracionário aceita pixels levemente desiguais. |
| Filtro padrão de textura | `rendering/textures/canvas_textures/default_texture_filter` = **Nearest** | O padrão do Godot 4 é Linear (suave). Para pixel art, precisa ser Nearest no projeto inteiro. |
| Snap de transformações 2D | Verificar `rendering/2d/snap/snap_2d_transforms_to_pixel` e `snap_2d_vertices_to_pixel` | Evita sprites "tremendo" em subpixel. Não consegui confirmar o nome exato nas fontes; conferir no editor. |

**Cuidados com `viewport`:** se a janela ficar menor que a base, o conteúdo é cortado. Não permitir redimensionar abaixo de 640×360.

**Texto e HUD:**
- Usar fonte pixel (ou fonte com tamanho múltiplo de 8) com filtro Nearest.
- O HUD em `CanvasLayer` separado, para que a escala da câmera (zoom) não afete os textos.
- Não escalar `Control` nodes com transform não inteiro; preferir ajustar o tamanho da fonte.

### 3.2. Importação dos assets

| Item | Recomendação |
| :--- | :--- |
| Formato-mestre | **PNG sem perdas** como fonte da arte. `.webp` só para exportação web, se houver. |
| Compressão no import | Se usar `.webp`, definir **Lossless**. O modo Lossy (padrão) borra bordas de pixel. |
| Mipmaps | Desligados para pixel art. |
| Hitbox | Áreas de acerto como `Rect2` ou `Area2D` separadas, não por transparência do sprite. |
| Tamanho | Todo asset de objeto em escala única (ex.: 1 px = 1 px da base 640×360). Hoje variam de 41 a 363 px de largura. |

### 3.3. Migração do protótipo (`.webp` / `.png` / `.jpg`)

Cuidados específicos:

1. **Duplicatas.** Existem versões repetidas: `cadaver.png`, `cadaver.webp`, `cadaver_novo.webp`; `fundo_investigacao.jpg` e `.webp`; `livro.png` e `livro.webp`; pasta `jogo/` e pasta `novos/` com sprites em resolução diferente (ex.: `simbolos.png` 101×136 e `novos/simbolos.png` 292×293). **Definir uma única fonte** antes de importar e arquivar as outras fora de `res://`.
2. **Proporções inconsistentes na Ana Paula.** `assets/paula_em_pe.webp` é 864×1152 (proporção 0,75), mas `assets/jogo/paula_em_pe.webp` é 344×1036 (proporção 0,33). Confirmar qual é a versão correta antes de importar; a diferença não é só de escala.
3. **Estilos misturados.** A maioria dos objetos em `jogo/` é pintada, mas `simbolos.webp` tem só 91 cores (chapado/vetorial). Em uma mesma cena isso chama atenção. Decidir um estilo único (ver [DECISÃO 1]).
4. **Transparência.** Alguns sprites têm margem transparente grande (`relogio.png`: conteúdo em 40–190 px de 238 px). Fazer *trim* e definir o ponto de apoio (pivot) na base do objeto.
5. **Nomes.** Os nomes atuais são ASCII (bom). Manter assim. Pastas com espaço ("Segredos Ocultos") são aceitas pelo Godot, mas usar `res://` limpo no projeto.
6. **`.import` e `.godot/`** do protótipo não vêm junto; não copiar arquivos de cache de outra máquina.

---

## 4. Riscos de escopo e recomendações finais

### 4.1. Os 3 maiores riscos do Capítulo 1

**Risco 1 — Arte fora da especificação (o maior).**
- **Fato:** cenários e objetos são pintados (ilustração), não pixel art. O GDD exige pixel art e filtro Nearest obrigatório.
- **Consequência:** se a arte pintada for importada com Nearest em 1280×720, a imagem sai com serrilhado e ruído. Se for redesenhada em pixel art, são semanas de trabalho que não estão no cronograma.
- **Ajuste:** **[DECISÃO]** escolher uma das duas opções:
  - **(A) Pixel art de verdade:** base 640×360, redesenho dos 6 cenários + objetos. Fiel ao GDD, mais trabalho.
  - **(B) Ilustração pintada:** manter a arte atual (ou redesenhar em 1920×1080), filtro Linear para cenários, Nearest só para sprites pixelados. Atualizar o GDD §5.1 e a "Regra de Legibilidade". Menos trabalho, mas muda a identidade visual que o GDD promete.
  - **Recomendação:** (B) se o prazo for curto; (A) se o estilo pixel for o diferencial do itch. Não começar o Agente de Arte sem essa decisão.

**Risco 2 — Escopo de objetos subestimado.**
- **Fato:** o protótipo tem **uma** cena de busca com 12 objetos. O GDD pede 6 cenas (Sala, Cozinha, Banheiro, Corredor, Varanda, Rua). Cozinha, banheiro, corredor, varanda e rua existem só como fundo narrativo, sem objetos.
- **Consequência:** 48 a 72 objetos + 5 cenas de busca novas, mais diálogos e o enigma. É o maior volume de trabalho do Capítulo 1.
- **Ajuste:** reduzir para **3 cenas de busca** no MVP (ex.: Sala, Cozinha, Corredor), e as outras 3 viram narrativa com clique simples ou sem busca. Ou fixar 8 objetos por cena (o piso do GDD) no MVP. Registrar no GDD como decisão de escopo.

**Risco 3 — Regras contraditórias entre GDD e protótipo.**

| Regra | GDD v1.0 | Protótipo (`jogo.js`) | Sugestão |
| :--- | :--- | :--- | :--- |
| Tempo por cena | 180 s | `TEMPO = 120` | **180 s** (GDD). Ou decidir 120 s e atualizar o GDD. |
| Penalidade | -5 s após 3 erros consecutivos | -10 pontos a cada clique fora | **Adotar o GDD** (é o que a pesquisa sugere: penalidade no tempo, não no placar). |
| Dica | Cooldown de 30 s, ilimitada no tempo | 5 dicas no total, sem cooldown, destaque de 2,5 s | **Adotar o GDD** com cooldown. Se quiser limite, manter o teto como opção de dificuldade. |
| Pontuação | +100 por objeto + combo | +100 por objeto + bônus de tempo (×5) | Definir o combo (ex.: +50 por acerto sem erro) ou retirar do GDD. |
| Caderno / Mala | "Caderno de Pistas" | "Mala" | Escolher um nome e usar nos textos (dados em JSON). |

**Ação:** escrever uma tabela única de "valores de regra" no GDD, e o Agente de Código lê só dela. Sem isso, cada agente escolhe um valor.

### 4.2. Ajustes práticos antes de começar

1. **Decidir o estilo (Risco 1)** e escrever no GDD §5.1.
2. **Fixar a resolução base em 640×360** e o stretch em `viewport` + `expand`, e registrar no GDD §3.1 (hoje está 1280×720).
3. **Regra de hitbox mínima de 88×88 px** (base) escrita no GDD §3.2.
4. **Reduzir o escopo do MVP** para 3 cenas de busca ou 8 objetos por cena (Risco 2).
5. **Unificar as regras** (tabela do Risco 3).
6. **Limpar os assets** (duplicatas, proporção da Ana Paula, sprites de escala diferente) antes de o Agente de Arte começar, para ele não trabalhar sobre uma base errada.
7. **Dados em JSON desde o início:** cenas, objetos, falas e regras em arquivo, não no código. Isso resolve a localização futura e evita o Agente de Código ficar redigitando valores.
8. **Teste de celular cedo:** com uma cena pronta, testar em um aparelho real antes de fechar o layout do HUD.

---

## 5. Lacunas que o protótipo ainda não cobre (para o GDD)

- Modo Relaxado (toggle no menu e sem cronômetro).
- Autosave em `user://savegame.json` (o protótipo não salva nada).
- Diálogos com até 3 escolhas e ramificação para 2 finais.
- Sequência de perseguição/pressão (point-and-click sob pressão) do gancho.
- Tela de pausa/opções com volume (Música/SFX).
- Zoom e pan (não existem no protótipo).
- Caderno de Pistas acessível pelo canto.

---

## 6. Fontes consultadas

- [Pocket Gamer — Hidden Through Time 2: Myths & Magic, review](https://www.pocketgamer.com/hidden-through-time-2-myths-magic/review)
- [Xbox Hub — Hidden Through Time 2: Myths & Magic, review](https://www.thexboxhub.com/hidden-through-time-2-myths-magic-review/)
- [TheGamer — Hidden Through Time, review](https://www.thegamer.com/hidden-through-time-review-find-seek/)
- [Kotaku — Criminal Case](https://kotaku.com/the-dark-and-gritty-criminal-case-could-use-a-little-mo-5967749)
- [Gamezebo — Criminal Case, review](https://www.gamezebo.com/reviews/criminal-case-review/)
- [GameBrain — Criminal Case](https://gamebrain.co/game/criminal-case)
- [GameBrain — Murder by Choice](https://gamebrain.co/game/murder-by-choice-mystery-game)
- [App Store — Murder by Choice](https://apps.apple.com/app/id1483785220)
- [Common Sense Media — Murder by Choice](https://www.commonsensemedia.org/app-reviews/murder-by-choice-clue-mystery)
- [HorrorBuzz — The Last NightMary](https://horrorbuzz.com/last-nightmary-lenda-cabeca-de-cuia)
- [itch.io — Godot 4.4 settings for pixel art](https://itch.io/blog/806788/godot-44-settings-for-pixel-art)
- [GDQuest — Setting up pixel art graphics in Godot 4](https://www.gdquest.com/library/pixel_art_setup_godot4/)
- [Fórum Godot — Integer scaling e artefatos de resolução](https://forum.godotengine.org/t/pixelart-resolution-artefacts-with-integer-scaling/109353)
- [Google — Touch target size (Android)](https://support.google.com/accessibility/android/answer/7101858?hl=en)
- [Apple — Design tips](https://developer.apple.com/design/tips)

**Limitações desta pesquisa:** as avaliações de Criminal Case e Murder by Choice são em grande parte de reviews antigos e agregadores; as regras de energia podem ter mudado. Não consegui confirmar o nome exato de algumas configurações do Godot (snap 2D) nas fontes. Os números de hitbox são cálculos sobre a escala de celulares típicos, não medições em aparelho.
