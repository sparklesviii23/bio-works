"""Generate the manuscript ledger, the bibliography and the evidence index."""
from pathlib import Path
import re,csv,html,unicodedata
from collections import Counter,OrderedDict
from sources import sources,write_sources
P=Path('paper');G=P/'generated';S=P/'sections'
LAYER=[6,12,19,25,29,33,37,40]
classes={'P':'Proof','X':'Counterexample','R':'Reproduction','E':'Estimate','U':'Open question'}

def tex(s):
    s=unicodedata.normalize("NFC",s)
    return ''.join({'ń':r"\'{n}",'%':r'\%','#':r'\#','&':r'\&','_':r'\_','<':r'$<$','>':r'$>$','−':r'$-$','≤':r'$\le$','≥':r'$\ge$','✓':r'$\checkmark$','×':r'$\times$','β':r'$\beta$','α':r'$\alpha$','τ':r'$\tau$','ρ':r'$\rho$','·':r'\textperiodcentered{}','±':r'$\pm$','²':r'$^2$','°':r'$^\circ$','~':r'$\sim$','^':r'\textasciicircum{}','{':r'\{','}':r'\}','\\':r'\textbackslash{}'}.get(t,t) for t in s)

def citations(t):
    return list(dict.fromkeys(k.strip() for m in re.findall(r'\\cite(?:\[[^]]*\])?\{([^{}]*)\}',t) for k in m.split(',')))

def remove_tex(t):
    for _ in range(4):t=re.sub(r'\\[a-zA-Z]+\{([^{}]*)\}',r'\1',t)
    return t.replace('$','').replace('\\%','%').replace('\\_','_').replace('~',' ')

def writecsv(file,rows):
    with open(Path("results",file+".csv"),"w",newline="") as stream:
        w=csv.DictWriter(stream,fieldnames=rows[0]);w.writeheader();w.writerows(rows)

def item(key,meta):
    title,url=sources[key]
    z=meta.get(key)
    if key=='kremerdata':z=None
    pref='';end=''
    if z:
        a=z.get('authors','').strip().strip('.').split(', ')
        if len(a)>3:a=a[:3]+['et al']
        if a and a[0]:
            pref=tex(', '.join(a))+r'. '
        title=z['title'].strip().rstrip('.')
        venue=z['journal'].strip().rstrip('.')
        if venue:end=r' \emph{'+tex(venue)+'}.'
        if z['year']:end+=' '+tex(z['year'])+'.'
        if z['doi']:end+=' '+r'\url{https://doi.org/'+z['doi']+'}.'
        elif z['identifier']:end+=' '+tex(z['identifier'])+'.'
    if url.startswith('https:'):
        desc=r'\href{'+url+'}{'+tex(title)+r'}.'
        if not z and key.isdigit():end=r' NCBI Gene Expression Omnibus.'
        elif not z:end+=r' \url{'+url+'}.'
    else:
        desc=tex(title)+r'. \nolinkurl{'+url+'}.'
    return r'\bibitem{'+key+'} '+pref+desc+end

def index(partial=False):
    G.mkdir(exist_ok=True,parents=True)
    write_sources()
    src=Path("input/atlas.txt").read_text().splitlines()
    titles={int(m[1]):m[2] for l in src if (m:=re.match(r'^(\d+)\. \*\*(.*?)\*\*',l))}
    assert sorted(titles)==list(range(1,41))
    tabs={int(r['topic']):r['tables'].split() for r in csv.DictReader(open(P/'tables.tsv'),delimiter='\t')}
    refs={r['key']:r for r in csv.DictReader(open('audit/references.csv'))}
    topics=[];checks=[];links=[]
    for i in range(1,41):
        s=S/f'{i:02}.tex'
        if partial and not s.exists():continue
        txt=s.read_text();q=s.with_suffix('.psv').read_text().strip().splitlines()
        assert txt.startswith('\\topic{'+str(i)+'}{'),s
        title=remove_tex(txt.splitlines()[0].split('}{',1)[1][:-1])
        cites=citations(txt)
        assert cites and all(c in sources for c in cites),(s,[c for c in cites if c not in sources])
        assert all(Path('results',k+'.csv').exists() for k in tabs[i]),s
        assert any(t.startswith('U|') for t in q) and len(q)>=3,s
        row=dict(topic=i,group=1+sum(i>x for x in LAYER),subject=title,source_title=titles[i],section_file=str(s),citations=' '.join(cites),tables=' '.join(tabs[i]))
        topics.append(row)
        for j,r in enumerate(q,1):
            t,k,v=r.split('|')
            assert t in classes and k.endswith('?') and v.endswith('.'),r
            checks.append(dict(id=f'{i}.{j}',topic=i,type=t,status=classes[t],question=k,result=v))
        for t in tabs[i]:links.append(dict(topic=i,table=t+'.csv'))
    if not partial:
        writecsv('topics',topics);writecsv('claims',checks);writecsv('evidence',links)
    rows=[r'''\section{Claim ledger}\label{sec:ledger}
Each row gives a separate claim.
The first number is the question number in the supplied list.
The page number gives the start of the corresponding section.
The letter specifies the type of evidence.

\begin{description}[leftmargin=2.2em,style=nextline]
\item[P] A proof establishes the claim under the stated assumptions.
\item[X] A counterexample disproves a general claim.
\item[R] A calculation reproduces a result from a source.
\item[E] A measurement or a numerical model gives an estimate.
\item[U] The available evidence leaves the question open.
\end{description}

\begingroup\footnotesize
\setlength{\tabcolsep}{3.3pt}
\renewcommand{\arraystretch}{1.15}
\begin{longtable}{@{}r c L{.297\linewidth} L{.500\linewidth} r@{}}
\toprule
No. & Type & Question & Result or limit & Page \\
\midrule
\endfirsthead
\toprule
No. & Type & Question & Result or limit & Page \\
\midrule
\endhead
\bottomrule
\endfoot
''']
    for k in checks:
        n=str(k['topic'])
        rows.append(r'\hyperref[topic:'+n+']{'+k['id']+'} & '+k['type']+' & '+tex(k['question'])+' & '+tex(k['result'])+r' & \pageref{topic:'+n+r'} \\[2pt]')
    rows.append(r'\end{longtable}'+'\n'+r'\endgroup')
    (G/'ledger.tex').write_text('\n'.join(rows)+'\n')
    main=(P/'main.tex').read_text()
    order=[]
    for name in re.findall(r'\\input\{(sections/[^}]+)\}',main):
        f=P/name
        if not partial or f.exists():order.extend(citations(f.read_text()))
    order=list(dict.fromkeys(order))
    assert all(o in sources for o in order),[k for k in order if k not in sources]
    bib=[r'\begin{thebibliography}{999}',r'\addcontentsline{toc}{section}{References}',r'\small']+[item(o,refs) for o in order]+[r'\end{thebibliography}']
    (G/'refs.tex').write_text('\n\n'.join(bib)+'\n')
    print(len(topics),'questions,',len(checks),'claims,',len(order),'references,',len({q['table'] for q in links}),'tables')
    print(dict(Counter(o['type'] for o in checks)))
    return topics,checks

if __name__=='__main__':index()

