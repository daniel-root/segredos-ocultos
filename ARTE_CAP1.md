# Arte e narrativa do Capítulo 1 — v2 (aprovado)

Base: `DECISOES_PRE_PRODUCAO.md`. Complemento: `PESQUISA_PRE_PRODUCAO.md`. Em caso de diferença na ordem das cenas ou na dona dos cômodos, vale este arquivo.

**Constantes:** ilustração pintada 2D, arte-base 1344×756, filtro `LinearWithMipmaps`, base 1280×720, hitbox ≥ 88×88 px, texto ≥ 28 px, caixa de diálogo ≥ 85% de opacidade.

## 0. Ordem das cenas

| # | Cena | Lugar | Tipo |
|---|---|---|---|
| 1 | Rua | Aldeota, Fortaleza | Narrativa |
| 2 | Banheiro | Apto de Ana Paula | Narrativa |
| 3 | Varanda | Apto de Ana Paula | Narrativa |
| 4 | Cozinha | Apto de Ana Paula | **Busca 1** |
| 4b | Passagem de tempo | Apto de Ana Paula | Narrativa, sem busca, sem pistas e sem pontos |
| 5 | Corredor | Área comum | **Busca 2** |
| 6 | Sala | Apto de Lucas (cena do crime) | **Busca 3** + decisão |
| 7 | `floresta` | — | Gancho |

`casa.webp` fica fora do MVP.

### Falas da abertura

| Cena | Som | Fala de Ana Paula |
|---|---|---|
| Rua | | "Que dia longo… Só quero um pouco de paz." |
| Rua | | "Amanhã eu pego aquele documento na casa da Babi." |
| Banheiro | | "Enfim em casa. Um banho, um vinho, e o mundo que espere." |
| Varanda | `POW!` | "O que foi isso? Deve ser algo que caiu." |
| Cozinha | | "Deve ser coisa da minha cabeça. Dia cansativo dá nisso." |
| Cozinha | `BOOM!` | "Minha Oxum! Isso veio aqui do lado. Da casa do Lucas." |
| Cozinha, antes da busca | | "Tem coisa errada. Vou pegar o que preciso e ver de perto." |
| Passagem, após a busca | | narração: "Ana Paula olha para o celular." · "Já passou da meia-noite?" · "Eu fiquei esse tempo todo aqui…" · "Lucas, por favor… atende." · narração: "Nenhuma resposta." · "Chega de esperar. Vou lá ver com meus próprios olhos." |
| Corredor, ao entrar | | "A porta do vizinho está aberta." |
| Sala, ao entrar | | "O que aconteceu aqui…" |

## 1. Objetos das buscas 1 e 2

Medidas em px da arte-base 1344×756 (escala para 1280×720: ×0,952).

- **Hitbox:** mínimo de 96×96 px na arte (≈ 91 px na base), sem sobreposição.
- **Área útil:** y entre 70 e 640.
- São 16 PNG novos. Nenhum dos 4 sobrantes da Sala é usado.
- **Arte pronta** em `godot/assets/objetos/cozinha/` e `corredor/`. Cada objeto tem dois arquivos: `<id>.png`, misturado à luz da cena, e `<id>_icone.png`, limpo, para a lista, a pista e o Caderno. As medidas abaixo são em pixels da tela base (1280×720).

### Cozinha de Ana Paula

O que ela junta para sair, o que o tremor derrubou e o que veio estranho da parede que divide com Lucas. Não há evidência do crime.

| # | Nome | Grupo | `pista` | Tamanho na cena (L×A) | Hitbox | Descrição visual | Posição |
|---|---|---|---|---|---|---|---|
| 1 | Celular | Levar | "Lucas, às 23h20… 'Tu tá em casa?' Como é que eu não vi isso?" | 46×55 | 91×91 | Tela acesa em azul | Peitoril da janela, contra o vidro escuro |
| 2 | Lanterna | Levar | "Pilha nova. Do jeito que a luz piscou, melhor levar." | 86×38 | 93×91 | Metal amarelo, cabo emborrachado | Bancada, na frente do porta-pão |
| 3 | Distintivo | Levar | "De folga ou não, continuo sendo perita." | 42×59 | 91×91 | Carteira de couro aberta, brasão genérico | Bancada, encostado na cafeteira |
| 4 | Luvas de perícia | Levar | "Se for o que eu tô pensando, não encosto em nada sem elas." | 70×40 | 91×91 | Par de luvas azuis de nitrilo | Borda da pia |
| 5 | Chave reserva | Levar | "A chave que o Lucas deixou comigo. 'Só por garantia', ele disse." | 36×52 | 91×91 | Chave de latão com fita vermelha | Pendurada no puxador do armário |
| 6 | Caneca quebrada | Tremor | "A caneca caiu com aquele estrondo. A parede chegou a tremer." | 51×45 | 91×93 | Caneca esmaltada vermelha, com cacos | Piso, ao lado do fogão |
| 7 | Rádio de pilha | Sinal | "Desliguei isso cedo. Por que tá chiando?" | 74×87 | 91×91 | Vermelho desbotado, antena reta | Mesa, atrás da fruteira |
| 8 | Azulejo rachado | Sinal | "Essa rachadura não tava aqui. É bem na parede que dá pro apartamento do Lucas." | 43×45 | 93×91 | Azulejo creme com uma trinca fina e seca na diagonal, do impacto das 23h47. Sem barro | Parede, sob o micro-ondas |

A chave reserva é narrativa: a porta já está aberta quando ela chega.

### Corredor

Vestígios entre os dois apartamentos.

| # | Nome | `pista` | Tamanho na cena (L×A) | Hitbox | Descrição visual | Posição |
|---|---|---|---|---|---|---|
| 1 | Pegada de barro | "Pé descalço, barro vermelho. No quinto andar?" | 63×34 | 91×93 | Pé em barro vermelho | Piso, na luz da porta aberta |
| 2 | Pega-ladrão arrancado | "Arrancado de dentro pra fora. Alguém tentou sair à força." | 23×70 | 91×91 | Corrente de latão pendurada | Batente da porta aberta |
| 3 | Sal grosso rompido | "Uma linha de sal na porta… bem aqui, ó. Tá toda pisada." | 63×38 | 93×91 | Linha de sal grosso interrompida | Soleira da porta aberta |
| 4 | Fio de contas arrebentado | "Isso é proteção. E arrebentou." | 55×27 | 90×91 | Contas brancas, fio partido | Capacho da porta aberta |
| 5 | Sacola do mercado | "Recibo de 6 de outubro, de manhã. Sete velas." | 48×72 | 91×91 | Papel pardo, recibo para fora | Encostada na parede, perto da porta de Ana Paula |
| 6 | Chapéu de palha | "Não é do Lucas. Ele nunca usou chapéu." | 61×40 | 91×91 | Aba larga, faixa escura | Banco |
| 7 | Cachimbo | "Ainda morno. Cadê quem tava fumando?" | 45×32 | 91×91 | Barro escuro, piteira de madeira | Piso, sob o banco |
| 8 | Envelope lacrado | "Meu nome, na letra dele. Abro depois de ver o que houve." | 59×37 | 91×92 | Creme, lacre de cera vermelha | Capacho de Ana Paula |

O andar ("quinto") é proposta.

## 2. Sala de Lucas

Oito objetos: Cadáver, Símbolos, Velas, Papéis, Livro, Faca, Relógio, Vaso. O Cadáver mantém a pista de `jogo.js`.

| Objeto | `pista` |
|---|---|
| `cadaver` | "É o Lucas. Alguém esteve aqui antes de mim." |
| `simbolos` | "Esse desenho na parede… Parece que alguém copiou de algum lugar." |
| `livro` | "Livro de encantarias, cheio de página marcada. Tava estudando isso, Lucas... ou com medo?" |
| `faca` | "Nem uma gota de sangue na lâmina… Lucas, tu tentou te defender?" |
| `velas` | "Sete velas vermelhas… A mesma quantidade daquele recibo." |
| `papeis` | "Recortes de gente sumida, datas circuladas. Tu tava investigando sozinho, era?" |
| `relogio` | "Parado às 23h47. Foi a hora do estrondo." |
| `vaso` | "Foi esse vaso que eu ouvi cair? A terra é escura… e esse barro vermelho veio de onde?" |

**Papéis (P7): arte aprovada por Daniel, integrada e conferida na tela em 2027-01-02.** Recorte “Desaparecidos” com AGO circulado junto à mulher e MAR junto ao rapaz, e o cartão com o nome Mãe Jandira. O endereço fica no verso e não aparece. O cartão faz parte dos Papéis: não há nono objeto, e a pista não muda. `papeis.png` (342×259 px) vai na cena; `papeis_icone.png` (264×198 px), na lista, na pista e no Caderno.

Arte pronta, escolhida por Daniel:

- **Relógio:** pendurado na parede, parado às 23h47, com o vidro trincado.
- **Velas:** sete velas vermelhas, como no recibo do Corredor, em roda no chão entre o sofá e Lucas, longe do `exu`.
- **Vaso:** terra escura e, na frente, poeira seca de barro vermelho. Sem brilho nem poça, para não parecer sangue.
- Cada um tem também um `<id>_icone.png` limpo, para a lista, a pista e o Caderno.

### `exu` (área neutra, não clicável)

Objeto de devoção da casa. **Nunca é pista, arma, suspeito ou fonte do mal.**

- O toque nele não conta como erro nem zera o combo.
- Fica de pé, em lugar de respeito, fora do círculo de velas e longe do corpo.
- Sem chifres, olhos brilhantes ou efeitos sombrios; nenhuma fala o liga ao crime.
- Recomenda-se revisão por praticante de Candomblé ou Umbanda (inclui o fio de contas e o sal).

## 3. Decisão e finais

**Ponto de decisão:** após o 8º objeto da Sala. Ana Paula abre o envelope achado no Corredor.

> "Paula, se tu tá lendo isso, não deixa levarem o fio. Procura a Mãe Jandira. — L."

O nome é o mesmo do cartão que está nos Papéis.

| Opção | Texto | Efeito |
|---|---|---|
| 1 | "Isso é prova. Vou chamar a perícia e registrar tudo." | `final = "laudo"` |
| 2 | "Vou atrás da Mãe Jandira antes que apaguem esse rastro." | `final = "chamado"` |
| 3 | "Calma. Deixa eu rever o caderno." | Abre o Caderno e volta à decisão |

**Condição:** só a opção escolhida define o final, gravado em `user://savegame.json`.

Texto igual ao de `godot/dados/finais.json`, que é a versão que vale.

**Final A — O Laudo**
> Chamei a perícia ainda de madrugada. Fotografei cada canto da sala antes que alguém encostasse em qualquer coisa. A perícia chegou antes do sol. Levaram o corpo, as velas, os papéis, o fio de contas e o envelope. Assinei cada item da lista. O delegado da região assumiu o caso naquela mesma manhã. Três dias depois daquela madrugada, o envelope que Lucas deixou pra mim desapareceu do cofre de evidências. Ninguém soube explicar. Ninguém pareceu querer. No sexto dia, saiu o laudo: “causa indeterminada”. Fui afastada do caso por ser vizinha e testemunha. Foi o que me disseram, e era verdade. Não era a única verdade. Na minha bolsa, sem que eu tenha guardado, estava uma conta branca.

**Final B — O Chamado**
> Não chamei ninguém. Peguei o fio e o envelope. Lembrei do cartão no meio dos papéis do Lucas. Era o mesmo nome da carta. Pedi um carro pro endereço escrito atrás do cartão. Na porta da casa de Mãe Jandira, o cheiro de mato molhado era mais forte que o da cidade. Mãe Jandira abriu a porta antes que eu batesse. Olhou pro fio na minha mão e ficou um tempo calada. “Esse menino tentou segurar sozinho o que não se segura sozinho. Entra, minha filha. Tu vai precisar ouvir tudo.” Só soube na manhã seguinte que a síndica tinha encontrado a porta do Lucas aberta. A perícia já estava no corredor, e eu não estava lá. Disseram que alguém me viu sair do prédio de madrugada.

Os dois terminam em `floresta`, com a legenda: *"Os recortes de Lucas apontavam todos para o mesmo lugar: a mata."*

## 4. Telas mais largas que 16:9

Com `stretch/aspect = expand`, 20:9 vira 1600×720, com 160 px de cada lado da cena.

**Laterais:** madeira escura (jacarandá) pintada, veios discretos, vinheta de 24 px na junção. Sem ornamentos ou figuras que pareçam alvos.

| Elemento | 16:9 | 20:9 |
|---|---|---|
| Miniaturas (8) | Faixa inferior de 108 px, 1 linha, 88 px, fundo a 85%, recolhível | Lateral direita, grade 2×4, 68 px |
| Nomes dos itens | Toque na miniatura mostra o nome em 28 px | Igual |
| Cronômetro, pontos, pausa | Topo, sobre a cena | Lateral esquerda, em cima |
| Dica, Caderno, Zoom | Cantos (alvos ≥ 88 px) | Lateral esquerda, embaixo |
| Item achado | Esmaecido e riscado | Igual |

- Respeitar `DisplayServer.get_display_safe_area()`. Com menos de 150 px livres à direita, usar 1 coluna de 64 px.
- Em 19,5:9 (laterais de 140 px), mesma regra.
- Em 4:3, HUD e miniaturas vão para as faixas de cima e de baixo (120 px cada).

## 5. Prompts

### Objetos

Cada prompt = **BASE** + linha do objeto. Gerar em 1024×1024, remover o fundo, aparar e reduzir ao tamanho da tabela.

**BASE**
```
2D hand-painted game asset, soft watercolor shading with clean warm dark-brown ink outlines, warm earthy palette (terracotta, ochre, sand, olive), deep contrasted shadows, three-quarter view slightly from above, single object centered, strong readable silhouette, isolated on a plain flat white background, no cast shadow, no text, no logos, no pixel art, no photorealism:
```

**Cozinha**
1. `a black smartphone with its screen lit in soft blue, blank notification bubble`
2. `a yellow metal flashlight with a black rubber grip`
3. `an open black leather badge wallet with a generic brass police-style shield`
4. `a pair of folded blue nitrile forensic gloves`
5. `a single brass door key tied with a short red ribbon`
6. `a broken red enamel mug in a few large shards`
7. `an old faded-red portable battery radio with a bent antenna`
8. `a single cream ceramic wall tile with one thin dry diagonal crack, no mud, no clay` (a arte final, aprovada em 2027-01-02, veio do ChatGPT)

**Corredor**
1. `a single bare human footprint in reddish clay mud, seen from above, no blood`
2. `a ripped-off brass door security chain hanging with loose screws`
3. `a thin line of coarse rock salt on the floor, broken in the middle, seen from above` (gerar em fundo cinza-médio, porque o sal é branco)
4. `a broken strand of small white glass beads, snapped thread, a few loose beads, treated respectfully` (fundo cinza-médio)
5. `a brown kraft paper market bag with twine handles and a curled receipt sticking out`
6. `a wide-brimmed woven straw hat with a dark band`
7. `a dark clay smoking pipe with a wooden stem and a faint ember`
8. `a cream paper envelope sealed with red wax`

### Sala de Lucas: repintura noturna

Enviar `jogo/fundo_investigacao.webp` como referência (16:9).

```
Repaint this living room keeping the same camera angle, furniture layout and proportions. 2D hand-painted illustration, soft watercolor with clean dark-brown ink outlines, no pixel art, no photorealism. Night in an apartment in Fortaleza, northeastern Brazil: window showing a warm night skyline of modern beach-city apartment towers with balconies and palm trees, a ceiling fan instead of any radiator, a woven hammock hook on the wall, ceramic floor tiles. Moody contrasted lighting, one warm table lamp and cool blue light from the window. Disordered but uncluttered: very few books, no loose papers, no knives, no candles, no clocks, no potted plants on the floor, no figurines. Leave clear calm areas for game objects to be placed. No people, no text.
```

### Ana Paula

Enviar `paula_em_pe.png` como referência.

**Corpo inteiro** (2:3)
```
2D hand-painted character art, soft watercolor shading, clean warm dark-brown ink outlines, no pixel art. Ana Paula, an Afro-Brazilian woman from Ceará, criminal investigator in her early thirties, deep brown skin, dark brown eyes, calm observant expression, royal-blue twisted headwrap, long cream linen field coat with rolled sleeves and patch pockets, beige scoop-neck top, olive-green wide-leg trousers, brown leather lace-up shoes. Full body, standing, front view, arms relaxed, warm key light with deep side shadow, plain flat white background, no text.
```

**Retrato de diálogo** (1:1)
```
Same character and same painting style as the reference: bust portrait, three-quarter view facing right, royal-blue twisted headwrap, cream linen coat collar, beige top, alert and determined expression, warm lamp light from one side and cool deep shadow on the other, plain flat white background, no text, no pixel art.
```

### `floresta` (1344×756)

```
2D hand-painted illustration, 16:9, soft watercolor with ink outlines, night at the edge of a dense Brazilian forest, Ana Paula seen from behind (royal-blue headwrap, long cream linen coat, olive trousers) holding a flashlight, mist between tall trunks, a pair of faint amber eyes far away among the leaves, deep shadows with one warm light source, mysterious and restrained, no gore, no religious garments or symbols on any creature, no text.
```

## 6. Pendências

- `paula_em_pe.png` é pixel art: repintar.
- `floresta.jpg`: **resolvida em 2027-01-02.** A repintura de 1344×756 foi aprovada por Daniel, integrada localmente e testada em 16:9 e 20:9. Substitui a imagem de 1024×576, que mostrava a entidade. Falta publicar no GitHub e testar em aparelho físico.
- `fundo_investigacao`: substituir pela repintura e reposicionar as hitboxes.
