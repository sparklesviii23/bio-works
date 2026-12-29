// Orthographic longitudinal projection for devices without WebGL2.
export function fallback(host,defaults){
  const cfg={...defaults},el=document.createElement('canvas'),ctx=el.getContext('2d');
  el.style.cssText='display:block;width:100%;height:100%;touch-action:none;cursor:grab';
  el.setAttribute('role','img');
  el.setAttribute('aria-label','Two-dimensional projection of the cortical arteriole with blood cells, wall deposits, fluid and tissue');
  host.appendChild(el);
  let seed=127;
  const rand=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
  const pts=Array.from({length:400},()=>[rand(),rand(),rand(),rand()]);
  const {min,max,sin,cos,PI}=Math;
  let width,height,dpr,zoom=1,angle=0,dirty=true,active=true,clock=0,flow=0,frame,last=0;
  function ellipse(x,y,rx,ry,col,theta=0){
    ctx.fillStyle=col;ctx.beginPath();ctx.ellipse(x,y,rx,ry,theta,0,2*PI);ctx.fill();
  }
  function glow(x,y,r,col){
    const g=ctx.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,col);g.addColorStop(1,col.slice(0,7)+'00');
    ellipse(x,y,r,r,g);
  }
  function band(y,h,top,light,bottom){
    const g=ctx.createLinearGradient(0,y-h,0,y+h);
    g.addColorStop(0,top);g.addColorStop(.33,light);g.addColorStop(1,bottom);
    ctx.fillStyle=g;ctx.fillRect(-168,y-h,336,h*2);
  }
  function draw(){
    const detail=cfg.view==='tissue',inside=cfg.view==='lumen';
    ctx.setTransform(dpr,0,0,dpr,0,0);
    ctx.fillStyle='#091522';ctx.fillRect(0,0,width,height);
    ctx.save();ctx.translate(width/2,height/2);
    const scale=zoom*min(height/83,width/102)*(detail?1.38:inside?1.93:1);
    ctx.scale(scale,scale);ctx.rotate(angle-(inside?.02:.206));if(detail)ctx.translate(0,19);
    for(const [x,y,t] of pts)ellipse(x*208-104,y*140-70,.13+.07*t,.13+.07*t,'#7aa6de57');
    for(const [x,y] of [[-26,-33],[19,35],[39,-36],[-61,33],[64,37]]){
      glow(x,y,28,'#23627d88');
      for(const [a,b,c,d] of pts.slice(0,18)){
        const theta=2*PI*a,dx=cos(theta)*17,dy=sin(theta)*17;
        ctx.strokeStyle='#369498';ctx.lineCap='round';ctx.lineWidth=.2+c;
        ctx.beginPath();ctx.moveTo(x,y);ctx.quadraticCurveTo(x+dx*.6+3*d,y+dy*.6,x+dx,y+dy);ctx.stroke();
        ctx.beginPath();ctx.moveTo(x+dx*.6+1.6*d,y+dy*.6);ctx.lineTo(x+dx+3*b,y+dy-5*c);ctx.lineWidth=.52;ctx.stroke();
      }
      ellipse(x,y,4.6,3.8,'#48acaa');
    }
    const p=Math.sqrt(cfg.plaque);
    if(p)for(const [x,y] of [[-41,-30],[-17,34],[28,-34],[58,34],[2,-31]]){
      glow(x,y,14*p,'#ffb34188');
      for(const [a,b,c] of pts.slice(0,103)){
        const t=a*6.28;ellipse(x+cos(t)*b*p*7,y+sin(t)*b*p*7,p*(1+c),p*.64,'#ffdf91e0',t);
      }
    }
    band(0,22,'#62558e','#ad9edb','#44395f');
    for(let i=-42;i<42;i++){
      ctx.strokeStyle='#433b7059';ctx.lineWidth=1.37;
      ctx.beginPath();ctx.moveTo(i*4,-22);ctx.bezierCurveTo(i*4-1.6,-7,i*4+1,7,i*4,22);ctx.stroke();
    }
    if(!detail){
      ctx.save();
      ctx.beginPath();ctx.roundRect(-53,-18.95,106,37.9,13);
      ctx.clip();
      band(0,19,'#ffbeb4','#ffdad5','#b18090');
      band(0,18,'#341328','#763246','#381320');
      for(let j=0;j<5;j++)for(let i=0;i<15;i++){
        const [a,b,c,d]=pts[j*15+i],x=((i+a*.29)*9+flow*(16-1.85*Math.abs(j-2))+j*6)%135-68;
        const y=(j-2)*6.9+b-.5,theta=6.28*d+.24*sin(flow+a);
        const ratio=.33+.63*c;
        ctx.save();ctx.translate(x,y);ctx.rotate(theta);ctx.scale(1,ratio);
        const grad=ctx.createRadialGradient(-.5,-.4,0,0,0,3.9);
        grad.addColorStop(0,'#901729');grad.addColorStop(.49,'#dd2933');grad.addColorStop(.74,'#ff5662');grad.addColorStop(1,'#a6192c');
        ellipse(0,0,3.9,3.9,grad);ctx.restore();
      }
      ctx.restore();
    }
    for(const [x,y] of [[-39,-20],[7,-20],[-11,20],[31,20],[54,-12],[-59,11]]){
      ctx.globalAlpha=cfg.damage;glow(x,y,7,'#d32162c9');ctx.globalAlpha=1;
      const s=Math.sqrt(cfg.caa);
      for(const [a,b,c,d] of pts.slice(0,72)){
        const yy=y+(b-.5)*(detail?12:3.75),xx=x+(a-.5)*12;
        ellipse(xx,yy,s*(.42+.47*d),s*(.55+.58*c),c>.5?'#ffb74ace':'#ffe094ce',c*.5);
      }
    }
    const l=Math.sqrt(cfg.leak);
    for(const [x,y] of [[7,-22],[-11,22]]){
      if(l>0)glow(x,y,16*l,'#4adaffbd');
      for(const [a,b,c,d] of pts.slice(0,Math.floor(69*l))){
        const f=(a+clock*.45)%1;
        ellipse(x+(b-.5)*(3+12*f),y*(1+.79*l*f),.22+.16*d,.19+.29*c,'#73e1ffe4');
      }
    }
    ctx.restore();ctx.font='11px system-ui';ctx.fillStyle='#d3e1ff';
    ctx.fillText('2D projection',12,height-12);
  }
  function resize(){
    width=host.clientWidth;height=host.clientHeight;dpr=min(2,window.devicePixelRatio||1);
    el.width=width*dpr;el.height=height*dpr;dirty=true;
  }
  const obs=new ResizeObserver(resize);obs.observe(host);
  const vis=new IntersectionObserver(([e])=>{active=e.isIntersecting;dirty=true});vis.observe(host);
  function reset(){zoom=1;angle=0;dirty=true;}
  let px;
  el.onpointerdown=e=>{px=e.clientX;el.setPointerCapture(e.pointerId)};
  el.onpointermove=e=>{if(px!==undefined){angle+=(e.clientX-px)*.007;px=e.clientX;dirty=true}};
  el.onpointerup=el.onlostpointercapture=()=>{px=undefined};
  el.onwheel=e=>{e.preventDefault();zoom=max(.72,min(2,zoom*Math.exp(-e.deltaY*.0017)));dirty=true};
  el.ondblclick=reset;
  function animate(t){
    frame=requestAnimationFrame(animate);
    if(!active||document.hidden||(!dirty&&(!cfg.playing||t-last<1000/35)))return;
    if(cfg.playing){const dt=min(.064,(t-last)*.001);clock+=dt;flow+=dt*cfg.flow}
    last=t;draw();dirty=false;
  }
  resize();frame=requestAnimationFrame(animate);
  return {update(patch){if(patch.view&&patch.view!==cfg.view)reset();Object.assign(cfg,patch);dirty=true},reset,
    destroy(){obs.disconnect();vis.disconnect();cancelAnimationFrame(frame);el.remove()}};
}
