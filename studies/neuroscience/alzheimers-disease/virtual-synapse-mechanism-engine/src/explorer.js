const $=id=>document.getElementById(id)
const textAt=(id,str)=>{if($(id).textContent!==str)$(id).textContent=str}
const percent=v=>(100*v).toFixed(1)+'%',nice=(x,k=2)=>Number(x).toFixed(k)
const preset={
  wash:['Tag and release','Can a warning fade?','Can a tagged spine recover?',24,'Watch the amber lipids','After one day of exposure, the bath clears. A surface warning can linger while transmission recovers. Gain compares this contact with its own starting response.'],
  health:['Healthy LTP','Strengthening a contact','A brief train strengthens the contact',.91667,'Test the response after induction','A five-minute train engages the calcium-sensitive plasticity switch. Gain above 100% indicates a stronger response to the same input.'],
  fast:['C · Fast offset','Direct channel response','C · The fast response',.10,'Read the direct response','The direct component depends only on occupied binding sites. Compare the outward and return paths in the loop. Binding takes time, even when the response to occupancy is immediate.'],
  pause:['A · Delayed return','90-day pause and restart','A · A delayed return',91.5*24,'Compare the same occupancy twice','The bath clears rapidly on restart. Receptor availability and tau can lag behind. The loop compares the response at equal unoccupied fractions. Playback expands the first days after restart.'],
  loss:['B · Structural loss','12 contacts in one circuit','B · When structure is lost',90*24,'Switch among the twelve contacts','At the model’s absorbing boundary, the same connection cannot return. Restart can protect surviving contacts. Each dot marks one contact in the shared circuit.'],
  dual:['Quiet spine, fast circuit','Excitation and inhibition','A quiet synapse in an active circuit',72,'Compare gain with excitatory rate','Weak local transmission can coexist with higher network activity. PV inhibition and extrasynaptic drive also control E. The mean rate alone cannot demonstrate bursts.'],
  energy:['Energy cliff','A tight neck under load','When supply falls behind',72,'Widen the neck and replay','ATP must move through the neck or be made locally. Compare the ATP level at 72 hours with a wider neck. This drop is steep and continuous. The irreversible step belongs to the removal rule.'],
  pair:['Two neighbors','Change only the neck','One branch, two different fates',804,'Two contacts share one circuit','Only the first neck radius changes. The second stays at 75 nm. Follow both removal scores before switching the visible contact.'],
  rescue:['Rescue order','Immune brake ⇄ PV support','Does the order of two actions matter?',49,'The two paths start in exactly the same state','The first path applies the immune brake for 24 hours, then supports PV cells for 24 hours. The other path reverses them. Both then wash for 28 days. Keeping a contact alive and restoring all six electrical tests can take different lengths of time.']
}
const ops={
  coop:['Sharper calcium switch','Steepen the lipid response'],
  transducer:['Curvature sensor','Couple bending to scrambling'],
  valve:['Neck valve','Restrict ATP exchange'],
  proof:['Glial checkpoint','Delay recognition at ATP cost'],
  tether:['Organelle tether','Add local oxidative support'],
  shear:['Nanocolumn shear','Offset release and receptors']
}
const plots=[
 ['vm','Membrane voltage','#73e1d0','mV'],['ca','Spine Ca²⁺','#87baff','µM'],
 ['atp','Local ATP','#70e7c2','mM'],['outer','Outer PS','#ffcd76','%'],
 ['tau','Detached tau','#ff9d87','%'],['psd','PSD integrity','#92d5e6','%'],
 ['ei','E / I rate','#73e1d0','Hz'],['loop','Response loop','#ffcc7b','']
]
let cfg=baseConfig('wash'),full=null,view=null,frame=0,playing=false,showLabels=true,generation=0
let wantReduced=matchMedia('(prefers-reduced-motion: reduce)').matches
let lastTime=0,motion=0,nextProbe=0,frozenProbe=null,lastFrame=-1,dirty=true,timer=0
let otherPath=false,probeEpoch=-1,focus=0,pausedWhileReading=false
const controls=['level','radius','reserve','gaba']
for(let [id,[name,byline]] of Object.entries(preset)){
  const btn=document.createElement('button')
  btn.type='button';btn.className='scenario';btn.dataset.id=id
  btn.innerHTML='<span class="num">'+String($('steps').children.length+1).padStart(2,'0')+'</span><span><b>'+name+'</b><small>'+byline+'</small></span>'
  btn.onclick=()=>loadCase(id);$('steps').append(btn)
}
for(let [key,[name,msg]] of Object.entries(ops)){
  const btn=document.createElement('button');btn.className='option';btn.dataset.key=key
  btn.innerHTML='<b>'+name+'</b><small>'+msg+'</small>'
  btn.onclick=()=>{
    cfg.toggles=cfg.toggles.includes(key)?cfg.toggles.filter(s=>s!==key):[...cfg.toggles,key]
    updateSettings();recalculate()
  }
  $('toggles').append(btn)
}
for(let [id,title,col,units] of plots){
  if(id==='vm'||id==='atp'){
    const sub=document.createElement('div');sub.className='probesplit'
    sub.innerHTML=id==='vm'?'<span>Electrical probe</span><span>0 – 20 ms</span>':'<span>Remodeling</span><span>Experiment time</span>'
    $('plots').append(sub)
  }
  const el=document.createElement('div');el.className='trace '+id
  el.innerHTML='<div class="statline"><span>'+title+'</span><output id="out-'+id+'"></output></div><canvas id="plot-'+id+'" role="img" aria-label="'+title+' '+units+'"></canvas>'+(id==='loop'?'<small id="loopKey">Gain vs. unoccupied sites</small>':'')
  $('plots').append(el);$('out-'+id).style.color=col
}

function graph(id,x,lines,scaleY,idx,alpha=.12){
  const cv=$('plot-'+id),[w,h,c]=sizeCanvas(cv)
  if(w<1||h<1)return
  c.setTransform(cv.width/w,0,0,cv.height/h,0,0);c.clearRect(0,0,w,h)
  const bot=h-(id==='loop'?16:5),top=6
  c.lineWidth=.85;c.strokeStyle='#253240'
  for(let i=0;i<5;i++){
    const a=3+i*(w-6)/4;c.beginPath();c.moveTo(a,top);c.lineTo(a,bot);c.stroke()
  }
  for(let i=0;i<3;i++){
    const b=top+(bot-top)*i/2;c.beginPath();c.moveTo(3,b);c.lineTo(w-3,b);c.stroke()
  }
  const finite=x.filter(Number.isFinite)
  if(!finite.length){
    c.fillStyle='#9dadbf';c.textAlign='center';c.font='11px system-ui';c.fillText('Contact removed',w/2,h/2+4)
    return
  }
  let xlo=Math.min(...finite),xhi=Math.max(...finite)
  if(xhi-xlo<1e-8){xlo-=.005;xhi+=.005}
  const X=value=>3+(w-6)*(value-xlo)/(xhi-xlo),Y=value=>bot-(bot-top)*(value-scaleY[0])/(scaleY[1]-scaleY[0])
  if(id!=='loop'&&Number.isFinite(x[idx])){
    const cursor=X(x[idx]);c.beginPath();c.moveTo(cursor,top-5);c.lineTo(cursor,bot+4)
    c.lineWidth=1;c.strokeStyle='#7192a6';c.stroke()
  }
  for(const [values,color] of lines){
    c.lineCap=c.lineJoin='round'
    for(let k=0;k<2;k++){
      if(k===0&&!alpha)continue
      c.beginPath();let fresh=true
      for(let j=0;j<=(k?idx:values.length-1);j++){
        let a=x[j],b=values[j]
        if(!Number.isFinite(a)||!Number.isFinite(b)){fresh=true;continue}
        if(fresh){c.moveTo(X(a),Y(b));fresh=false}
        else c.lineTo(X(a),Y(b))
      }
      c.lineWidth=k?1.9:1.55;c.globalAlpha=k?1:alpha
      c.strokeStyle=color;c.stroke();c.globalAlpha=1
    }
    if(Number.isFinite(values[idx])&&Number.isFinite(x[idx])){
      c.beginPath();c.arc(X(x[idx]),Y(values[idx]),3,0,Math.PI*2);c.fillStyle=color;c.fill()
    }
  }
  if(id==='loop'){
    c.font='10px ui-monospace, monospace';c.fillStyle='#b9ccdc'
    c.textAlign='left';c.fillText(nice(xlo*100,1)+'%',6,h-2)
    c.textAlign='right';c.fillText(nice(xhi*100,1)+'%',w-6,h-2)
  }
}
function axes(arr,lo,hi){
  let a=lo,b=hi
  for(const x of arr)if(Number.isFinite(x)){a=Math.min(a,x);b=Math.max(b,x)}
  if(b-a<.0005){a-=.002;b+=.002}
  return [a,b]
}
function buildPlots(q){
  const rows=q.rows,curves={},time=rows.map(r=>r.clock),E=rows.map(r=>r.a[S_eRate]),I=rows.map(r=>r.a[S_iRate])
  const pick=fn=>rows.map(r=>r.a[S_lost]?null:fn(r))
  const v=row=>row.a[S_direct],direct=q.cfg.id==='fast'
  let response=pick(direct?v:r=>r.gain)
  curves.atp=[time,[[pick(r=>r.a[S_atp]),plots[2][2]]],[0,Math.max(2.15,...pick(r=>r.a[S_atp]))]]
  curves.outer=[time,[[pick(r=>r.a[S_outer]),plots[3][2]]],[0,Math.max(.35,...pick(r=>r.a[S_outer]))]]
  curves.tau=[time,[[pick(r=>r.a[S_tauP]+r.a[S_tauD]),plots[4][2]]],[0,1]]
  curves.psd=[time,[[pick(r=>r.a[S_psd]),plots[5][2]]],[0,1]]
  curves.ei=[time,[[E,plots[6][2]],[I,ink.violet]],[0,Math.max(5,...E,...I)*1.06]]
  const limits=axes(response,1,1)
  curves.loop=[pick(r=>r.unbound),[[response,plots[7][2]]],[limits[0]-.02,limits[1]+.04]]
  return curves
}
function showPlots(q,idx){
  let r=q.rows[idx],lost=r.a[S_lost],s=r.a
  for(let k in q.charts)graph(k,...q.charts[k],idx,k==='loop'?0:.20)
  textAt('out-atp',lost?'—':nice(s[S_atp])+' mM')
  textAt('out-outer',lost?'—':percent(s[S_outer]))
  textAt('out-tau',lost?'—':percent(s[S_tauD]+s[S_tauP]))
  textAt('out-psd',lost?'—':percent(s[S_psd]))
  $('out-ei').innerHTML=nice(s[S_eRate],1)+' <span style="color:#c0aaff">/ '+nice(s[S_iRate],1)+' Hz</span>'
  const direct=q.cfg.id==='fast'
  textAt('out-loop',lost?'—':percent(direct?s[S_direct]:r.gain))
  textAt('loopKey',(direct?'Direct factor':'Gain')+' vs. unoccupied sites')
}
function electricalPlots(w,j){
  let x=w?w.v.map((_,i)=>i):[]
  const m=w?w.v:[],ca=w?w.c:[]
  graph('vm',x,[[m,plots[0][2]]],axes(m,-80,44),j,.36)
  graph('ca',x,[[ca,plots[1][2]]],axes(ca,0,.38),j,.36)
  textAt('out-vm',w?nice(m[j],1)+' mV':'—')
  textAt('out-ca',w?nice(ca[j],3)+' µM':'—')
}

function timeLabel(q,row){
  if(q.pausing)return 'Day '+nice(row.clock/24,Number.isInteger(row.clock/24)?0:Math.abs(row.clock/24-90)<.2?4:2)
  if(q.cfg.id==='fast')return nice(row.clock*60,1)+' min'
  if(row.clock>=240&&q.cfg.id!=='rescue')return nice(row.clock/24,1)+' d'
  return nice(row.clock,q.cfg.id==='health'?2:1)+' h'
}
function mainReadouts(q,row){
  let s=row.a,removed=!!s[S_lost],id=q.cfg.id
  textAt('clock',timeLabel(q,row))
  textAt('segment',id==='rescue'&&otherPath?({'Immune brake first':'PV support first','PV support second':'Immune brake second'}[row.label]||row.label):row.label)
  textAt('vLoad',nice(row.ab,row.ab<10?2:0)+' nM')
  textAt('vGain',percent(row.gain))
  textAt('vE',nice(s[S_eRate],1)+' Hz')
  textAt('m4',q.n>2?'Surviving':'Removal')
  $('testDrive').hidden=id!=='dual'
  $('testReturn').hidden=id!=='pause'
  textAt('vProgress',q.n>2?row.alive+' / '+q.n:removed?'Lost':percent(s[S_progress]))
  $('time').value=row.j
  $('time').setAttribute('aria-valuetext',timeLabel(q,row))
  function status(x){
    if(x[S_lost])return 'lost'
    return percent(x[S_progress])+' removal'
  }
  let comp=''
  if(id==='rescue'){
    if(q.unavailable)comp='This exposure never reached an accessible late state during 21 days.'
    else{
      const primary=otherPath?row.b:s,reverse=otherPath?s:row.b
      const clockTarget=nice(q.trigger,2)+' h'
      comp='Trigger at '+clockTarget+' · Removal progress'
      $('fb').value=primary[S_progress];$('rb').value=reverse[S_progress]
      textAt('fo',primary[S_lost]?'Lost':percent(primary[S_progress]))
      textAt('ro',reverse[S_lost]?'Lost':percent(reverse[S_progress]))
      const lock=q.cfg.level===50&&q.cfg.gaba===1&&q.cfg.reserve===1&&q.cfg.radius===50&&!q.cfg.toggles.length&&!q.cfg.baseline&&!q.cfg.scaffold&&!q.cfg.mobility
      textAt('forkNote',lock?'Stored six-test follow-up for immune first. Largest deviation at day 14 was '+percent(VECTORS.reversal[0])+', falling to '+percent(VECTORS.reversal[1])+' at day 28.':'Custom run. The two bars track structural fate. Use the paired pulse to test surviving contacts.')
    }
  }else if(id==='pair'){
    comp=nice(q.m[M_radius]*1000,0)+' nm · '+status(s)+'<i>Neighbor · '+status(row.b)+'</i>'
  }else if(q.pausing){
    comp='Agent activity '+percent(row.agent)+'<span>Intact contacts '+row.alive+' / '+q.n+'</span>'
    if(id==='pause'&&row.b){
      const fmt=x=>(x>0?'+':'')+(100*x).toFixed(2)+' pp'
      const effect=row.gain-row.b[S_viability]/row.pre
      comp+='<span>Gain vs continued pause '+fmt(effect)+'</span>'
      if(Number.isFinite(q.reference))comp+='<span>vs early pause '+fmt(row.gain-q.reference)+'</span>'
    }
  }else if(id==='energy'&&!removed){
    comp='Pump '+percent(s[S_pump]/q.base[S_pump])+'<span>Inward lipid transport '+percent(s[S_flipDrive]/q.base[S_flipDrive])+'</span>'
  }else if(id==='dual'){
    comp='E rate '+nice(s[S_eRate]/q.base[S_eRate])+'× start<span>PV support '+percent(s[S_pvSupport])+'</span>'
  }else if(!removed&&id==='wash'){
    comp='Complement tag '+percent(s[S_comp])+'<span>Outer PS '+percent(s[S_outer])+'</span>'
  }else if(id==='fast'&&!removed)comp='Direct factor '+percent(s[S_direct])+'<span>Synaptic receptors '+percent(row.rec)+'</span>'
  if(removed&&id!=='rescue'&&id!=='pair')comp+='<i>Removed at '+nice(s[S_death]-(q.pausing?28*24:0),1)+' h</i>'
  $('comparison').innerHTML=comp
}
function updateSettings(){
  for(let k of controls)$(k).value=cfg[k]
  for(let btn of $('steps').children)btn.setAttribute('aria-pressed',String(btn.dataset.id===cfg.id))
  for(let btn of $('toggles').children)btn.setAttribute('aria-pressed',String(cfg.toggles.includes(btn.dataset.key)))
  $('regime').value=cfg.scaffold?'structure':cfg.baseline?'initial':cfg.mobility?'mobility':'locked'
  textAt('neckLabel',cfg.id==='loss'?'Neck scale':cfg.id==='pair'?'Neck 1 radius':'Neck radius')
  textAt('oRadius',cfg.id==='loss'?nice(cfg.radius/50)+'×':cfg.radius+' nm')
  textAt('oLevel',cfg.level+' nM')
  textAt('oReserve',nice(cfg.reserve)+'×');textAt('oGaba',nice(cfg.gaba)+'×')
}
function playingNow(v){
  playing=v
  $('play').setAttribute('aria-label',v?'Pause simulation':'Play simulation')
  $('play').innerHTML='<svg viewBox="0 0 24 24" aria-hidden="true"><path d="'+(v?'M6 4h4v16H6zM14 4h4v16h-4z':'M7 3v18l15-9z')+'"/></svg>'
  dirty=true
}
function displayFocus(i=0){
  focus=i;view=selectContact(full,focus)
  if(view.cfg.id==='pause'){
    const vals=[17.5,25.5].map(day=>view.rows.find(r=>Math.abs(r.clock-day*24)<1e-6).gain)
    view.reference=(vals[0]+vals[1])/2
  }
  const fork=view.cfg.id==='rescue'&&!view.unavailable
  $('fork').hidden=!fork
  if(otherPath&&fork){
    view.rows=view.rows.map(r=>({...r,a:r.b,b:r.a,gain:r.b[S_viability]/r.pre,unbound:1-r.b[S_occ]}))
  }
  $('mainArm').setAttribute('aria-pressed',String(!otherPath))
  $('otherArm').setAttribute('aria-pressed',String(otherPath))
  view.charts=buildPlots(view)
  $('focus').hidden=full.n===1
  $('focus').innerHTML=Array.from({length:full.n},(_,i)=>'<option value="'+i+'">Spine '+(i+1)+'</option>').join('')
  $('focus').value=focus;lastFrame=-1;probeEpoch=-1;dirty=true
}
function seekTime(value){
  if(!view)return
  frame=Math.max(0,Math.min(view.rows.length-1,value));playingNow(false)
  dirty=true;nextProbe=0
}
function jump(){
  if(!view)return
  const target=preset[view.cfg.id][3]
  let i=view.rows.findIndex(q=>q.clock>=target-1.e-5)
  seekTime(i<0?view.rows.length-1:i)
}
function recalculate(reset=false){
  clearTimeout(timer)
  const ticket=++generation
  let reuse=!reset&&view&&view.cfg.id===cfg.id
  const fraction=reuse?frame/(view.rows.length-1):0,go=reuse?playing:!wantReduced
  const run=simulate({...cfg,toggles:[...cfg.toggles]})
  $('loading').hidden=false
  function work(){
    if(ticket!==generation)return
    let start=performance.now(),q
    try{
      do{q=run.next()}while(!q.done&&performance.now()-start<13)
    }catch(error){textAt('loading','Could not solve this combination. Try Reset.');throw error}
    if(!q.done){requestAnimationFrame(work);return}
    full=q.value;displayFocus(reuse?Math.min(focus,full.n-1):0)
    frame=fraction*(view.rows.length-1)
    if(!reuse&&wantReduced)frame=Math.round(.28*(view.rows.length-1))
    $('time').max=view.rows.length-1
    textAt('start',timeLabel(view,view.rows[0]))
    textAt('end',timeLabel(view,view.rows.at(-1)))
    textAt('units',['wash','rescue','health','fast','pause','energy'].includes(cfg.id)?'Event-expanded':'Elapsed time')
    textAt('sceneTitle',preset[cfg.id][2])
    textAt('sliceId','EXP '+String(Object.keys(preset).indexOf(cfg.id)+1).padStart(2,'0'))
    textAt('prompt',preset[cfg.id][4]);textAt('note',preset[cfg.id][5]+(cfg.id==='energy'?' The energy trace uses an averaged demand law. The selected model misses the pump and flippase cutoffs when individual spikes are resolved.':'')+(cfg.id==='pause'?' After restart compare gain against continuing the pause and against its earlier average. pp means percentage points.':'')+(cfg.mobility?' The mobility test lowers effective ATP diffusion to '+VECTORS.mobility+' µm²/s.':'')+(cfg.scaffold?' The scaffold variant changes the stress response and relaxation rates across every experiment.':''))
    textAt('tierTag',cfg.toggles.length?'Tier 2 · '+cfg.toggles.length+' optional':'Model · Tier 2')
    $('loading').hidden=true
    nextProbe=0;lastTime=performance.now();playingNow(go)
  }
  requestAnimationFrame(work)
}

function loadCase(id){
  otherPath=false;const old=cfg
  cfg=baseConfig(id);cfg.baseline=old.baseline;cfg.scaffold=old.scaffold;cfg.mobility=old.mobility
  updateSettings();recalculate(true)
}
function anim(time){
  requestAnimationFrame(anim)
  if(!view||!$('loading').hidden)return
  const elapsed=Math.max(0,Math.min(.10,(time-lastTime)*.001))
  if(elapsed<1/38&&!dirty)return
  lastTime=time
  if(!dirty&&!playing&&wantReduced)return
  if(!wantReduced||playing)motion+=elapsed
  if(playing){
    frame+=elapsed*Number($('speed').value)*(view.rows.length-1)/27
    if(frame>=view.rows.length-1){frame=view.rows.length-1;playingNow(false)}
  }
  const i=Math.round(frame),r=view.rows[i],isLost=!!r.a[S_lost]
  if(isLost){frozenProbe=null;probeEpoch=-1}
  else if(!frozenProbe||dirty||(probeEpoch!==i&&(time>=nextProbe||!playing))){
    frozenProbe=electricalProbe(r.a,view.m,view.p,$('probe').value==='paired')
    nextProbe=time+110;probeEpoch=i
  }
  if(lastFrame!==i||dirty){
    showPlots(view,i);mainReadouts(view,r)
    lastFrame=i;dirty=false
  }
  const j=wantReduced&&!playing?100:Math.floor(frac(motion/3.6)*401)
  electricalPlots(frozenProbe,j)
  scopeScene($('scene'),view,r,frozenProbe,motion,j,showLabels)
}
for(const k of controls){
  $(k).oninput=()=>{
    cfg[k]=Number($(k).value);updateSettings();clearTimeout(timer)
    timer=setTimeout(()=>recalculate(),85)
  }
}
$('mainArm').onclick=()=>{otherPath=false;displayFocus(0)}
$('otherArm').onclick=()=>{otherPath=true;displayFocus(0)}
$('again').onclick=()=>{seekTime(0);playingNow(true)}
$('play').onclick=()=>{
  if(!view)return
  if(frame>=view.rows.length-1)frame=0
  playingNow(!playing)
}
$('focus').onchange=()=>displayFocus(+$('focus').value)
$('time').oninput=()=>seekTime(Number($('time').value))
$('jump').onclick=jump
$('reset').onclick=()=>{cfg.baseline=false;cfg.scaffold=false;cfg.mobility=false;loadCase(cfg.id)}
$('regime').onchange=()=>{cfg.baseline=$('regime').value==='initial';cfg.scaffold=$('regime').value==='structure';cfg.mobility=$('regime').value==='mobility';recalculate()}
$('labels').onclick=()=>{showLabels=!showLabels;$('labels').setAttribute('aria-pressed',String(showLabels));dirty=true}
$('probe').onchange=()=>{dirty=true;nextProbe=0}
$('openGuide').onclick=()=>{pausedWhileReading=playing;playingNow(false);$('guide').showModal()}
$('guide').onclose=()=>playingNow(pausedWhileReading)
window.addEventListener('keydown',e=>{
  if(e.code==='Space'&&document.activeElement===document.body&&!$('guide').open){e.preventDefault();$('play').click()}
})
window.addEventListener('resize',()=>{dirty=true})
window.addEventListener('pageshow',()=>{dirty=true})
// The audit uses the numerical entry points, never a table of canned traces.
window.sliceLab={baseConfig,solveNow,selectContact,electricalProbe,current:()=>view,index:()=>Math.round(frame)}
updateSettings()
recalculate(true)
requestAnimationFrame(anim)
