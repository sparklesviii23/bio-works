// Frozen-state electrical probe with a linearly implicit midpoint for
// the stiff neck. Every other derivative uses the same midpoint state.
// The two neck corrections cancel exactly in capacitive charge units.
function electricalProbe(s,m,p,paired=true,dt=.0025,command=null){
  if(s[S_lost])return null
  let d=Float64Array.from([...VECTORS.d,1]),y=Float64Array.from(VECTORS.f)
  d[D_radius]=m[M_radius];d[D_length]=m[M_length];d[D_volume]=m[M_volume]
  d[D_align]=m[M_align]+p[P_shear]*.10*s[S_toxin]
  d[D_diff]=p[P_diff];d[D_load]=s[S_toxin];d[D_pore]=p[P_poreG]
  d[D_receptor]=s[S_direct]*s[S_syn]/.60;d[D_psd]=s[S_psd]*(1-.26*s[S_toxin])
  d[D_sensitization]=1+p[P_tauGain]*s[S_fyn];d[D_glia]=s[S_glia]
  d[D_pv]=s[S_pvSupport];d[D_mitochondria]=s[S_mito]
  d[DN]=d[D_pv]
  if(command){d[D_pv]=command.sodium;d[DN]=command.gaba;d[D_stimPV]=command.pv}
  d[D_ip3]=.25+.45*s[S_toxin]+.65*s[S_fyn]
  d[D_actinCost]=s[S_ATPact];d[D_flipCost]=s[S_ATPlipid]
  y[F_atp]=s[S_atp];y[F_adp]=3-s[S_atp];y[F_pcr]=10*s[S_atp]/(3+s[S_atp]);y[F_cr]=5-y[F_pcr]
  y[F_psi]=s[S_psi];y[F_ros]=s[S_ros];y[F_bulk]=s[S_ca];y[F_nano]=s[S_hot];y[F_mam]=s[S_ca]
  const g=conduct(d[D_radius],d[D_length],d[D_rho]),cap=.01*area(d[D_volume])
  const h=dt/2,neckH=h*g/cap,neckD=h*g/120,stride=Math.round(.05/dt)
  const tmp=new Float64Array(FN),k=new Float64Array(FN)
  let v=[],c=[],nano=[],pv=[],glu=[],dend=[],ampa3=0,charge=0,steps=Math.round((command?100:20)/dt)
  for(let i=0;i<=steps;i++){
    if(i%stride===0){
      v.push(y[F_vh]);c.push(y[F_bulk]);nano.push(y[F_nano])
      pv.push(y[F_vp]);dend.push(y[F_vd]);glu.push(y[F_glu]+y[F_ann])
      charge=Math.max(charge,Math.abs((y[F_vh]+65)*cap+y[F_qhead]+y[F_qneck]))
    }
    if(i===Math.round(3/dt))ampa3=y[F_qAMPA]
    if(i===steps)break
    d[D_pulse]=(paired&&i>=Math.round(3/dt)&&i<Math.round((command?90:6)/dt))?(command?command.e:14):0
    fast_rhs(y,d,k)
    for(let j=0;j<FN;j++)tmp[j]=y[j]+h*k[j]
    const move=h*(k[F_vh]-k[F_vd])/(1+neckH+neckD)
    tmp[F_vh]-=neckH*move;tmp[F_vd]+=neckD*move
    fast_rhs(tmp,d,k)
    for(let j=0;j<FN;j++)y[j]+=dt*k[j]
  }
  if(!Number.isFinite(y[F_bulk]+y[F_vh]))throw Error('Electrical probe left its physical range')
  return {v,c,nano,pv,dend,glu,charge,ampa3}
}
const copyVec=x=>Float64Array.from(x), TABLE=copyVec(VECTORS.z)
function baseConfig(id){
  const cases={health:[0,50],fast:[50,50],pause:[5,50],loss:[10,50],dual:[50,50],energy:[200,19],rescue:[50,50],wash:[50,50],pair:[7,19]}
  let [level,radius]=cases[id]
  return {id,level,radius,reserve:1,gaba:1,baseline:false,scaffold:false,mobility:false,toggles:[]}
}

function *simulate(cfg){
  const {id,level,radius,reserve,gaba,baseline,scaffold,toggles}=cfg,pausing=id==='pause'||id==='loss'
  let u=copyVec(VECTORS.u),p=copyVec([...(baseline?VECTORS.initial:VECTORS.p),.78,1,.66,1,1,1,1])
  if(cfg.mobility)p[P_diff]=VECTORS.mobility
  if(scaffold){
    const [threshold,slowing,gain,tau,diff]=VECTORS.structural
    p[PN]=threshold;p[PN+1]=slowing;p[PN+2]=gain
    p[P_tauHours]=tau;p[P_diff]=diff
  }
  for(const name of toggles)p[{'coop':P_coop,'valve':P_valve,'proof':P_proof,'shear':P_shear,'transducer':P_transducer,'tether':P_tether}[name]]=1
  const n=id==='loss'?12:id==='pair'?2:1, m=new Float64Array(n*MN)
  if(id==='loss'){
    m.set(VECTORS.neighbors)
    for(let i=0;i<n;i++)m[i*MN+M_radius]*=radius/50
  }else{
    m.set(VECTORS.m);m[M_radius]=radius*.001
    if(id==='energy'||id==='pair')m[M_length]=.85
    if(id==='pair'){m.set(m.slice(0,MN),MN);m[MN+M_radius]=.075}
  }
  let s=new Float64Array(n*SN)
  for(let i=0;i<n;i++)s.set(VECTORS.s,SN*i)
  advance_slice(s,m,u,p,TABLE,n,.10,2400)
  for(let i=0;i<n;i++)s[i*SN+S_time]=0
  let base=s.slice(),compare=null,rev=null
  const model={cfg,p,m,n,base,rows:[],segments:[],trigger:null,pausing}
  let clock=pausing?-28*24:0
  const bath=new Float64Array([1,level/20,0,0,0,0])
  u[C_reserve]=reserve;u[C_gaba]=gaba;u[C_abeta]=level
  function save(label){
    const alive=new Array(n).fill(0).reduce((a,v,i)=>a+s[SN*i+S_locked],0)
    if(!Number.isFinite(s[S_ca]+s[S_eRate]+s[S_atp]))throw Error('Undefined state')
    const rows=model.rows,prev=rows.at(-1),x=s.slice()
    if(!prev||prev.label!==label)model.segments.push({label,idx:Math.max(0,rows.length-1)})
    rows.push({clock,label,x,other:compare?compare.slice():null,alive,
      agent:pausing?bath[0]:null,ab:pausing?bath[1]:u[C_abeta]})
  }
  function advance(y,ctrl,amount,step=.05){
    const steps=Math.max(1,Math.ceil(amount/step-1.e-10))
    advance_slice(y,m,ctrl,p,TABLE,n,amount/steps,steps)
  }
  function *segment(label,hours,frames,ab,train=0,step=.05){
    u[C_abeta]=ab;u[C_induce]=train
    const t0=clock
    for(let frame=1;frame<=frames;frame++){
      const delta=hours/frames
      advance(s,u,delta,step)
      if(compare)advance(compare,rev,delta,step)
      clock=t0+delta*frame
      save(label)
      if((frame&3)===0)yield
    }
  }
  if(pausing){
    let cBath=null
    const days=id==='pause'?VECTORS.grid:Array.from({length:349},(_,i)=>-28+i/2)
    for(let j=0;j<days.length;j++){
      const prev=clock/24,day=days[j],on=prev<0||prev>=90
      if(j){
        const hours=(day-prev)*24,steps=Math.max(1,Math.ceil(hours/.08-1.e-10))
        if(id==='pause'&&prev>=90){
          if(!cBath){cBath=bath.slice();compare=s.slice();rev=u.slice()}
          bath_block(compare,m,rev,p,TABLE,n,hours/steps,cBath,level,0,7,2,19,steps)
        }
        bath_block(s,m,u,p,TABLE,n,hours/steps,bath,level,+on,7,2,19,steps)
      }
      clock=day*24
      save(day<0?'Active clearance':day<90?'Clearance paused':'Clearance restarted')
      if((j&1)===0)yield
    }
  }else if(id==='rescue'){
    for(let k=1;k<=2016;k++){
      advance(s,u,.25)
      if(s[S_progress]>=.85){model.trigger=k*.25;break}
      if((k&127)===0)yield
    }
    if(!model.trigger||s[S_lost]){
      model.unavailable=true;s.set(base)
      save('Start')
      yield*segment('No accessible late stage',504,504,level)
    }else{
      compare=s.slice();rev=u.slice()
      save('Same tagged state')
      u[C_immune]=1;rev[C_brakePV]=1
      yield*segment('Immune brake first',24,120,level)
      u[C_immune]=0;rev[C_brakePV]=0
      u[C_brakePV]=1;rev[C_immune]=1
      yield*segment('PV support second',24,120,level)
      u[C_brakePV]=0;rev[C_immune]=0;rev[C_abeta]=0
      yield*segment('Early washout',24,120,0)
      yield*segment('Washout to day 14',312,156,0)
      yield*segment('Washout to day 28',336,168,0)
    }

  }else{
    save('Reference')
    if(id==='health'){
      yield*segment('Pre-train',1/3,167,level,0,.002)
      yield*segment('20 Hz induction',1/12,167,level,20,.0005)
      yield*segment('Early response',.5,100,level,0,.005)
      yield*segment('Relaxation',12,240,level)
    }else if(id==='fast'){
      yield*segment('Rapid occupancy',.10,100,level,0,.0005)
      yield*segment('Free bath cleared',.60,300,0,0,.001)
    }else if(id==='wash'){
      yield*segment('Tagged, still intact',24,120,level,0,.01)
      yield*segment('Early washout',24,120,0,0,.025)
      yield*segment('Recovery',312,312,0,0,.025)
    }else if(id==='pair'){
      yield*segment('One shared circuit',1080,540,level)
    }else if(id==='dual'){
      yield*segment('Shared exposure',72,360,level)
    }else{
      yield*segment('High demand',72,180,level)
      yield*segment('Continued exposure',168,210,level)
      yield*segment('Free bath cleared',336,168,0)
    }
  }
  return model
}
function solveNow(cfg){
  const job=simulate(cfg)
  while(true){let q=job.next();if(q.done)return q.value}
}
function selectContact(model,i){
  const n=model.n
  const idx=Math.max(0,Math.min(n-1,i)),o=idx*SN
  let base=model.base.subarray(o,o+SN)
  const m=model.m.subarray(idx*MN,(idx+1)*MN)
  const rows=model.rows.map((r,j)=>{
    let a=r.x.subarray(o,o+SN)
    const b=r.other||(n===2?r.x.subarray((1-idx)*SN,(2-idx)*SN):null)
    return {...r,a,b,j,gain:a[S_viability]/base[S_viability],pre:base[S_viability],
      rec:a[S_syn]/base[S_syn],unbound:1-a[S_occ]}
  })
  return {...model,idx,base,m,rows}
}

