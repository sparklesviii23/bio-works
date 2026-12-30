"""Small dimensional algebra. Four independent axes are um, ms, fC and mol.
The voltage unit mV is carried as a fifth basis for electrical constitutive laws.
Factors convert to the displayed base system before ratios are taken.
"""
from dataclasses import dataclass
from math import pi
import math
@dataclass(frozen=True)
class Unit:
    factor: float
    dim: tuple
    def __mul__(self, other):
        if isinstance(other,Unit):
            return Unit(self.factor*other.factor,tuple(a+b for a,b in zip(self.dim,other.dim)))
        return Unit(self.factor*other,self.dim)
    __rmul__=__mul__
    def __pow__(self,p):
        return Unit(self.factor**p,tuple(i*p for i in self.dim))
    def __truediv__(self,d):
        return self*(d**(-1))
    def ratio(self,d):
        if self.dim!=d.dim:raise ValueError((self.dim,d.dim))
        return self.factor/d.factor

um,ms,fC,mol,mV=[Unit(1.,tuple(int(i==j) for j in range(5))) for i in range(5)]
one=um**0
s=1000*ms
hour=3600*s
pA=fC/ms
pF=fC/mV
nS=pA/mV
MOhm=(.001*nS**-1)
liter=1e15*um**3
mM=1e-3*mol/liter
uM=1e-6*mol/liter
nm=1e-3*um
nM=1e-9*mol/liter
faraday=96485.33212331002*1e15*fC/mol
AVOGADRO=6.02214076e23
ELEMENTARY=1.602176634e-19
MOL_PER_MMUM3=(mM*um**3).ratio(mol)
PARTICLES=AVOGADRO*MOL_PER_MMUM3
QIONS=1e-15/ELEMENTARY
QUM=(pA*ms/faraday).ratio(uM*um**3)
# Named constitutive identities. Every ratio also checks the exponent vector.
def checks():
    return {
     'capacitive_current_pA':(pF*mV/ms).ratio(pA),
     'ohmic_current_pA':(nS*mV).ratio(pA),
     'megohm_conductance_to_nS':(MOhm**-1).ratio(nS),
     'ohm_m_to_megohm_um':(1.e-6*MOhm*1.e6*um).ratio(MOhm*um),
     'flux_charge_to_uM_um3':QUM,
     'nm_to_um':nm.ratio(um),
     'memory_rate_s_to_per_hour':(s**-1).ratio(hour**-1),
     'permeability':((um**2/s)*um**2/um/um**3).ratio(s**-1),
     'calcium_amount':((uM*um**3/ms)*ms).ratio(uM*um**3),
     'pressure_ratio':(nM/nM).ratio(one),
     'ATP_amount_to_particles':PARTICLES,
     'ATP_to_ADP_mM_s':((mol/s)/(um**3)).ratio(mM/s),
     'adenine_from_pA':(pA/faraday/(um**3)).ratio(mM/s),
     'ATPase_turnover':(mol/s/(mol/um**3)).ratio(um**3/s),
     'rate_to_flux':((mM/s)*um**3).ratio(mol/s),
     'first_order':(hour**-1*hour).ratio(one),
     'rate_event':(s**-1*mol*um**-3).ratio(uM/s),
     'beta_buffer':((uM*um**3)/(um**3)).ratio(uM),
     'calcium_mM_to_uM':mM.ratio(uM),
    }

def geometry(radius_um=.05,length_um=.5,volume_um3=.1,diffusion_um2_s=100.,rho_ohm_m=1.5):
    if min(radius_um,length_um,volume_um3,diffusion_um2_s,rho_ohm_m)<=0:raise ValueError('positive lengths, volume, diffusivity and resistivity required')
    area=pi*radius_um**2
    surf=(36*pi*volume_um3**2)**(1/3)
    conductance=diffusion_um2_s*area/length_um
    return dict(neck_area_um2=area,head_area_um2=surf,neck_R_MOhm=rho_ohm_m*length_um/area,
                head_pF=.01*surf,transport_um3_s=conductance,exchange_per_s=conductance/volume_um3,
                molecules_per_s_per_mM=conductance*PARTICLES,
                molecules_per_mM=volume_um3*PARTICLES)

