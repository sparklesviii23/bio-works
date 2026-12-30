// Two fixed counterexamples. All seven measurements come from live dynamics.
const contrastNames=['Bound tau','Scaffold','Synaptic AMPA','Gain','Outer PS','Tag','Tau − scaffold']
const twinSeeds=VECTORS.twins.map(a=>{
  const p=copyVec(a),m=copyVec(VECTORS.m),ref=copyVec(VECTORS.s)
  advance_slice(ref,m,copyVec(VECTORS.u),p,TABLE,1,.1,2400)
  ref[S_time]=0
  return {p,m,ref}
})
function compareInputs(level,hours,timed){
  return twinSeeds.map(({p,m,ref})=>{
    const start=ref.slice(),end=ref.slice(),u=copyVec(VECTORS.u),dt=.025,ticks=Math.round(hours/dt)
    if(timed)advance_slice(start,m,u,p,TABLE,1,dt,ticks)
    u[C_abeta]=level
    advance_slice(end,m,u,p,TABLE,1,dt,ticks)
    if(end[S_lost])return {lost:true,when:end[S_death]}
    const v=[S_tauBound,S_psd,S_syn,S_viability].map(k=>end[k]/start[k])
    v.push(end[S_outer],end[S_comp],v[0]-v[1])
    return {lost:false,values:v}
  })
}
function makeComparison(){
  const table=$('cutTable')
  table.innerHTML='<span>Readout</span><span></span><b class="leftVal">Tau</b><b class="rightVal">Scaffold</b>'
  for(let i=0;i<contrastNames.length;i++){
    table.insertAdjacentHTML('beforeend','<span>'+contrastNames[i]+'</span><div class="rail"><i class="leftVal" id="aBar'+i+'"></i><i class="rightVal" id="bBar'+i+'"></i></div><output class="leftVal" id="aVal'+i+'"></output><output class="rightVal" id="bVal'+i+'"></output>')
  }
  let refresh=()=>{
    const level=+$('testLoad').value,h=+$('testHours').value,match=$('timed').checked
    textAt('trialLevel',level+' nM');textAt('trialHours',h+' h')
    for(let b of $('trialButtons').children)b.setAttribute('aria-pressed',String(level===+b.dataset.load&&h===+b.dataset.hours))
    const result=compareInputs(level,h,match)
    const bound=Math.max(1,...result.flatMap(x=>x.lost?[0]:x.values.map(Math.abs)))
    result.forEach(({lost,values},i)=>{
      const symbol='ab'[i]
      contrastNames.forEach((name,j)=>{
        textAt(symbol+'Val'+j,lost?'Lost':nice(values[j],4))
        $(symbol+'Bar'+j).style.width=(lost?0:100*Math.abs(values[j])/bound)+'%'
      })
    })
    let msg
    if(result.some(z=>z.lost)){
      msg=result.map((q,i)=>['Tau','Scaffold'][i]+(q.lost?' case lost at '+nice(q.when,1)+' h.':' case retained.')).join(' ')
    }else{
      const gaps=result[0].values.map((a,i)=>Math.abs(a-result[1].values[i]))
      const max=Math.max(...gaps),name=contrastNames[gaps.indexOf(max)]
      msg=max<1e-8?'All seven readings agree to numerical precision at this setting.':name+' differs most. The gap is '+nice(max,5)+' on this scale.'
      msg+=' '+(max<=.01?'At ±0.005 per reading, one panel could fit both.':'At ±0.005 per reading, this pair can be distinguished.')
    }
    textAt('separation',msg)
  }
  $('testHours').oninput=$('testLoad').oninput=$('timed').onchange=refresh
  for(let b of $('trialButtons').children)b.onclick=()=>{
    $('testLoad').value=b.dataset.load;$('testHours').value=b.dataset.hours
    $('timed').checked=+b.dataset.hours!==24;refresh()
  }
  refresh()
}
sliceLab.compareInputs=compareInputs
makeComparison()
