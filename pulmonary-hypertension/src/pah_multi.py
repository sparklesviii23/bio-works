"""Two-signal sensitivity by eQTL Catalogue release on identical PAH markers."""
from qtl_reanalysis import fetch,collect,matches,posterior
from multisignal import marginal,intersection
from ldref import parse
from common import np,pd,save

def get(gene):
    obs=collect()
    x,y,_=fetch(271,gene)
    x,y=[matches(u,gene,"PAH",obs) for u in (x,y)]
    p=x.merge(y[['variant','beta','se']],on='variant',suffixes=['_7','_8'],validate='1:1')
    p=p[p.hm_code.isin([5,10])&(p.n_studies==4)].copy()
    p['pos37']=p.b37.str.split(':').str[-1].astype(int)
    info,g,cohort=parse(2,202640000,203780000) if gene=='BMPR2' else parse()
    info['row']=np.arange(len(info))
    z=p.merge(info,on=['pos37','ref','alt']).sort_values('pos').reset_index(drop=True)
    geno=g[z.row][:,(cohort.super_pop=='EUR').values].astype(float)
    ref=geno.mean(axis=1)/2
    freq=np.where(z.alt==z.ea,z.eaf,1-z.eaf)
    k=(np.abs(freq-ref)<.12)&(ref>=.025)&(ref<=.975)
    z=z[k].reset_index(drop=True)
    assert len(z)>200
    return z,np.corrcoef(geno[k])
def run():
    out=[]
    for gene in ['BMPR2','ACVRL1']:
        z,ld=get(gene)
        for tag in ['full','coordinate','expression lead first','PAH lead first']:
            if tag=='full':sel=np.arange(len(z))
            else:
                first={'coordinate':'','expression lead first':'rs7576387' if gene=='BMPR2' else 'rs2277381','PAH lead first':z.loc[z.py.idxmin(),'rsid']}[tag]
                order=np.argsort((z.rsid!=first).values,kind='stable')
                selected=np.zeros(len(z),bool);keep=np.ones(len(z),bool)
                for j in order:
                    if keep[j]:
                        selected[j]=True
                        keep[ld[j]**2>=.95]=False
                sel=np.flatnonzero(selected)
            pat=z.iloc[sel]
            print(gene,tag,len(sel),flush=True)
            i,j=np.triu_indices(len(sel),1)
            cor=ld[sel[i],sel[j]]
            for sh in [0,.05,.2]:
                rf=cor*(1-sh)
                M=marginal((pat.by/pat.sy).to_numpy(),.2/pat.sy.to_numpy(),i,j,rf)
                for release in [7,8]:
                    u=pat.rename(columns={f'beta_{release}':'beta',f'se_{release}':'se'})
                    N=marginal((u.beta/u.se).to_numpy(),.15/u.se.to_numpy(),i,j,rf)
                    for pr in [1.e-6,1.e-5]:
                        p,meet=intersection(N,M,i,j,pr/1.e-8)
                        ref=posterior(u,'PAH',pr)['H4']
                        out.append(dict(gene=gene,selection=tag,n=len(sel),release=release,shrink=sh,prior=pr,one_signal=ref,at_least_one_shared=p[1]+p[2],two_shared=p[2],PAH_two=M[2].sum(),expression_two=N[2].sum(),top=pat.rsid.iloc[np.argmax(meet)],top_joint=meet.max()))
    save(out,'pah_multisignal')
if __name__=='__main__':run()
