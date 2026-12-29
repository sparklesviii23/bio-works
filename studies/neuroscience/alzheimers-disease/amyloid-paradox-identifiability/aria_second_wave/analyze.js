/* Run with Node.js. No downloaded records or third-party packages. */
'use strict';
const fs=require('node:fs'),path=require('node:path');
const T=require('./theory.js'),{zimmer:z,alz6}=require('./evidence.json');
const root=path.join(__dirname,'results');
fs.mkdirSync(root,{recursive:true});
function save(name,object){
  fs.writeFileSync(path.join(root,name+'.json'),JSON.stringify(object,null,2)+'\n');
}
function table(name,rows) {
  fs.writeFileSync(path.join(root,name+'.csv'), [Object.keys(rows[0]),...rows.map(r=>Object.values(r))]
    .map(row=>row.map(x=>typeof x==='number'?+x.toPrecision(10):x).join(',')).join('\n')+'\n');
}
function prop(k,n){return {k,n,proportion:k/n,wilson95:T.wilson(k,n)}}
function heterogeneity(rows,key,den){
  const sum=k=>rows.reduce((s,d)=>s+d[k],0),p=sum(key)/sum(den);
  const x2=rows.reduce((s,d)=>s+(d[key]-d[den]*p)**2/(d[den]*p*(1-p)),0);
  // Upper tail of chi-squared with 2 degrees of freedom.
  return {x2,df:2,asymptoticP:Math.exp(-x2/2)};
}
const known=z.byCopies.slice(0,3),[asym,sym]=z.bySymptoms;
const empirical={
  source:'evidence.json, Zimmer integrated series (MRI episode definition) and ALZ 6 safety set kept separate',
  first:prop(z.first,z.n),earlyAmongCases:prop(z.byThird,z.first),
  rechallengeNarrative:prop(z.rechallenged,z.narrativeCaseDenominator),recurrence:prop(z.recurrent,z.rechallenged),
  byCopies:known.map(g=>({copies:g.copies,first:prop(g.first,g.n),returned:prop(g.rechallenged,g.first),
    recurrence:prop(g.recurrent,g.rechallenged)})),
  heterogeneityFirst:heterogeneity(known,'first','n'),
  heterogeneityRecurrence:heterogeneity(known,'recurrent','rechallenged'),
  bySymptoms:z.bySymptoms.map(d=>({firstSymptoms:d.initial,returned:prop(d.rechallenged,d.first),
    recurrence:prop(d.recurrent,d.rechallenged),symptomaticRecurrence:prop(d.symptomaticRecurrence,d.rechallenged)})),
  symptomaticMinusAsymptomaticRecurrence:sym.recurrent/sym.rechallenged-asym.recurrent/asym.rechallenged,
  alz6:alz6.weeks.map((week,i)=>{
    const [s,m]=alz6.arms.map(a=>prop(a.events[i],a.n));
    const rr=m.proportion/s.proportion,se=Math.sqrt(1/s.k-1/s.n+1/m.k-1/m.n);
    return {week,standard:s,modified:m,riskDifference:m.proportion-s.proportion,
      rawRelativeReduction:1-rr,rawRR:rr,logWaldRR95:[rr*Math.exp(-1.96*se),rr*Math.exp(1.96*se)]};
  })
};
// Analytic benchmark. Grouping by published MRI and APOE categories
// accounts for measured heterogeneity only. Unknown genotype gets one cell.
const cells=Object.entries(z.byMRI).flatMap(([mri,group])=>[0,1,2].map(copies=>({
  mri,copies,...T.reference(z,copies,mri)
})));
cells.push({mri:'any',copies:'unknown',first:2,n:10});
const expected=x=>cells.reduce((s,d)=>s+d.n*(1-(1-d.first/d.n)**x),0);
const required=T.bisect(x=>expected(x)-z.byThird,0,1);
empirical.measuredHeterogeneityBenchmark={
  note:'Assumed homogeneous within each cell. Equal drive per interval for 19 intervals, complete observation.',
  expectedEarly:expected(3/19),expectedEarlyShare:expected(3/19)/z.first,
  driveShareRequiredWithoutResidualFrailty:required,
  excessObservedOverBenchmark:z.byThird-expected(3/19)
};
table('mri_cells',cells.map(d=>({...d,firstFraction:d.first/d.n,expectedEarlyAtEqualDrive:d.n*(1-(1-d.first/d.n)**(3/19))})));
save('counts',empirical);
const f=T.fit(z), p=z.first/z.n, e=z.byThird/z.first, r=z.recurrent/z.rechallenged;
const bound=a=>T.bounds(p,e,a);
const matched=bound(f.a);
const sweep=[...Array.from({length:50},(_,i)=>(i+1)/100),f.a].sort((a,b)=>a-b).map(a=>{
  const fit=T.fit(z,a);
  return {a,...bound(a),theta:fit.theta,gammaCase:T.replay(fit).risk,
    gammaFree:T.replay(fit,{history:'free'}).risk};
});
table('matched_replay_bounds',sweep);
const years=[0,1,2,3,5,7,10], scenarios=[];
for(const a of [f.a,.30,.45]) for(const copies of ['all',0,1,2])
for(const marker of ['all',...Object.keys(z.byMRI)]) for(const history of ['case','early','late','free'])
for(const bridge of ['wall','matched','pet']) for(const y of years){
  const fit=T.fit(z,a,copies,marker);
  scenarios.push({a,copies,marker,history,bridge,...T.scenario(fit,y,{history,bridge})});
}
table('synthetic_restart',scenarios);
const equivalence=Array.from({length:101},(_,i)=>{
  const t=i/100, row={drive:t};
  for(const k of [0,.25,.5,.75,1]) row['F_'+k]=1-T.mechanism(f,k).survive(t);
  return row;
});
table('first_course',equivalence);
const seed=468201;
let state=seed;
function rng(){state=(Math.imul(1664525,state)+1013904223)>>>0;return state/2**32;}
function quantiles(x){
  const sorted=x.slice().sort((a,b)=>a-b);
  return [.025,.5,.975].map(q=>sorted[Math.floor(q*sorted.length)]);
}
function binomial(n,p){let k=0; for(let i=0;i<n;i++) if(rng()<p)k++; return k;}
const boot=[];
for(let i=0;i<5000;i++){
  const first=binomial(z.n,p),early=binomial(first,e);
  boot.push(T.bounds(first/z.n,early/first,f.a));
}
const sampling=Object.fromEntries(['caseLower','caseUpper','noEventUpper','minimumDifference'].map(key=>
  [key,quantiles(boot.map(b=>b[key]))]));
// Invert recurrence in a known-clock, full-retention synthetic experiment.
function recover(recurrence,b=f.a){
  const g=k=>T.replay(f,{k,b}).risk-recurrence;
  return g(0)>=0 ? 0 : g(1)<=0 ? 1 : T.bisect(g,0,1);
}
const recovery=[];
for(const k of [0,.25,.5,.75,1])for(const fraction of [1,.25]){
  const truth=T.replay(f,{k,b:f.a*fraction}).risk;
  const estimates=Array.from({length:2000},()=>recover(binomial(315,truth)/315));
  const [lo,median,hi]=quantiles(estimates);
  recovery.push({k,trueEarlyDriveFraction:fraction,assumedFraction:1,truth,lo,median,hi});
}
table('synthetic_recovery',recovery);
// Aggregate recurrence can be reproduced under multiple exposure/selection assumptions.
const compatibility=['caseLower','caseUpper'].map(key=>T.bisect(a=>bound(a)[key]-r,.1,.54));
const reduce=T.bisect(x=>T.replay(f,{b:x*f.a}).risk-r,0,1);
const tilt=T.bisect(x=>T.replay(f,{tilt:x}).risk-r,0,5);
const alt=T.bisect(a=>T.replay(T.fit(z,a)).risk-r,.40,.52);
const unknown=z.first-z.rechallenged;
save('theory',{
  scope:'Counterfactual model under common early replay. No observed common replay interval.',
  p,e,a:f.a,theta:f.theta,D:f.D,matched,seed,bootstrap5000percentiles:sampling,
  worstCaseSelection:{
    countMissing:unknown,rangeIfSelectedWindowMatched:[z.recurrent/z.first,(z.recurrent+unknown)/z.first],
    neededUnselectedRiskAtLowerBound:(matched.caseLower*z.first-z.recurrent)/unknown
  },
  examplesAtSameRecurrenceScalar:{
    target:r, hypotheticalMatchedCompatibleEarlyShare:compatibility, effectiveReplayFractionOfEarlyDrive:reduce,
    gammaTilt:tilt,tiltedFractionReturning:T.replay(f,{tilt}).returned,
    alternativeEarlyDrive:alt,mixedKAtFullReplay:recover(r),
    note:'Single-scalar inversions, not simultaneous trial fits. Tilt alone may fail the return count.'
  },
  maxFirstCourseError:Math.max(...equivalence.map(row=>Math.max(...Object.values(row).slice(1))-Math.min(...Object.values(row).slice(1)))),
  matchedExample:[0,.25,.5,.75,1].map(k=>({k,...Object.fromEntries(['early','late','case','free'].map(history=>
    [history,T.replay(f,{k,history}).risk]))})),
  restartExample:years.map(y=>T.scenario(f,y))
});
console.log('Recomputed observed summaries, bounds, synthetic scenarios and recovery.');
