/* Exposure-clock model. All fitted quantities are descriptive. No personal inputs. */
(function(host) {
  'use strict';
  function bisect(f, lo, hi) {
    const sign = Math.sign(f(lo));
    if (!sign) return lo;
    if (sign === Math.sign(f(hi))) throw RangeError('root outside interval');
    for(let i=0;i<85;i++){
      const m = (lo+hi)/2;
      if (Math.sign(f(m)) === sign) lo=m;
      else hi=m;
    }
    return (lo+hi)/2;
  }
  function wilson(k,n){
    const z=1.959963984540054, p=k/n, w=1+z*z/n;
    const c=(p+z*z/(2*n))/w, h=z*Math.sqrt((p*(1-p)+z*z/(4*n))/n)/w;
    return [c-h,c+h];
  }
  // Sharp two-moment bounds under persistent frailty and matched early replay.
  function bounds(p, earlyShare, a) {
    const s=1-p, sa=1-p*earlyShare;
    if (!(p>0 && p<1 && a>0 && a<1 && earlyShare<1 && sa <= s**a+1e-14))
      throw RangeError('incompatible early and final survival');
    const y=bisect(y => (y===1?a:(1-y)/(-Math.expm1(Math.log(y)/a)))-earlyShare, 0,1);
    const noEventUpper = -Math.expm1(Math.log(s/sa)*a/(1-a));
    return {
      caseLower:earlyShare-s/p*noEventUpper, caseUpper:1-y,
      noEventUpper, noEventLower:p*(earlyShare-1+y)/s,
      minimumDifference:earlyShare-noEventUpper/p,
      upperWitnessMass:p/(1-y**(1/a)), upperWitnessHazard:-Math.log(y)/a,
      lowerWitnessFiniteHazard:Math.log(sa/s)/(1-a),
      lowerWitnessInfiniteMass:1-sa*(sa/s)**(a/(1-a))
    };
  }
  // S(t)=(1+D*t)^(-1/theta) interpolates two pooled fractions.
  // Change cumulative hazard by a power c to represent a stratum.
  function reference(z,copies='all',marker='all') {
    if (marker==='all') return copies==='all'?z:z.byCopies.find(d=>d.copies===Number(copies));
    const i=copies==='all'?3:Number(copies), row=z.byMRI[marker];
    return {first:row.first[i],n:row.n[i]};
  }
  function fit(z,a=3/19,copies='all',marker='all') {
    const lp=-Math.log1p(-z.first/z.n), le=-Math.log1p(-z.byThird/z.n);
    if(!(a>0 && a<le/lp)) throw new RangeError('incompatible drive fraction');
    const th=bisect(t=>Math.expm1(t*le)/Math.expm1(t*lp)-a,1e-9,500);
    const ref=reference(z,copies,marker);
    const c=-Math.log1p(-ref.first/ref.n)/lp;
    const D=Math.expm1(th*lp), theta=th/c;
    const survive=t=>Math.exp(-Math.log1p(D*t)/theta);
    return {a, D, theta, c, survive};
  }
  // k=0 has homogeneous acquired resistance, k=1 has only fixed frailty.
  // k in (0,1) shares the marginal risk decline between those mechanisms.
  function mechanism(f,k) {
    if(!(k>=0 && k<=1)) throw RangeError('invalid frailty share');
    const {D,theta}=f, v=k*theta;
    const logL=h=> v===0?-h:-Math.log1p(v*h)/v;
    const H=t=>k===0? Math.log1p(D*t)/theta : Math.expm1(k*Math.log1p(D*t))/v;
    const harm=(r,b)=>H(r+b)-H(r);
    return {v,logL,H,harm,survive:t=>Math.exp(logL(H(t)))};
  }
  // The tilt exp(-s H(1) Z) preferentially removes high-frailty restarters.
  // History is interval-censored and the risk window starts after resolution.
  function replay(f,{k=1,b=f.a,retained=1,history='case',tilt=0,scar=1}={}) {
    const {H,logL,harm}=mechanism(f,k);
    if(!(b>=0 && retained>=0 && retained<=1 && tilt>=0 && scar>=0)) throw RangeError('invalid replay');
    const delta=scar*harm(retained,b), s=tilt*H(1);
    const window={case:[0,1],early:[0,f.a],late:[f.a,1],free:[1,Infinity]}[history];
    if(!window) throw RangeError('invalid history');
    const l=H(window[0]), u=window[1]===Infinity?Infinity:H(window[1]);
    // Log difference avoids cancellation in narrow MRI intervals.
    function logMass(offset) {
      const first=logL(l+offset);
      return u===Infinity?first:first+Math.log(-Math.expm1(logL(u+offset)-first));
    }
    return {
      risk:-Math.expm1(logMass(s+delta)-logMass(s)),
      returned:Math.exp(logMass(s)-logMass(0)), delta
    };
  }
  // Synthetic substrate bridge. 52 wk local exposure defines the off-state.
  // The PET and CAA clocks are separate. No estimated mapping to ARIA-E.
  function gapState(years,{regrowth=2.4,caaReturn=.1,halfLife=3,bridge='wall'}={}) {
    const plaque=80*Math.exp(-.044*52)+regrowth*years;
    const wall=1-(1-Math.exp(-.035*52))*Math.exp(-caaReturn*years);
    const factor={wall,matched:1,pet:plaque/80}[bridge];
    if(!(years>=0 && halfLife>0 && regrowth>=0 && caaReturn>=0 && factor>=0)) throw RangeError('invalid gap state');
    return {years,plaque,wall,factor,retained:2**(-years/halfLife)};
  }
  function scenario(f,years,settings={}) {
    const state=gapState(years,settings);
    const risk=(k,history)=>replay(f,{k,b:f.a*state.factor,retained:state.retained,history,
      tilt:settings.tilt??0,scar:history==='free'?1:settings.scar??1}).risk;
    const h=settings.history??'case';
    return {...state,A:risk(0,h),B:risk(1,h),mixed:risk(settings.k??.5,h),
      A_free:risk(0,'free'),B_free:risk(1,'free'),mixed_free:risk(settings.k??.5,'free')};
  }
  const api={reference,bisect,wilson,bounds,fit,mechanism,replay,gapState,scenario};
  if(typeof module!=='undefined' && module.exports) module.exports=api;
  else host.Theory=api;
})(typeof window==='undefined'?globalThis:window);
