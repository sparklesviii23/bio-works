// Local, schematic, in micrometres. The open window is a display cut.
// Inputs change visual encodings only. Nothing here predicts clinical outcomes.
import * as T from 'three';
import { fallback } from './fallback.js';

const TAU=2*Math.PI, {sin,cos,sqrt,max,min,exp,abs}=Math;
const v=(x=0,y=0,z=0)=>new T.Vector3(x,y,z);
const defaults={view:'cutaway',playing:true,caa:.6,plaque:.6,damage:.45,leak:.55,flow:1};
const clamp=(x,a,b)=>max(a,min(x,b));
function randomStream(){
  let seed=127;
  return ()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
}
// The small smooth bends keep the camera's long axis inside the lumen.
const center=x=>v(x,1.9*sin(.057*x+.41),1.8*sin(x*.047-.41));
const radial=a=>v(0,sin(a),cos(a));
const point=(x,a,r)=>center(x).addScaledVector(radial(a),r);
const halfWindow=x=>1.245*sqrt(max(0,1-Math.pow(min(abs(x)/48,1),8)));
const focus=[[9,1.34],[-26,-1.47],[38,1.58]];

function meshGrid(n,m,fn){
  const pos=[],uv=[],idx=[];
  for(let i=0;i<=n;i++)for(let j=0;j<=m;j++){
    const [p,s,t]=fn(i/n,j/m);
    pos.push(p.x,p.y,p.z); uv.push(s,t);
    if(i&&j){
      const d=i*(m+1)+j,a=d-m-2,b=d-1,c=a+1;
      idx.push(a,b,c,c,b,d);
    }
  }
  const geo=new T.BufferGeometry();
  geo.setAttribute('position',new T.Float32BufferAttribute(pos,3));
  geo.setAttribute('uv',new T.Float32BufferAttribute(uv,2));
  geo.setIndex(idx); geo.computeVertexNormals();
  return geo;
}
// Rotating a fitted thickness profile produces a biconcave, 7.8 µm red cell.
function disc(){
  const profile=[];
  for(let j=0;j<=24;j++){
    const phi=Math.PI*(j/24-.5),u=cos(phi);
    const y=.5*sin(phi)*(.81+7.83*u*u-4.39*u**4);
    profile.push(new T.Vector2(3.9*u,y));
  }
  return new T.LatheGeometry(profile,32);
}

const surfaceVS=`
varying vec3 N,P;
varying vec2 V;
varying float strength;
void main(){
  vec4 p=vec4(position,1.);
  vec3 n=normal;
  strength=1.;
  #ifdef USE_INSTANCING
    p=instanceMatrix*p;
    mat3 b=mat3(instanceMatrix);
    n=b*(normal/vec3(dot(b[0],b[0]),dot(b[1],b[1]),dot(b[2],b[2])));
  #endif
  #ifdef USE_INSTANCING_COLOR
    strength=instanceColor.r;
  #endif
  N=normalize(normalMatrix*n);
  V=uv;
  P=(modelViewMatrix*p).xyz;
  gl_Position=projectionMatrix*vec4(P,1.);
}`;
// Soft reflected light, ambient occlusion in the lumen, procedural cell boundaries.
const surfaceFS=`
uniform vec3 tint;
uniform float fogStart,damage;
varying vec3 N,P;
varying vec2 V;
varying float strength;
float random2(vec2 xy){
  vec3 k=fract(vec3(xy.xyx)*vec3(.1031,.103,.0973));
  k+=dot(k,k.yzx+33.33);
  return fract((k.x+k.y)*k.z);
}
float noise(vec2 p){
  vec2 i=floor(p),f=fract(p);
  f=f*f*(3.-2.*f);
  return mix(mix(random2(i),random2(i+vec2(1,0)),f.x),
             mix(random2(i+vec2(0,1)),random2(i+1.),f.x),f.y);
}
void main(){
  vec3 n=normalize(N),e=normalize(-P);
  if(dot(n,e)<0.)n=-n;
  vec3 l=normalize(vec3(-.25,.78,.62)),h=normalize(l+e);
  float dif=max(0.,dot(n,l));
  float rim=pow(1.-clamp(dot(n,e),0.,1.),2.);
  float spec=pow(max(0.,dot(n,h)),22.);
  vec3 col=tint*strength*(.54+.48*dif+.08*n.x);
  float boost=.18;
  #ifdef RBC
    float grain=noise(V*vec2(84.,36.));
    col=mix(vec3(.32,.021,.086),vec3(1.,.165,.222),.24+.80*dif);
    col=mix(col,vec3(1.,.32,.37),.12+.25*rim);
    col*=strength*(.96+.06*grain)*(.70+.30*smoothstep(.03,.24,min(V.y,1.-V.y)));
    col+=vec3(.33,.145,.12)*spec+vec3(.14,.02,.01)*rim;
    boost=.14;
  #endif
  #ifdef WALL
    vec2 p=V*vec2(1.,21.7);
    float d=distance(p,vec2(9.,29.));
    d=min(d,distance(p,vec2(-26.,104.5)));
    d=min(d,distance(p,vec2(38.,34.)));
    float mark=exp(-d*d/91.)*damage;
    vec2 tissueUV=vec2(p.x+5.25*sin(2.*V.y),22.*sin(V.y)-6.*cos(3.*V.y));
    float grain=noise(tissueUV*2.7);
    float xx=p.x*.226+.072*sin(12.*V.y+.14*p.x)+.21*sin(4.*V.y)+.12*noise(.5*tissueUV)+.23*sin(.37*p.x+2.*V.y);
    float yy=V.y*.636619772+.357*floor(xx)+.068*noise(tissueUV*.16);
    vec2 q=vec2(fract(xx),fract(yy))-.5;
    float r=length(q*vec2(1.,.66));
    float seam=smoothstep(.39,.5,r);
    float nucleus=1.-smoothstep(.086,.157,length(q*vec2(.9,1.08)));
    col*=.73+.21*noise(.42*tissueUV)+.13*grain+.05*sin(xx*6.28)-.15*seam+.10*noise(.12*tissueUV);
    col=mix(col,col*vec3(.55,.45,.82),nucleus*.83);
    col+=vec3(.086,.065,.127)*smoothstep(.32,.41,r)*(1.-seam);
    float tear=smoothstep(.36,.44,noise(.35*p));
    col=mix(col,vec3(.88,.16,.34),min(1.,2.1*mark)*(.31+.19*grain+.45*tear));
    col+=spec*.10;
    boost=.23;
  #endif
  #ifdef INNER
    vec2 p=V*vec2(1.,18.);
    vec2 lining=vec2(p.x+7.*cos(2.*V.y),sin(V.y)*18.);
    float wav=noise(lining*.25);
    vec2 xy=vec2((p.x+.85*wav)*.046,1.909859317*V.y+.07*sin(p.x*.62)+.1*wav);
    vec2 ij=floor(xy),f=fract(xy);
    float r=2.,r2=2.;
    vec2 q=vec2(0.);
    for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){
      vec2 offs=vec2(float(i),float(j));
      vec2 cell=ij+offs;
      cell.y=mod(cell.y,12.);
      vec2 center=vec2(.26+.48*mod(cell.y,2.),.5);
      center+=.37*(vec2(random2(cell),random2(cell+11.))-.5);
      vec2 diff=offs+center-f;
      float ds=dot(diff,diff);
      if(ds<r){r2=r;r=ds;q=diff;}
      else if(ds<r2){r2=ds;}
    }
    float seam=1.-smoothstep(.0,.067,r2-r);
    float nuc=1.-smoothstep(.10,.169,length(q*vec2(.83,.88)));
    float fleck=noise(1.68*lining);
    float mark=exp(-pow(distance(p,vec2(9.,24.)),2.)/55.)*damage;
    col=(.71+.20*wav+.13*fleck-.11*seam-.36*nuc)*col;
    col+=vec3(.165,.102,.127)*(1.-smoothstep(0.,.035,abs(r2-r-.056)));
    col+=vec3(.15,.07,.07)*spec+mark*vec3(.20,.04,.05);
    boost=.08;
  #endif
  #ifdef DEPOSIT
    col+=vec3(.20,.16,.086)*spec;
    boost=.29;
  #endif
  #ifdef GLIA
    col+=vec3(.022,.13,.14)*spec;
    boost=.14;
  #endif
  #ifdef EDGE
    col=tint*(.70+.30*dif+.03*noise(V*6.));
    boost=.115;
  #endif
  col+=rim*vec3(.75,.82,1.)*boost;
  float fade=smoothstep(fogStart,fogStart+62.,-P.z);
  gl_FragColor=vec4(mix(col,vec3(.035,.082,.135),fade),1.);
}`;

function makeRenderer(host){
  const canvas=document.createElement('canvas');
  const gl=canvas.getContext('webgl2',{alpha:false,antialias:true,powerPreference:'low-power'});
  if(!gl)return null;
  const renderer=new T.WebGLRenderer({canvas,context:gl,alpha:false,antialias:true});
  renderer.setClearColor(0x091522);
  return renderer;
}

function run(host,renderer){
  const rng=randomStream(),rand=(a,b)=>a+(b-a)*rng();
  const scene=new T.Scene(), camera=new T.PerspectiveCamera(36,1,.26,460);
  const el=renderer.domElement;
  el.style.cssText='display:block;width:100%;height:100%;touch-action:none;cursor:grab';
  el.setAttribute('aria-label','Illustrative cortical arteriole with blood cells, wall deposits, fluid and adjacent brain tissue');
  el.setAttribute('role','img');
  host.appendChild(el);
  const cfg={...defaults};
  const damage={value:cfg.damage},fogStart={value:120};
  const mat=(name,color)=>new T.ShaderMaterial({
    defines:{[name]:1},side:T.DoubleSide,
    uniforms:{tint:{value:new T.Color(color).convertLinearToSRGB()},damage,fogStart},
    vertexShader:surfaceVS,fragmentShader:surfaceFS
  });
  const put=(o,parent=scene)=>{parent.add(o);return o};
  const group=(parent=scene)=>put(new T.Group(),parent);
  const mesh=(g,m,parent=scene)=>put(new T.Mesh(g,m),parent);
  function instances(geom,material,count,parent=scene){
    const obj=put(new T.InstancedMesh(geom,material,count),parent);
    obj.frustumCulled=false;
    return obj;
  }
  const temp=new T.Object3D(),shade=new T.Color();
  function set(obj,i,p,scale,rot=0,value=1){
    temp.position.copy(p);
    if(typeof scale==='number')temp.scale.setScalar(max(.0001,scale));
    else temp.scale.copy(scale);
    if(rot?.isQuaternion)temp.quaternion.copy(rot);
    else if(rot?.isVector3)temp.rotation.set(rot.x,rot.y,rot.z);
    else temp.rotation.set(rot,0,0);
    temp.updateMatrix(); obj.setMatrixAt(i,temp.matrix);
    if(value!==null)obj.setColorAt(i,shade.setScalar(value));
  }

  const outside=group(),edges=group(),shutter=group();
  const inner=mat('INNER',0x945064),outer=mat('WALL',0x9a8ad1);
  function wall(r,material){
    for(const cover of [false,true]){
      const geo=meshGrid(320,130,(u,t)=>{
        const x=cover?(u-.5)*96:(u-.5)*220;
        const w=halfWindow(x);
        const a=cover?(2*t-1)*w:w+(TAU-2*w)*t;
        const deviation=r>20?.17*sin(x*1.35+.65*sin(4*a))+.14*cos(x*.61+5*a):.03*sin(x*.4+7*a);
        return [point(x,a,r+deviation),x,a];
      });
      mesh(geo,material,cover?shutter:scene);
    }
  }
  wall(18,inner); wall(22,outer);
  for(const [lo,hi,color] of [[17.87,18.55,0xf5ada9],[18.55,18.95,0xffdbca],[18.95,19.65,0x684d7b],[19.65,21.72,0x9875a2],[21.72,22.26,0xbfb5f9]]){
    const material=mat('EDGE',color);
    for(const sign of [-1,1]){
      mesh(meshGrid(270,2,(u,t)=>{
        const x=-48*cos(Math.PI*u),a=sign*halfWindow(x);
        return [point(x,a,lo+(hi-lo)*t),x,t];
      }),material,edges);
    }
  }
  // Deposits wrap circumferentially around the media. Granules are enlarged.
  const sphere=new T.IcosahedronGeometry(1,1);
  const caaSeeds=[[-48,.85],[-40,-1.19],[-31,1.50],[-16,-1.56],[7,1.43],[24,-1.46],[39,1.31],[52,-.65],[64,.45]];
  for(let i=0;i<34;i++)caaSeeds.push([rand(-90,90),rand(-Math.PI,Math.PI)]);
  const caaList=[];
  caaSeeds.forEach(([x,a],id)=>{
    const weight=id<9?rand(.75,1.23):rand(.38,1.14);
    for(let n=0;n<95;n++){
      const dx=(rng()+rng()-1)*6.8*weight,da=(rng()+rng()-1)*.52*weight;
      const xx=x+dx, ang=a+da;
      const opening=abs(ang)<halfWindow(xx);
      const distance=abs(dx)/8+abs(da)*1.5;
      const size=rand(.2,1.21)*weight*(1.12-.45*distance);
      const p=point(xx,ang,21.83+rand(.08,1.52)*weight*(1-min(distance,.95)));
      caaList.push({p,size,opening,ang,intensity:rand(.8,1.24),affinity:rand(.3,1)});
    }
  });
  const caa=instances(sphere,mat('DEPOSIT',0xffaf39),caaList.length,outside);

  // Loose fibrillar plaques in the neuropil, spatially separate from CAA.
  const tissueGroup=group(outside);
  const cores=[[-38,32,-2],[36,-37,2],[36,36,-8],[-14,-35,-5],[68,14,-28],[-65,-26,-17],[-12,41,-29],[19,5,-37],[-20,4,-42],[51,26,-32],[-56,41,-17]];
  const fragments=[];
  for(const [x,y,z] of cores){
    const p=v(x,y,z),s=rand(.76,1.22);
    for(let n=0;n<320;n++){
      const z=rand(-1,1),phi=TAU*rng(),r=sqrt(1-z*z);
      const axis=v(r*cos(phi),r*sin(phi),z),d=7.8*s*rng()**.73*(.88+.20*sin(5*phi+4*z)+.09*cos(2*phi+z));
      const width=rand(.21,1.06)*s*(1.49-d/(8.3*s));
      fragments.push({p,axis,d,width,rotation:new T.Quaternion().setFromUnitVectors(v(0,1,0),axis),shade:rand(.69,1.31)});
    }
  }
  const plaque=instances(new T.IcosahedronGeometry(1,0),mat('DEPOSIT',0xffdb8a),fragments.length,tissueGroup);
  function deposits(){
    let i=0;
    for(const d of caaList){
      if(d.opening&&cfg.view==='cutaway')continue;
      const s=d.size*min(1.34,1.45*cfg.caa**.59*d.affinity**.44);
      if(s<.09)continue;
      set(caa,i++,d.p,v(s*.81,s*1.48,s),-d.ang,d.intensity);
    }
    caa.count=i;caa.instanceMatrix.needsUpdate=true;
    if(caa.instanceColor)caa.instanceColor.needsUpdate=true;
    const k=cfg.plaque**.52;
    i=0;
    if(k>0)for(const d of fragments){
      const s=d.width*k,fragment=d.p.clone().addScaledVector(d.axis,d.d*k);
      if(fragment.distanceTo(center(fragment.x))<24.3)continue;
      set(plaque,i++,fragment,v(s,k*(.67+d.d*.097),s),d.rotation,d.shade);
    }
    plaque.count=i;plaque.instanceMatrix.needsUpdate=true;
    if(plaque.instanceColor)plaque.instanceColor.needsUpdate=true;
  }
  // Astrocyte silhouettes and endfeet. Tapered processes share one geometry.
  const glialMat=mat('GLIA',0x449e9d);
  const fiberP=[],fiberI=[];
  const tendril=(p,q,thick,tip,bend)=>{
    const path=new T.CatmullRomCurve3([p,p.clone().lerp(q,.32).add(bend),p.clone().lerp(q,.68).addScaledVector(bend,-.53),q]);
    const n=11,m=8,frame=path.computeFrenetFrames(n,false);
    for(let i=0;i<=n;i++){
      const r=tip+(thick-tip)*(1-i/n)**1.37,p0=path.getPointAt(i/n);
      const ix=fiberP.length/3;
      for(let j=0;j<m;j++){
        const a=TAU*j/m;
        const pt=p0.clone().addScaledVector(frame.normals[i],r*cos(a)).addScaledVector(frame.binormals[i],r*sin(a));
        // Endfeet can touch the wall but a glial branch must never enter the lumen.
        const axis=center(pt.x),delta=pt.clone().sub(axis);
        if(delta.lengthSq()<22.5*22.5)pt.copy(axis).addScaledVector(delta.normalize(),22.5);
        fiberP.push(pt.x,pt.y,pt.z);
        if(i){const c=ix+j,d=ix+(j+1)%m;fiberI.push(c,c-m,d,d,c-m,d-m);}
      }
    }
  };
  // Faint neuropil processes behind the vessel.
  for(let n=0;n<128;n++){
    const p=v(rand(-100,95),rand(-70,70),rand(-68,-44));
    const q=p.clone().add(v(rand(-36,36),rand(-42,42),rand(-4,4)));
    tendril(p,q,rand(.09,.28),.08,v(4*sin(n),4*cos(n),1));
  }
  const cellBodies=[];
  function branch(p,dir,length,width,order){
    const q=p.clone().addScaledVector(dir,length);
    tendril(p,q,width,width*.36,v(rand(-1,1),rand(-1,1),rand(-1,1)).multiplyScalar(length*.14));
    if(order===0)return;
    for(let j=0;j<3;j++){
      const next=dir.clone().add(v(rand(-.95,.95),rand(-.95,.95),rand(-.69,.69))).normalize();
      branch(q,next,length*rand(.42,.85),width*rand(.34,.56),order-1);
    }
  }
  const glia=[[-6,34,-8],[-44,-38,-2],[55,31,-12],[4,-42,-15],[-68,14,-28],[31,2,-46],[-30,-14,-39],[9,27,-37],[74,-35,-15]];
  for(const [x,y,z] of glia){
    const p=v(x,y,z);
    cellBodies.push([p,v(5,3.8,4),rand(-1,1),1.1]);
    for(let j=0;j<11;j++){
      const a=j*TAU/11+rand(-.22,.22);
      let dir=v(cos(a),sin(a),rand(-.69,.69));
      if(abs(y)>30 && y*dir.y<0)dir.y*=.54;
      branch(p,dir.normalize(),rand(7,15),rand(1.13,2.5),2);
    }
    const a=Math.atan2(y,z);
    for(let j=0;j<3;j++){
      const x0=x+(j-1)*7,foot=point(x0,a,22.94);
      tendril(p,foot,1.88,.89,v(rand(-2,2),1,-.53));
      cellBodies.push([foot,v(4.5,2.79,1.25),-a,rand(.88,1.13)]);
    }
  }
  const branches=new T.BufferGeometry();
  branches.setAttribute('position',new T.Float32BufferAttribute(fiberP,3));
  branches.setIndex(fiberI);branches.computeVertexNormals();
  mesh(branches,glialMat,outside);
  const bodies=instances(new T.IcosahedronGeometry(1,2),glialMat,cellBodies.length,outside);
  cellBodies.forEach(([p,s,a,intensity],i)=>set(bodies,i,p,s,a,intensity));

  // Cell-free layer near the lining. Axial speeds decrease with radius.
  const streams=[[0,0]];
  for(let j=0;j<8;j++){
    const a=j*TAU/8+.17;
    streams.push([12.1*sin(a),12.1*cos(a)]);
  }
  const blood=[];
  for(const [y,z] of streams){
    const speed=(1-(y*y+z*z)/(18*18))*rand(22,24), offset=rng();
    for(let j=0;j<19;j++){
      blood.push({x:(j+offset+rng()*.21)*200/19,y,z,speed,
        tilt:rand(0,Math.PI),rot:rand(0,TAU),scale:rand(.9,1.02),shade:rand(.86,1.1)});
    }
  }
  const bloodCells=instances(disc(),mat('RBC',0xf63645),blood.length);
  bloodCells.instanceMatrix.setUsage(T.DynamicDrawUsage);
  function flow(time){
    let i=0;
    for(const c of blood){
      const x=(c.x+time*c.speed)%200-100, a=c.rot+time*.4;
      if(cfg.view==='cutaway'&&abs(x)>59)continue;
      if(cfg.view==='lumen'&&x<-56)continue;
      const p=center(x);p.y+=c.y+.52*sin(a);p.z+=c.z+.50*cos(a);
      const tilt=c.tilt+.32*sin(a*1.3);
      set(bloodCells,i++,p,c.scale,v(tilt,c.rot,.58*cos(a)+time*.14),c.shade);
    }
    bloodCells.count=i;bloodCells.instanceMatrix.needsUpdate=true;
    bloodCells.instanceColor.needsUpdate=true;
  }

  function softTexture(){
    const el=document.createElement('canvas');el.width=el.height=64;
    const ctx=el.getContext('2d'),g=ctx.createRadialGradient(32,32,0,32,32,32);
    g.addColorStop(0,'#fff');g.addColorStop(.28,'#ffffff90');g.addColorStop(.72,'#ffffff19');g.addColorStop(1,'#ffffff00');
    ctx.fillStyle=g;ctx.fillRect(0,0,64,64); return new T.CanvasTexture(el);
  }
  const soft=softTexture();
  function haze(p,w,h,color,opacity,parent){
    const m=new T.SpriteMaterial({map:soft,color,opacity,transparent:true,blending:T.AdditiveBlending,depthWrite:false});
    const o=put(new T.Sprite(m),parent);o.position.copy(p);o.scale.set(w,h,1);return o;
  }
  for(const [x,y,z] of glia)haze(v(x,y,z-15),97,79,0x154668,.47,outside);
  const halos=cores.map(([x,y,z])=>haze(v(x,y,z+1),22,22,0xffc364,.22,outside));
  function particles(n,color,size,parent){
    const geom=new T.BufferGeometry();
    geom.setAttribute('position',new T.BufferAttribute(new Float32Array(n*3),3));
    const obj=put(new T.Points(geom,new T.PointsMaterial({color,map:soft,size,transparent:true,depthWrite:false,blending:T.AdditiveBlending})),parent);
    obj.frustumCulled=false;return obj;
  }
  const background=particles(2100,0x9cd3ee,1.05,outside);
  background.material.opacity=.53;
  for(let i=0;i<2100;i++)background.geometry.attributes.position.setXYZ(i,rand(-129,129),rand(-74,74),rand(-79,-24));

  // An outward particle field encodes leakage separately from the wall tint.
  const fluid=particles(380,0x77ecff,1.58,outside);
  const water=Array.from({length:380},(_,i)=>({site:focus[i%3],t:rng(),speed:rand(.27,.58),dx:rand(-1,1),da:rand(-1,1)}));
  const clouds=focus.map(([x,a])=>haze(point(x,a,25.9),32,35,0x37cef4,.5,outside));
  function leakage(t){
    const L=sqrt(cfg.leak);
    clouds.forEach((s,i)=>{s.material.opacity=L*(i===0?.97:.58);s.scale.set(12+24*L,10+26*L,1);});
    halos.forEach(s=>s.material.opacity=cfg.plaque*.29);
    const attr=fluid.geometry.attributes.position;
    fluid.geometry.setDrawRange(0,Math.floor(water.length*L));
    fluid.material.opacity=.35+.64*L;
    water.forEach(({site:[x,a],dx,da,t:t0,speed},i)=>{
      const s=(t*speed+t0)%1,spread=3+s*8*L;
      const p=point(x+dx*spread+.47*sin(8*s+i),a+da*.04*spread,21.5+s*(4+17*L));
      attr.setXYZ(i,p.x,p.y,p.z);
    });
    attr.needsUpdate=true;
  }

  let yaw=0,pitch=0,zoom=1,now=0,volume=0,dirty=true,onscreen=true,dead=false;
  function cameraPosition(){
    const ratio=camera.aspect;
    let target=v(),dist;
    if(cfg.view==='lumen'){
      camera.fov=81;
      const from=point(-39,1.54,5.85);
      const theta=.15+yaw,phi=pitch-.04;
      camera.position.copy(from);
      target=from.clone().add(v(cos(theta)*cos(phi),sin(phi),sin(theta)*cos(phi)));
      camera.fov=clamp(camera.fov/zoom,39,103); fogStart.value=25;
      camera.up.set(0,1,0);
    }else{
      const detail=cfg.view==='tissue';
      camera.fov=35;
      target=detail?v(-10,22,0):v();
      const xx=(detail?-.26:.28)+yaw,yy=clamp((detail?.71:.065)+pitch,-1.47,1.47);
      dist=(detail?103:139)*max(1,1.24/ratio)**.54/zoom;
      camera.position.copy(target).addScaledVector(v(sin(xx)*cos(yy),sin(yy),cos(xx)*cos(yy)),dist);
      camera.up.set(.235,1,0);
      fogStart.value=dist-1;
    }
    camera.lookAt(target);camera.updateProjectionMatrix();dirty=true;
  }
  function resize(){
    const w=host.clientWidth,h=host.clientHeight;
    if(!w||!h)return;
    renderer.setPixelRatio(min(1.65,window.devicePixelRatio||1));
    renderer.setSize(w,h,false);
    camera.aspect=w/h;cameraPosition();
  }
  function reset(){
    yaw=pitch=0;zoom=1;cameraPosition();
  }
  const ctrl=new AbortController();
  const pointers=new Map();
  let prevDistance=0;
  const on=(type,fn)=>el.addEventListener(type,fn,{signal:ctrl.signal,passive:false});
  on('pointerdown',e=>{
    el.setPointerCapture(e.pointerId);
    pointers.set(e.pointerId,[e.clientX,e.clientY]);el.style.cursor='grabbing';
  });
  const cancel=e=>{
    pointers.delete(e.pointerId);prevDistance=0;
    if(!pointers.size)el.style.cursor='grab';
  };
  on('pointercancel',cancel);on('pointerup',cancel);on('lostpointercapture',cancel);
  on('pointermove',e=>{
    const p=pointers.get(e.pointerId);if(!p)return;
    pointers.set(e.pointerId,[e.clientX,e.clientY]);
    if(pointers.size===2){
      const [a,b]=[...pointers.values()],d=Math.hypot(a[0]-b[0],a[1]-b[1]);
      if(prevDistance)zoom=clamp(zoom*d/prevDistance,.68,2.48);prevDistance=d;
    }else{
      yaw-=(e.clientX-p[0])*.008;pitch=clamp(pitch+(e.clientY-p[1])*.008,-1.43,1.43);
    }
    cameraPosition();
  });
  on('wheel',e=>{
    e.preventDefault();zoom=clamp(zoom*Math.exp(-e.deltaY*.0017),.68,2.48);
    cameraPosition();
  });
  on('dblclick',reset);

  let deposited=false;
  function update(patch={}){
    const {view,caa,plaque}=cfg;
    Object.assign(cfg,patch);
    if(view!==cfg.view)reset();
    damage.value=cfg.damage;
    outside.visible=cfg.view!=='lumen';bloodCells.visible=cfg.view!=='tissue';
    shutter.visible=cfg.view!=='cutaway';edges.visible=!shutter.visible;
    if(!deposited||view!==cfg.view||caa!==cfg.caa||plaque!==cfg.plaque){
      deposits();deposited=true;
    }
    dirty=true;
  }
  const resizeObserver=new ResizeObserver(resize);
  resizeObserver.observe(host);
  const observer=new IntersectionObserver(([entry])=>{onscreen=entry.isIntersecting;dirty=true});
  observer.observe(host);
  let frame=0,last=0;
  function draw(t){
    if(dead)return;
    frame=requestAnimationFrame(draw);
    if(!onscreen||document.hidden||(!dirty&&!cfg.playing))return;
    if(!dirty&&t-last<1000/42)return;
    if(cfg.playing){
      const dt=min(.064,(t-last)*.001);
      now+=dt;
      volume+=dt*cfg.flow*(1+.11*sin(now*5.7));
    }
    last=t;
    flow(volume);leakage(now);
    renderer.render(scene,camera);dirty=false;
  }
  resize();update();frame=requestAnimationFrame(draw);
  return {update,reset,destroy(){
    dead=true;cancelAnimationFrame(frame);resizeObserver.disconnect();observer.disconnect();
    ctrl.abort();
    const resources=new Set([soft]);
    scene.traverse(o=>{
      if(o.geometry)resources.add(o.geometry);
      if(o.material)resources.add(o.material);
      if(o.isInstancedMesh)o.dispose();
    });
    resources.forEach(o=>o.dispose());
    renderer.dispose();el.remove();
  }};
}

window.createVessel=host=>{
  const renderer=makeRenderer(host);
  return renderer?run(host,renderer):fallback(host,defaults);
};
