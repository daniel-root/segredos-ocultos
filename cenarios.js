// Cenários desenhados em código (tela de 1920x1080).
// Para usar uma imagem sua, salve em assets/ e troque o desenho por:
//   cozinha: '<img class="fundo" src="assets/cozinha.jpg">'
const R = (x,y,w,h,f,extra='') => `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${f}" ${extra}/>`;
const C = (x,y,r,f,extra='') => `<circle cx="${x}" cy="${y}" r="${r}" fill="${f}" ${extra}/>`;
const P = (d,f,extra='') => `<path d="${d}" fill="${f}" ${extra}/>`;
const vezes = (n,fn) => Array.from({length:n},(_,i)=>fn(i)).join('');
const luz = (x,y,r,cor,id) => `<radialGradient id="${id}"><stop offset="0" stop-color="${cor}" stop-opacity=".55"/><stop offset="1" stop-color="${cor}" stop-opacity="0"/></radialGradient>${C(x,y,r,`url(#${id})`,'stroke="none"')}`;
const ceu = (id,a,b) => `<linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient>`;
const desenho = c => `<svg class="fundo" viewBox="0 0 1920 1080" preserveAspectRatio="xMidYMid slice" stroke="#160f14" stroke-width="4">${c}</svg>`;
const predio = (x,y,w,cor,cols) => R(x,y,w,800-y,cor) + vezes(Math.floor((760-y)/110), l =>
  vezes(cols, c => R(x+30+c*(w-40)/cols, y+35+l*110, (w-40)/cols-24, 65, (l*3+c*5)%4 ? '#ffd27a' : '#2b2440')));

const CENARIOS = {
  rua: desenho(ceu('c1','#2a1b4d','#e8763a') + R(0,0,1920,800,'url(#c1)')
    + predio(0,180,330,'#24463f',3) + predio(330,330,260,'#3b2f52',2) + predio(590,480,200,'#2b2440',2)
    + predio(1130,450,220,'#2b2440',2) + predio(1350,260,260,'#4a2f3d',2) + predio(1610,150,310,'#6b2f2f',3)
    + R(0,800,1920,280,'#2a2730') + P('M760 800h400l340 280H420z','#3a3742')
    + vezes(4,i=>R(950-i*3,830+i*65,20+i*6,40,'#e8d9a0'))
    + vezes(2,i=>{const x=i?1500:420; return R(x,480,14,400,'#15121a') + C(x+7,470,26,'#ffe9a8') + luz(x+7,470,190,'#ffd27a','p'+i);})
    + P('M0 120q960 130 1920 -20M0 190q960 150 1920 0','none')),

  sala: desenho(R(0,0,1920,760,'#8a5a44') + R(0,760,1920,320,'#4a2f20') + vezes(9,i=>P(`M${i*240} 760l-90 320`,'none'))
    + R(1250,150,460,380,'#1b2350') + P('M1480 150v380M1250 340h460','none') + C(1610,230,45,'#f4efc8')
    + P('M1200 120h110q-10 260 40 500h-150zM1760 120h-110q10 260-40 500h150z','#c9a36a')
    + R(560,500,620,190,'#3f6b63','rx="50"') + R(520,620,700,170,'#4d8077','rx="40"') + R(600,540,240,130,'#e3b04b','rx="30"')
    + R(240,300,20,520,'#2a1c14') + P('M170 300h160l-35-120h-90z','#f2d39a') + luz(250,280,330,'#ffd27a','s1')
    + R(760,170,230,180,'#e9dcc0') + P('M775 335l70-100 45 55 35-40 50 85z','#6f8f5a')),

  banho: desenho(R(0,0,1920,780,'#6fa3a8') + vezes(17,i=>P(`M${i*120} 0v780`,'none','opacity=".25"')) + vezes(7,i=>P(`M0 ${i*120}h1920`,'none','opacity=".25"'))
    + R(0,780,1920,300,'#3b5358') + vezes(16,i=>R(i*240-(i>7?1800:0),i>7?930:780,120,150,'#dfe8e6','opacity=".35"'))
    + P('M860 560h900v60q-20 200-200 210H1060q-180-10-200-210z','#f4f4ef') + R(830,530,960,46,'#fff','rx="22"')
    + vezes(14,i=>C(900+i*62,520-(i%3)*18,34+(i%4)*7,'#fff'))
    + P('M1690 530V220q0-70-90-60','none','style="stroke:#c9ced2;stroke-width:22"') + P('M1560 150l60 20-20 40-60-20z','#c9ced2')
    + R(200,190,360,420,'#cfe4ea','rx="180"') + R(230,640,300,60,'#f4f4ef','rx="20"') + R(355,700,50,160,'#f4f4ef')
    + R(690,720,26,120,'#5a1230') + R(665,835,76,14,'#5a1230') + P('M668 640h70q0 80-35 80t-35-80z','#8d1f3f')),

  varanda: desenho(ceu('c2','#070a24','#35407e') + R(0,0,1920,1080,'url(#c2)') + C(1520,200,90,'#f4efc8') + luz(1520,200,300,'#f4efc8','v1')
    + vezes(40,i=>C((i*373)%1920,(i*197)%420,3,'#fff','stroke="none"'))
    + vezes(9,i=>{const x=i*220, y=470+(i*73)%200; return R(x,y,200,420,'#141830') + vezes(6,j=>(i+j)%3?'':R(x+30+(j%2)*90,y+40+Math.floor(j/2)*90,40,50,'#ffd27a'));})
    + R(0,860,1920,220,'#2a1f1a') + R(0,640,1920,34,'#0d0b10') + vezes(24,i=>R(40+i*80,674,16,190,'#0d0b10'))
    + P('M180 940l40-150h130l40 150z','#8a4a2e') + vezes(5,i=>P(`M285 790q${-160+i*80} -90 ${-190+i*95} -230q${90-i*20} 80 ${190-i*95} 230`,'#2f5a35'))),

  cozinha: desenho(R(0,0,1920,780,'#c9a86a') + R(0,780,1920,300,'#5a3d28') + vezes(8,i=>R(i*250,780,125,300,'#6e4c33','stroke="none"'))
    + vezes(4,i=>R(120+i*260,90,240,260,'#7a4a2c') + C(120+i*260+(i%2?30:210),270,10,'#e8d9a0'))
    + R(100,560,1180,40,'#e9e1d0') + vezes(4,i=>R(120+i*290,600,270,240,'#8a5533') + R(215+i*290,640,80,16,'#e8d9a0'))
    + R(330,470,150,90,'#a8323a','rx="18"') + P('M480 495l70-20','none','style="stroke-width:16"') + P('M370 450q-30-40 5-75M430 450q30-40-5-75','none','style="stroke:#fff;opacity:.6"')
    + R(820,510,180,50,'#b9c2c7') + P('M900 510v-90h70v30','none','style="stroke:#8d979d;stroke-width:18"')
    + R(1420,210,330,660,'#dfe4e6','rx="24"') + P('M1420 440h330','none') + R(1460,300,18,90,'#8d979d') + R(1460,500,18,160,'#8d979d')
    + C(1240,200,80,'#f3ead6') + P('M1240 200v-55M1240 200l40 20','none')),

  corredor: desenho(R(0,0,1920,1080,'#2a2f45') + P('M0 0l660 230v520L0 1080z','#394063') + P('M1920 0l-660 230v520l660 330z','#394063')
    + P('M0 1080l660-330h600l660 330z','#5b3a30') + P('M850 750h220l230 330H620z','#8d2f38')
    + R(660,230,600,520,'#454d74') + R(840,330,240,420,'#1a0f0a') + P('M848 338h150l-60 40v372h-90z','#ffe9a8') 
    + P('M840 750h240l170 330H760z','#ffe9a8','opacity=".28" stroke="none"')
    + P('M1080 330l-110 35v420l110-35z','#6b3f27') + C(995,590,9,'#e8d9a0') + luz(940,520,420,'#ffe9a8','k1')
    + vezes(2,i=>{const m=i?'translate(1920,0) scale(-1,1)':''; return `<g transform="${m}">` + P('M170 330l210 60v520l-210 90z','#5a3524') + C(345,660,12,'#e8d9a0') + C(520,360,22,'#ffd27a') + '</g>';}))
};

// Imagens do jogo. Apague uma linha para voltar ao desenho em código.
const foto = nome => `<img class="fundo" src="assets/${nome}.webp">`;
CENARIOS.rua = foto('rua');
CENARIOS.sala = foto('casa');
CENARIOS.banho = foto('banheiro');
CENARIOS.varanda = foto('varanda');
CENARIOS.cozinha = foto('cozinha');
CENARIOS.corredor = foto('corredor');
