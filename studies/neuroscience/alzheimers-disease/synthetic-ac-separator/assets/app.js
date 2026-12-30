const state={h:14,n:256,r:.15,f:1,attack:"reference",shape:"ramp",id:0};
const options=rows=>rows.map(([k,v])=>'<option value="'+k+'">'+v+'</option>').join("");
const toSlide=(v,l,u)=>Math.round(1000*Math.log(v/l)/Math.log(u/l));
const fromSlide=(v,l,u)=>l*Math.pow(u/l,v/1000);
const names=["A","B","C"];
let anim=0;
function refresh(){
  const opts=Array.from($("freq").options).sort((a,b)=>D.entries[+a.value].days.length-D.entries[+b.value].days.length);
  const c=$("cadence"); c.max=String(opts.length-1); c.value=String(opts.findIndex(o=>+o.value===state.id));
  $("cadenceWrap").hidden=opts.length<2;
  $("cadMin").textContent=D.entries[+opts[0].value].days.length+" visits";
  $("cadMax").textContent=D.entries[+opts.at(-1).value].days.length+" visits";
  c.setAttribute("aria-valuetext",opts[+c.value].text);
  document.querySelectorAll("#sizes button").forEach(k=>k.classList.toggle("selected",+k.textContent===state.n));
  const cfg=D.entries[state.id], attack=D.attacks.find(a=>a.key===state.attack);
  const a=predict(state.id,state.attack,state.h,state.n,state.f,state.r);
  $("ac").textContent=pct(a.ac);
  $("abc").textContent=pct(a.abc);
  $("weak").textContent=pct(a.weak);
  $("size").textContent=state.n.toLocaleString("en-US")+(state.n===1?" person · ":" people · ")+cfg.days.length+" visits";
  $("acAuc").textContent="AUROC "+fmt(a.auc,3);
  $("abcAuc").textContent="Mean AUROC "+fmt(a.auc3,3);
  $("weakName").textContent= Math.max(...a.recall)-a.weak<.0005?"Similar recall":"Recall for "+names[a.recall.indexOf(a.weak)];
  $("hd").value=state.h;$("nd").value=state.n;
  $("h").value=toSlide(state.h,3,365);$("n").value=toSlide(state.n,1,100000);
  $("h").setAttribute("aria-valuetext",state.h+" days");$("n").setAttribute("aria-valuetext",state.n+" people");
  $("floorText").textContent=fmt(state.r*100,0)+"%";
  $("noiseText").textContent=fmt(state.f,2)+"×";
  $("units").textContent="SD "+fmt(a.sigma,3)+" · "+cfg.unit;
  $("attackNote").textContent=attack.explanation;
  document.querySelectorAll("#speeds button").forEach(k=>k.classList.toggle("selected",+k.dataset.speed===state.h));
  document.querySelectorAll("#shapes button").forEach(k=>k.classList.toggle("selected",k.dataset.shape===state.shape));
  const truth=$("truth");
  const nominal=state.attack==="reference"&&state.r===.15&&state.f===1;
  const exact=cfg.primary&&nominal&&state.n===256&&D.speeds.includes(state.h);
  let txt="";
  if(state.attack==="alias"||state.attack==="input_only"){
    txt="<b>The rapid reading loses its identifying signal.</b> "+(state.attack==="alias"?"A and C have identical rapid readings.":"All three rapid readings are identical.")+" In the paired chart only digital cognition can still separate those cases.";
  }else if(state.r===1){
    txt="<b>All perturbation signals vanish.</b> With the residual at 100%, equal-prior accuracy is 50% for two choices and 33⅓% for three. A fixed rule may repeatedly guess the same class.";
  }else if(nominal&&state.id===0&&D.confirmed[state.n]?.[state.h]){
    const row=D.confirmed[state.n][state.h];
    txt="<b>Speed hidden · fresh confirmation</b>   "+pct(row.abc)+" average accuracy. With an inconclusive option, the weakest class was correctly identified "+pct(row.worst)+" of the time. Lower bound "+pct(row.lower)+" within this check.";
  }else if(exact){
    const row=D.validation[cfg.design][state.h];
    txt="<b>With speed hidden</b> · "+pct(row.abc)+" three-way accuracy and "+pct(row.low)+" worst recall "+(cfg.design==="D4"?"in 1,920 fresh groups per mechanism.":"in 5,000 resampled groups per mechanism.");
    if(cfg.design==="D1")txt+=" The archived 51.4% result used a separate 32-point comparison.";
  }else if(cfg.design==="D1"){
    txt="<b>The coarse chart is a separate simulation.</b> The historical summary benchmark scored 51.4% at 14 days. The forced match below gives exactly chance. The live chart estimates noise around unforced repeated exposure.";
  }else if(state.h>90||state.h<3.5){
    txt="<b>Beyond the five training speeds.</b> The live rule is told the speed. A speed-blind model trained at 3.5–90 days had only "+pct(D.far)+" three-way accuracy at one year in the independent check.";
  }else{
    txt="<b>Model estimate.</b> At the reference settings with speed hidden, the selected 12-visit paired chart reached 96.7–99.8% in independent simulated groups of 256. The rapid measurement is hypothetical.";
  }
  if(nominal&&state.id===0&&D.compact[state.n]?.[state.h]){
    const row=D.compact[state.n][state.h];
    if(state.n===128)txt="";
    txt+=(txt?"<br>":"")+"<b>Separate test with speed hidden</b> · "+(state.n===128?"Three comparisons from 11 rapid readings":"One comparison from four rapid readings")+" reached "+pct(row.abc)+" three-way accuracy in "+row.groups.toLocaleString("en-US")+" fresh groups per mechanism. The live score above uses both channels and knows the speed.";
  }
  truth.innerHTML=txt;
  truth.classList.toggle("warn",state.attack!=="reference"||state.r===1);
  $("methods").innerHTML="<p>This chart uses moment estimates from "+(cfg.group<4?"12,000":"2,048")+" simulated people at 15 speeds. Between grid values it interpolates the projected means and covariances on a log time scale. It integrates bivariate normal probabilities in the browser. At six-month visits the noise slider uses a fixed approximation to half-point rounding. The reference rule removes one linear trend per channel. Attacks change the test population only.</p><p>Accuracy weights the mechanisms equally. The weakest class is the lowest fraction correctly identified for one mechanism. AUROC measures ranking ability. The three-way value averages the three pairwise AUROCs. A classification score is distinct from statistical power.</p>";
  $("coarse").classList.toggle("selected",cfg.design==="D1");
  $("best").classList.toggle("selected",state.id===0&&state.attack==="reference");
  $("break").classList.toggle("selected",state.attack==="alias");
  mechanisms(state);population(state);
}
function chooseAttack(old){
  const valid=D.attacks.filter(a=>Object.hasOwn(D.data[state.id],a.key));
  $("attack").innerHTML=options(valid.map(a=>[a.key,a.name]));
  state.attack=valid.some(a=>a.key===old)?old:"reference";
  $("attack").value=state.attack;
}
function chooseGroup(group,attack){
  $("schedule").value=group;
  const list=D.entries.map((m,i)=>[i,m]).filter(([i,m])=>m.group===+group);
  $("freq").innerHTML=options(list.map(([i,m])=>[i,m.method]));
  state.id=list[0][0];chooseAttack(attack);refresh();
}
function preset(group,attack="reference"){
  Object.assign(state,{h:14,n:256,r:.15,f:1,shape:"ramp"});
  $("floor").value=15;$("noise").value=1;
  chooseGroup(group,attack);
}
function readable(){
  const v=D.simple[$("challenge").value];
  $("simple").innerHTML=v.values.map((p,j)=>'<div class="barrow"><span>'+["Three contrasts","Four readings"][j]+'</span><div><em style="width:'+100*p+'%"></em></div><b>'+pct(p)+'</b></div>').join("")+'<figcaption>#LABEL#</figcaption><div class="small">Dashed line · chance at 33⅓%</div>';
}
function replayDemo(){
  const examples=D.groups.filter(z=>z.show);
  const mistake=D.groups.find(z=>z.declaration!==z.truth);
  let which=0;
  function show(g,answer){
    $("blockNumber").textContent="Group "+g.block+" · 128 people";
    $("differences").innerHTML=g.observations.map((v,k)=>
      '<div><span>'+["Depth","Rebound","Final change"][k]+'</span><b>'+(v>0?"+":"")+fmt(v,3)+'</b><small>'+g.counts[k]+' pairs</small></div>').join("");
    for(const b of document.querySelectorAll("#guess button")){
      b.classList.toggle("selected",!!answer&&b.dataset.guess===g.truth);
      b.onclick=()=>show(g,b.dataset.guess);
    }
    const label=answer==="error"?"The rule missed this one. ":answer===g.truth?"Correct. ":"You chose "+answer+". ";
    $("reveal").textContent=answer?label+"The hidden mechanism was "+g.truth+". The rule chose "+g.declaration+". Squared distances · "+g.d2.map((v,k)=>names[k]+" "+fmt(v,4)).join("   /   ")+". The shortest wins.":"Which mechanism fits this group? Choose A, B or C to reveal the answer.";
  }
  $("wrong").onclick=()=>show(mistake,"error");
  $("nextGroup").onclick=()=>{which=(which+1)%examples.length;show(examples[which]);};
  show(examples[which]);
}
function orderedCount(key,band){
  const sample=D.ordered.data[key],lo=.75-band,hi=.75+band;
  function mean(a,b,span,tau){
    return tau===0?b:b+(b-a)/Math.expm1(Math.LN2*span/tau);
  }
  let neg=0,pos=0;
  for(const [x,y,a,b,c,d] of sample){
    const l=mean(a,b,x,lo),h=mean(a,b,x,hi),m=mean(c,d,y,lo),n=mean(c,d,y,hi);
    if(Math.max(m,n)<Math.min(l,h))neg++;
    if(Math.min(m,n)>Math.max(l,h))pos++;
  }
  const eligible=sample.length,cutoff=D.ordered.critical[eligible];
  return {eligible,cutoff,negative:neg,positive:pos,unclear:eligible-neg-pos,
    conclusion:neg>=cutoff?"negative":pos>=cutoff?"positive":"inconclusive"};
}
function orderedDisplay(){
  const b=+$("orderedBand").value/100;
  const r=orderedCount($("orderedCase").value,b);
  $("orderedRange").textContent=b===0?"0.75 days":(.75-b).toFixed(2)+" to "+(.75+b).toFixed(2)+" days";
  $("orderedBand").setAttribute("aria-valuetext",$("orderedRange").textContent);
  const el=$("orderCount");
  el.style.setProperty("--threshold",r.cutoff*100/r.eligible+"%");
  el.innerHTML=[["Fell",r.negative,"#00786e"],["Rose",r.positive,"#6849b3"],["Uncertain",r.unclear,"#758386"]].map(([label,n,color])=>
    '<div class="barrow"><span>'+label+'</span><div><em style="background:'+color+';width:'+n*100/r.eligible+'%"></em></div><b>'+n+'</b></div>').join("");
  const ans=$("orderCall");
  ans.classList.toggle("warn",r.conclusion==="inconclusive");
  ans.innerHTML="<b>"+r.cutoff+" signs needed.</b> "+({
    negative:"Enough readings fell to challenge every fixed direct response that increases or stays flat, including a constant retained rate. A delay fits this pattern.",
    positive:"Enough readings rose to challenge a constant retained rate. A direct response fits this pattern. A lag can also produce a rise.",
    inconclusive:"Neither direction cleared the cutoff. The readings are compatible with a retained rate, a flat direct response or too little information."
  })[r.conclusion];
}
function init(){
  initExtensions();
  $("orderedCase").innerHTML=options(Object.keys(D.ordered.data).map(k=>[k,k==="C"?"C · Direct":k==="B"?"B · Retained":"A · Delayed, "+k.slice(1)+" days"]));
  $("orderedCase").onchange=$("orderedBand").oninput=orderedDisplay;
  orderedDisplay();
  replayDemo();
  $("challenge").innerHTML=options(Object.entries(D.simple).map(([k,v])=>[k,v.name]));
  $("challenge").onchange=readable;readable();
  $("sizes").onclick=e=>{if(e.target.tagName==="BUTTON"){state.n=+e.target.textContent;refresh()}};
  $("cadence").oninput=e=>{
    const opts=Array.from($("freq").options).sort((a,b)=>D.entries[+a.value].days.length-D.entries[+b.value].days.length);
    $("freq").value=opts[+e.target.value].value;
    $("freq").dispatchEvent(new Event('change'));
  };
  const groups=new Map(D.entries.map(u=>[u.group,u.title]));
  $("schedule").innerHTML=options([...groups]);
  $("speeds").innerHTML=D.speeds.map(h=>'<button data-speed="'+h+'">'+h+'d</button>').join("");
  $("schedule").onchange=e=>chooseGroup(e.target.value,state.attack);
  $("freq").onchange=e=>{state.id=+e.target.value;chooseAttack(state.attack);refresh()};
  $("attack").onchange=e=>{state.attack=e.target.value;refresh()};
  $("hd").onchange=e=>{state.h=+clamp(+e.target.value||14,3,365).toFixed(1);refresh()};
  $("nd").onchange=e=>{state.n=Math.round(clamp(+e.target.value||256,1,100000));refresh()};
  $("h").oninput=e=>{state.h=+fromSlide(+e.target.value,3,365).toFixed(1);refresh()};
  $("n").oninput=e=>{state.n=Math.round(fromSlide(+e.target.value,1,100000));refresh()};
  $("floor").oninput=e=>{state.r=e.target.value/100;refresh()};
  $("noise").oninput=e=>{state.f=+e.target.value;refresh()};
  $("clock").oninput=()=>mechanisms(state);
  $("speeds").onclick=e=>{if(e.target.dataset.speed){state.h=+e.target.dataset.speed;refresh()}};
  $("shapes").onclick=e=>{if(e.target.dataset.shape){state.shape=e.target.dataset.shape;refresh()}};
  $("best").onclick=$("reset").onclick=()=>preset(0);
  $("break").onclick=()=>preset(0,"alias");$("coarse").onclick=()=>preset(1);
  $("play").onclick=()=>{
    if(anim){cancelAnimationFrame(anim);anim=0;$("play").textContent="▶ Trace";return}
    const start=performance.now();
    function frame(t){
      const frac=Math.min(1,(t-start)/8000);
      $("clock").value=Math.round(400*frac);
      mechanisms(state);
      if(frac<1)anim=requestAnimationFrame(frame);
      else{anim=0;$("play").textContent="▶ Trace"}
    }
    $("play").textContent="Ⅱ Pause";anim=requestAnimationFrame(frame);
  };
  $("patient").innerHTML=options(Object.keys(D.examples).map(u=>[u,"Synthetic record "+String(u).padStart(3,"0")]));
  $("channel").innerHTML=options(Object.entries(D.channels));
  $("patient").onchange=$("channel").onchange=records;
  preset(0);anchorPlot();records();
  let pending;
  window.addEventListener("resize",()=>{clearTimeout(pending);pending=setTimeout(()=>{anchorPlot();records();refresh()},100)});
}
init();
