'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const T=require('./theory.js'),{zimmer:z,alz6}=require('./evidence.json'),simulate=require('./micro/micro.js');
const p=z.first/z.n,e=z.byThird/z.first, a=3/19, f=T.fit(z);
function near(x,y,tol=1e-10){assert.ok(Math.abs(x-y)<tol,x+' != '+y);}
test('published MRI cells reconcile to eTable 13 including unknown APOE',()=>{
  assert.equal(z.byThird,259);assert.equal(z.first,444);assert.equal(z.recurrent,99);
  for(const key of ['n','first','rechallenged','recurrent']){
    assert.equal(z.byCopies.reduce((s,d)=>s+d[key],0),z[key]);
    if(key!=='n')assert.equal(z.bySymptoms.reduce((s,d)=>s+d[key],0),z[key]);
  }
  for(const key of ['n','first'])for(let i=0;i<4;i++){
    assert.equal(Object.values(z.byMRI).reduce((s,d)=>s+d[key][i],0),i===3?z[key]:z.byCopies[i][key]);
  }
  assert.equal(alz6.arms.reduce((s,d)=>s+d.n,0),842);
  for(const arm of alz6.arms)assert.ok(arm.events.every((n,i)=>n<=arm.n&&(!i||n>=arm.events[i-1])));
});
test('pooled and conditional first-course curves coincide in every decomposition',()=>{
  for(const copies of ['all',0,1,2])for(const marker of ['all',...Object.keys(z.byMRI)])for(const a of [.08,3/19,.35,.5]){
    const fit=T.fit(z,a,copies,marker), ref=T.reference(z,copies,marker);
    near(1-fit.survive(1),ref.first/ref.n);
    if(copies==='all'&&marker==='all')near(1-fit.survive(a),z.byThird/z.n);
    for(const k of [0,.001,.2,.6,.999,1])for(const t of [0,.03,a,.62,1])
      near(T.mechanism(fit,k).survive(t),fit.survive(t));
  }
});
test('full memory makes free continuation invariant, recurrence strictly increases with k',()=>{
  for(const b of [.01,a,.7]){
    let prev=-1;
    for(let i=0;i<=100;i++){
      const k=i/100, risk=T.replay(f,{b,k}).risk;
      near(T.replay(f,{b,k,history:'free'}).risk,1-f.survive(1+b)/f.survive(1));
      assert.ok(risk>prev);prev=risk;
    }
  }
});
test('fixed-frailty two-moment limits attained by explicit distributions',()=>{
  for(const t of [.01,a,.25,.35,.50]){
    const d=T.bounds(p,e,t);
    const laws=[
      [[[0,1-d.upperWitnessMass],[d.upperWitnessHazard,d.upperWitnessMass]],d.caseUpper,d.noEventLower],
      [[[Infinity,d.lowerWitnessInfiniteMass],[d.lowerWitnessFiniteHazard,1-d.lowerWitnessInfiniteMass]],d.caseLower,d.noEventUpper]];
    for(const [law,prior,free] of laws){
      const S=x=>law.reduce((y,[h,w])=>y+w*Math.exp(-h*x),0);
      near(1-S(t),e*p);near(1-S(1),p);
      near(1-(S(t)-S(1+t))/p,prior);near(1-S(1+t)/S(1),free);
      near(prior*p+free*(1-p),p*e);
    }
  }
  assert.throws(()=>T.bounds(p,e,.85));
});
test('bounds contain arbitrary finite positive mixtures',()=>{
  for(let n=1;n<501;n++){
    const t=.05+.85*(n%31)/31,H=Array.from({length:6},(_,j)=>Math.exp(4*Math.sin(n*(j+1))));
    const S=x=>H.reduce((s,h)=>s+Math.exp(-h*x),0)/6;
    const P=1-S(1),E=(1-S(t))/P,d=T.bounds(P,E,t),R=1-(S(t)-S(1+t))/P;
    assert.ok(R>=d.caseLower-1e-10&&R<=d.caseUpper+1e-10);
  }
});
test('early, late and event-free posteriors, selection weights and unconditional mass',()=>{
  for(const k of [0,.5,1])for(const tilt of [0,.12,.5]){
    const [early,late,free,any]=['early','late','free','case'].map(history=>T.replay(f,{k,tilt,history}));
    near(any.returned,e*early.returned+(1-e)*late.returned);
    near(any.risk*any.returned,e*early.risk*early.returned+(1-e)*late.risk*late.returned);
    if(k>0)assert.ok(early.risk>late.risk&&late.risk>free.risk);
    else near(early.risk,free.risk);
    if(k===1&&tilt===0)near(p*any.risk+(1-p)*free.risk,p*e);
  }
});
test('synthetic MRI and exposure extremes stay bounded, zero exposure gives no new event',()=>{
  for(const copies of ['all',0,1,2])for(const marker of ['all',...Object.keys(z.byMRI)])for(const a of [.08,.5]){
    const fit=T.fit(z,a,copies,marker);
    for(const k of [0,.01,.5,1])for(const history of ['early','late','case','free'])for(const tilt of [0,.5]){
      near(T.replay(fit,{k,history,tilt,b:0}).risk,0);
      const q=T.replay(fit,{k,history,tilt,b:a,scar:4,retained:.001});
      for(const v of [q.risk,q.returned])assert.ok(v>=0&&v<=1);
    }
  }
});
test('cohort substrate agrees with default local clock and distinguishes PET from wall return',()=>{
  for(const y of [0,.25,1,3,7,10]){
    const row=simulate({gapYears:y})[52+y*52],d=T.scenario(f,y);
    near(d.plaque,row.cl);near(d.wall,row.caa/.65);
    near(d.B,T.scenario(f,y,{regrowth:0}).B);
    near(T.scenario(f,y,{bridge:'matched'}).B,T.replay(f).risk);
  }
  assert.ok(T.scenario(f,5,{caaReturn:.4}).B>T.scenario(f,5,{caaReturn:0}).B);
});
test('aggregate recurrence has distinct mathematical explanations',()=>{
  const r=z.recurrent/z.rechallenged;
  near(T.replay(f,{k:.6527221726359738}).risk,r);
  near(T.replay(f,{k:1,b:a*.2872760266356147}).risk,r);
  near(T.replay(T.fit(z,.47444179078641124)).risk,r);
});
