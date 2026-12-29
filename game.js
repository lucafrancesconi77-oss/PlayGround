(() => {
  const canvas=document.getElementById('game'),ctx=canvas.getContext('2d');
  const mini=document.getElementById('minimap'),mctx=mini.getContext('2d'),$=id=>document.getElementById(id);
  const ui={start:$('startOverlay'),call:$('callOverlay'),complete:$('completeOverlay'),startBtn:$('startBtn'),accept:$('acceptCall'),continueBtn:$('continueBtn'),missionTitle:$('missionTitle'),address:$('missionAddress'),icon:$('incidentIcon'),distance:$('distance'),supportLine:$('supportLine'),status:$('statusText'),missionStatus:$('missionStatus'),action:$('actionBtn'),actionLabel:$('actionLabel'),actionSub:$('actionSub'),actionHint:$('actionHint'),speed:$('speed'),speedFill:$('speedFill'),callDescription:$('callDescription'),callSupport:$('callSupport'),callNumber:$('callNumber'),severity:$('severityText'),fleet:$('supportVehicles'),fleetCount:$('fleetCount'),tip:$('tipText'),returnBanner:$('returnBanner'),toast:$('toast'),score:$('scoreValue'),missionValue:$('missionValue'),completeCopy:$('completeCopy')};
  const MAP={w:1900,h:1420},roadsX=[250,650,1050,1450,1770],roadsY=[225,575,925,1275],station={x:250,y:575};
  const incidents=[
    {type:'home',title:'Incendio in abitazione',address:'Via delle Magnolie 24 · Centro',x:1070,y:575,support:'AS',vehicle:'Autoscala',icon:'⌂',severity:'PRIORITÀ ALTA',desc:'Fumo visibile da un appartamento al terzo piano. Richiesta autoscala.',tip:'L’autoscala AS è in coda al convoglio. Raggiungi l’indirizzo indicato.'},
    {type:'warehouse',title:'Incendio in capannone',address:'Viale dell’Industria 8 · Zona Nord',x:1450,y:225,support:'ABP',vehicle:'Autobotte',icon:'▤',severity:'PRIORITÀ ALTA',desc:'Fiamme in un deposito. Necessario supporto idrico con ABP.',tip:'L’ABP porta una riserva idrica aggiuntiva. Raggiungi il capannone.'},
    {type:'forest',title:'Incendio boschivo',address:'Parco delle Querce · Settore Est',x:1650,y:1010,support:'MB',vehicle:'Ford Ranger',icon:'♣',severity:'PRIORITÀ MEDIA',desc:'Focolaio nel parco collinare. In arrivo il pick-up MB.',tip:'Il Ford Ranger MB ti segue per raggiungere il fronte boschivo.'},
    {type:'rescue',title:'Soccorso in ambiente impervio',address:'Argine del Torrente · Sud',x:650,y:1275,support:'SAF',vehicle:'Fiat Ducato',icon:'⚒',severity:'PRIORITÀ MEDIA',desc:'Richiesto soccorso SAF per intervento in ambiente fluviale.',tip:'Il furgone SAF si unisce alla squadra per il soccorso tecnico.'},
    {type:'home',title:'Fumo in edificio residenziale',address:'Piazza del Mercato 3 · Ovest',x:1050,y:925,support:'AS',vehicle:'Autoscala',icon:'⌂',severity:'PRIORITÀ ALTA',desc:'Segnalazione di fumo ai piani alti. Centrale 112 richiede APS e AS.',tip:'Tieni d’occhio la distanza e porta la squadra sul posto.'},
    {type:'warehouse',title:'Principio d’incendio in officina',address:'Via dei Mestieri 16 · Artigianale',x:1450,y:925,support:'ABP',vehicle:'Autobotte',icon:'▤',severity:'PRIORITÀ ALTA',desc:'Incendio in un’officina. Supporto idrico ABP richiesto.',tip:'Convoglio in formazione: guida l’APS fino all’officina.'}
  ];
  let W=innerWidth,H=innerHeight,DPR=1,last=performance.now(),time=0,state='intro',missionIndex=0,mission=null,missionCount=0,score=0,siren=false;
  let player={x:station.x,y:station.y,angle:-Math.PI/2,speed:0},support=[],history=[],traveled=0,water=1,extinguish=0,fireHeld=false;
  let key={},joystick={x:0,y:0,active:false},pedal={gas:false,brake:false};
  const clamp=(n,a,b)=>Math.max(a,Math.min(b,n)),dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);
  const vehicleSpecs={APS:{name:'Iveco Super City',gap:0},ABP:{name:'Iveco Stralis',gap:85},AS:{name:'Autoscala',gap:158},SAF:{name:'Fiat Ducato',gap:85},MB:{name:'Ford Ranger',gap:85}};
  function resize(){DPR=Math.min(devicePixelRatio||1,2);W=innerWidth;H=innerHeight;canvas.width=Math.round(W*DPR);canvas.height=Math.round(H*DPR);ctx.setTransform(DPR,0,0,DPR,0,0);}addEventListener('resize',resize);resize();
  function newMission(){mission=incidents[missionIndex%incidents.length];missionIndex++;ui.missionTitle.textContent=mission.title;ui.address.textContent=mission.address;ui.icon.textContent=mission.icon;ui.supportLine.textContent=`RICHIESTO: ${mission.support} · ${mission.vehicle.toUpperCase()}`;ui.severity.textContent=mission.severity;ui.callDescription.textContent=mission.desc;ui.callSupport.textContent=`SUPPORTO ${mission.support} DISPONIBILE`;ui.callNumber.textContent=`#${String(missionCount+1).padStart(3,'0')}`;ui.tip.textContent=mission.tip;water=1;extinguish=0;updateFleet();ui.call.classList.add('show');state='dispatch';}
  function updateFleet(){support=[];const spec=vehicleSpecs[mission.support];support.push({code:mission.support,name:spec.name,gap:spec.gap,x:player.x-Math.cos(player.angle)*spec.gap,y:player.y-Math.sin(player.angle)*spec.gap,angle:player.angle,spacing:spec.gap});if(mission.support==='AS')support.push({code:'ABP',name:'Iveco Stralis',gap:245,x:player.x-Math.cos(player.angle)*245,y:player.y-Math.sin(player.angle)*245,angle:player.angle,spacing:245});ui.fleet.innerHTML='';support.forEach(v=>{const row=document.createElement('div');row.className='fleet-row';row.innerHTML=`<span class="fleet-light"></span><b>${v.code}</b><span>${v.name}</span><i>IN CODA</i>`;ui.fleet.appendChild(row);});const count=support.length+1;ui.fleetCount.textContent=`${String(count).padStart(2,'0')} ${count===1?'MEZZO':'MEZZI'}`;}
  function toast(text){ui.toast.textContent=text;ui.toast.classList.add('show');setTimeout(()=>ui.toast.classList.remove('show'),2100);}
  ui.startBtn.addEventListener('click',()=>{ui.start.classList.remove('show');newMission();});
  ui.accept.addEventListener('click',()=>{ui.call.classList.remove('show');state='enroute';initHistory();ui.status.textContent='IN USCITA · INTERVENTO';ui.missionStatus.textContent='CENTRALE 112 · SQUADRA IN USCITA';ui.actionLabel.textContent='SIRENA';ui.actionSub.textContent='ATTIVA';ui.actionHint.textContent='RAGGIUNGI IL PUNTO ROSSO';toast('Chiamata presa in carico · Buon intervento');});
  ui.continueBtn.addEventListener('click',()=>{ui.complete.classList.remove('show');state='return';ui.returnBanner.classList.add('show');ui.status.textContent='RIENTRO IN CASERMA';ui.missionStatus.textContent='INTERVENTO CONCLUSO · RIENTRO';ui.actionLabel.textContent='RIENTRO';ui.actionSub.textContent='IN CASERMA';ui.actionHint.textContent='TORNA AL DISTACCAMENTO';});
  ui.action.addEventListener('pointerdown',e=>{e.preventDefault();ui.action.setPointerCapture?.(e.pointerId);if(state==='extinguish')fireHeld=true;else if(state==='enroute'){siren=!siren;ui.actionSub.textContent=siren?'ATTIVA':'DISATTIVA';}});
  ['pointerup','pointercancel','lostpointercapture'].forEach(ev=>ui.action.addEventListener(ev,()=>fireHeld=false));
  $('sirenBtn').addEventListener('click',()=>{siren=!siren;$('sirenBtn').classList.toggle('active',siren);});
  $('soundBtn').addEventListener('click',e=>{e.currentTarget.classList.toggle('active');toast('Audio ambientale disattivato');});
  addEventListener('keydown',e=>{const k=e.key.toLowerCase();key[k]=true;if(['arrowup','arrowdown','arrowleft','arrowright',' '].includes(k))e.preventDefault();if(k===' '){siren=true;$('sirenBtn').classList.add('active');}});
  addEventListener('keyup',e=>{key[e.key.toLowerCase()]=false;if(e.key===' '){siren=false;$('sirenBtn').classList.remove('active');}});
  const joy=$('joystick'),knob=$('joyKnob');
  function joyMove(e){const r=joy.getBoundingClientRect(),dx=e.clientX-(r.left+r.width/2),dy=e.clientY-(r.top+r.height/2),max=32,l=Math.hypot(dx,dy),scale=l>max?max/l:1;joystick.x=dx*scale/max;joystick.y=dy*scale/max;knob.style.transform=`translate(${dx*scale}px,${dy*scale}px)`;}
  joy.addEventListener('pointerdown',e=>{e.preventDefault();joy.setPointerCapture(e.pointerId);joystick.active=true;joyMove(e);});joy.addEventListener('pointermove',e=>{if(joystick.active)joyMove(e);});
  function joyEnd(){joystick.active=false;joystick.x=joystick.y=0;knob.style.transform='translate(0,0)';}joy.addEventListener('pointerup',joyEnd);joy.addEventListener('pointercancel',joyEnd);
  for(const [id,type] of [['gasBtn','gas'],['brakeBtn','brake']]){const b=$(id);b.addEventListener('pointerdown',e=>{e.preventDefault();b.setPointerCapture(e.pointerId);pedal[type]=true;});['pointerup','pointercancel','lostpointercapture'].forEach(ev=>b.addEventListener(ev,()=>pedal[type]=false));}
  function initHistory(){history=[];traveled=0;for(let i=0;i<18;i++)history.push({x:player.x,y:player.y});}

  function updateSupport(dt){
    if(!support.length)return;
    support.forEach((v,i)=>{
      const targetIndex=Math.max(0,history.length-1-Math.round(v.spacing/10)-(i*5));
      const target=history[targetIndex]||player;
      const dx=target.x-v.x,dy=target.y-v.y,nd=Math.hypot(dx,dy);
      if(nd>2){const desired=Math.atan2(dy,dx);let da=((desired-v.angle+Math.PI*3)%(Math.PI*2))-Math.PI;v.angle+=clamp(da,-2.4*dt,2.4*dt);const speed=clamp(nd*2.2,0,260)*dt;v.x+=Math.cos(v.angle)*speed;v.y+=Math.sin(v.angle)*speed;}
    });
  }

  function update(dt){
    time+=dt;
    if(state==='dispatch'||state==='intro'||state==='complete')return;
    const left=key.a||key.arrowleft,right=key.d||key.arrowright,up=key.w||key.arrowup,down=key.s||key.arrowdown;
    let steer=(left?-1:0)+(right?1:0)+joystick.x;
    let throttle=(up||pedal.gas?1:0)-(down||pedal.brake?1:0)-joystick.y;
    steer=clamp(steer,-1,1);throttle=clamp(throttle,-1,1);
    const maxSpeed=throttle<0?95:230;
    const targetSpeed=throttle*maxSpeed;
    const accel=throttle===0?player.speed*1.5:90;
    player.speed+=clamp(targetSpeed-player.speed,-accel*dt,accel*dt);
    if(Math.abs(player.speed)>2)player.angle+=steer*(1.7-(Math.abs(player.speed)/300))*dt*Math.sign(player.speed);
    const ox=player.x,oy=player.y;
    player.x+=Math.cos(player.angle)*player.speed*dt;
    player.y+=Math.sin(player.angle)*player.speed*dt;
    player.x=clamp(player.x,20,MAP.w-20);player.y=clamp(player.y,20,MAP.h-20);
    traveled+=Math.hypot(player.x-ox,player.y-oy);
    if(history.length===0||Math.hypot(player.x-history[history.length-1].x,player.y-history[history.length-1].y)>8){history.push({x:player.x,y:player.y});if(history.length>220)history.shift();}
    updateSupport(dt);

    const speedKmh=Math.round(Math.abs(player.speed)*0.42);ui.speed.textContent=speedKmh;ui.speedFill.style.width=`${clamp(speedKmh/100*100,0,100)}%`;
    if(state==='enroute'||state==='extinguish'||state==='return'){const target=state==='return'?station:mission;if(target){const d=Math.round(dist(player,target));ui.distance.textContent=d>999?(d/1000).toFixed(1)+' km':d+' m';}}

    if(state==='enroute'&&mission){
      if(dist(player,mission)<105){state='extinguish';player.speed*=0.25;ui.status.textContent='SUL LUOGO · ESTINGUENTE';ui.missionStatus.textContent='INTERVENTO IN CORSO';ui.actionLabel.textContent='ESTINGUI';ui.actionSub.textContent='TENERE PREMUTO';ui.actionHint.textContent='Tieni premuto per spegnere le fiamme';toast('Mezzo sul luogo dell’intervento');}
    }
    if(state==='extinguish'){
      if(fireHeld&&water>0){extinguish+=dt*0.16;water-=dt*0.055;if(water<0)water=0;}
      if(extinguish>=1){extinguish=1;missionCount++;score+=250;ui.completeCopy.textContent=`${mission.title} gestito correttamente. Squadra e supporti al sicuro.`;ui.scoreValue.textContent=`+${score}`;ui.missionValue.textContent=String(missionCount).padStart(2,'0');ui.complete.classList.add('show');state='complete';ui.actionSub.textContent='CONCLUSO';}
    }
    if(state==='return'){
      if(dist(player,station)<72){player.speed=0;ui.returnBanner.classList.remove('show');state='dispatch';toast('Rientro completato');setTimeout(newMission,550);}
    }
  }

  function drawBuilding(x,y,w,h,color='#efe8d5',roof='#d8cfb7',accent='#b9ac91'){
    ctx.fillStyle='#7f927866';ctx.fillRect(x+9,y+10,w,h);ctx.fillStyle=color;ctx.fillRect(x,y,w,h);ctx.strokeStyle=accent;ctx.lineWidth=2;ctx.strokeRect(x,y,w,h);ctx.fillStyle=roof;ctx.fillRect(x+5,y+5,w-10,8);
    ctx.fillStyle='#718d8b';for(let yy=y+20;yy<y+h-8;yy+=24)for(let xx=x+16;xx<x+w-10;xx+=28){ctx.fillRect(xx,yy,12,10);ctx.fillStyle='#91aaa5';ctx.fillRect(xx+2,yy+2,8,2);ctx.fillStyle='#718d8b';}
  }
  function drawFire(x,y,t){ctx.save();ctx.translate(x,y);for(let i=0;i<7;i++){const a=i/7*Math.PI*2+t*(i%2?.8:-.6);const r=14+(i%3)*5;ctx.rotate(a);ctx.beginPath();ctx.moveTo(0,0);ctx.quadraticCurveTo(r*.25,-r*.8,r*.55,-r*.15);ctx.quadraticCurveTo(r*.9,r*.15,r*.2,r*.7);ctx.closePath();ctx.fillStyle=i%2?'#ffb229':'#ed513d';ctx.fill();ctx.rotate(-a);}ctx.restore();}
  function drawVehicle(v,type,isPlayer=false){ctx.save();ctx.translate(v.x,v.y);ctx.rotate(v.angle);const red=type==='APS'||type==='ABP'||type==='AS'||type==='SAF';ctx.fillStyle='#28383a';ctx.fillRect(-23,-13,46,26);ctx.fillStyle=red?'#ed513d':'#cf6a3f';ctx.fillRect(-20,-12,40,24);ctx.fillStyle='#f7f5ec';ctx.fillRect(-12,-11,24,22);ctx.fillStyle='#ffd66b';ctx.fillRect(-19,-12,7,24);ctx.fillStyle='#2f4547';ctx.fillRect(-24,-10,5,20);ctx.fillStyle='#a9c9cf';ctx.fillRect(7,-9,8,18);ctx.fillStyle='#1d2b2d';ctx.fillRect(-17,-15,8,4);ctx.fillRect(9,-15,8,4);ctx.fillRect(-17,11,8,4);ctx.fillRect(9,11,8,4);if(isPlayer&&siren){ctx.fillStyle=(time*8|0)%2?'#408cff':'#ed513d';ctx.fillRect(-7,-14,7,4);ctx.fillStyle=(time*8|0)%2?'#ed513d':'#408cff';ctx.fillRect(1,-14,7,4);}ctx.restore();}

  function render(){
    ctx.clearRect(0,0,W,H);
    const zoom=clamp(Math.min(W/920,H/700),.72,1.05);
    const cam={x:clamp(player.x-W/(2*zoom),0,Math.max(0,MAP.w-W/zoom)),y:clamp(player.y-H/(2*zoom),0,Math.max(0,MAP.h-H/zoom))};
    ctx.save();ctx.scale(zoom,zoom);ctx.translate(-cam.x,-cam.y);
    ctx.fillStyle='#b9c9aa';ctx.fillRect(0,0,MAP.w,MAP.h);
    ctx.globalAlpha=.22;ctx.fillStyle='#8fa58c';for(let y=40;y<MAP.h;y+=70){ctx.fillRect(0,y,MAP.w,1);}for(let x=40;x<MAP.w;x+=70){ctx.fillRect(x,0,1,MAP.h);}ctx.globalAlpha=1;

    ctx.fillStyle='#edf0e8';roadsX.forEach(x=>ctx.fillRect(x-52,0,104,MAP.h));roadsY.forEach(y=>ctx.fillRect(0,y-52,MAP.w,104));
    ctx.fillStyle='#cfd7cf';roadsX.forEach(x=>{ctx.fillRect(x-3,0,6,MAP.h);ctx.fillRect(x-55,0,3,MAP.h);ctx.fillRect(x+52,0,3,MAP.h);});roadsY.forEach(y=>{ctx.fillRect(0,y-3,MAP.w,6);ctx.fillRect(0,y-55,MAP.w,3);ctx.fillRect(0,y+52,MAP.w,3);});

    drawBuilding(330,300,250,210,'#e8dcbf');drawBuilding(760,300,230,200,'#dfd6bd');drawBuilding(1120,300,250,210,'#e8dfcb');drawBuilding(1500,300,230,210,'#d9d7ba');
    drawBuilding(330,650,250,220,'#e4dec9');drawBuilding(760,650,230,220,'#ece2c8');drawBuilding(1120,650,250,220,'#ddd5bc');drawBuilding(1500,650,230,220,'#e6dec8');
    drawBuilding(330,980,250,210,'#dfd8c3');drawBuilding(760,980,230,210,'#e9dfc5');drawBuilding(1120,1030,250,180,'#ddd7c3');drawBuilding(1500,980,230,210,'#e4dfc9');

    ctx.fillStyle='#87a978';ctx.beginPath();ctx.arc(160,120,85,0,Math.PI*2);ctx.fill();ctx.beginPath();ctx.arc(1710,1110,125,0,Math.PI*2);ctx.fill();ctx.fillStyle='#557a55';[[130,95],[180,130],[1740,1080],[1660,1120],[1780,1150]].forEach(p=>{ctx.beginPath();ctx.arc(p[0],p[1],18,0,Math.PI*2);ctx.fill();});

    ctx.fillStyle='#b35a45';ctx.fillRect(station.x-60,station.y-45,120,90);ctx.fillStyle='#ece7d8';ctx.fillRect(station.x-48,station.y-34,96,68);ctx.fillStyle='#d64032';ctx.fillRect(station.x-38,station.y-26,76,20);ctx.fillStyle='#314648';ctx.fillRect(station.x-30,station.y+8,60,26);

    if(mission&&(state==='enroute'||state==='extinguish'||state==='dispatch')){
      const pulse=20+Math.sin(time*5)*7;ctx.strokeStyle='#ed513d';ctx.lineWidth=5;ctx.beginPath();ctx.arc(mission.x,mission.y,pulse,0,Math.PI*2);ctx.stroke();ctx.fillStyle='#ed513daa';ctx.beginPath();ctx.arc(mission.x,mission.y,12,0,Math.PI*2);ctx.fill();ctx.fillStyle='#fff';ctx.font='800 24px Barlow Condensed';ctx.textAlign='center';ctx.fillText(mission.icon,mission.x,mission.y+8);
    }
    if(mission&&state==='enroute'){ctx.setLineDash([10,12]);ctx.strokeStyle='#ed513d88';ctx.lineWidth=3;ctx.beginPath();ctx.moveTo(station.x,station.y);ctx.lineTo(mission.x,mission.y);ctx.stroke();ctx.setLineDash([]);}
    if(state==='extinguish'){drawFire(mission.x,mission.y,time);if(water<1){ctx.fillStyle='#89b6bd';ctx.globalAlpha=.7;ctx.fillRect(mission.x+35,mission.y-30,12+water*18,40);ctx.globalAlpha=1;}}

    support.forEach(v=>drawVehicle(v,v.code,false));drawVehicle(player,'APS',true);
    if(history.length>1&&state==='enroute'){ctx.strokeStyle='#ed513d55';ctx.lineWidth=3;ctx.beginPath();history.forEach((p,i)=>i?ctx.lineTo(p.x,p.y):ctx.moveTo(p.x,p.y));ctx.stroke();}
    ctx.restore();drawMinimap();
  }

  function drawMinimap(){
    const mw=mini.width,mh=mini.height,sx=mw/MAP.w,sy=mh/MAP.h;mctx.clearRect(0,0,mw,mh);mctx.fillStyle='#d3dcc9';mctx.fillRect(0,0,mw,mh);mctx.fillStyle='#edf0e8';roadsX.forEach(x=>mctx.fillRect(x*sx-3,0,6,mh));roadsY.forEach(y=>mctx.fillRect(0,y*sy-3,mw,6));mctx.fillStyle='#d64032';mctx.fillRect(station.x*sx-4,station.y*sy-4,8,8);if(mission&&(state==='enroute'||state==='extinguish'||state==='dispatch')){mctx.fillStyle='#ed513d';mctx.beginPath();mctx.arc(mission.x*sx,mission.y*sy,5,0,Math.PI*2);mctx.fill();}mctx.fillStyle='#26444a';mctx.beginPath();mctx.arc(player.x*sx,player.y*sy,4,0,Math.PI*2);mctx.fill();
  }

  function loop(now){const dt=Math.min((now-last)/1000,.05);last=now;update(dt);render();requestAnimationFrame(loop);}requestAnimationFrame(loop);
})();
