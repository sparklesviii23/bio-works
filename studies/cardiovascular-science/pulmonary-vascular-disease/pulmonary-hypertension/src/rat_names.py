"""Independent sample-to-column check using submitted file names, without storing those names."""
from xml.etree import ElementTree as ET
from urllib.parse import urlencode
from rat_expression import workbook
from geo import pd,geo,grab
from common import save

def run():
    path=grab("https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=sra&id=34156578,34156577,34156576,34156575,34156574,34156573&retmode=xml","PRJNA1139786_sra.xml")
    f=ET.parse(path)
    url='https://www.ebi.ac.uk/ena/portal/api/filereport?'+urlencode(dict(accession='PRJNA1139786',result='read_run',fields='run_accession,experiment_accession,library_name,experiment_title,sample_alias,sample_title,run_alias,submitted_ftp',format='tsv'))
    record=pd.read_csv(grab(url,"PRJNA1139786_names.tsv"),sep="\t").set_index("run_accession")
    b,m=workbook()
    tab=pd.read_excel(geo(273007,'QuantMatrix.xlsx'),sheet_name=1,engine='calamine')
    labels=tab.iloc[:,0].str.extract(r"FG2015_(\d+)",expand=False)
    assert list(labels)==list(b.index)
    book={k:set(s.split()) for k,s in zip(labels,tab['fastq'])}
    assert len(book)==6 and all(len(s)==2 for s in book.values())
    rows=[]
    for v in f.findall('.//EXPERIMENT_PACKAGE'):
        sr=v.find('.//RUN')
        code=sr.get('accession')
        gsm=v.findtext('.//LIBRARY_NAME')
        assert record.at[code,'library_name']==gsm==m.at[code,"geo_accession"]
        assert record.at[code,'experiment_accession']==m.at[code,'experiment_accession']
        assert int(sr.get('total_spots'))==m.at[code,'read_count']
        names={q.get("filename").removesuffix(".gz")for q in v.findall(".//SRAFile") if q.get("filename","").startswith("FG2015_")}
        hits=[k for k in book if book[k]==names]
        assert len(hits)==1,(code,hits)
        rows.append(dict(run=code,geo=gsm,column=hits[0],file_matches=len(names),description=m.at[code,'column'],
                         expression_match=hits[0]==str(int(gsm[3:])-8416795+31)))
    rows=pd.DataFrame(rows).sort_values("geo")
    assert rows.column.to_list()==list(b.index)
    z=pd.read_csv('results/rat_pairs.csv')
    assert all(v.optimal.split()==list(b.index) and v.ties==1 and v.run_order.split()==list(rows.run)
               for v in z.itertuples())
    save(rows,"rat_files")

if __name__=="__main__":run()
