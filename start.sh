#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${PORT:-3000}"
DIST_DIR="$PROJECT_DIR/dist"

run() { /usr/bin/time -p "$@"; }

cd "$PROJECT_DIR"

if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    run npm ci --no-audit --no-fund
  else
    run npm install --no-audit --no-fund
  fi
  if run node -e "process.exit(require('./package.json').scripts?.build ? 0 : 1)"; then
    run npm run build
  fi
fi

mkdir -p "$DIST_DIR"
if [[ ! -s "$DIST_DIR/index.html" ]]; then
  run cat > "$DIST_DIR/index.html" <<'HTML'
<!doctype html>
<html lang="it">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"><meta name="theme-color" content="#101a20">
<title>Squadra 115 — Allarme Incendio</title><link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64'%3E%3Crect width='64' height='64' rx='14' fill='%2323352d'/%3E%3Ctext x='32' y='45' text-anchor='middle' font-size='42' fill='%23c8f05b'%3E✳%3C/text%3E%3C/svg%3E">
<style>
:root{color-scheme:dark;--ink:#f4f3e8;--muted:#9daead;--orange:#ff713d;--lime:#c8f05b;--panel:#172429;--line:#344449}*{box-sizing:border-box}html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#101a20;color:var(--ink);font-family:Inter,ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif;touch-action:none}body{background:radial-gradient(ellipse at 82% 15%,#20353a 0,transparent 36%),#101a20}.shell{width:min(1160px,100%);height:100dvh;margin:auto;padding:20px 34px 18px;display:flex;flex-direction:column;gap:14px}.topbar{height:46px;display:flex;align-items:center;justify-content:space-between;flex:none}.brand{display:flex;align-items:center;gap:10px;font-weight:850;font-size:13px;letter-spacing:.13em}.brandmark{width:34px;height:34px;border:1px solid #536359;border-radius:11px;background:#23352d;display:grid;place-items:center;color:var(--lime);font-size:19px}.brand small{display:block;color:#9daead;font-size:9px;font-weight:650;letter-spacing:.17em;margin-top:3px}.live{font-size:10px;letter-spacing:.16em;color:#a8b7ae;display:flex;align-items:center;gap:8px}.live i{width:7px;height:7px;background:#ff673f;border-radius:100%;box-shadow:0 0 14px #ff673f}.missionline{display:flex;align-items:end;justify-content:space-between;flex:none}.eyebrow{font-size:10px;letter-spacing:.2em;color:var(--lime);font-weight:800}.title{font-size:clamp(23px,3vw,34px);line-height:1.04;letter-spacing:-.04em;margin:5px 0 0;font-weight:900}.title em{font-style:normal;color:var(--orange)}.objective{font-size:11px;color:#b5c2bb;text-align:right;line-height:1.55}.objective b{color:#fff}.stage{position:relative;min-height:0;flex:1;border:1px solid #425158;border-radius:20px;overflow:hidden;background:#192628;box-shadow:0 18px 60px #0005}canvas{width:100%;height:100%;display:block}.mission-tag{position:absolute;top:15px;left:16px;padding:8px 11px;background:#111b20d9;border:1px solid #64716e;border-radius:7px;font-size:9px;letter-spacing:.15em;font-weight:800;color:#e8e8d9;pointer-events:none}.mission-tag span{color:var(--lime);margin-right:6px}.stats{position:absolute;top:14px;right:15px;display:flex;gap:8px;pointer-events:none}.stat{min-width:76px;padding:8px 10px;background:#111b20dd;border:1px solid #4a5859;border-radius:8px}.stat label{display:block;color:#9bada8;font-size:8px;letter-spacing:.14em}.stat b{font-size:14px;letter-spacing:.02em}.bar{height:3px;margin-top:5px;background:#384749;border-radius:5px;overflow:hidden}.bar i{display:block;height:100%;width:100%;background:var(--lime);transition:width .2s}.bar.water i{background:#61d8e6}.target-note{position:absolute;right:16px;bottom:15px;color:#e3e1cf;background:#111b20c9;padding:8px 11px;border:1px solid #53615d;border-radius:7px;font-size:9px;letter-spacing:.08em}.target-note b{color:var(--orange)}.bottom{height:75px;flex:none;display:flex;align-items:center;justify-content:space-between;gap:18px}.tips{display:flex;gap:17px;color:#a2b1aa;font-size:10px}.key{display:inline-grid;place-items:center;height:20px;min-width:22px;padding:0 5px;border:1px solid #52615b;border-radius:5px;color:#eceddf;font-size:9px;font-weight:800;margin-right:5px}.actions{display:flex;align-items:center;gap:10px}.sound{border:1px solid #455451;background:#1a282b;color:#d4dfd4;border-radius:9px;height:42px;width:44px;font-size:17px;cursor:pointer}.start{border:0;border-radius:9px;height:44px;padding:0 22px;background:var(--lime);color:#18211b;font-size:11px;font-weight:900;letter-spacing:.12em;cursor:pointer;box-shadow:0 5px 0 #829d36;transition:transform .12s,filter .12s}.start:hover{filter:brightness(1.08);transform:translateY(-1px)}.start:active{transform:translateY(3px);box-shadow:0 2px 0 #829d36}.toast{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);padding:11px 16px;background:#142126e8;border:1px solid #81918a;border-radius:8px;color:#fff;font-size:12px;font-weight:750;letter-spacing:.06em;pointer-events:none;opacity:0;transition:opacity .2s}.toast.show{opacity:1}.mobile-controls{display:none}
@media(max-width:650px){.shell{padding:12px 13px 10px;gap:9px}.topbar{height:34px}.brandmark{width:29px;height:29px;border-radius:9px}.brand{font-size:11px}.brand small{font-size:7px}.live{font-size:8px}.missionline{align-items:center}.eyebrow{font-size:8px}.title{font-size:22px;margin-top:4px}.objective{font-size:9px;max-width:130px}.stage{border-radius:14px;flex:1}.mission-tag{top:9px;left:9px;padding:7px 8px;font-size:7px}.stats{top:8px;right:8px;gap:5px}.stat{min-width:56px;padding:6px 7px}.stat label{font-size:6px}.stat b{font-size:11px}.bar{margin-top:3px}.target-note{right:8px;bottom:8px;font-size:7px;padding:6px 8px}.bottom{height:102px;align-items:stretch;flex-direction:column;justify-content:center;gap:8px}.tips{justify-content:center;font-size:8px;gap:10px}.key{height:17px;min-width:18px;margin-right:3px;font-size:7px}.actions{justify-content:space-between}.sound{height:35px;width:39px}.start{height:38px;flex:1;font-size:9px}.mobile-controls{display:flex;gap:8px;position:absolute;left:10px;bottom:10px;pointer-events:auto}.mobile-controls button{width:43px;height:43px;border:1px solid #cfddd58a;border-radius:50%;background:#102026b8;color:#fff;font-size:16px;touch-action:none}.mobile-controls button.spray{background:#64d8e7;color:#102127;font-size:10px;font-weight:900}.tips .desktop-tip{display:none}}
@media(max-height:680px) and (min-width:651px){.shell{padding-top:10px;padding-bottom:8px;gap:8px}.topbar{height:35px}.bottom{height:58px}.stage{border-radius:15px}}
</style></head>
<body><main class="shell"><header class="topbar"><div class="brand"><div class="brandmark">✳</div><div>SQUADRA 115<small>PROTEZIONE CIVILE · ITALIA</small></div></div><div class="live"><i></i> CENTRALE OPERATIVA · IN LINEA</div></header><section class="missionline"><div><div class="eyebrow">MISSIONE 01 · LIGURIA</div><h1 class="title">ALLARME <em>INCENDIO</em></h1></div><div class="objective">Proteggi il bosco.<br><b>Salva il rifugio.</b></div></section><section class="stage" aria-label="Campo di gioco"><canvas id="gameCanvas" aria-label="Gioco antincendio"></canvas><div class="mission-tag"><span>●</span> SETTORE SAN FRUTTUOSO</div><div class="stats"><div class="stat"><label>INCENDIO</label><b id="fireStat">72%</b><div class="bar"><i id="fireBar"></i></div></div><div class="stat"><label>RISERVA IDRICA</label><b id="waterStat">100%</b><div class="bar water"><i id="waterBar"></i></div></div></div><div class="target-note"><b>●</b> FOCOLAI ATTIVI <span id="targets">3</span></div><div class="mobile-controls"><button id="leftBtn" aria-label="Muovi a sinistra">◀</button><button id="rightBtn" aria-label="Muovi a destra">▶</button><button class="spray" id="sprayBtn" aria-label="Spruzza acqua">ACQUA</button></div><div class="toast" id="toast" role="status"></div></section><footer class="bottom"><div class="tips"><span><b class="key">A</b><b class="key">D</b> MUOVI</span><span><b class="key">SPAZIO</b> GETTO D’ACQUA</span><span class="desktop-tip">PROTEGGI IL RIFUGIO</span></div><div class="actions"><button class="sound" id="soundBtn" aria-label="Attiva o disattiva audio">♫</button><button class="start" id="startBtn">AVVIA LA MISSIONE&nbsp; ↗</button></div></footer></main>
<script>
(()=>{'use strict';const canvas=document.querySelector('#gameCanvas'),ctx=canvas.getContext('2d'),ui={fire:document.querySelector('#fireStat'),water:document.querySelector('#waterStat'),fireBar:document.querySelector('#fireBar'),waterBar:document.querySelector('#waterBar'),targets:document.querySelector('#targets'),toast:document.querySelector('#toast'),start:document.querySelector('#startBtn')};let w=0,h=0,scale=1,running=false,won=false,water=100,fire=72,playerX=.19,aimX=.8,aimY=.42,spraying=false,last=0,toastTimer=0,sound=false;const fires=[{x:.68,y:.61,size:1.1},{x:.81,y:.48,size:.87},{x:.91,y:.66,size:1.25}],particles=[];function resize(){const r=canvas.getBoundingClientRect();scale=Math.min(devicePixelRatio||1,2);canvas.width=Math.max(1,Math.floor(r.width*scale));canvas.height=Math.max(1,Math.floor(r.height*scale));w=r.width;h=r.height;ctx.setTransform(scale,0,0,scale,0,0)}new ResizeObserver(resize).observe(canvas);function rounded(x,y,bw,bh,r){ctx.beginPath();ctx.roundRect(x,y,bw,bh,r);ctx.fill()}function tree(x,y,s,c){ctx.fillStyle='#21352c';ctx.fillRect(x-2*s,y-15*s,4*s,17*s);ctx.fillStyle=c;ctx.beginPath();ctx.moveTo(x,y-37*s);ctx.lineTo(x-15*s,y-9*s);ctx.lineTo(x+15*s,y-9*s);ctx.closePath();ctx.fill();ctx.beginPath();ctx.moveTo(x,y-26*s);ctx.lineTo(x-18*s,y-2*s);ctx.lineTo(x+18*s,y-2*s);ctx.closePath();ctx.fill()}function draw(t){if(!w||!h)return;ctx.clearRect(0,0,w,h);const sky=ctx.createLinearGradient(0,0,0,h);sky.addColorStop(0,'#314d4d');sky.addColorStop(.52,'#82916b');sky.addColorStop(1,'#c29b61');ctx.fillStyle=sky;ctx.fillRect(0,0,w,h);ctx.fillStyle='#e7c77d';ctx.globalAlpha=.72;ctx.beginPath();ctx.arc(w*.79,h*.2,Math.min(w,h)*.07,0,7);ctx.fill();ctx.globalAlpha=1;
// distant ridges
ctx.fillStyle='#526e57';ctx.beginPath();ctx.moveTo(0,h*.53);ctx.lineTo(w*.14,h*.31);ctx.lineTo(w*.26,h*.47);ctx.lineTo(w*.43,h*.27);ctx.lineTo(w*.6,h*.5);ctx.lineTo(w*.81,h*.3);ctx.lineTo(w,h*.49);ctx.lineTo(w,h*.76);ctx.lineTo(0,h*.76);ctx.fill();ctx.fillStyle='#344f40';ctx.beginPath();ctx.moveTo(0,h*.63);ctx.lineTo(w*.2,h*.46);ctx.lineTo(w*.41,h*.61);ctx.lineTo(w*.66,h*.4);ctx.lineTo(w*.83,h*.6);ctx.lineTo(w,h*.43);ctx.lineTo(w,h*.84);ctx.lineTo(0,h*.84);ctx.fill();
// sloped scrubland
ctx.fillStyle='#68734a';ctx.beginPath();ctx.moveTo(0,h*.7);ctx.quadraticCurveTo(w*.5,h*.53,w,h*.66);ctx.lineTo(w,h);ctx.lineTo(0,h);ctx.fill();ctx.fillStyle='#59613e';ctx.beginPath();ctx.moveTo(0,h*.85);ctx.quadraticCurveTo(w*.48,h*.67,w,h*.76);ctx.lineTo(w,h);ctx.lineTo(0,h);ctx.fill();for(let i=0;i<32;i++){const x=((i*73)%997)/997*w,y=h*(.55+((i*37)%42)/100),s=.42+((i*17)%40)/100;tree(x,y,s,i%3?'#293f32':'#344a35')}
// remote refuge
const rx=w*.86,ry=h*.51;ctx.fillStyle='#e6d9bb';ctx.fillRect(rx-20,ry,40,27);ctx.fillStyle='#914d39';ctx.beginPath();ctx.moveTo(rx-25,ry+2);ctx.lineTo(rx,ry-15);ctx.lineTo(rx+25,ry+2);ctx.fill();ctx.fillStyle='#394841';ctx.fillRect(rx-4,ry+13,9,14);ctx.fillStyle='#eddb99';ctx.fillRect(rx-15,ry+8,7,7);
// road
ctx.strokeStyle='#b8a377';ctx.lineWidth=Math.max(9,w*.018);ctx.beginPath();ctx.moveTo(w*.03,h*.96);ctx.bezierCurveTo(w*.34,h*.72,w*.48,h*.96,w*.69,h*.76);ctx.stroke();
// fire and smoke
fires.forEach((f,i)=>{if(f.out)return;const x=f.x*w,y=f.y*h,fl=.8+Math.sin(t*.009+i*2)*.16+Math.random()*.09;ctx.fillStyle='#24292770';for(let j=0;j<4;j++){const sy=y-10-j*13-((t*.012+j*9)%12);ctx.beginPath();ctx.arc(x+Math.sin(t*.001+j)*7,sy,7+j*3,0,7);ctx.fill()}for(let j=0;j<4;j++){ctx.fillStyle=j%2?'#ff8b38':'#ffce59';ctx.beginPath();ctx.ellipse(x+(Math.random()-.5)*8,y-7-j*10,5*fl,10*fl,0,0,7);ctx.fill()}ctx.fillStyle='#ff623c';ctx.beginPath();ctx.ellipse(x,y,15*f.size,5*f.size,0,0,7);ctx.fill();});
// fire engine
const px=playerX*w,py=h*.8;ctx.fillStyle='#1b2826';rounded(px-25,py-16,51,25,5);ctx.fillStyle='#d94e39';rounded(px-25,py-22,48,21,5);ctx.fillStyle='#f8e9c6';ctx.fillRect(px+3,py-19,13,9);ctx.fillStyle='#283638';ctx.beginPath();ctx.arc(px-13,py+9,6,0,7);ctx.arc(px+17,py+9,6,0,7);ctx.fill();ctx.fillStyle='#e8dfc6';rounded(px-17,py-31,22,10,3);ctx.fillStyle='#ffdb76';ctx.fillRect(px-9,py-34,6,4);
if(spraying&&running&&water>0&&!won){ctx.strokeStyle='#91e8f4';ctx.lineWidth=4;ctx.lineCap='round';ctx.beginPath();ctx.moveTo(px+17,py-18);ctx.quadraticCurveTo(w*.48,h*.56,aimX*w,aimY*h);ctx.stroke();for(let i=0;i<15;i++){const q=(i/15+((t%800)/800))%1;particles.push({x:px+17+(aimX*w-px-17)*q+(Math.random()-.5)*7,y:py-18+(aimY*h-py+18)*q+(Math.random()-.5)*7,life:.2+Math.random()*.3})}}
for(let i=particles.length-1;i>=0;i--){const p=particles[i];p.life-=.025;if(p.life<=0){particles.splice(i,1);continue}ctx.globalAlpha=Math.min(1,p.life*3);ctx.fillStyle='#a5f2fa';ctx.beginPath();ctx.arc(p.x,p.y,2.1,0,7);ctx.fill();ctx.globalAlpha=1}
if(running&&!won){const hit=fires.find(f=>!f.out&&Math.hypot(f.x*w-aimX*w,(f.y*h)-aimY*h)<Math.min(w,h)*.12);if(spraying&&hit){hit.health=(hit.health||100)-.45;fire=Math.max(0,fire-.13);if(hit.health<=0){hit.out=true;show('FOCOLAIO SPENTO · OTTIMO LAVORO');}}if(spraying){water=Math.max(0,water-.11);if(water===0){spraying=false;show('RISERVA ESAURITA · RIENTRA ALL’AUTOBOTTE')}}else water=Math.min(100,water+.035);const left=fires.filter(f=>!f.out).length;ui.targets.textContent=left;if(!left){won=true;show('MISSIONE COMPLETATA · BOSCO IN SALVO!')}}ui.fire.textContent=Math.round(fire)+'%';ui.water.textContent=Math.round(water)+'%';ui.fireBar.style.width=fire+'%';ui.waterBar.style.width=water+'%';requestAnimationFrame(draw)}function show(txt){ui.toast.textContent=txt;ui.toast.classList.add('show');clearTimeout(toastTimer);toastTimer=setTimeout(()=>ui.toast.classList.remove('show'),2100)}function aim(e){const r=canvas.getBoundingClientRect();aimX=Math.max(.08,Math.min(.98,(e.clientX-r.left)/r.width));aimY=Math.max(.2,Math.min(.78,(e.clientY-r.top)/r.height))}canvas.addEventListener('pointermove',aim);canvas.addEventListener('pointerdown',e=>{aim(e);if(running){spraying=true;canvas.setPointerCapture(e.pointerId)}});canvas.addEventListener('pointerup',()=>spraying=false);canvas.addEventListener('pointercancel',()=>spraying=false);ui.start.addEventListener('click',()=>{if(won){fires.forEach(f=>{f.out=false;f.health=100});water=100;fire=72;won=false;playerX=.19;ui.start.textContent='AVVIA LA MISSIONE ↗';show('NUOVA MISSIONE PRONTA')}else{running=!running;ui.start.textContent=running?'MISSIONE IN CORSO':'RIPRENDI LA MISSIONE';show(running?'SQUADRA 115 · INIZIO INTERVENTO':'PAUSA OPERATIVA')}});function key(e,on){if(['ArrowLeft','ArrowRight',' ','a','d','A','D'].includes(e.key))e.preventDefault();if(!on)return;if(e.key==='ArrowLeft'||e.key.toLowerCase()==='a')playerX=Math.max(.08,playerX-.025);if(e.key==='ArrowRight'||e.key.toLowerCase()==='d')playerX=Math.min(.52,playerX+.025);if(e.key===' ')spraying=true}addEventListener('keydown',e=>key(e,true));addEventListener('keyup',e=>{if(e.key===' ')spraying=false});function hold(id,dir){const b=document.querySelector(id);b.addEventListener('pointerdown',e=>{e.preventDefault();playerX=Math.max(.08,Math.min(.52,playerX+dir*.06))})}hold('#leftBtn',-1);hold('#rightBtn',1);const spray=document.querySelector('#sprayBtn');spray.addEventListener('pointerdown',e=>{e.preventDefault();spraying=true});spray.addEventListener('pointerup',()=>spraying=false);spray.addEventListener('pointercancel',()=>spraying=false);document.querySelector('#soundBtn').addEventListener('click',e=>{sound=!sound;e.currentTarget.textContent=sound?'♪':'♫';show(sound?'AUDIO ATTIVO':'AUDIO DISATTIVATO')});canvas.dataset.ready='true';resize();requestAnimationFrame(draw)})();
</script></body></html>
HTML
fi

if [[ -n "${OPENCODE_WEB_DIR:-}" ]]; then
  run mkdir -p "$OPENCODE_WEB_DIR"
  run node - "$PROJECT_DIR" "$DIST_DIR" <<'NODE'
const fs = require('node:fs');
const [project, directory] = process.argv.slice(2);
const target = process.env.OPENCODE_WEB_DIR + '/deployment-output.json';
fs.writeFileSync(target, JSON.stringify({ project, directory }, null, 2) + '\n');
NODE
fi

run node - "$DIST_DIR" "$PORT" <<'NODE'
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[2]);
const port = Number(process.argv[3]);
const types = { '.html':'text/html; charset=utf-8', '.css':'text/css; charset=utf-8', '.js':'application/javascript; charset=utf-8', '.json':'application/json', '.svg':'image/svg+xml', '.png':'image/png', '.jpg':'image/jpeg' };
const server = http.createServer((req, res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); } catch { res.writeHead(400).end('Bad request'); return; }
  let file = path.resolve(root, '.' + pathname);
  if (!file.startsWith(root + path.sep) && file !== root) { res.writeHead(403).end('Forbidden'); return; }
  try { if (fs.statSync(file).isDirectory()) file = path.join(file, 'index.html'); }
  catch { if (!path.extname(file)) file = path.join(root, 'index.html'); }
  fs.readFile(file, (error, data) => {
    if (error) { res.writeHead(404).end('Not found'); return; }
    res.writeHead(200, { 'Content-Type': types[path.extname(file)] || 'application/octet-stream', 'Cache-Control':'no-store' });
    res.end(data);
  });
});
server.listen(port, '0.0.0.0', () => console.log(`Squadra 115 ready at http://0.0.0.0:${port}`));
for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => server.close(() => process.exit(0)));
NODE
