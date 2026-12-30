"""Falsifiable model alternatives. No entity is promoted solely from a fit."""
from .experiments import *
from .locked import selected
from .neptune_discovery import OPS
from .units import geometry
from .io import write,read,budget
# Descriptions of realizations are functional sketches. Neither a structure
# nor a binding affinity can be inferred from these system-level constraints.
CATALOG={
'coop':dict(name='Calcium cooperativity',classification='Known-family coupling hypothesis',
  equation='x = max(hot × (1 + 0.45 b + 0.65 Fyn) − 0.10, 0) µM. Replace x²/(0.41² + x²) by x⁴/(0.41⁴ + x⁴).',
  structure='A cytosolic calcium-sensitive interface beside an ER release site and a plasma-membrane lipid conduit. A cooperative cluster and a multistate single conduit could give the same response.',
  chemistry='The assumed midpoint is 0.41 µM above the offset. The power changes from 2 to 4. Neither value measures calcium affinity, subunit count or the number of EF hands.',
  locality='Head membrane next to a spine-apparatus release domain.',
  triage='ANO3 with ITPR1 is provisional. ANO6/TMEM16F supports bidirectional transport in other systems. XKR8 is a separate apoptotic route. None establishes a fourth-power neuronal response.',
  energy='Passive scrambling conserves total PS. Gradient restoration is paid by the separate inward pump.',
  tests=[('scramble',2,'Calcium and leaflet imaging'),('outer',24,'Calibrated PS accessibility'),('progress',72,'Serial contact imaging')]),
'transducer':dict(name='Curvature-sensitive scrambling',classification='Hypothetical membrane organization',
  equation='Multiply the symmetric exchange rate by exp(1000 b/r²) with r in nm and b the dimensionless membrane load.',
  structure='A curved lipid patch can bias a membrane-associated gate. The sketch assumes a 100 nm² responsive patch and a 20 kBT bending modulus. A force-sensitive channel is an alternative realization.',
  chemistry='The dimensionless coefficient comes from the cylindrical bending energy κA/(2 kBT r²). Its positive coupling to scrambling is hypothetical. No ligand binding site is implied.',
  locality='Membrane on the neck and its transition into the head. Curvature here is represented by 1/r.',
  triage='PIEZO1 and TMEM16F provide a comparator in other preparations. Their specific role at this spine is undetermined. Lipid packing alone could also change the effective rate.',
  energy='Both directions are multiplied together. There is no inward work supplied by changing the symmetric rate.',
  tests=[('scramble',2,'Geometry-resolved scrambling'),('outer',24,'Lipid accessibility at matched calcium'),('drive',72,'Tag and shield imaging')]),
'valve':dict(name='Restricted neck mobility',classification='Hypothetical mesoscale diffusion barrier',
  equation='D_eff = D/(1 + 8 b). ATP and ADP counterexchange remains passive.',
  structure='A partially obstructed aqueous aperture or a reversible mesh at the neck could reduce mobile cross section. A membrane-only ring is insufficient to imply reduced soluble ATP permeability.',
  chemistry='The assumed transport ratio is 1/9 at saturated load. Reduced free diffusivity or a narrower unobstructed neck produce the same equilibrium deficit.',
  locality='Cytosolic cross section of the neck, not a proposed membrane pore.',
  triage='Septin 7 assemblies alter membrane diffusion. The missing measurement is soluble nucleotide conductance with geometry and consumption held fixed.',
  energy='The restriction creates no energy. Predicted exchange time grows with the same factor that reduces passive flux.',
  tests=[('exchangeRate',2,'Photoactivation with a calibrated small-solute tracer'),('atp',24,'Ratiometric local ATP measurement'),('outer',72,'Leaflet accessibility after matched challenge')]),
'proof':dict(name='Delayed recognition checkpoint',classification='Hypothetical assembly of known recognition activities',
  equation='dQ/dt = [c A/(A+0.21) × (1−Q) − (1−c)Q]/24 per hour. Use Q instead of c for the complement contribution.',
  structure='Reversible occupied sites at the neuron–phagocyte interface and an ATP-coupled state transition. The motor or kinase fold, binding surface, clustering and stoichiometry remain unresolved.',
  chemistry='A is ATP in mM. c is tag occupancy. The forward and reverse time constants vary with c. One hundred available sites is an illustrative cost calculation.',
  locality='Juxtaposed tagged membrane and a surveying process.',
  triage='C1q/C3–CR3, TREM2/DAP12 and CD47–SIRPα are candidate recognition pathways. A distinct proofreading molecule is unnecessary. The location of its ATP supply would need independent measurement.',
  energy='One ATP per forward event is charged to the head as a deliberately explicit test. This is a one-step delay, without a claim of error-correcting kinetic proofreading.',
  tests=[('drive',12,'Tag occupancy and recognition timing'),('progress',48,'Time-resolved membrane coverage'),('progress',96,'Ultrastructural staging of contact progression')]),
'tether':dict(name='Local oxidative support',classification='Known organelle-contact coupling hypothesis',
  equation='Multiply available oxidative supply capacity by 1 + b. Glycolytic supply and the shaft boundary remain unchanged.',
  structure='A contact between dendritic ER and a nearby mitochondrion could organize calcium transfer or ATP delivery. This term does not place a mitochondrion inside every head.',
  chemistry='The additional oxidative capacity is limited by ADP, polarization and the external substrate supply. A tether length or coupling affinity cannot be inferred from that multiplier.',
  locality='Adjacent parent-shaft ER and mitochondrial membranes.',
  triage='VDAC1, GRP75, IP3R, PDZD8 and sigma-1 receptor motivate contact-dependent coupling. Direct ATP tunneling across the spine neck is unestablished.',
  energy='Additional ATP is synthesized from ADP with explicit supply in the ledger. Fuel and oxygen are external reservoirs.',
  tests=[('ATPmade',2,'Local energy turnover under matched load'),('atp',24,'Independent ATP and ADP sensing'),('flipDrive',72,'ATP-dependent inward transport')]),
'shear':dict(name='Nanocolumn displacement',classification='Known alignment mechanism with hypothetical load dependence',
  equation='Shift the lateral offset d by 100 b nm. Multiply aligned conductance by exp(−(d+100 b)²/(2×115²)) relative to the reference offset.',
  structure='Displacement between presynaptic release sites and postsynaptic receptor-rich regions. Alternative realizations include altered anchoring or a change in receptor cluster size.',
  chemistry='The spread is an effective length scale. Neither a bending stiffness nor a specific molecular architecture is identified.',
  locality='Lateral offset across the cleft. The width of the cleft stays fixed.',
  triage='PSD-95, SynGAP, Homer and Shank are plausible organizers. Alignment alone does not establish a new trans-synaptic linker.',
  energy='The prescribed displacement redistributes effective drive. No new glutamate or receptors are created. Mechanical work is external to this geometry approximation.',
  tests=[('alignment',2,'Two-color nanocolumn localization'),('viability',24,'Standardized evoked AMPAR charge'),('synSignal',72,'Synaptic calcium mapping')])}

UNITS={'scramble':'per hour','atp':'mM','ATPmade':'mM/s','exchangeRate':'per second','outer':'fraction',
       'drive':'signed score','progress':'fraction','flipDrive':'fraction','viability':'normalized response',
       'synSignal':'relative calcium contribution','alignment':'relative coupling'}
def posters(p):
    rows=[]
    tests=read('neptune')['grammar']['operations']
    m=contact()[None,:]
    ref=run(m,p=p,hours=0.)
    hours=[2.,12.,24.,48.,72.,96.]
    baseline=series(m,controls(50.),p,hours,ref,.025)
    for op in OPS:
        q=p.copy()
        q[P[op]]=1.
        augmented=series(m,controls(50.),q,hours,ref,.025)
        meta=CATALOG[op]
        detail=next(row for row in tests if row['name']==op)
        metrics=[]
        for k,t,method in meta['tests']:
            j=hours.index(t)
            assert not augmented[j,0,S['lost']]
            x=augmented[j,0,S[k]]
            y=baseline[j,0,S[k]]
            metrics.append(dict(assay=method,observable=k,hour=t,unit=UNITS[k],on=float(x),off=float(y),
                           difference=float(x-y),test='Reject this locked implementation if an independently calibrated interval for the matched contrast excludes its predicted difference.'))
        rows.append(dict(key=op,**{k:v for k,v in meta.items() if k!='tests'},tests=metrics,
          tier=2,qualifies_for_tier_3=False,necessity='A common vector with this term set to zero met all twelve model criteria.',
          fitted_count=detail['fitted']['passed'],after_removal=detail['removed']['passed'],
          kd='Unidentified. A response midpoint need not be a binding affinity.',
          structural_limits='The constraints identify no unique copy number, domains, sequence, oligomer size, atomic positions, binding residues or free energy.',
          times='Quasi-steady unless an explicit kinetic rate is given. Association and dissociation rates are not independently fitted.'))
    return rows

def main():
    p=selected()
    entries=posters(p)
    out=dict(tier=2,scope='Conditional response templates for testing. No new molecular entity is established.',
       accepted_tier3=[],known_mechanism_fit=read('candidate')['count'],tested=entries,
       protocol=dict(level_nM=50.,radius_um=.05,length_um=.5,volume_um3=.1,initial='matched reference state',
            off=0,on=1,field_note='Only the selected alternative is switched. Mask weights have no drug interpretation.'),
       decision_rule='A structural claim would require exclusion of admissible known mechanisms, observation and timing alternatives. The tests do not provide that exclusion.')
    write('theoretical_atlas',out)
    for row in entries:print(row['key'],[round(z['difference'],6) for z in row['tests']])
    budget()

if __name__=='__main__':main()

