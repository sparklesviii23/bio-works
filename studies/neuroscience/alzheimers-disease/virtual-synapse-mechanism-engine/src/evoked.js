// Matched currents in the selected contact. One release in each trial.
// Only the two indicated fast PV factors may be replaced during the probe.
const evokedPrep=[0,50].map(level=>{
  const p=copyVec([...VECTORS.p,.78,1,.66,1,1,1,1]),m=copyVec(VECTORS.m)
  const s=copyVec(VECTORS.s),u=copyVec(VECTORS.u)
  advance_slice(s,m,u,p,TABLE,1,.1,2400)
  s[S_time]=0;u[C_abeta]=level
  advance_slice(s,m,u,p,TABLE,1,.05,1440)
  return {s,p,m}
})
function evokedInputs(e,pv,clamp='none'){
  const support=evokedPrep[0].s[S_pvSupport]
  function spikeTimes(v){
    const t=[]
    for(let i=1;i<v.length;i++){
      if(v[i-1]<0&&v[i]>=0)t.push(.05*(i-1-v[i-1]/(v[i]-v[i-1])))
    }
    return t
  }
  return evokedPrep.map(({s,m,p},j)=>{
    const sodium=j>0&&['both','sodium'].includes(clamp)?support:s[S_pvSupport]
    const gaba=j>0&&['both','gaba'].includes(clamp)?support:s[S_pvSupport]
    const w=electricalProbe(s,m,p,true,.0025,{e,pv,sodium,gaba})
    return {e:spikeTimes(w.dend),pv:spikeTimes(w.pv),volt:w.dend,inh:w.pv}
  })
}
function drawEvoked(){
  const e=+$('driveE').value,pv=+$('drivePV').value,clamp=$('fixPV').value
  textAt('driveEval',String(e))
  textAt('drivePVval',String(pv))
  const q=evokedInputs(e,pv,clamp)
  let svg='<rect x="21" y="12" width="609" height="197" fill="#192b3a"/><text x="325" y="26" text-anchor="middle" fill="#a2bccf" font-size="12">Excitatory current window</text>'
  for(let i=0;i<=100;i+=20){
    const x=i*7
    svg+='<path d="M'+x+' 12V209" stroke="#304050" stroke-width="1"/><text x="'+x+'" y="226" fill="#a4bdcd" font-size="13" text-anchor="middle">'+i+'</text>'
  }
  for(const [j,key,sig] of [[0,'e','volt'],[1,'e','volt'],[0,'pv','inh'],[1,'pv','inh']]){
    const id=key+j
    textAt('n_'+id,String(q[j][key].length))
    const y=key==='e'?33+44*j:122+44*j
    let path=''
    for(let a=0;a<q[j][sig].length;a++){
      path+=(a?'L':'M')+(a*.35).toFixed(2)+' '+(y+32-(q[j][sig][a]+75)*.235).toFixed(2)
    }
    svg+='<path d="'+path+'" stroke="'+(j?'#ffaf92':'#78dfcf')+'" stroke-width="1.45" fill="none" stroke-linejoin="round"/>'
  }
  $('driveGraph').innerHTML=svg
  const delta=q[1].e.length-q[0].e.length
  textAt('driveStatus',delta===0?'Same number of excitatory spikes.':Math.abs(delta)+(delta>0?' extra':' fewer')+' excitatory spike'+(Math.abs(delta)===1?'':'s')+' after exposure.')
}
let firingTimer
function updateFiring(){
  textAt('driveEval',$('driveE').value)
  textAt('drivePVval',$('drivePV').value)
  clearTimeout(firingTimer)
  firingTimer=setTimeout(drawEvoked,90)
}
$('driveE').oninput=$('drivePV').oninput=$('fixPV').onchange=updateFiring
$('driveReset').onclick=()=>{
  $('driveE').value=7;$('drivePV').value=16;$('fixPV').value='none'
  clearTimeout(firingTimer);drawEvoked()
}
$('evoked').ontoggle=()=>{if($('evoked').open){playingNow(false);drawEvoked()}}
$('testDrive').onclick=()=>{
  $('evoked').open=true
  $('evoked').scrollIntoView({block:'center'})
}
sliceLab.evokedInputs=evokedInputs
