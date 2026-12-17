"""Offline publication checks. No external data or network access required."""
import csv, hashlib, re
from collections import Counter
from pathlib import Path
from pypdf import PdfReader
import affinity_check, mixed_check, artery_check

def rows(name):
    with open('results/'+name+'.csv',newline='') as stream:
        return list(csv.DictReader(stream))

def main():
    topics=rows('topics')
    claims=rows('claims')
    assert [int(r['topic']) for r in topics]==list(range(1,41))
    assert Counter(r['type'] for r in claims)==dict(P=154,X=62,R=56,E=163,U=46)
    assert len({r['id'] for r in claims})==481
    labels={r['key'] for r in rows('sources')}
    for r in topics:
        src=Path(r['section_file'])
        assert src.is_file() and set(r['citations'].split())<=labels
        assert src.with_suffix('.psv').read_text().splitlines()==[
            '|'.join([v['type'],v['question'],v['result']]) for v in claims if v['topic']==r['topic']]
    tables={r['table'] for r in rows('evidence')}
    assert len(tables)==640
    assert all((Path('results')/t).stat().st_size>0 for t in tables)
    assert len(affinity_check.check())==408 and len(mixed_check.check())==24
    assert artery_check.check()==(111,1157,579,54846140,54846150)
    assert all(int(v['brute'])==int(v['extreme']) for v in rows('mirna_assignment_test'))
    assert int(rows('gtex_primary')[0]['pairs'])==467
    assert all(abs(float(v['error']))<1e-8 for v in rows('artery_r'))
    for tag in ['Research','Methods']:
        pdf=PdfReader('output/pdf/PH-'+tag+'.pdf')
        assert len(pdf.pages)>10 and 'Pulmonary hypertension' in pdf.pages[0].extract_text()
        print(tag,len(pdf.pages),'pages')
    if Path('README.md').exists():
        s=Path('README.md').read_text()
        for link in re.findall(r'\]\(([^)]+)\)',s):
            assert Path(link.split('#')[0]).exists(),link
        assert not re.search(r'claude|codex|astra|anthropic|openai|chatgpt|llm|ai assistant|/Users/|\b(I|we|our)\b',s,re.I)
    print(len(topics),'questions,',len(claims),'claims,',len(tables),'linked tables. Checks passed.')

if __name__=='__main__':
    main()
