"""Reanalyse published HUVEC BMP9 and BMP10 contrasts with explicit selection and shared controls."""
import io,zipfile
from common import np,pd,stats,bh,save
from bmpdata import phospho

def read():
    with zipfile.ZipFile(phospho()) as z:
        with pd.ExcelFile(io.BytesIO(z.read('Table S3 .xlsx')),engine='calamine') as f:
            out=[]
            for j in range(3):
                ind=[0,2,8,12,16,20,13,17,21,14,18,22,15,19,23] if j==0 else [0,2,8,12,13,14]
                d=pd.read_excel(f,sheet_name=j,header=2 if j==0 else 0)
                assert [z.split('_')[1].lower() for z in d.columns[ind[3:6]]]==['bmp9','bmp10','bmp10']
                assert d.columns[ind[2]]=='Localization_probability'
                d=d.iloc[:,ind].copy()
                d.columns=['uid','gene','localization','b9','b10','diff','p9','p10','pdiff','q9','q10','qdiff','reported9','reported10','reporteddiff'][:len(ind)]
                assert d.uid.is_unique
                assert np.allclose(d.b10-d.b9,d['diff'],atol=1.e-9)
                out.append(d.set_index('uid'))
            return out
def metrics(a,b,group):
    r,p=stats.pearsonr(a,b)
    return dict(group=group,n=len(a),r=r,spearman=stats.spearmanr(a,b).statistic,same_sign=(np.sign(a)==np.sign(b)).mean(),median_abs_difference=np.median(abs(a-b)),rms_difference=np.sqrt(np.mean((a-b)**2)),rms_common=np.sqrt(np.mean(((a+b)/2)**2)))
def main():
    z,u,v=read();common=u.index.intersection(v.index)
    assert set(z.index)==set(u.index.union(v.index))
    assert [len(z),len(u),len(v),len(common)]==[12779,9891,10453,7565]
    tests=[]
    for suffix in ['9','10','diff']:
        s=z['diff'] if suffix=='diff' else z['b'+suffix]
        nominal=z['p'+suffix];q=z['q'+suffix]
        hits=z['reported'+suffix]
        assert np.all(hits==((abs(s)>=.1)&(q<.05)))
        whole=bh(nominal)
        tests.append(dict(contrast=suffix,n=len(z),p_lt05=(nominal<.05).sum(),published_adjusted_lt05=(q<.05).sum(),reported_flag=hits.sum(),min_p=nominal.min(),min_published_adjusted=q.min(),BH_single_family_min=np.min(whole),BH_single_family_lt05=(whole<.05).sum(),BH_and_threshold=((whole<.05)&(abs(s)>=.1)).sum(),median_abs_effect=np.median(abs(s)),fraction_ge_010=(abs(s)>=.1).mean()))
    save(tests,'bmp_phospho_tests')
    masks={'all':pd.Series(True,index=z.index),'either reported':z.reported9|z.reported10,'both reported':z.reported9&z.reported10,'neither reported':~(z.reported9|z.reported10),'localized >= .75':z.localization>=.75,'both tracks':z.index.isin(common)}
    co=[]
    for name,q in masks.items():
        w=z.loc[q]
        co.append(metrics(w.b9,w.b10,name))
    for label,q in [('gene means',z.groupby('gene')[['b9','b10']].mean()),('gene medians',z.groupby('gene')[['b9','b10']].median())]:
        co.append(metrics(q.b9,q.b10,label))
    save(co,'bmp_phospho_concordance')
    a=u.loc[common];b=v.loc[common]
    cross=[]
    for i,j in [('b9','b9'),('b10','b10'),('diff','diff'),('b9','b10'),('b10','b9')]:
        cross.append(metrics(a[i],b[j],f'TR1 {i} to TR2 {j}'))
    for i,q in [('TR1',a),('TR2',b)]:cross.append(metrics(q.b9,q.b10,i+' within'))
    save(cross,'bmp_technical')
    targets=[]
    for gene in ['SMAD1','SMAD5','SMAD9','SMAD2','SMAD3','YAP1','WWTR1','LOX','LOXL2','COL1A1','CCN2','CCN1','MAPK14']:
        q=z[z.gene==gene]
        targets.append(dict(gene=gene,n=len(q),reported9=q.reported9.sum(),reported10=q.reported10.sum(),direct=q.reporteddiff.sum(),median9=q.b9.median(),median10=q.b10.median(),min9=q.q9.min(),min10=q.q10.min(),min_direct=q.qdiff.min()))
    save(targets,'bmp_phospho_targets')
    # A null model with independent group estimates and shared subtractive control.
    examples=[]
    for v9,v10,vc in [(1,1,1),(.25,.2,.2),(1,1,4),(1,1,0)]:
        expected=vc/np.sqrt((v9+vc)*(v10+vc))
        examples.append(dict(var9=v9,var10=v10,var_control=vc,rho=expected))
    save(examples,'bmp_shared_control')
if __name__=='__main__':main()
