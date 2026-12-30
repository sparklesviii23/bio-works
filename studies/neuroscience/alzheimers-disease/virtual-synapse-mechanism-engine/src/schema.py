"""State layout shared by the compiled kernels, Python solver and browser.

All concentrations refer to the indicated compartment. The dimensionless
labels denote fractions or ratios, except for masks and counts.
"""
from pathlib import Path
import numpy as np
from .units import QUM,PARTICLES
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'results'
def fields(spec):
    result={}
    for line in spec.strip().splitlines():
        unit,*names=line.split()
        for name in names:
            if name in result:raise ValueError(name)
            result[name]=unit
    return result

FAST=fields("""
mV vh vd vp
1 md hd nd mp hp np opA opN opX inhib excite
uM.um3 glu ann cleared astroHydro astroNa
uM nano bulk er mam matrix
mM atp adp pcr cr na
mV psi
1 ros
fC qhead qdend qpv qneck
uM.um3 caBath caShaft naNet kNet clNet hNet naNeck
mM hydro synth exchange ck
fC qAMPA qNMDA qExtra qVGCC qPore qGABA qNaA qNaN qNaX
uM.um3 caNMDA caExtra caVGCC caPore
""")
DRIVE=fields("""
um radius length align
um3 volume
um2/s diff
ohm.m rho
mM shaft
1 load receptor psd sensitization glia pv mitochondria
pA/pF pulse stimPV
1 ip3
mM/s actinCost flipCost
nS/um2 pore
um3 cleft annulus
""")
# State variables with units for the slow hybrid model and its diagnostic outputs.
SLOW=fields("""
1 occ glia tauBound tauP tauD kinase phosphatase syn extra endo inner outer
1 actin monomer psd scaffold mito pore ros comp shield progress lost pvSupport checkpoint
mV psi
mM atp adp pcr cr
uM ca hot
Hz eRate iRate
1 eGain inhibitory plasticity synSignal extSignal toxin fyn
Hz release
mM/s ATPneck ATPmade ATPna ATPca ATPact ATPlipid ATPproof ATPdemand
1 pump flipDrive stress drive viability locked direct alignment
1/h scramble flipRate
mM/s balance
1/s exchangeRate
h time death
""")
# Numerical values outside a 0 to 1 state carry explicit units above.
# Experimental control vector. Entries are common across the ensemble.
CONTROL=fields("""
nM abeta
1 clearance energy blockScr boostFlip brakePV blockX uncouple immune tauSupply
Hz induce
1 packing reserve gaba uptake baselineStimulation duty
mM shaft
""")
MORPH=fields("""
um radius length align
um3 volume
1 capacity defense crowding
""")
# Inverse-search axes. Literature-informed ranges and exploratory assumptions
# are kept separate in the evidence table and the inference report.
PAR=fields("""
um2/s diff
nM kd
nS/um2 poreG
1 scramble flip shield tauGain pvLoss bioGain isoformA
h tauHours tagHours eatHours
1 coop transducer valve proof tether shear
""")
LINK=fields("""
fC ampa nmda extra naA naN naX probe
uM.um3 caN caX caV
uM.ms peakArea
1 coupling
""")
SCHEMAS={'F':FAST,'D':DRIVE,'S':SLOW,'C':CONTROL,'M':MORPH,'P':PAR,'L':LINK}
INDEX={key:{name:i for i,name in enumerate(s)} for key,s in SCHEMAS.items()}
F,D,S,C,M,P,L=(INDEX[k] for k in SCHEMAS)
def vector(prefix,**values):
    a=np.zeros(len(SCHEMAS[prefix]))
    for k,v in values.items():a[INDEX[prefix][k]]=v
    return a
def as_dict(prefix,a):return {name:float(a[i]) for name,i in INDEX[prefix].items()}
def definitions():
    v={k+'_'+name:i for k,sub in INDEX.items() for name,i in sub.items()}
    v.update({k+'N':len(sub) for k,sub in INDEX.items()})
    return dict(v,UNIT_Q=QUM,PARTICLES=PARTICLES,PI=3.141592653589793)

