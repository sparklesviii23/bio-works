"""Necessary precision bounds for the arm-logit interpretation of Table 1."""
from trial_review import publication,data,table
from fractions import Fraction as F
import math
from common import np,pd,stats,save

def displays():
    rows=publication(8556931).findall('.//table-wrap')[0].findall('.//tr')[5:]
    assert len(rows)==20
    for j,row in enumerate(rows):
        t=table(row);v,p=map(lambda z:F(z.replace('−','-')),t[-3:-1])
        x=['mPAP','PVR','RAP','CI','Y1'][j%5];name='Y'+str(2+j//5)
        yield name,x,v,p

def floor_tail(zsq):
    # For 0 <= t <= z, e^(-t^2/2) is bounded by the even Taylor polynomial.
    # Integrate up to an upper bound on z. The derivative of the integral is positive.
    q=10**14
    z=F(math.isqrt(int(zsq*q*q))+1,q)
    assert z>=0 and z*z>=zsq
    c=F("0.797885")
    assert c*c*F("3.14159")>2
    if z>5:return F(0)
    top=sum((-z*z/2)**j/(math.factorial(j)*(2*j+1)) for j in range(41))*z
    return max(0,1-c*top)

def certify(d,name,x,b,p,source,tol):
    # Every arm carries at most the information allowed by adding half a
    # count to each cell. The 'any' bound allows every count from 0 to n.
    xw=[]
    for row in d.dropna(subset=[x]).itertuples():
        v=F(str(getattr(row,x)))
        n=row.n
        if source=='any':
            w=F(n+1,4)
        else:
            if source=='row maximum':
                vals=[getattr(row,name) for name in ['Y2','Y3','Y4','Y5']]
                valid=[q for q in vals if np.isfinite(q)]
                if not valid:
                    xw.append((v,F(n+1,4)));continue
                k=int(max(valid));assert k*2<=n
            else:
                e=getattr(row,source)
                if not np.isfinite(e): continue
                k=int(e); assert k==e
            w=F((2*k+1)*(2*(n-k)+1),4*(n+1))
        xw.append((v,w))
    centre=sum(v*w for v,w in xw)/sum(w for v,w in xw)
    info=sum(w*(abs(v-centre)+tol)**2 for v,w in xw)
    e=F(1,20000)
    pmin=floor_tail((abs(b)+e)**2*info)
    implied=float(abs(b)+e)/stats.norm.isf(float(p+e)/2)
    return dict(outcome=name,x=x,count_source=source,x_error=float(tol),
            arms=len(xw),display_slope=float(b),display_p=float(p),
            se_allowed_max=implied,se_needed_min=1/np.sqrt(float(info)),
            information_upper=float(info),p_lower=float(pmin),incompatible=pmin>p+e)

def main():
    d,_=data()
    cert=[]
    for y,x,b,p in displays():
        for source in ['Y2','Y3','Y4','Y5','row maximum','any']:
            for tol in (F(0),F(1,20) if x=='CI' else F(1,2)):
                c=certify(d,y,x,b,p,source,tol)
                cert.append(c)
                if y==source=='Y4' or (y=='Y5' and x=='RAP' and (not tol or source!='any')):
                    assert c['incompatible']
    out=pd.DataFrame(cert)
    save(out,'trial_information')
    print(out.query('(outcome=="Y4" and count_source=="Y4" and x_error>0) or (outcome=="Y5" and x=="RAP" and count_source=="any")')[['x','se_allowed_max','se_needed_min','p_lower','incompatible']])
if __name__=="__main__":
    main()

