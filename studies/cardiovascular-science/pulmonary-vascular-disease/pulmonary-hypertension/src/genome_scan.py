"""Whole-file descriptive QC for the public GCST007228 meta-analysis."""
from common import np,pd,stats,save
from pahraw import get
def scan():
    counts=np.zeros(5,int);valid=counts.copy();sig=counts.copy();data=[]
    cols=['chromosome','base_pair_location','p_value','z','n_studies','n_samples','OR','OR_95L','OR_95U','effect_allele','other_allele','effects','eaf']
    for df in pd.read_csv(get(),sep='\t',usecols=cols,chunksize=200000,low_memory=False):
        ok=(df.p_value>=0)&(df.p_value<=1)
        under=ok&(df.p_value<5.e-8)
        for mask,acc in [(np.ones(len(df),bool),counts),(ok,valid),(under,sig)]:
            acc+=np.bincount(df.n_studies[mask],minlength=5)
        data.append(df[under].copy())
    z=pd.concat(data).sort_values(['chromosome','base_pair_location'])
    z['cluster']=((z.chromosome!=z.chromosome.shift())|(z.base_pair_location.diff()>1.e6)).cumsum()
    z['p_from_z']=2*stats.norm.sf(np.abs(z.z))
    for k in ['OR','OR_95L','OR_95U']:
        z[k]=pd.to_numeric(z[k],errors='coerce')
    rows=[]
    for i,g in z.groupby("cluster"):
        a=g.loc[g.p_value.idxmin()]
        rows.append(dict(chr37=int(a.chromosome),low37=g.base_pair_location.min(),high37=g.base_pair_location.max(),hits=len(g),four_studies=(g.n_studies==4).sum(),lead37=a.base_pair_location,lead_effect=a.effect_allele,lead_other=a.other_allele,freq=a.eaf,n=a.n_samples,OR=a.OR,p_lead=a.p_value,p_from_z=a.p_from_z,effects=a.effects))
    save(pd.DataFrame(rows),'pah_scan')
    save([dict(studies=k,rows=counts[k],valid_p=valid[k],p_below_5e8=sig[k]) for k in range(1,5)],'pah_scan_qc')
if __name__=='__main__':scan()
