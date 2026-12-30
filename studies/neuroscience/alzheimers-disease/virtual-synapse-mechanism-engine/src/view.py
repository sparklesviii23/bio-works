"""One-file offline simulator. Generated from the production model kernels."""
from pathlib import Path
import json,re
from .engine import contact,neighbors,defaults,controls,fresh,fast,links
from .schema import ROOT,P
from .native import javascript
from .locked import selected
from .pause import chart_grid
from .structural_challenge import variant_equations,rate_equations
from .io import publish,basic,budget,read

def seeds():
    m=contact()
    strict=read('strict_orders')['stages']['late']['2']['trials']
    errors=[max(map(abs,strict[d]['74'][2:])) for d in ('14','28')]
    pair=read('matched_readings')['cases']['same_rates']
    twins=[]
    for label in ('tau','scaffold'):
        q=pair[label]
        vals=[q['axes'][k] for k in ('theta','slowing','slope','phosphorylation','dephosphorylation','recruitment','return')]
        twins.append([*defaults(**q['parameters']),*vals])
    optical={name:[*q['kd_nM'],*q['off_h'],*q['site']] for name,q in
             read('optical_bridge')['identical_rise'].items()}
    optical['reference']=[selected()[P['kd']]]*2+[24.,24.,.5,.5]
    optical['off_only']=[40.,40.]+[read('binding_evidence')['raw']['equivalent_per_h']]*2+[.5,.5]
    return dict(optical=optical,mobility=read('coherence')['chosen'],twins=twins,structural=read("structural_fine")["selected"]["coeff"],reversal=errors,p=selected(),initial=defaults(),m=m,u=controls(),s=fresh(m[None])[0],
        d=fast.drive(),f=fast.initial(),z=links().reshape(-1),neighbors=neighbors().reshape(-1),grid=chart_grid())

def kernel():
    x=json.dumps(seeds(),ensure_ascii=False,separators=(',',':'),default=basic)
    js=rate_equations(variant_equations(javascript()))
    for i,k in enumerate(['phos','pp','recruit','retreat']):
        js=re.sub(r'\b'+k+r'\b',f'p[PN+{i+3}]',js)
    for i,k in enumerate(['thetaPSD','lagPSD','gainPSD']):
        js=js.replace(k,f'p[PN+{i}]')
    gaba='y[F_inhib]*d[D_pv]*(vd+74.0)'
    binding='approach(s[b+S_occ],target,dt*24.0*(1.0+load/p[P_kd]))'
    assert js.count(binding)==1
    js=js.replace(binding,'p.length===PN+15 ? pulseOccupancy(p,load,dt) : '+binding)
    assert js.count(gaba)==1
    js=js.replace(gaba,'y[F_inhib]*d[DN]*(vd+74.0)')
    return js+'\nconst VECTORS='+x+';\n'+(ROOT/'src/simulation.js').read_text()

def render():
    text=(ROOT/'src/explorer.html').read_text()
    for name,value in [('EQUATIONS',kernel()),('DRAWING',(ROOT/'src/microscope.js').read_text()),
                       ('CONTROL',(ROOT/'src/explorer.js').read_text()+'\n'+(ROOT/'src/comparison.js').read_text()+'\n'+(ROOT/'src/evoked.js').read_text()+'\n'+(ROOT/'src/return.js').read_text()+'\n'+(ROOT/'src/pulse.js').read_text())]:
        assert text.count('/*'+name+'*/')==1
        text=text.replace('/*'+name+'*/',value)
    assert len(text.encode())<400_000
    return text

def main():
    html=render()
    publish(ROOT/'interactive/virtual_brain_slice.html',html)
    print('Offline explorer',len(html.encode()),'bytes')
    budget()

if __name__=='__main__':main()
