function driftResult(channel,shift){
  const rows=D.drift.data[channel],cut=D.drift.threshold;
  const counts=[{negative:0,positive:0,mean:0},{negative:0,positive:0,mean:0}];
  for(const [a,b,c,x,y,z] of rows){
    const first=a+x*shift/180,second=b+y*shift/180,last=c+z*shift/180;
    const raw=second-first;
    const pair=[raw,raw-(last-first)*(y-x)/(z-x)];
    for(let i=0;i<2;i++){
      const n=counts[i],v=pair[i];
      n.negative+=+(v<0);n.positive+=+(v>0);n.mean+=v;
    }
  }
  for(const n of counts){
    n.mean/=rows.length;
    n.message=n.negative>=cut?"Drop":n.positive>=cut?"Rise":"Inconclusive";
  }
  return counts;
}
function updateDrift(){
  const v=+$("driftSlope").value/100,k=D.drift.threshold;
  const key=$("driftCase").value;
  $("driftValue").textContent=(v>0?"+":"")+v.toFixed(2)+" units";
  $("driftSlope").setAttribute("aria-valuetext",$("driftValue").textContent);
  const a=driftResult(key,v);
  $("driftCounts").innerHTML=a.map((r,j)=>
      '<div class="'+(j?"steady":"unstable")+'"><span>'+(j?'With third window':'First two windows')+'</span><strong>'+r.message+
      '</strong><span>Mean '+(r.mean>0?"+":"")+r.mean.toFixed(3)+'</span><small>'+r.negative+' falls · '+r.positive+' rises</small></div>').join("");
  $("driftContext").textContent="It takes "+k+" signs in one direction. "+(v===0?"Now add a drift and compare the results.":"The corrected mean stays fixed as you move the slider.")+
   (key==="B"&&a[0].message!=="Inconclusive"?" The apparent change on the left is a false alarm.":"");
}
function updateDaily(){
  const n=Object.keys(D.daily.metrics)[+$("dailySize").value];
  const h=$("dailySpeed").value,u=D.daily.metrics[n][h];
  $("dailyN").textContent=Number(n).toLocaleString("en-US");
  $("dailySize").setAttribute("aria-valuetext",$("dailyN").textContent+" people");
  $("dailyRates").innerHTML=[["A vs C",u.ac_accuracy,"#00786e"],["Best-case A/C",u.mean_oracle,"#809892"],
     ["All three",u.three_accuracy,"#6849b3"],["Weakest class",u.worst_recall,"#a35b05"]].map(([label,v,c])=>
        '<div class="barrow"><span>'+label+'</span><div><em style="background:'+c+';width:'+v*100+'%"></em></div><b>'+pct(v)+'</b></div>').join("");
  $("dailyNote").textContent="A/C AUROC "+u.ac_auc.toFixed(4)+". "+(n==="20000"?
    "This was the preselected size for confirmation. The other sizes use subsets of the same people.":
    "The main controls do not change this trial. Select a different group size or response speed here.");
  const c=D.daily.calendar[$("sharedDecay").value];
  const sd=["0","0.002","0.005","0.01","0.02"][+$("sharedLevel").value];
  const shared=c[sd][h];
  $("sharedAmount").textContent=Number(sd).toFixed(3);
  $("sharedLevel").setAttribute("aria-valuetext",$("sharedAmount").textContent);
  $("sharedBars").innerHTML=Object.entries(shared).map(([m,u])=>
    '<div class="barrow"><span>'+(m==="1"?"Same day":m+"-day spread")+'</span><div><em style="background:'+
    (m==="1"?"#a35b05":"#00786e")+';width:'+u*100+'%"></em></div><b>'+pct(u)+'</b></div>').join("");
  $("sharedText").textContent="A/C accuracy at "+h+" days. The group size stays at 20,000. Each group uses 8,192 noise draws. "+
  ($("sharedDecay").value==="16"?"The shared change has a 16-day correlation scale.":"Each date gets an independent change.");
  const z=D.daily.challenges[$("dailyChallenge").value].data[h];
  $("dailyAttacked").textContent="At "+h+" days, A vs C reached "+pct(z[0])+", all three reached "+pct(z[1])+
    " and the weakest class reached "+pct(z[2])+".";
}
function initExtensions(){
  $("driftSlope").oninput=$("driftCase").onchange=updateDrift;
  $("zeroDrift").onclick=()=>{$("driftSlope").value=0;updateDrift()};
  $("dailySpeed").innerHTML=options(D.speeds.map(v=>[v,v+"-day response"]));
  $("dailyChallenge").innerHTML=options(Object.entries(D.daily.challenges).map(([k,v])=>[k,v.name]));
  $("dailyChallenge").value="joint";
  $("dailySpeed").onchange=$("dailySize").oninput=$("dailyChallenge").onchange=updateDaily;
  $("sharedLevel").oninput=$("sharedDecay").onchange=updateDaily;
  updateDrift();updateDaily();
}
