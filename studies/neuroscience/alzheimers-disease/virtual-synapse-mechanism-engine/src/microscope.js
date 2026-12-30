// Schematic optical section. Geometry, molecule populations and colors are
// projections of model state. Particle offsets have no inferred microscopic units.
const ink={nerve:'#64e5d4',gold:'#ffd369',sky:'#72bcff',violet:'#b198ff',red:'#ff9279',rose:'#ef9cb8',cold:'#d9f9ff'}
const frac=x=>x-Math.floor(x),snoise=x=>frac(Math.sin(x*78.233+371.03)*43758.5453)
function sizeCanvas(canvas,ratio=2){
  const box=canvas.getBoundingClientRect(),q=Math.min(ratio,window.devicePixelRatio||1)
  const width=Math.round(box.width*q),height=Math.round(box.height*q)
  if(canvas.width!==width||canvas.height!==height){canvas.width=width;canvas.height=height}
  return [box.width,box.height,canvas.getContext('2d')]
}
function scopeScene(cv,model,row,wave,t,testIndex,labels){
  let [w,h,c]=sizeCanvas(cv,2.4)
  if(w<2)return
  const {a:s,gain,b}=row,removed=!!s[S_lost],small=w<525
  const TAU=Math.PI*2,cos=Math.cos,sin=Math.sin
  const scale=840/w
  c.setTransform(cv.width/840,0,0,cv.height/546,0,0)
  function path(d,fill,stroke,width=1,opacity=1){
    const p=typeof d==='string'?new Path2D(d):d
    c.globalAlpha=opacity
    if(fill){c.fillStyle=fill;c.fill(p)}
    if(stroke){c.lineWidth=width;c.strokeStyle=stroke;c.stroke(p)}
    c.globalAlpha=1;return p
  }
  function line(x1,y1,x2,y2,color,width=1,opacity=1){
    c.globalAlpha=opacity;c.beginPath();c.moveTo(x1,y1);c.lineTo(x2,y2)
    c.strokeStyle=color;c.lineWidth=width;c.stroke();c.globalAlpha=1
  }
  function form(x,y,rx,ry,col,op=1,angle=0,edge=null,lw=1){
    c.globalAlpha=op;c.beginPath();c.ellipse(x,y,rx,ry,angle,0,TAU)
    if(col){c.fillStyle=col;c.fill()}
    if(edge){c.strokeStyle=edge;c.lineWidth=lw;c.stroke()}
    c.globalAlpha=1
  }
  function halo(x,y,r,col,op){
    if(op<.001)return
    let g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,col);g.addColorStop(1,col+'00')
    form(x,y,r,r,g,op)
  }
  function grad(x0,y0,x1,y1,...colors){
    const g=c.createLinearGradient(x0,y0,x1,y1)
    colors.forEach((v,i)=>g.addColorStop(i/(colors.length-1),v));return g
  }
  function label(msg,x,y,tx,ty,col,side='left',minor=false){
    if(!labels||(small&&minor))return
    const n=small?20:Math.min(17,Math.max(14.5,12*scale))
    c.font='500 '+n+'px -apple-system, system-ui, sans-serif'
    const dir=side==='right'?-1:1,wide=c.measureText(msg).width
    const lead=x+dir*(wide+7)
    if((tx-lead)*dir>8){
      path('M'+lead+' '+(y-5)+' L'+(lead+dir*11)+' '+(y-5)+' L'+tx+' '+ty,null,col,1.05,.60)
    }
    form(tx,ty,3,3,col,.94)
    c.textAlign=side;c.lineWidth=4;c.strokeStyle='#07131fee';c.strokeText(msg,x,y)
    c.fillStyle=col;c.fillText(msg,x,y)
  }
  function clipped(shape,fn){
    c.save();c.clip(shape);fn();c.restore()
  }
  function dust(num,x,y,width,height,col,mag,opacity,drift=0){
    for(let i=1;i<=num;i++){
      const u=x+width*frac(snoise(i+55)+t*drift),v=y+height*snoise(i+13)+2*sin(t*.4+i)
      const r=mag*(.23+snoise(i+73))
      form(u,v,r,r,col,opacity*(.3+snoise(i)))
    }
  }
  function filament(d,col,r=8,alpha=.84,bright=0){
    c.lineCap=c.lineJoin='round'
    path(d,null,col,r+8,.09+bright*.20);path(d,null,col,r+2,.28)
    path(d,null,'#132d3b',r,alpha)
    path(d,null,col,r*.63,alpha*.3+bright*.24)
    path(d,null,col,1.5,alpha*.64)
  }
  const ca=wave?wave.c[testIndex]:0,nano=wave?wave.nano[testIndex]:0
  const voltage=wave?wave.v[testIndex]:-65,excitation=unit((voltage+57)/96)
  const firePV=wave?unit((wave.pv[testIndex]+48)/94):0
  const current=wave?unit(wave.glu[testIndex]/5):0
  const E=s[S_eRate],I=s[S_iRate],energy=removed?0:unit(s[S_atp]/2)
  const glia=removed?.5:s[S_glia],tag=removed?0:s[S_comp],z=s[S_progress]
  const ps=removed?0:s[S_outer],amplitude=removed?0:s[S_toxin]
  const actin=removed?0:s[S_actin],cond=removed?0:s[S_psd]
  const neck=12+Math.min(52,model.m[M_radius]*565)
  const left=413-neck,right=413+neck
  const y0=191+(1-actin)*11,dx=13*(1-actin)
  const xStart=287+dx,xEnd=542-dx
  c.lineCap=c.lineJoin='round'
  c.fillStyle=grad(0,0,840,546,'#081727','#071421','#07121d');c.fillRect(0,0,840,546)
  halo(426,250,375,'#123c4d',.5)
  for(let i=1;i<34;i++){
    const x=840*snoise(i+501),y=545*snoise(i+901)
    halo(x,y,45*snoise(i+55)+8,i%2?'#347a83':'#554d88',.075)
  }

  for(let i=0;i<13;i++){
    let yy=snoise(i*11.11)*540
    let d='M-10 '+yy+' C150 '+(yy-180*sin(i))+' 465 '+(yy+140*cos(i))+' 880 '+(yy+130*sin(i*7))
    path(d,null,i%3?'#367481':'#7268a1',3+snoise(i+9)*12,.035)
  }
  dust(550,0,0,840,546,'#b9d1e4',.95,.16,.0016)
  // Perisynaptic astrocytic processes reach the edge of the cleft.
  const astro='#78adff'
  filament('M-25 279 Q33 248 68 200 Q116 165 147 166 T228 177 Q265 179 289 169',astro,26,.80)
  filament('M57 213 Q73 125 21 91 L-16 77',astro,12)
  filament('M125 165 Q199 124 220 65 T220 -10',astro,10)
  filament('M191 173 Q195 206 223 222 Q263 232 267 249 T292 281',astro,12)
  filament('M73 221 Q115 221 112 273 Q92 307 109 335 T89 397',astro,12)
  filament('M146 166 Q202 181 246 141 L262 108',astro,7)
  const astroHead=path('M-6 209 C46 244 17 166 62 183 Q48 206 112 166 Q69 211 116 262 Q74 214 66 271 Q45 230 -18 284Z',grad(10,160,50,284,'#304970','#162a4a'),astro,1,.75)
  halo(53,211,79,astro,.22);form(48,215,22,18,'#152e53',.76,-.62,astro)
  for(let i=0;i<8;i++){
    let xx=268+i*4,yy=164+4*cos(i)
    line(xx,yy,xx+4,yy+7,astro,3.8,.22+.70*glia)
  }
  // Release site and molecular contents.
  const pre=path('M344 -9 C344 34 270 35 267 86 Q258 133 303 146 C343 161 463 155 510 153 Q574 155 579 109 C586 39 500 35 493 -9Z',
    grad(309,-10,432,154,'#0c2937','#1b5261','#20565d','#276965'),'#539b9d',2.2)
  clipped(pre,()=>{
    dust(250,260,0,320,165,'#80e5d6',1.45,.36)
    halo(430,147,123,ink.nerve,.25*current+.17)
    for(let i=0;i<29;i++){
      let rowId=Math.floor(i/8),x=307+(i%8)*32+8*sin(i+3),y=29+rowId*30+6*cos(i)+2*sin(t*.9+i)
      if(y>105&&x>350&&x<470)continue
      form(x,y,11.1,10.7,'#102e42',.90,0,'#83c2c1',1.45)
      for(let j=0;j<5;j++)form(x+5*sin(j*2.35+i),y+5*cos(j*2.35+i),1.6,1.6,ink.gold,.6)
    }
    for(let i=0;i<4;i++){
      let x=365+i*32
      form(x,136,14,13,'#0b3943',1,.15,'#abe8dc',2)
      if(i!==1||current<.2)for(let j=0;j<8;j++)form(x+7*sin(j*2.22),136+6*cos(j*3),1.9,1.9,ink.gold,.91)
    }
  })
  path('M328 152Q401 156 501 151',null,'#adfff2',4,.78)
  if(!removed){
    for(let i=0;i<28+Math.floor(43*current);i++){
      let q=frac(t*.6+i*.136),spread=(66+52*q)*(snoise(i)-.5)*2
      let x=404+spread+(glia<.6?-42:0)*q,y=157+q*28+4*sin(7*i+t)
      form(x,y,1.7,1.7,ink.gold,.15+.7*current)
    }
    for(let i=0;i<Math.floor(29*glia*current);i++){
      const q=frac(i*.124+t*.73)
      form(390-105*q+12*sin(i),170+sin(i+q*2)*10,2,2,ink.gold,.95*(1-q))
    }
    halo(417,172,78,ink.gold,.15*current)
  }
  // Parent shaft, microtubules and head form one cytosolic space.
  let shaft='M-10 426 Q105 400 271 420 '
  if(!removed){
    shaft+='C348 424 '+left+' 421 '+left+' 385 L'+left+' 363 C'+left+' 345 '+xStart+' 340 '+xStart+' 266 Q'+xStart+' '+(y0+5)+' 353 '+y0+' Q412 '+(y0-5)+' 479 '+y0+' Q'+xEnd+' '+y0+' '+xEnd+' 259 C'+xEnd+' 334 '+right+' 337 '+right+' 365 L'+right+' 386 C'+right+' 426 507 435 577 426 '
  }else shaft+='Q386 399 433 417 T577 426 '
  shaft+='Q740 402 855 432 L855 560 Q600 524 385 556 Q180 526 -10 559 Z'
  path(shaft,null,'#3fadaa',14,.11+excitation*.33)
  const cyt=path(shaft,grad(400,190,375,551,'#286561','#17424a','#12343f','#133b45','#12303a'),'#6fc6bb',2.6,.98)

  clipped(cyt,()=>{
    dust(455,0,410,840,139,ink.nerve,1.3,.24)
    dust(325,292,185,243,235,'#b3e4dd',1.25,.25)
    halo(406,246,155,ink.nerve,.05+.25*energy+.44*excitation)
    halo(419,350,112,'#f4734e',.19*(1-energy))
    for(let i=0;i<5;i++){
      const y=449+i*20
      path('M-3 '+y+' C165 '+(y-28)+' 239 '+(y+19)+' 453 '+(y-1)+' S676 '+(y-26)+' 852 '+(y-3),null,'#74cbb9',2.4,.40)
    }
    for(let i=0;i<65;i++){
      const x=frac(i*.163+t*.004)*835,y=443+(i%5)*20-8*sin(x/75)
      const off=!removed&&snoise(i+136)<s[S_tauD]+s[S_tauP]&&x>198&&x<610
      form(x+(off?10*cos(t+i):0),y-(off?90*snoise(i+19)+5*sin(t+i):0),off?5.4:5,off?2.9:2.1,off?ink.red:ink.violet,.94,off?i+t*.75:-.17)
    }
    if(!removed){
      const fil=Math.round(6+actin*24)
      for(let i=0;i<fil;i++){
        const d=(snoise(i)-.5)*1.8
        const cx=412+d*neck,tx=412+105*d,ty=221+snoise(i+152)*76
        path('M'+cx+' 433 C'+(cx+12*sin(i))+' 364 '+cx+' 359 '+tx+' '+ty,null,'#58d4c3',1.3,.15+.15*actin)
        line(tx,ty,tx+18*sin(i),ty-29,ink.nerve,1.6,.24)
      }
      for(let i=0;i<100*energy;i++){
        const q=frac(snoise(i+348)+.09*t),x=411+sin(i+q*7)*(q<.53?neck*.85:90),y=445-q*225
        form(x,y,1.93,2.4,ink.nerve,.31+.4*snoise(i+410),i+t)
      }
      const particles=6+Math.min(115,Math.round(ca*36+nano*3))
      for(let i=0;i<particles;i++){
        const q=frac(i*.213+t*.64),x=416+(2*snoise(i)-1)*(64+65*q)+8*sin(i+q*11),y=y0+10+q*(i%2?124:91)
        form(x,y,2.3,2.3,'#bfdfff',.43+.56*(1-q))
        if(i%3===0)halo(x,y,7,'#77caff',.5)
      }
      for(let i=0;i<Math.floor(32*s[S_tauD]);i++){
        const x=414+(snoise(i)-.5)*120,y=295+55*cos(i+1.1*t)
        form(x,y,5,2.2,ink.red,.91,t+i)
      }
      // Smooth ER and the contact region with a shaft mitochondrion.
      filament('M418 432 C383 389 442 374 422 332 S353 319 362 289 C372 265 403 299 442 289 C481 281 461 268 480 252','#9799ed',7,.72)
      filament('M417 364 Q404 325 465 321 T496 292','#a39ee9',5,.68)
    }
    let mito='M311 473 C300 448 341 434 373 446 C405 464 422 438 454 444 Q502 452 482 484 C461 506 423 478 385 497 Q338 511 311 473Z'
    halo(391,469,111,'#f6a365',.17+.28*energy)
    path(mito,grad(314,467,477,452,'#724548','#9b5240','#9c5844','#764552'),'#ffb672',2.8,.99)
    path('M326 471C317 449 338 445 348 476S363 482 358 466S369 454 382 478S398 474 396 463S410 456 420 476S436 478 433 463S452 449 454 465S474 477 470 461',null,'#ffcb8c',4,.68+.31*energy)
    path('M328 450 Q346 439 373 448 T419 450 Q457 437 477 457',null,'#ffdb95',2,.95)
    filament('M277 472 Q301 426 349 429 C371 430 405 447 429 433 Q479 413 513 459','#a39ced',6,.87)
    for(let i=0;i<6;i++)line(368+i*11,435+3*sin(i),368+i*11,443+4*sin(i),ink.gold,1.5,.87)
    halo(frac(t*E*.057)*1010-90,442,90,ink.nerve,.13+excitation*.38)
  })

  if(!removed){
    // Receptor lanes, local clustering and the inner/outer membrane markers.
    const delta=25*model.p[P_shear]*amplitude
    form(413+delta,212,98,15,'#87ead4',.09+.18*cond)
    for(let i=0;i<118;i++){
      const condensed=snoise(i*3+9)<cond
      const x=414+delta+87*(snoise(i+291)*2-1)+(condensed?0:8*sin(i+t))
      const y=212+9*sin(i)+(condensed?0:84*snoise(i)+4*sin(t*1.6+i))
      form(x,y,3,2,i%2?ink.nerve:ink.cold,condensed?.8:.22,i/4)
    }
    for(let i=0;i<13;i++){
      let x=325+i*15+delta,y=y0-3+.00029*(x-414)**2
      const nmda=i%4===0
      const live=nmda?snoise(i+57)<cond:snoise(i+13)<unit(s[S_syn]/.60)
      if(!live){
        const q=frac(i*.79+t*.038)
        form(x+5*sin(i+t),230+35*q,4,5,ink.nerve,.4,.4)
        continue
      }
      const col=nmda?ink.sky:ink.nerve
      path('M'+(x-5)+' '+(y-5)+' l3 5v10m'+4+' 0v-10l3-5',null,col,3,.94)
      if(nmda)halo(x,y+3,18,col,unit(nano*.054))
    }
    const outer=ps*1.40
    for(let side of [-1,1]){
      for(let i=0;i<40;i++){
        const a=-1.05+i*.058
        const rise=unit(.5+25*(outer-snoise(243+i+side*77)))
        const rad=119-dx+rise*15
        const px=414+side*rad*cos(a),py=263+(68+rise*18)*sin(a)
        let col=rise>.5?(z>.72?ink.red:ink.gold):ink.sky
        form(px,py,2.95,2.95,col,.36+.60*rise)
        line(px,py,px-4*side*cos(a),py-4*sin(a),col,1.3,.52)
        if(rise>.5&&snoise(142+i+side*92)<tag){
          path('M'+px+' '+py+'l'+side*6+' -7l'+side*9+' -1m'+(-side*9)+' 1l2 -7',null,ink.rose,1.8,.89)
          halo(px,py,12,ink.gold,.33)
        }
      }
    }
    for(let i=0;i<Math.floor(34*s[S_shield]);i++){
      let x=472+10*i,y=330-8*i
      path('M'+x+' '+y+'q5 -7 11 -2l-3 9h-5Z','#1b716c','#8df6d6',1.25)
    }
  }
  // Extracellular Aβ motifs. Bound fraction and free pool are independent.
  const free=unit(row.ab/(row.ab+40))
  for(let i=0;i<Math.round(63*free+17*amplitude);i++){
    const bound=i<Math.round(17*amplitude),side=i%2===0?1:-1
    let x,y
    if(bound){
      const theta=-.83+1.87*snoise(i+5)
      x=414+side*(135-dx)*cos(theta);y=255+102*sin(theta)
    }else{
      x=414+side*(157+151*snoise(i+118))+14*cos(t*.62+i)
      y=52+300*snoise(94+i)+9*sin(t*.71+i)
    }
    halo(x,y,14,ink.red,.18)
    for(let k=0;k<4;k++)form(x+3.45*cos(k*1.8+t*.31),y+3.45*sin(k*1.8+t*.31),2.65,2.4,k%2?'#ff8b76':'#ffb292',.92)
  }
  // A glial branch patrols the edge before its progress variable advances.
  const meet=removed?.71:unit(.12+z*.74+.28*tag)
  const tipX=681-131*meet+4*sin(1.11*t),tipY=170+108*meet+5*cos(t)
  const hue='#e18dab'
  filament('M844 82 Q794 83 758 132 Q704 203 '+tipX+' '+tipY,hue,17,.92)
  filament('M765 122 Q733 92 759 38 T719 -9',hue,10)
  filament('M803 116 Q765 178 790 205 T847 260',hue,8)
  filament('M738 148 Q670 112 625 68 L624 6',hue,6)
  filament('M656 103 Q694 75 679 31',hue,4)
  for(let i=0;i<6;i++){
    const theta=i*.62-1.6
    let ex=tipX-12-(19+25*meet)*cos(theta),ey=tipY+45*sin(theta)
    filament('M'+(tipX+19)+' '+(tipY-8)+' Q'+(tipX-6)+' '+(tipY+19*sin(theta))+' '+ex+' '+ey,hue,3+i%2,.87)
  }
  form(798,98,29,25,'#552f4b',.96,-.44,hue,1.5)
  form(805,93,13,16,'#a44f76',.8,.68)
  halo(tipX,tipY,45,hue,.17+.28*tag)

  // PV terminal apposed to the shaft.
  const violet=ink.violet
  filament('M855 286 Q806 274 774 306 Q735 340 695 350 T653 385',violet,18)
  filament('M767 312 Q814 355 866 335',violet,7)
  const pv=path('M610 404 C600 377 637 366 646 366 Q676 361 691 381 C717 402 679 410 657 410 Q619 418 610 404Z',
    grad(668,360,659,416,'#392c56','#654887','#674f92'),violet,2)
  clipped(pv,()=>{
    for(let i=0;i<13;i++)form(627+(i%5)*11,381+10*Math.floor(i/5)+2*sin(t+i),4.3,4.4,'#423360',.95,0,violet,1)
  })
  for(let i=0;i<Math.floor(I*3.5);i++){
    let q=frac(t*.64+i*.469)
    form(630+snoise(83+i)*53,411+q*9,2,2,violet,.33+.5*firePV)
  }
  halo(653,401,61,violet,.17+firePV*.52)
  if(removed){
    form(409,272,99,69,'#102232',.5)
    c.save();c.setLineDash([6,6])
    form(409,272,99,69,null,.7,0,'#da9a9a',1.8)
    c.restore()
    c.font='600 19px system-ui';c.fillStyle='#ffb7a3';c.textAlign='center';c.fillText('Contact lost',409,270)
    c.font='14px system-ui';c.fillStyle='#b8c5d1';c.fillText('No further probe',409,293)
  }
  label('Release site',21,77,354,148,'#9bddd4')
  label('Astrocyte',21,139,177,167,'#a2c6ff')
  label('Microglia',817,58,722,125,'#efabc3','right')
  label('PV terminal',817,370,689,384,'#c7b5ff','right')
  if(!removed){
    label('PSD cluster',21,306,336,213,'#a2eddd','left',true)
    label('Spine neck',21,379,left,373,'#c3ddd7')
    if(amplitude>.01||free>.01)label('Aβ oligomers',817,185,551,194,ink.red,'right',true)
    label(tag>.28&&!small?'PS + C1q tag':'Outer PS',817,260,543,258,ink.gold,'right')
    label('Ca²⁺',21,257,311,271,ink.sky,'left',true)
    label('CD47 brake',817,327,519,317,'#a7f2d8','right',true)
  }
  label('Mitochondrion',21,483,322,474,'#ffd3a0')
  label('ER contact',817,473,493,444,'#cac4ff','right')
  label('Tau',817,523,553,512,'#e1cfff','right',true)
  c.textAlign='left';c.fillStyle='#b7d9de'
  c.font='500 '+(small?18:13)+'px ui-monospace, monospace'
  c.fillText(removed?'PROBE OFF':'PROBE  '+(testIndex*.05).toFixed(1)+' ms',21,29)
  if(!removed){
    if(labels&&!small){
      c.textAlign='center';c.fillStyle='#d5fff3'
      c.font='600 14px system-ui';c.fillText('ATP',411,354)
      form(411,363,17,2,'#0e3341',.84);line(395,363,395+32*energy,363,ink.nerve,3)
    }
  }
  if(model.n>1){
    const y=520
    for(let i=0;i<model.n;i++){
      const q=26+20*i,ix=SN*i
      const color=row.x[ix+S_lost]?'#ff8b76':row.x[ix+S_outer]>.10?ink.gold:ink.nerve
      form(q,y,6,6,color,.94,0,i===model.idx?'white':null,2)
    }
  }
}
