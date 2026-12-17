"""Exchangeable pole labels in two-component affinity fits."""
from affinity import bound,save,Q,ONE
from geo import grab
import itertools
from xml.etree import ElementTree as ET


def source():
    path=grab("https://pmc-oa-opendata.s3.amazonaws.com/PMC7614001.1/PMC7614001.1.xml")
    t=ET.parse(path)
    def table(i):
        return [[" ".join("".join(c.itertext()).split()) for c in r]
            for r in t.findall(".//table-wrap")[i-1].findall(".//tr")]
    data=table(2); mixed=table(3)
    assert data[1][2].startswith("ALK2")
    names=["BMPR-II","ACTR-IIA","ACTR-IIB"]
    assert names==data[-5][1:]==mixed[1][1:]
    def measurement(token):
        a,b=map(Q,token.split(" ± "))
        assert 0<b<a
        return [a,b]
    for i in range(3):
        ligand=data[2+i][0]
        assert ligand==mixed[3+i][0]==data[-4+i][0]
        alone=[measurement(w) for w in [data[2+i][2]]+data[-4+i][1:]]
        together=[measurement(w) for w in mixed[3+i][1:]]
        yield ligand,names,alone,together


def run():
    opt=[];poles=[];proof=[]
    for ligand,names,indiv,dual in source():
        for j,h in enumerate(names):
            for form,u,v in [("single",indiv[0],indiv[j+1]),("dual",dual[2*j],dual[2*j+1])]:
                poles.append(dict(ligand=ligand,partner=h,source=form,a=float(u[0]),sd1=float(u[1]),b=float(v[0]),sd2=float(v[1])))
        for d in [0,1,2]:
            for relative in [0,1]:
                for group in [[0],[1],[2],[0,1,2]]:
                    choices=[]
                    for bits in itertools.product((0,1),repeat=len(group)):
                        values=[]
                        def add(a,b,x):
                            m,e=x
                            lo=m-d*e
                            hi=m+d*e
                            values.append(("s"+str(a),b,hi,1))
                            if lo>0:values.append((b,"s"+str(a),1/lo,1))
                        add(0,"ALK2",indiv[0])
                        for j,b in zip(group,bits):
                            add(0,names[j],indiv[j+1])
                            add(relative*(j+1),"ALK2",dual[2*j+b])
                            add(relative*(j+1),names[j],dual[2*j+1-b])
                        t,z=bound(values)
                        k="".join(map(str,bits))
                        choices.append((t["high"],k,t))
                        proof.append(dict(ligand=ligand,partner=names[group[0]] if len(group)==1 else "all",
                            freedom=relative,sd=d,assignment="b"+k,**t,
                            solution=" ".join(a+"="+str(b) for a,b in sorted(z.items()))))
                    _,k,t=min(choices)
                    opt.append(dict(ligand=ligand,partner=names[group[0]] if len(group)==1 else "all",
                        freedom=relative,sd=d,assignment="b"+k,possible=int(t["high"]==1),**t))
    save(poles,"binding_poles")
    save(opt,"binding_mixed")
    save(proof,"binding_enumeration")


if __name__=="__main__":
    run()
