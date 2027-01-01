// Sons gerados pelo navegador (Web Audio). Não precisa de arquivos de áudio.
const Som = (() => {
  let ctx, geral, fundo = null, querFundo = false;
  let ligado = true;
  try { ligado = localStorage.getItem('som') !== 'nao'; } catch (e) {}

  // o navegador só libera áudio depois do primeiro toque ou tecla
  function iniciar(){
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    if (!ctx){
      ctx = new AC();
      geral = ctx.createGain(); geral.gain.value = ligado ? 1 : 0; geral.connect(ctx.destination);
    }
    if (ctx.state === 'suspended') ctx.resume();
    if (querFundo) tocarFundo();
  }
  function envelope(volume, dur, quando = 0, destino = geral){
    const g = ctx.createGain(), t = ctx.currentTime + quando;
    g.gain.setValueAtTime(.0001, t);
    g.gain.exponentialRampToValueAtTime(volume, t + .01);
    g.gain.exponentialRampToValueAtTime(.0001, t + dur);
    g.connect(destino); return g;
  }
  function nota(freq, dur, volume, tipo = 'sine', quando = 0, ate = freq){
    if (!ctx) return;
    const o = ctx.createOscillator(), t = ctx.currentTime + quando;
    o.type = tipo; o.frequency.setValueAtTime(freq, t); o.frequency.exponentialRampToValueAtTime(ate, t + dur);
    o.connect(envelope(volume, dur, quando)); o.start(t); o.stop(t + dur);
  }
  function ruido(dur, volume, corte){
    if (!ctx) return;
    const b = ctx.createBuffer(1, Math.floor(ctx.sampleRate*dur), ctx.sampleRate), d = b.getChannelData(0);
    for (let i = 0; i < d.length; i++) d[i] = (Math.random()*2 - 1) * (1 - i/d.length);
    const s = ctx.createBufferSource(), f = ctx.createBiquadFilter();
    s.buffer = b; f.type = 'lowpass'; f.frequency.value = corte;
    s.connect(f); f.connect(envelope(volume, dur)); s.start();
  }
  // suspense: duas notas graves levemente desafinadas que "respiram"
  function tocarFundo(){
    if (!ctx || fundo) return;
    const g = ctx.createGain(), lfo = ctx.createOscillator(), forca = ctx.createGain();
    g.gain.value = .07; lfo.frequency.value = .15; forca.gain.value = .045;
    lfo.connect(forca); forca.connect(g.gain); g.connect(geral);
    const vozes = [55, 58.3, 110.5].map(f => {
      const o = ctx.createOscillator(); o.type = 'triangle'; o.frequency.value = f; o.connect(g); o.start(); return o;
    });
    lfo.start(); fundo = [...vozes, lfo];
  }
  function pararFundo(){
    querFundo = false;
    if (fundo){ fundo.forEach(o => o.stop()); fundo = null; }
  }

  const botao = document.createElement('button');
  botao.id = 'botao-som';
  const rotulo = () => { botao.textContent = ligado ? '🔊' : '🔇'; botao.setAttribute('aria-label', ligado ? 'Desligar o som' : 'Ligar o som'); };
  botao.onclick = e => {
    e.stopPropagation(); botao.blur();
    ligado = !ligado; rotulo(); iniciar();
    if (geral) geral.gain.value = ligado ? 1 : 0;
    try { localStorage.setItem('som', ligado ? 'sim' : 'nao'); } catch (err) {}
  };
  rotulo(); document.body.append(botao);
  addEventListener('pointerdown', iniciar, true);
  addEventListener('keydown', iniciar, true);

  return {
    pow(){   // algo caindo: baque surdo, quique e um arrastar abafado
      nota(130, .35, .9, 'sine', 0, 45); ruido(.18, .7, 700);
      nota(100, .2, .5, 'sine', .22, 50); ruido(.1, .35, 900);
      nota(70, .45, .35, 'sine', .34, 35); ruido(.5, .18, 350);
    },
    boom(){ ruido(1.3, 1, 500); nota(90, 1.2, .9, 'sine', 0, 30); },
    achou(){ nota(660, .15, .25); nota(990, .3, .25, 'sine', .1); },
    erro(){ nota(180, .22, .2, 'sawtooth', 0, 110); },
    dica(){ nota(1200, .5, .12, 'sine', 0, 1600); },
    vitoria(){ [523, 659, 784, 1047].forEach((f,i) => nota(f, .5, .22, 'triangle', i*.14)); },
    derrota(){ [300, 240, 180].forEach((f,i) => nota(f, .5, .25, 'triangle', i*.25)); },
    suspense(){ querFundo = true; tocarFundo(); },
    silencio: pararFundo
  };
})();
