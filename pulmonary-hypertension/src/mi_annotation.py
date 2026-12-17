"""Reference annotation and distinguishability of duplicate mature RNA profiles."""
from common import *
from geo import grab
from Bio import SeqIO
from difflib import SequenceMatcher
from itertools import combinations
import html,io,re,hashlib

digest={'22/mature':'3c521fc9bea3c7993e71cf188b11caf73e2d40ac83454e32876455317cc6d342',
        '22/hairpin':'57419931ac0421c5dcbe871128b48d4b2ee1af219313f6183388be8da9b52517',
        'current/mature':'25344bb92fd22aa332f862ede18b4c1f028e5924624fcc3c5f06de8e02607cfe',
        'current/hairpin':'4889d3752d4796dca53823ebeadb92b032191169b7e2e6f8a720df45bb5bd916'}

def reference(ver,kind):
    stem="https://www.mirbase.org/"+('download_version_files/22' if ver=='22' else 'download/CURRENT')
    p=grab(stem+"/"+kind+".fa",f"mirbase_{ver}_{kind}.fa")
    assert hashlib.sha256(p.read_bytes()).hexdigest()==digest[ver+'/'+kind], 'Reference changed. See archived digests.'
    s=p.read_text().strip()
    if s.startswith('<p>'):
        s=html.unescape(re.sub(r'<br\s*/?>','\n',s.removeprefix('<p>').removesuffix('</p>')))
    data=[t for t in SeqIO.parse(io.StringIO(s),'fasta') if t.id.startswith('hsa-')]
    assert len(set(q.id for q in data))==len(data)
    return {q.id:str(q.seq).upper() for q in data}

def rc(t):
    return t.translate(str.maketrans('AUGC','UACG'))[::-1]

def main():
    rows=[]; look=[]
    for ver in ['22','current']:
        m=reference(ver,'mature')
        h=reference(ver,'hairpin')
        assert len(m)>2500 and len(h)>1800
        for line in pd.read_csv(R/'valve_aliases.csv').labels:
            for a,b in combinations(line.split(' | '),2):
                u=m.get(a)
                v=m.get(b)
                z=dict(release='22' if ver=='22' else 'current',label_a=a,label_b=b,resolved=bool(u and v))
                if u and v:
                    same=SequenceMatcher(None,u,v).find_longest_match().size
                    rev=SequenceMatcher(None,u,rc(v)).find_longest_match().size
                    z.update(length_a=len(u),length_b=len(v),identical=u==v,common_forward=same,common_reverse=rev,
                        contains_forward=min(len(u),len(v))==same,contains_reverse=min(len(u),len(v))==rev,
                        both_in_same_precursor=sum(u in t and v in t for t in h.values()))
                rows.append(z)
        a,b=m["hsa-miR-550a-3p"],m["hsa-miR-550b-2-5p"]
        if ver=='22':assert a==rc(b) and len(a)==22
        else:assert a.find(rc(b))==2 and len(a)==23 and len(b)==18
        for k,rna in h.items():
            if 'mir-550' in k:
                look.append(dict(release=ver,reference=k,length=len(rna),
                            mature_A=a in rna,mature_B=b in rna,
                            antisense_A=rc(a) in rna,antisense_B=rc(b) in rna,
                            exact_reverse_partner=' '.join(k2 for k2,t in h.items() if t==rc(rna))))
    save(rows,"mirna_annotation")
    save(look,"mirna_precursors")

if __name__=="__main__":main()
