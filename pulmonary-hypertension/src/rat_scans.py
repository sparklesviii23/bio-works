"""Sensitivity of optical summaries in published scans to unreported lane links."""
import zipfile,itertools,math
from io import BytesIO
from PIL import Image
from common import np,pd,save
from geo import grab

def load():
    p=grab('https://pmc-oa-opendata.s3.amazonaws.com/PMC11608234.1/41598_2024_79029_MOESM1_ESM.docx')
    with zipfile.ZipFile(p)as z:
        for i in range(7,19):
            path="word/media/image%d."%i+("jpeg"if i==18 else"png")
            im=Image.open(BytesIO(z.read(path))).convert("RGBA")
            w=Image.new("RGB",im.size,"white")
            w.paste(im,mask=im.getchannel("A"))
            yield i,np.array(w)

def values(image,row,s,t,mode,dx=0,dy=0):
    w=round(row.half_width*s)
    h=round(row.half_height*t)
    z=[]
    for pair in row.coordinate_pairs.split():
        x,y=map(int,pair.split(","))
        x+=dx;y+=dy
        assert x-w>0 and y-2*h>0
        data=image[y-2*h:y+2*h+1,x-w:x+w+1,:]
        assert data.shape==(4*h+1,2*w+1,3)
        good=np.ptp(data,axis=2)<25
        gray=np.mean(data,axis=2)
        core=gray[h:3*h+1,:]
        assert np.mean(good[h:3*h+1,:])>.95
        sel=good&(np.abs(np.arange(-2*h,2*h+1))[:,None]>=1.25*h)
        assert np.sum(sel)>h*w
        # A local, common brightness level at both sides. No conversion to molecular abundance.
        back=np.median(gray[sel])
        if mode=="linear":
            value=np.maximum(0,(back-core)/max(back,1))
        else:
            value=np.maximum(0,np.log((back+1)/(core+1)))
        assert np.isfinite(value).all() and value.mean()>0
        z.append((value.mean(),np.mean(core<=2),np.mean(core>=253)))
    return np.array(z)

def limits(x,y,k):
    lo=np.mean(np.sort(x)[:k]/np.sort(y)[-k:])
    hi=np.mean(np.sort(x)[-k:]/np.sort(y)[:k][::-1])
    assert 0<lo<=hi+1e-10
    return lo,hi

def compare():
    rng=np.random.default_rng(20261216)
    checks=[]
    for n,m in itertools.product(range(1,6),repeat=2):
        a,b=rng.uniform(.01,1,size=(2,5))
        x=a[:n];y=b[:m]
        for k in range(1,min(n,m)+1):
            values=[sum(x[i]/y[j]for i,j in zip(c,t))/k for c in itertools.combinations(range(n),k)
                         for t in itertools.permutations(range(m),k)]
            lo,hi=limits(x,y,k)
            assert max(abs(min(values)-lo),abs(max(values)-hi))<1e-12
            checks.append(dict(n=n,m=m,k=k,total=len(values),formula_low=lo,formula_high=hi,low=min(values),high=max(values)))
    save(checks,"rat_scan_test")

def run():
    data=pd.read_table("input/scan_centers.tsv")
    a=dict(load())
    rows=[];ratios=[]
    for w,h,mode in itertools.product([.7,1.],[.8,1.,1.2],['linear','log']):
        d={}
        for q in data.itertuples():
            z=values(a[q.image],q,w,h,mode)
            grid=np.array([values(a[q.image],q,w,h,mode,dx,dy)[:,0] for dx,dy in itertools.product(range(-2,3),repeat=2)])
            d[q.model,q.protein,q.group]=(z[:,0],grid.min(0),grid.max(0))
            rows.append(dict(panel=q.image,model=q.model,assay=q.protein,group=q.group,width=w,height=h,mode=mode,
                             lanes=len(z),average_signal=z[:,0].mean(),dark_clipping=z[:,1].mean(),light_clipping=z[:,2].mean()))
        for model in ["MCT","SuHx"]:
            for name,top,base in [('AMPK','pAMPK','AMPK'),('mTOR','pmTOR','mTOR'),('SERCA2','SERCA2','GAPDH')]:
                for label in ["cap five","maximum"]:
                    record={}
                    for tag in ["case","control"]:
                        x,xl,xh=d[model,top,tag];y,yl,yh=d[model,base,tag]
                        k=min(len(x),len(y))
                        if label=="cap five":k=min(5,k)
                        lo,hi=limits(x,y,k)
                        record.update({tag+'_low_shift':limits(xl,yh,k)[0],tag+'_high_shift':limits(xh,yl,k)[1],tag+'_top':len(x),tag+'_base':len(y),tag+'_k':k,tag+'_low':lo,tag+'_high':hi})
                    lower=record['case_low']/record['control_high']
                    upper=record['case_high']/record['control_low']
                    low2=record['case_low_shift']/record['control_high_shift']
                    high2=record['case_high_shift']/record['control_low_shift']
                    assert low2<=lower<=upper<=high2
                    ratios.append(dict(low_shift=low2,high_shift=high2,model=model,name=name,width=w,height=h,mode=mode,selection=label,
                        **record,low=lower,high=upper,direction='increase' if lower>1 else 'decrease'if upper<1 else 'both',
                        five_feasible=min(record['case_k'],record['control_k'])>=5))
    save(rows,"rat_scan_summary")
    save(ratios,"rat_scan_ratios")
    x=pd.DataFrame(ratios)
    s=x.groupby(["model","name","selection"],as_index=False).agg(
        control_top=("control_top","first"),control_base=("control_base","first"),case_top=("case_top","first"),case_base=("case_base","first"),
        trials=("low","size"),can_use_five=("five_feasible","min"),minimum=("low","min"),maximum=("high","max"),
        low_shift=('low_shift','min'),high_shift=('high_shift','max'),
        positive=("direction",lambda s:(s=="increase").sum()),negative=("direction",lambda s:(s=="decrease").sum()))
    save(s,"rat_scan_bounds")
    compare()
    print(s.query("selection=='cap five'").round(3).to_string(index=False))
if __name__=="__main__":run()
