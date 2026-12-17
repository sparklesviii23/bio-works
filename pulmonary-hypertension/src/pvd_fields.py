"""Test the public data dictionary and the dated specimen inventory. No participant rows."""
import hashlib
import html
import re
from pathlib import Path
import subprocess

from common import pd, save
from geo import grab

BASE = "https://biolincc.nhlbi.nih.gov/media/studies/pvdomics/"
DICT = "data_dictionary/PVDOMICS_2026a.pdf"
FORMS = "PVDOMICS_Case_Report_Forms.pdf"
SNAP = Path("input/pvd_inventory.tsv")


def inventory(raw):
    def cells(row):
        return [" ".join(html.unescape(re.sub(r"<[^>]*>", "", x)).split()) for x in
                re.findall(r"<t[dh]\b[^>]*>(.*?)</t[dh]>", row, re.S|re.I)]
    tables = [[cells(r) for r in re.findall(r"<tr\b[^>]*>(.*?)</tr>",t,re.S|re.I)]
              for t in re.findall(r"<table\b[^>]*>(.*?)</table>",raw,re.S|re.I)]
    assert "November 20, 2026" in raw
    for table in tables[:3]:
        assert sum(int(x[1]) for x in table[1:])==1193
    a=tables[3]
    counts={}
    for row in a[1:]:
        nn = [int(x.replace(",","")) if x!="." else 0 for x in row[1:]]
        assert sum(nn[:-1])==nn[-1]
        for k,v in zip(a[0][1:-1],nn[:-1],strict=True):
            if v: counts[(k,row[0])]=v
    out=[]
    for i,table in enumerate(tables[4:],start=1):
        lab = a[0][i]
        assert lab in table[0]
        for row in table:
            if len(row)==3 and row[0] and row[0] in [r[0] for r in a[1:]]:
                visit,n,mL=row
                v=counts.pop((lab,visit))
                out.append(dict(as_of="2026-11-20",type=lab,visit=visit,
                    subjects=int(n.replace(",","")),vials=v,mean_mL=float(mL)))
    assert not counts and len(out)==16
    return pd.DataFrame(out)


def official(path,digest):
    f=grab(BASE+path)
    assert hashlib.sha256(f.read_bytes()).hexdigest()==digest
    return subprocess.check_output(["pdftotext","-layout",f,"-"],text=True)


def dictionary():
    text=official(DICT,"120fb78fafb855b3b9184ca0db2957de18b4a3fc063ac9f791e7b427d0de62dc")
    form=official(FORMS,"c1e6309efb392bcd804ff70cdc3cd68e9887f30bd45797e4cb9ec777bf5aafd1")
    assert re.search(r"187\s+01/09/2023\s+Annual Follow-up",form)
    records=[]
    for page,body in enumerate(text.split("\f"),1):
        m=re.search(r"Data Set Name: +(\S+)",body)
        if m: name=m[1].removesuffix(".sas7bdat")
        for line in body.splitlines():
            p=re.match(r"^\s*(\d+)\s+(\S+)\s+(Num|Char)\s+(\d+)(.*)$",line)
            if p: records.append(dict(dataset=name,page=page,item=int(p[1]),field=p[2],
                    kind=p[3],length=int(p[4]),description=" ".join(p[5].split())))
    data=pd.DataFrame(records)
    out=[]
    for name,q in data.groupby("dataset",sort=False):
        assert q.item.tolist()==list(range(1,len(q)+1)) and q.field.is_unique
        out.append(dict(dataset=name,variables=len(q),start=q.page.min(),end=q.page.max(),
                    code_A=q.field.str.fullmatch(r"A\d+").sum(),
                    participant=int("pidd" in q.field.values),sample=int("sid" in q.field.values)))
    assert [a["variables"] for a in out]==[24,1709,10,1270,1271,1270,13]
    save(out,"pvd_files")
    roles={
        "link":"pidd sid aid sample_location time_point",
        "contact":"GENETIC_CONSENT",
        "blood":"RDW MCV PLT hgb_f200 ALB egfr egfr_raceneut PRO_BNPn",
        "ultrasound":"RVGLOB6n RVEF3Dn RVFACn RVFACC1n RVEDV3Dn RVESV3Dn TAPSEn",
        "MR":"mri_RVEDV mri_RVESV mri_RVEF",
        "catheter":"PA_SP_SPONT PA_SP_EXPIR PA_MP_MEAS_SPONT PA_MP_MEAS_EXPIR pvr_spont pvr_expir",
        "interval":"tim_enr_echo tim_enr_mri tim_enr_rhc tim_enr_sixmwt",
        "outcome":"death dthtx t_survenrdth t_enrtxdth tx_stat_excl",
    }
    look={v:r for r,k in roles.items() for v in k.split()}
    assert set(look)<=set(data.field)
    q=data[data.field.isin(look)].drop(columns="description").copy()
    q["role"]=q.field.map(look)
    save(q,"pvd_fields")
    vals=data.drop_duplicates("field").set_index("field")
    for f,m in {"RDW":"(%)","MCV":"(fL)","TAPSEn":"(cm)","GENETIC_CONSENT":"contacted",
            "ALB":"(g/dL)","PRO_BNPn":"(pg/ml)","time_point":"exercise","dthtx":"Transplant"}.items():
        assert m in vals.loc[f,"description"]
    terms=[r"blee\w*",r"ha?emorr\w*",r"BMP[ \-]?(?:9|10)",r"s?ALK[ \-]?1",r"GDF[ \-]?2",
            r"ACVRL1",r"collagen\w*",r"lysyl",r"NT[ \-]?pro[ \-]?BNP",r"RDW[ \-]?SD"]
    hits=[]
    for term in terms:
        n=len(re.findall(r"\b"+term+r"\b",text.replace("_"," "),re.I))
        hits.append(dict(pattern=term,n_matches=n))
    save(hits,"pvd_terms")


def run():
    dictionary()
    z=pd.read_csv(SNAP,sep="\t")
    f=Path("cache/geo/BioLINCC_2026a.source")
    if f.exists() and "November 20, 2026" in f.read_text():
        pd.testing.assert_frame_equal(inventory(f.read_text()),z)
    assert (z.subjects<=z.vials).all()
    ser="Venous Serum"
    ve="Venous EDTA Plasma"
    levels={(r.type,r.visit):r.subjects for r in z.itertuples()}
    pop={"C1 plasma":levels[ve,"C1"],"C1 serum":levels[ser,"C1"],
         "long plasma":levels[ve,"Longitudinal"],"long serum":levels[ser,"Longitudinal"],
         "metabolites":1108,"any image":979,"three images":479,
         "Group 1":353,"TOPMed":1176}
    out=[]
    for mix in ("C1 plasma+long plasma","C1 serum+long serum","long serum+long plasma",
                "metabolites+long plasma","any image+long plasma","three images+long plasma",
                "TOPMed+long plasma","TOPMed+C1 plasma+long plasma","TOPMed+metabolites+long plasma",
                "TOPMed+three images+long plasma+Group 1"):
        items=[pop[k] for k in mix.split("+")]
        for n in (1193,1195,1226):
            out.append(dict(sets=mix,common_universe=n,lower=max(0,sum(items)-n*(len(items)-1)),
                            upper=min(items)))
    save(out,"pvd_inventory")


if __name__=="__main__":
    run()
