# GDD — Segredos Ocultos: As Lendas do Brasil

> **Versão:** 1.0 (Base MVP)  
> **Status:** Aprovado para início de produção  
> **Estúdio / Responsável:** Scroll Games (Ceará) / `@daniel.albcar` (Daniel Albuquerque Carvalho)  
> **Destinatários:** Agente de Código (Godot 4 / GDScript) e Agente de Arte/Design (Pixel Art 2D)

---

## 1. Visão Geral (High Concept)

* **Título Oficial:** *Segredos Ocultos: As Lendas do Brasil*
* **Gênero:** *Hidden Objects* / *Point-and-Click* investigativo e narrativo em 2D.
* **Modo / Jogadores:** Solo (*single-player*).
* **Plataformas:** PC (mouse) e Mobile (toque com suporte a *zoom* e *pan*).
* **Engine / Tecnologia:** Godot 4 (GDScript).
* **Modelo de Negócio:** Gratuito (no momento), 100% *offline-friendly* e **sem sistema abusivo de energia**.
* **Classificação Indicativa:** +14 anos (suspense/terror sobrenatural sem *gore* explícito).
* **Idioma:** PT-BR como idioma principal, com todos os textos externalizados em JSON/`Resource` para futura localização.
* **Resumo:** Jogo 2D solo de investigação, busca de objetos escondidos e narrativa *point-and-click* em Pixel Art. O jogador controla Ana Paula, uma perita criminal de Fortaleza (Ceará). Após o assassinato de seu vizinho Lucas em seu apartamento, ela conduz uma perícia pelos cômodos e arredores, coletando pistas e objetos místicos que revelam fenômenos sobrenaturais ligados às lendas do folclore brasileiro. No MVP, o foco é o **Capítulo 1 completo (Fortaleza/CE)**, encerrando com o gancho narrativo para a primeira lenda.

### Público-Alvo

* Jovens e adultos (+14 anos) interessados em mistério policial, suspense sobrenatural, resolução de enigmas e cultura/folclore brasileiro.
* Jogadores que valorizam narrativa envolvente, diálogos bem escritos, direção de arte em Pixel Art legível e progresso fluido sem bloqueios artificiais.

### Pilares de Experiência

1. **Suspense Investigativo:** Atmosfera sombria e séria de perícia criminal que evolui para o sobrenatural, com alívios leves apenas em falas pontuais.
2. **Autenticidade Brasileira:** Representação respeitosa e diversa do Ceará, da cultura afro-brasileira e das lendas do folclore nacional, fugindo de estereótipos.
3. **Fluidez e Respeito ao Jogador:** Experiência *offline-friendly*, direta ao ponto, com opção de Modo Relaxado (sem tempo) e sem paywalls de energia.
4. **Legibilidade e Estímulo Cognitivo:** Cenas densas e bem compostas em Pixel Art 2D nítida, recompensando observação e lógica.

---

## 2. Loop Principal de Gameplay (Core Loop)

O loop do MVP segue um ciclo direto de investigação por cenas:

1. **Explorar Cena:** Visualizar o ambiente 2D (com *pan* e *zoom* no Mobile) e ler os objetivos/lista de itens na barra inferior.
2. **Buscar e Coletar (*Hidden Objects*):** Localizar e clicar/tocar nos **8 a 12 objetos fixos** ligados à narrativa (usando o botão de **Dica** caso necessário).
3. **Interagir e Decidir (*Point-and-Click* / Diálogos):** Acionar pistas-chave, analisar objetos místicos e dialogar com personagens escolhendo entre até **3 opções de resposta**.
4. **Resolver Desafio / Gancho Sobrenatural:** Superar sequências de tensão *point-and-click* sob pressão (quando aplicável) clicando no ponto ou item correto dentro do tempo.
5. **Recompensar e Avançar:** Receber pontuação por acerto/combo, registrar evidências no **Caderno de Pistas**, salvar automaticamente (`user://savegame.json`) e avançar para a próxima cena/desdobramento até o final do Capítulo 1.

---

## 3. Mecânicas e Sistemas (Escopo MVP)

### 3.1. Especificações Técnicas de Engine e Entrada

| Parâmetro | Especificação Oficial (Godot 4) |
| :--- | :--- |
| **Proporção / Resolução Base** | 16:9 Paisagem — base lógica escalável (`1280×720`). |
| **Renderização Pixel Art** | Filtro de textura `Nearest` (obrigatório para manter nitidez dos pixels). |
| **Controles — PC** | Mouse (clique esquerdo para interagir/coletar; scroll/arraste opcional se zoom estiver ativo). |
| **Controles — Mobile** | Toque simples para interagir/coletar; gesto/botão de *zoom* e *pan* para cenas densas. |
| **Save / Load** | Autosave local 100% offline em `user://savegame.json` (salva capítulo/cena atual, pistas coletadas, pontuação e configurações como Modo Relaxado e áudio). |
| **Localização / Textos** | Todos os diálogos, nomes de itens e textos de UI externalizados em JSON ou `Resource` (`.tres`). |

### 3.2. Regras de *Hidden Objects*

* **Objetos por cena:** 8 a 12 objetos fixos e integrados à narrativa daquele ambiente.
* **Tempo limite:** 3 minutos (`180s`) por cena no **Modo Padrão**.
* **Modo Relaxado (Sem Tempo):** Opção selecionável no menu para jogar sem cronômetro e sem penalidade de tempo.
* **Pontuação:** `+100` pontos por objeto encontrado, com bônus/combo para acertos em sequência.
* **Penalidade por erro:** Após **3 cliques errados consecutivos**, descontar **`-5s`** do cronômetro (no Modo Padrão).
* **Sistema de Dicas:** Botão de **Lupa/Lampião** com recarga (*cooldown*) de **30 segundos**. Ao acionar, destaca a área do próximo objeto pendente com efeito visual/pulso.

### 3.3. Diálogos, Escolhas e Sequências de Tensão

* **Diálogos e Escolhas:** Até **3 opções de resposta** por interação. As escolhas alteram falas, geram pequenos desdobramentos nas cenas e podem desbloquear **2 finais simples** ao término do Capítulo 1.
* **Perseguições e Confrontos (Sem Combate Complexo):** Sequências de ação sobrenatural (como a perseguição do Curupira em capítulos futuros ou eventos de tensão no gancho do Cap. 1) são implementadas exclusivamente como **sequências *Point-and-Click* sob pressão** (clicar no ponto certo ou acionar o item certo dentro de uma janela de tempo).
* **Caderno de Pistas:** Interface acessível pelo canto da tela para consultar evidências e objetos místicos já coletados.

### 3.4. Condições de Vitória e Derrota

* **Vitória de Cena:** Encontrar todos os objetos obrigatórios e/ou concluir o objetivo narrativo da cena.
* **Vitória do MVP:** Concluir todas as cenas do Capítulo 1 (Fortaleza/CE) e alcançar um dos 2 finais simples com o gancho para a primeira lenda.
* **Derrota (*Game Over*) e *Retry*:** Ao esgotar o cronômetro de 3 minutos (no Modo Padrão) ou falhar em uma janela *point-and-click* sob pressão, exibir tela de falha com botão **"Tentar Novamente"**, que **reinicia apenas a cena atual** (sem perda de progresso dos capítulos/cenas anteriores).

### 3.5. Recursos Explicitamente Fora do MVP (Backlog v2.0+)

* **Loja e Economia** (Suprimentos, Armamento, Vendas e moedas).
* **Sistema de Crafting / Criação de Poções** (receitas de 3 ingredientes e 12 ícones rúnicos).
* **Combate em tempo real ou por turnos.**
* **Dublagem / Voice Acting.**
* **Capítulos adicionais** além de Fortaleza (CE).

---

## 4. Narrativa, Mundo e Personagens

### Premissa e Tom

* **Premissa:** Ana Paula, perita criminal moradora de Fortaleza (Ceará), investiga o **assassinato de seu vizinho Lucas** em seu apartamento. A perícia revela objetos rituais e vestígios que apontam para um mistério sobrenatural ligado ao folclore brasileiro.
* **Tom:** Suspense investigativo sério, sombrio e imersivo, com alívio leve apenas em falas pontuais sem quebrar a tensão.
* **Temas:** Cultura cearense e brasileira, preservação cultural e ambiental, diversidade e quebra de estereótipos do folclore.

### Escopo Narrativo do MVP — Capítulo 1: Fortaleza (CE)

* **Progressão de Cenas:** Investigação completa no apartamento de Lucas e entorno — **Sala, Cozinha, Banheiro, Corredor, Varanda e Rua** — culminando no gancho narrativo para a primeira lenda folclórica.
* **Arquitetura Escalável:** O sistema de capítulos em JSON/Godot deve permitir plugar os capítulos futuros (Iara/Amazônia, Curupira/MG ou Floresta, Boitatá/MA, Homem do Saco/Sul, Mula sem Cabeça/SP e Saci-pererê) usando a mesma estrutura de cenas e *hidden objects*.

### Personagens do MVP

| Personagem | Papel | Diretriz Visual e Narrativa |
| :--- | :--- | :--- |
| **Ana Paula (Paula)** | Protagonista jogável | Perita criminal de Fortaleza (CE). Identidade visual **unificada** entre sprite de cena e retrato de diálogo: mulher afro-brasileira/cearense, turbante marcante e roupa de campo investigativa. Corajosa, inteligente e observadora. |
| **Lucas** | Vítima / Catalisador | Vizinho assassinado em seu apartamento no início do jogo. Presente como cadáver/evidência inicial e em referências/pistas da investigação. |
| **Mentor(a) / Entidade (Gancho)** | Suporte / Expansão | Gancho narrativo conectando as evidências do apartamento à mãe de Santo (mentora mística) e às primeiras manifestações das criaturas folclóricas. |

---

## 5. Direção de Arte, UI/UX e Áudio

### 5.1. Direção de Arte (Pixel Art 2D)

* **Estilo Oficial:** **Pixel Art 2D detalhada e legível**.
* **Paleta de Cores:**
  * **Fortaleza / Sertão (cenas internas iluminadas e externas):** Tons quentes e terrosos (terracota, âmbar, ocre, areia, verde-oliva/musgo e marrons).
  * **Cenas Noturnas / Suspense:** Alto contraste sombrio (cinza-carvão, sombras profundas, vinho escuro e pontos de luz quente/lampião para guiar o olhar do jogador).
* **Regra de Legibilidade:** Objetos interativos devem manter silhueta clara e contraste suficiente contra o fundo em `1280×720` (com filtro `Nearest`).
* **Uso do Protótipo Web:** Os arquivos HTML/CSS/JS e imagens do protótipo inicial (`daniel-root/segredos-ocultos`) servem **apenas como referência** de composição, transição e lista de objetos para a criação dos assets finais em Pixel Art na Godot 4.

### 5.2. Interface de Usuário (HUD do MVP)

| Região da Tela | Elementos |
| :--- | :--- |
| **Topo** | Cronômetro (oculto no Modo Relaxado), pontuação atual e botão de **Pausa/Menu**. |
| **Base** | Lista/barra de objetos a encontrar na cena e botão de **Dica** (ícone Lupa/Lampião com indicador de recarga de 30s). |
| **Canto** | Botão de **Zoom/Lupa** (focado em Mobile) e acesso ao **Caderno de Pistas**. |

* **Telas do MVP:**
  1. **Tela Inicial / Título:** Logo *Segredos Ocultos: As Lendas do Brasil*, botões *Novo Jogo*, *Continuar* (quando houver save), *Modo Relaxado (Toggle)* e *Opções*.
  2. **Cena Jogável (*Hidden Objects* / *Point-and-Click*):** Cenário + HUD acima.
  3. **Overlay de Diálogo:** Retrato de Ana Paula (ou interlocutor) + caixa de texto + até 3 botões de escolha.
  4. **Caderno de Pistas:** Visualização dos itens/evidências já coletados com descrição curta.
  5. **Tela de Pausa / Opções:** Controle de volume (Música/SFX), alternância de Modo Relaxado e retorno ao menu.
  6. **Tela de *Game Over* / Falha:** Mensagem temática e botão **"Tentar Novamente"** (reinicia apenas a cena atual).
  7. **Tela de Conclusão do Capítulo 1:** Exibição do final alcançado (entre os 2 finais simples), pontuação total e gancho para o próximo capítulo.
  8. **[APROVADO em 2027-01-01] Mapa da Jornada:** aparece ao fim do Cap. 1. Mostra os capítulos, o progresso e, conforme o final escolhido, para onde o jogador deve seguir. A partir de 2 capítulos, regiões ainda não feitas aparecem como silhueta sem nome. Deslocamento entre regiões por cena narrativa curta de transição; sem fast travel e sem viagem no tempo. Portal só como limiar narrativo, no máximo um por capítulo. Termos: "capítulo" e "cena", não "fase". Detalhes na Bíblia Narrativa §11.5.

### 5.3. Áudio

* **Música Ambiente:** Trilha minimalista de suspense com **violão sombrio, vento e percussão leve / atabaque**.
* **Efeitos Sonoros (SFX):** Táeis e claros — clique de UI, virar de papel/caderno, acerto (coleta de objeto), erro (penalidade/clique inválido), descoberta de pista-chave e pulso de dica.
* **Dublagem:** Sem dublagem no MVP.

---

## 6. Escopo Técnico e Conteúdo (Inventário de Referência do Protótipo)

A tabela abaixo mapeia os cenários e objetos presentes no protótipo web (`daniel-root/segredos-ocultos`) para orientar a migração e recriação em Pixel Art 2D na Godot 4:

### 6.1. Cenários do Capítulo 1 (MVP) e Referências

* **Cenas principais do Capítulo 1 (Fortaleza/CE):**
  1. `sala` (Sala do apartamento de Lucas)
  2. `cozinha`
  3. `banheiro`
  4. `corredor`
  5. `varanda`
  6. `rua` (Entorno imediato / fachada em Fortaleza)
* **Referências adicionais do protótipo (para abertura, transição e gancho):** `inicio`, `fim`, `casa`, `cidade`, `fortaleza`, `floresta` (gancho para lenda futura), `fundo_investigacao`.

### 6.2. Objetos de Referência para Recriação em Pixel Art

* **Itens investigativos e cenográficos citados:** `cadaver`, `faca`, `cachimbo`, `livro`, `exu`, `simbolos`, `velas`, `papeis`, `foto`, `relogio`, `controle`, `meia`, `pato`, `travesseiro`, `vaso`.
* **Meta por cena no MVP:** Distribuir/expandir para **8 a 12 objetos fixos** por cômodo/cena de Fortaleza, garantindo coerência narrativa com o assassinato de Lucas e o gancho sobrenatural.

---

## 7. Checklist de Execução para os Agentes

### Para o Agente de Código (Godot 4 / GDScript)
- [ ] Configurar projeto `1280×720` (16:9), *stretch mode* adequado para PC/Mobile e textura padrão `Nearest`.
- [ ] Implementar estrutura de cenas baseada em dados (JSON/`Resource`) para facilitar inserção de novas cenas e localização futura (PT-BR como base).
- [ ] Implementar cena base de *Hidden Objects* com: cronômetro (180s + toggle Modo Relaxado), pontuação (+100 + combo), penalidade (-5s a cada 3 erros consecutivos), botão de Dica com cooldown de 30s e *zoom/pan* para Mobile.
- [ ] Implementar sistema de diálogos com até 3 escolhas e ramificação para 2 finais simples.
- [ ] Implementar Caderno de Pistas, tela de *Game Over* (retry apenas da cena atual) e autosave offline em `user://savegame.json`.

### Para o Agente de Arte / Design (Pixel Art 2D)
- [ ] Definir sprite sheet / guia visual unificado de **Ana Paula** (mulher afro-brasileira/cearense, turbante marcante, roupa de campo) para sprite de cena e retrato de diálogo.
- [ ] Produzir os 6 cenários principais do Capítulo 1 (`sala`, `cozinha`, `banheiro`, `corredor`, `varanda`, `rua`) + telas de `inicio` e `fim` em Pixel Art 2D (16:9), respeitando a paleta quente/terrosa e o alto contraste sombrio.
- [ ] Produzir os assets de objetos interativos (8 a 12 por cena) com silhueta e leitura clara sobre os cenários.
- [ ] Produzir elementos de UI em Pixel Art (barra superior, barra inferior de itens, botões de Dica/Lupa/Lampião, Zoom, Caderno de Pistas e moldura de diálogo).