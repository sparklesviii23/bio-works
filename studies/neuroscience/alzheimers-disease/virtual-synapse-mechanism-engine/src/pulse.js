// Optional two-pool kinetics on a single contact. Final slots store occupancy.
function pulseOccupancy(p,c,dt){
  const k=PN+7
  for(let j=0;j<2;j++){
    const kd=p[k+j],rate=p[k+j+2]
    p[k+6+j]=approach(p[k+6+j],hill(c,kd),dt*rate*(1+c/kd))
  }
  return p[k+4]*p[k+6]+p[k+5]*p[k+7]
}
const pulseState={small:false,timer:null,latest:null}
function runPulseExperiment(model,order,small,washMin){
  const p=copyVec([...VECTORS.p,.78,1,.66,1,1,1,1,...VECTORS.optical[model],0,0])
  const m=copyVec(VECTORS.m),u=copyVec(VECTORS.u),s=copyVec(VECTORS.s)
  const n=small?8:64,on=small?120:30,gap=small?300:120
  function go(seconds,load=0,limit=.00025){
    if(seconds<=0)return
    const t=seconds/3600,ticks=Math.ceil(t/limit-1e-10)
    u[C_abeta]=load
    advance_slice(s,m,u,p,TABLE,1,t/ticks,ticks)
  }
  go(240*3600,0,.1)
  s[S_time]=0
  const base=s.slice(),q0=electricalProbe(base,m,p,false,.00125).ampa3
  const arms=[]
  for(let k=0;k<2;k++){
    const spaced=k===0?order!=='reverse':order!=='compact'
    if(k)go(24*3600-washMin*60)
    for(let i=0;i<n;i++){
      if(i&&spaced)go(gap,0,.000125)
      go(on,200,.000125)
    }
    go(washMin*60)
    if(s[S_lost])throw Error('Missing contact under pulse challenge')
    arms.push({o:s[S_occ],g:s[S_viability]/base[S_viability],r:s[S_syn]/base[S_syn],
        q:electricalProbe(s,m,p,false,.00125).ampa3/q0,spaced})
  }
  return {arms,n,on,gap,washMin,model,order}
}

function plotPulse(q,error){
  const svg=$('pulsePlot')
  const compact=svg.clientWidth<480,w=compact?340:670,h=238
  svg.setAttribute('viewBox','0 0 '+w+' '+h)
  const left=compact?47:66,right=w-12,track=right-left
  let body=''
  const text=(x,y,msg,c='#aec6d6',anchor='start')=>{body+='<text x="'+x+'" y="'+y+'" font-size="'+(compact?12:13)+'" text-anchor="'+anchor+'" fill="'+c+'">'+msg+'</text>'}
  const rect=(x,y,w,h,c,r=0)=>{body+='<rect x="'+x+'" y="'+y+'" width="'+Math.max(0,w)+'" height="'+h+'" rx="'+r+'" fill="'+c+'"/>'}
  const {n,on,gap,arms}=q
  const scale=track/(n*on+(n-1)*gap)
  text(2,20,compact?'Same total input':'Time in the bath · last pulse aligned')
  text(right,20,n*on/60+' min each','#d4e4ed','end')
  text(2,131,'Gain relative to baseline')
  text(right,131,'100%','#a7c2d3','end')
  arms.forEach((v,i)=>{
    const c=i?'#73e1d0':'#ffab87'
    const y=34+i*29,t=148+i*29
    for(const k of [y,t])text(1,k+13,i?'Later':'First',c)
    rect(left,y,track,16,'#203349',3)
    if(v.spaced){
      for(let j=0;j<n;j++)rect(right-(j*(on+gap)+on)*scale,y,Math.max(1,on*scale),16,c)
    }else rect(right-on*n*scale,y,on*n*scale,16,c,2)
    rect(left,t,track,16,'#203349',3)
    rect(left,t,Math.min(1,v.g)*track,16,c,3)
    const lo=left+Math.max(0,v.g-error)*track,hi=left+Math.min(1,v.g+error)*track
    rect(lo,t+7,hi-lo,2,'#f1f6fc')
    for(let a of [lo,hi])rect(a-1,t+2,2,12,'#f1f6fc')
  })
  text(right,99,on+' s on · '+gap+' s gaps when spaced','#a7c2d3','end')
  text(2,222,'White whiskers show the allowed gain error.')
  svg.innerHTML=body
}
function showPulse(){
  const q=pulseState.latest,[a,b]=q.arms,e=+$('pulseError').value/100
  const pp=x=>(x>.00005?'+':'')+(Math.abs(x)<.00005?'0.00':nice(100*x,2))+' pp'
  const delta=b.g-a.g
  textAt('pulseChange',pp(delta))
  textAt('peDisplay','±'+nice(100*e,2)+' pp')
  textAt('pwDisplay',nice(q.washMin,1)+' min')
  for(let k of ['o','r','g','q']){
    textAt('p'+k+'A',nice(100*a[k],2)+'%')
    textAt('p'+k+'B',nice(100*b[k],2)+'%')
    textAt('p'+k+'D',pp(b[k]-a[k]))
  }
  textAt('pulseNotes',{
    reference:'The original equation assumes rapid release. It misses the observed optical washout.',
    off_only:'Match the reported 15-minute washout, keeping the original binding affinity.',
    single:'Fit the rise and washout with one binding pool. Compare this with Very tight sites.',
    within:'Two pools in the search range match the same rise and washout as the one-pool fit.',
    outside:'The same optical summaries fit a very slow pool outside the original affinity range. This is a counterexample.',
    adjusted:'One pool after an illustrative correction for signal lost during imaging.'
  }[q.model])
  const z=q.order!=='compact'?'This is a control. Choose Spaced, then continuous to run the ordering test.':
    delta>2*e?'The later signal is stronger beyond the allowed error. Under the assumptions below, suppressive binding plus permanent loss cannot explain this rise, however slowly sites release amyloid.':
    'The later response does not clear both error margins. This trial leaves the binding explanation open.'
  textAt('pulseVerdict',z)
  textAt('pulseSwap','If we put only the earlier AMPA receptor distribution into the later state, the gain change becomes '+pp(b.g*a.r/b.r-a.g)+'. One percentage point (pp) is 1% of the reference scale.')
  plotPulse(q,e)
}
function requestPulse(){
  clearTimeout(pulseState.timer)
  for(const s of ['Small','Large'])$('pulse'+s).setAttribute('aria-pressed',String((s==='Small')===pulseState.small))
  textAt('pulseChange','Solving…')
  textAt('pulseVerdict','Recalculating the full sequence…')
  pulseState.timer=setTimeout(()=>{
    pulseState.latest=runPulseExperiment($('pulseModel').value,$('pulseOrder').value,pulseState.small,+$('pulseWash').value)
    showPulse()
  },45)
}
$('pulseTest').ontoggle=()=>{if($('pulseTest').open){playingNow(false);requestPulse()}}
$('pulseOrder').onchange=$('pulseModel').onchange=$('pulseWash').oninput=requestPulse
$('pulseError').oninput=()=>{if(pulseState.latest)showPulse()}
$('pulseSmall').onclick=()=>{pulseState.small=true;requestPulse()}
$('pulseLarge').onclick=()=>{pulseState.small=false;requestPulse()}
$('pulseReset').onclick=()=>{
  pulseState.small=false
  $('pulseOrder').value='compact';$('pulseModel').value='reference';$('pulseWash').value=3;$('pulseError').value=1
  requestPulse()
}
window.addEventListener('resize',()=>{if(pulseState.latest&&$('pulseTest').open)plotPulse(pulseState.latest,+$('pulseError').value/100)})
sliceLab.pulses=runPulseExperiment
