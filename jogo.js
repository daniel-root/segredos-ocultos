// ===== TEXTOS E CENAS (edite aqui) =====
const CENAS = [
  {img:'cidade', local:'Aldeota, Fortaleza\n6 de Outubro de 2020'},
  {cenario:'rua',   fala:'“Que dia longo… Só quero um pouco de paz.”', paula:true},
  {cenario:'rua',   fala:'“Lembrei que preciso ir pegar o documento na casa da Babi, vou lá amanhã!”', paula:true},
  {cenario:'rua',   fala:'“Mas agora só um banho relaxante e um bom vinho.”', paula:true},
  {cenario:'sala',  fala:'“Finalmente em casa, posso descansar.”', paula:true},
  {cenario:'banho'},
  {cenario:'varanda'},
  {cenario:'varanda', som:'POW!!'},
  {cenario:'varanda', fala:'“O que foi isso? Deve ser algo que caiu.”'},
  {cenario:'cozinha', fala:'“Espero que seja apenas minha imaginação após um dia tão cansativo.”'},
  {cenario:'cozinha', som:'BOOM!', fala:'“De onde veio isso?”'},
  {cenario:'cozinha', fala:'“Minha Oxum, o que está acontecendo hoje? Esse barulho veio aqui do lado?”'},
  {cenario:'corredor', fala:'“A porta do vizinho está aberta.”'},
  {img:'fundo_investigacao', fala:'“O que aconteceu aqui…”'}
];

// box = [x, y, largura, altura] dentro da cena de 1719x964 (abaixo da barra de cima)
const OBJETOS = [
  {id:'cadaver',  nome:'Cadáver', box:[640,665,470,167], pista:'É o Lucas. Alguém esteve aqui antes de mim.'},
  {id:'livro',    nome:'Livro', box:[300,570,105,78]},
  {id:'faca',     nome:'Faca', box:[95,765,110,57]},
  {id:'velas',    nome:'Velas', box:[915,380,68,77]},
  {id:'simbolos', nome:'Símbolos', box:[178,348,92,92], pista:'Que símbolo é esse? Não parece coisa de gente comum.'},
  {id:'papeis',   nome:'Papéis', box:[1105,625,140,106]},
  {id:'travesseiro', nome:'Travesseiro', box:[440,780,170,121]},
  {id:'pato',     nome:'Pato de Borracha', box:[395,712,66,73]},
  {id:'controle', nome:'Controle de TV', box:[385,605,92,93]},
  {id:'meia',     nome:'Meia', box:[1215,845,80,102]},
  {id:'relogio',  nome:'Relógio', box:[270,40,118,118]},
  {id:'vaso',     nome:'Vaso de Planta Caído', box:[875,565,135,103]}
];
// Peças da sua arte do Figma (imagens em assets/). O que não está aqui usa desenhos.js
const ARTE = ['cadaver','relogio','faca','velas','travesseiro','pato','controle','meia','vaso','simbolos','livro','papeis'];
ARTE.forEach(id => DESENHOS[id] = `<img src="assets/jogo/${id}.webp" style="width:100%;height:100%">`);
// Enfeites que não são para clicar: [imagem, x, y, largura, altura]
const ENFEITES = [['exu',772,385,48,92]];
const TEMPO = 120, DICAS = 5;

// ===== MALA (guarda as pistas encontradas) =====
let mala = [];
function abrirMala(aoFechar){
  const s = document.createElement('div'); s.className='sombra opaca';
  const itens = mala.map(id=>{
    const o = OBJETOS.find(o=>o.id===id);
    return `<figure><div>${DESENHOS[id] || ''}</div><figcaption><b>${o.nome}</b><br>${o.pista}</figcaption></figure>`;
  }).join('');
  s.innerHTML = `<h1>Mala da Ana Paula</h1>
    <div class="mala">${itens || '<p>A mala ainda está vazia.</p>'}</div>
    <button class="amarelo">Fechar</button>`;
  s.onclick = e => e.stopPropagation();
  s.querySelector('button').onclick = ()=>{ s.remove(); aoFechar && aoFechar(); };
  palco.firstChild.append(s);
}

// Ajuste de perspectiva de cada objeto (CSS transform)
const PERSPECTIVA = {
  relogio:  'matrix(.62,.23,0,1,0,0)',    // parede lateral esquerda
  simbolos: 'matrix(.6,-.09,0,1,0,0)',    // parede lateral esquerda
  faca:     'scaleY(.7)',                 // deitada na mesa
  meia:     'scaleY(.6) rotate(62deg)'    // jogada no chão
};
function arte(id){
  const t = PERSPECTIVA[id] ? ` style="transform:${PERSPECTIVA[id]}"` : '';
  return `<div class="forma"${t}>${DESENHOS[id] || ''}</div>`;
}
const caixa = ([x,y,w,h]) => `left:${x}px;top:${y}px;width:${w}px;height:${h}px`;
// a sala com tudo no lugar, sem cliques (antes da busca começar)
function salaMontada(){
  return `<div class="montada"><img class="base" src="assets/jogo/fundo_investigacao.webp" alt="">`
    + ENFEITES.map(([n,...box])=>`<img class="enfeite" src="assets/jogo/${n}.webp" alt="" style="${caixa(box)}">`).join('')
    + OBJETOS.map(o=>`<div class="objeto" style="${caixa(o.box)}">${arte(o.id)}</div>`).join('')
    + '</div>';
}

// ===== MOTOR =====
const palco = document.getElementById('palco');
let relogio = null;
function ajustar(){ palco.style.transform = `translate(-50%,-50%) scale(${Math.min(innerWidth/1920, innerHeight/1080)})`; }
addEventListener('resize', ajustar); ajustar();

function tela(html){
  clearInterval(relogio); onkeydown = null;
  palco.innerHTML = `<div class="tela">${html}</div>`;
  return palco.firstChild;
}
const $ = s => palco.querySelector(s);

function carregando(){
  const t = tela(`<div class="centro nome" style="top:360px">Segredos Ocultos</div>
    <div style="position:absolute;left:260px;top:780px;width:1400px;height:24px;background:#333;border-radius:12px">
    <div id="barra" style="height:100%;width:0;background:#9cc48a;border-radius:12px;transition:width 2s"></div></div>`);
  setTimeout(()=>$('#barra').style.width='100%', 50);
  setTimeout(titulo, 2300);
}

function titulo(){
  Som.silencio();
  const t = tela(`<img class="fundo" src="assets/inicio.webp"
      onload="if (this.src.includes('inicio')) this.parentNode.classList.add('nova')"
      onerror="this.onerror=null; this.src='assets/floresta.jpg'">
    <div class="centro nome">Segredos Ocultos</div>
    <div class="faixa">toque ou pressione qualquer tecla para continuar…</div>`);
  const ir = ()=>cena(0);
  t.onclick = ir; onkeydown = ir;
}

// Tamanho e posição da Ana Paula em cada cenário (tela 1920x1080).
// x = centro, pes = onde os pés tocam o chão, altura = tamanho dela.
const PAULA = {
  rua:  {x:620, pes:895, altura:370},
  sala: {x:520, pes:895, altura:540}
};
function paula(cenario){
  const p = PAULA[cenario];
  return `<div class="pes-sombra" style="left:${p.x - p.altura*.2}px;top:${p.pes - p.altura*.025}px;width:${p.altura*.4}px;height:${p.altura*.06}px"></div>
    <img class="paula" src="assets/jogo/paula_em_pe.webp" style="left:${p.x}px;top:${p.pes - p.altura}px;height:${p.altura}px">`;
}

function cena(i){
  if (i >= CENAS.length) return investigar();
  const c = CENAS[i];
  const fundo = c.img === 'fundo_investigacao' ? salaMontada() : c.img ? (c.img === 'cidade'
    ? `<img class="fundo" src="assets/fortaleza.webp" onerror="this.onerror=null; this.src='assets/cidade.jpg'">`
    : `<img class="fundo" src="assets/${c.img}.jpg">`) : CENARIOS[c.cenario];
  const t = tela(fundo
    + (c.paula ? paula(c.cenario) : '')
    + (c.local ? `<div class="local">${c.local.replace('\n','<br>')}</div>` : '')
    + (c.som ? `<div class="onomatopeia">${c.som}</div>` : '')
    + (c.fala ? `<div class="faixa${c.img === 'fundo_investigacao' ? ' no-topo' : ''}">${c.fala}</div>` : '')
    + '<div class="seta">▶</div>');
  if (c.som) c.som.startsWith('POW') ? Som.pow() : Som.boom();
  let avancou = false;
  const ir = ()=>{ if(!avancou){ avancou = true; cena(i+1); } };
  t.onclick = ir; onkeydown = e => { if(!e.repeat) ir(); };
}

function investigar(){
  tela(`${salaMontada()}
    <div class="fita" style="top:330px;transform:rotate(-10deg)"></div>
    <div class="fita" style="top:400px;transform:rotate(9deg)"></div>
    <div class="fita-texto">INVESTIGAR</div>
    <div class="centro" style="top:800px"><button class="amarelo" id="ok">Começar</button></div>`);
  $('#ok').onclick = ()=>partida(true);
}

function partida(comTutorial){
  Som.suspense();
  let tempo = TEMPO, pontos = 0, dicas = 0, achados = new Set(), pausado = false;
  mala = [];
  tela(`<div id="topo"><span style="left:96px">⏱ <b id="tempo"></b></span>
      <span style="left:1100px">Pontos <b id="pontos"></b></span>
      <button id="btn-mala">🧳 Mala (<b id="nmala">0</b>)</button></div>
    <div id="cena"><img src="assets/jogo/fundo_investigacao.webp" alt=""></div>
    <div id="lado"><h2>Objetos</h2>${OBJETOS.map(o=>`<div class="item" id="i-${o.id}">${o.nome}</div>`).join('')}
      <button id="dica">Dicas<br>💡<br><span id="ndicas"></span></button></div>`);
  const sala = $('#cena');
  const mostrar = ()=>{
    $('#tempo').textContent = `${Math.floor(tempo/60)}:${String(tempo%60).padStart(2,'0')}`;
    $('#pontos').textContent = String(pontos).padStart(4,'0');
    $('#ndicas').textContent = `${dicas}/${DICAS}`;
  };
  const flutua = (x,y,txt,cor)=>{
    const f = document.createElement('div'); f.className='flutua'; f.textContent=txt;
    f.style.cssText = `left:${x}px;top:${y}px;color:${cor}`; sala.append(f); setTimeout(()=>f.remove(),1000);
  };
  const aviso = (html, botao, depois)=>{
    pausado = true;
    const s = document.createElement('div'); s.className='sombra';
    s.innerHTML = html + `<button class="amarelo">${botao}</button>`;
    s.onclick = e => e.stopPropagation();
    s.querySelector('button').onclick = ()=>{ s.remove(); pausado=false; depois && depois(); };
    palco.firstChild.append(s);
  };

  ENFEITES.forEach(([n,x,y,w,h])=> sala.insertAdjacentHTML('beforeend',
    `<img src="assets/jogo/${n}.webp" alt="" style="position:absolute;left:${x}px;top:${y}px;width:${w}px;height:${h}px">`));

  OBJETOS.forEach(o=>{
    const d = document.createElement('div'); d.className='objeto'; d.id='o-'+o.id;
    const [x,y,w,h] = o.box;
    d.style.cssText = `left:${x}px;top:${y}px;width:${w}px;height:${h}px`;
    d.innerHTML = arte(o.id);
    d.onclick = e=>{
      e.stopPropagation();
      if (pausado || achados.has(o.id)) return;
      achados.add(o.id); pontos += 100; mostrar(); Som.achou();
      if (o.pista){ mala.push(o.id); $('#nmala').textContent = mala.length; }
      $('#i-'+o.id).className = 'item achado';
      d.classList.remove('brilho'); d.classList.add('sumindo');
      flutua(x, y, '+100', '#ffe44d');
      const fim = ()=>{ if(achados.size === OBJETOS.length) vitoria(pontos + tempo*5); };
      if (o.pista) aviso(`<h1>Nova Pista</h1>${DESENHOS[o.id] ? `<div class="cartao">${DESENHOS[o.id]}</div>`:''}<p>“${o.pista}”</p>`, 'Continuar', fim);
      else setTimeout(fim, 600);
    };
    sala.append(d);
  });

  sala.onclick = e=>{   // clique errado tira pontos (precisão)
    if (pausado) return;
    const r = sala.getBoundingClientRect(), k = r.width/1719;
    pontos = Math.max(0, pontos-10); mostrar(); Som.erro();
    flutua((e.clientX-r.left)/k, (e.clientY-r.top)/k, '-10', '#ff6b6b');
  };

  $('#btn-mala').onclick = ()=>{
    if (pausado) return;
    pausado = true; abrirMala(()=> pausado=false);
  };

  $('#dica').onclick = ()=>{
    if (pausado || dicas >= DICAS) return;
    const faltam = OBJETOS.filter(o=>!achados.has(o.id));
    if (!faltam.length || palco.querySelector('.brilho')) return;
    const o = faltam[Math.floor(Math.random()*faltam.length)];
    dicas++; mostrar(); Som.dica();
    const alvo = $('#o-'+o.id), item = $('#i-'+o.id);
    alvo.classList.add('brilho'); item.classList.add('dicado');
    setTimeout(()=>{ alvo.classList.remove('brilho'); item.classList.remove('dicado'); }, 2500);
  };

  mostrar();
  relogio = setInterval(()=>{
    if (pausado) return;
    tempo--; mostrar();
    if (tempo <= 0){
      clearInterval(relogio); Som.silencio(); Som.derrota();
      aviso('<h1>Tempo esgotado</h1><p>A cena do crime ainda esconde segredos.</p>', 'Tentar de novo', ()=>partida(false));
    }
  }, 1000);

  if (comTutorial){
    const passos = ['Na lateral ficam os itens que você deve encontrar.','Este é o tempo para finalizar o desafio: 2 minutos.','No topo fica sua pontuação no desafio. Cliques errados tiram pontos.','Se tiver dificuldade para encontrar os itens, pode pedir dicas.'];
    const passo = n => aviso(`<p>${passos[n]}</p>`, n < passos.length-1 ? 'Próximo' : 'Jogar', n < passos.length-1 ? ()=>passo(n+1) : null);
    passo(0);
  }
}

function vitoria(total){
  Som.silencio(); Som.vitoria();
  tela(`<img class="fundo" src="assets/jogo/fundo_investigacao.webp">
    <div class="fita" style="top:330px;transform:rotate(-10deg)"></div>
    <div class="fita" style="top:400px;transform:rotate(9deg)"></div>
    <div class="fita-texto">FINALIZADO</div>
    <div class="centro" style="top:800px"><button class="amarelo" id="ok">Continuar</button></div>`);
  $('#ok').onclick = ()=>{
    tela(`<img class="fundo" src="assets/fim.webp" onerror="this.onerror=null; this.src='assets/inicio.webp'"><div class="sombra final">
      <h1>Fim do primeiro capítulo</h1><p>Pontuação: ${total}</p><p>Os segredos continuam…</p>
      <button class="amarelo" id="ver-mala">Abrir a mala</button>
      <button class="amarelo" id="de-novo">Jogar de novo</button></div>`);
    $('#ver-mala').onclick = ()=>abrirMala();
    $('#de-novo').onclick = titulo;
  };
}

carregando();

// Carrega as imagens em segundo plano, na ordem em que aparecem na história.
const PRE_CARGA = ['fortaleza','rua','jogo/paula_em_pe','casa','banheiro','varanda','cozinha','corredor','jogo/fundo_investigacao',
  ...ARTE.map(id=>'jogo/'+id), ...ENFEITES.map(e=>'jogo/'+e[0]), 'fim'].map(n=>{ const i = new Image(); i.src = `assets/${n}.webp`; return i; });
