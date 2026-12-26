"""Conditional reconciliation to the ROI numbers in PMID 38568479, Figure 6.
Secondary region comparison for lymphoid chemokines reported in PMID 22108206."""
from lesions import data,exact
from common import S,np,pd,sc,stats,save,multipletests

def pairs(raw,z,high,low,genes,omit=()):
    frame=z.loc[z['case']&z.region.isin([high,low])&~z.index.isin(omit)]
    v=raw.loc[frame.index,genes].groupby([frame.id,frame.region]).mean()
    a=v.xs(high,level=1);b=v.xs(low,level=1)
    ids=a.index.intersection(b.index)
    t=sc(pd.concat([a.loc[ids],b.loc[ids]]),genes).to_numpy()
    delta=t[:len(ids)]-t[len(ids):]
    return dict(n=len(ids),mean=delta.mean(),positive=sum(delta>0),p=exact(delta))

def main():
    z,e,a=data()
    counts=z.groupby(['case','region']).size()
    expected={(True,'Plx'):39,(True,'Oblit'):37,(True,'Intima+Media'):36,(True,'Adventitia'):37,(False,'Intima+Media'):34,(False,'Adventitia'):28}
    audit=[dict(ipah=i,region=j,raw=n,article=expected.get((i,j),0),difference=n-expected.get((i,j),0)) for (i,j),n in counts.items()]
    checks=pd.DataFrame(audit)
    assert checks.article.sum()==211 and checks.difference.sum()==9 and checks.difference.min()>=0 and not z.flag.any()
    save(checks,'lesion_inventory')
    x=np.log2(1+e.div(z.total,axis=0)*1.e6)
    y=np.log2(1+e.div(z.q3,axis=0)*z.q3.median())
    t=z[z['case']&z.region.eq('Intima+Media')]
    assert len(t)==37 and counts[True,'Plx']==39
    rows=[]
    for name,v,genes in [('CPM',x,S),('Q3',y,S),('RUVIII_common6',a,[g for g in S if g!='LOX'])]:
        for high in ['Plx','Oblit']:
            values=[pairs(v,z,high,'Intima+Media',genes,[lab]) for lab in t.index]
            d=pd.DataFrame(values)
            assert d.n.eq(11).all()
            rows.append(dict(model=name,high=high,choices=len(d),min_delta=d['mean'].min(),max_delta=d['mean'].max(),min_p=d.p.min(),max_p=d.p.max(),positive_low=d.positive.min(),positive_high=d.positive.max()))
    save(rows,'lesion_subset')
    # One IPAH donor and one control have regions marked Lymph. These do not support a group test.
    markers={'chemokines':['CCL19','CCL20','CCL21','CXCL13'],'lymphotoxins':['LTA','LTB'],'B_cell':['CD79A','MS4A1','CD19'],'T_cell':['CD3D','CD3E','TRAC']}
    out=[]
    for name,panel in markers.items():
        assert set(panel)<=set(e)
        for high in ['Plx','Oblit','Adventitia']:
            unit=z['case']&z.region.eq(high)
            row=pairs(x,z,high,'Intima+Media',panel)
            row['mapping']=name;row['genes']=' '.join(panel);row['high']=high
            row['n_regions']=unit.sum()
            fraction=e.loc[unit,panel].gt(z.loc[unit,'noise'],axis=0).mean(axis=0)
            row['mean_detection']=fraction.mean()
            row['min_detection']=fraction.min()
            out.append(row)
    result=pd.DataFrame(out)
    result['holm']=multipletests(result.p,method='holm')[1]
    save(result,'lesion_immune')
if __name__=='__main__':main()
