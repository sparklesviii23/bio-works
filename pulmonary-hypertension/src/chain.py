"""A research test of longitudinal record completeness. No network or individual export."""
from dataclasses import dataclass, replace
from math import isfinite,log10
from pathlib import Path
from csv import DictReader
from collections import Counter
import csv


def units():
    with Path("input/visit_units.tsv").open() as f:
        return {r["field"]:(r["unit"],r["group"]) for r in DictReader(f,delimiter="\t")}


FIELDS=units()
ENDPOINTS=("death","transplant","PH_admission","bleed")


@dataclass(frozen=True)
class Reading:
    site:str
    subject:str
    visit:str
    field:str
    method:str
    day:int
    known:int
    value:float|str|None
    unit:str
    reason:str=""


@dataclass(frozen=True)
class Outcome:
    site:str
    subject:str
    name:str
    through:int
    first:int|None
    definition:str
    verified:bool


@dataclass(frozen=True)
class Record:
    site:str
    subject:str
    confirmed_group:int
    genetic_result_reviewed:bool
    genetics_available:int|None
    observations:tuple[Reading,...]
    outcomes:tuple[Outcome,...]


def audit(c:Record,methods,definitions,span=7):
    """Fixed day-365 analysis. Outcomes are first post-landmark events to day 1095."""
    if set(methods)!=set(FIELDS) or set(definitions)!=set(ENDPOINTS):
        raise ValueError("Incomplete definition")
    if type(span)!=int or not 0<=span<=30:
        raise ValueError("Invalid span")
    bad=set()
    a={}
    if c.confirmed_group!=1: bad.add("wrong_group")
    if c.genetic_result_reviewed is not True or type(c.genetics_available)!=int or c.genetics_available>365:
        bad.add("no_genetic_result")
    if not c.site or not c.subject or any((x.site,x.subject)!=(c.site,c.subject) for x in c.observations+c.outcomes):
        return {"cross_link"},{}
    for r in c.observations:
        key=(r.visit,r.field)
        if key in a:bad.add("duplicate")
        if r.field not in FIELDS or r.visit not in ("initial","repeat"):
            bad.add("unknown_field")
            continue
        a[key]=r
        if type(r.day)!=int or type(r.known)!=int or r.known<r.day or r.known>365:bad.add("late_or_invalid")
        elif not ((-30<=r.day<=30) if r.visit=="initial" else (335<=r.day<=365)):bad.add("outside_visit")
        if r.unit!=FIELDS[r.field][0]:bad.add("unit")
        if not methods[r.field] or r.method!=methods[r.field]:bad.add("method")
        if r.value is None:
            bad.add("missing" if r.reason else "unexplained")
        elif r.reason:bad.add("ambiguous")
        elif r.field=="REGIMEN":
            if not isinstance(r.value,str) or not r.value.strip():bad.add("value")
        elif type(r.value) not in (float,int) or not isfinite(r.value) or (r.field not in ("WEDGE","MATRIX","TAPSE","PLT") and r.value<=0):
            bad.add("value")
        elif r.field in ("TAPSE","PLT") and r.value<0:bad.add("value")
    for v in ("initial","repeat"):
        if any((v,f) not in a for f in FIELDS):bad.add("incomplete")
        elif "late_or_invalid" not in bad:
            days=[a[v,f].day for f in FIELDS]
            if max(days)-min(days)>span:bad.add("span")
            blood={a[v,f].day for f,(_,k) in FIELDS.items() if k in ("blood","plasma")}
            if len(blood)!=1:bad.add("blood_date")
    b={r.name:r for r in c.outcomes}
    if set(b)!=set(ENDPOINTS) or len(b)!=len(c.outcomes): bad.add("endpoints")
    if bad:return bad,{}
    values={}
    for v in ("initial","repeat"):
        m={f:a[v,f].value for f in FIELDS}
        if m["RVEDV"]<=m["RVESV"] or m["SPAP"]<m["MPAP"]:bad.add("order")
        nt=log10(m["NT"])-log10(m["ALB"])
        rgr=m["RDW_SD"]/m["GFR"]
        if not isfinite(rgr):bad.add("ratio")
        values[v]=(nt,rgr)
    for k,r in b.items():
        if not definitions[k] or r.definition!=definitions[k] or r.verified is not True:
            bad.add("endpoint_definition")
        if type(r.through)!=int or r.through<365 or (k=="death" and r.through==365):
            bad.add("landmark")
        if r.first is not None and (type(r.first)!=int or type(r.through)!=int or not 365<r.first<=r.through):
            bad.add("endpoint_date")
    if bad:return bad,{}
    death=b["death"].first
    final=min(1095,death) if death is not None else 1095
    status={}
    for k,r in b.items():
        if death is not None and r.first is not None and r.first>death:bad.add("post_death")
        if r.first is not None and r.first<=final:status[k]="event"
        elif r.through<final:status[k]="censored"
        elif death is not None and death<=1095:status[k]="death_before_event"
        else:status[k]="observed_without_event"
    if bad:return bad,{}
    return set(),dict(ratios=values,events=status)


def totals(records,methods,definitions,span=7):
    """Return local counts. Suppression and data governance are external to this function."""
    seen=set()
    counts=Counter()
    for c in records:
        if (c.site,c.subject) in seen:raise ValueError("Repeated person within a site")
        seen.add((c.site,c.subject))
        counts["screened"]+=1
        bad,z=audit(c,methods,definitions,span)
        if bad:
            counts.update(sorted(bad))
            continue
        counts["landmark_eligible"]+=1
        if "censored" not in z["events"].values():counts["endpoints_known"]+=1
        for k,r in z["events"].items():counts[k+"_"+r]+=1
    return dict(counts)


def tests():
    # Dimensionless placeholders check the code paths only. No fitted biological values.
    methods={k:"frozen_"+k for k in FIELDS}
    definitions={k:"adjudicated_"+k for k in ENDPOINTS}
    rr=tuple(Reading("S","T",v,k,methods[k],t,t+1,
             {"REGIMEN":"A","RVEDV":2,"SPAP":2,"ALB":5,"NT":50,"RDW_SD":45,"GFR":90}.get(k,1),u)
             for v,t in [("initial",0),("repeat",350)] for k,(u,_) in FIELDS.items())
    ends=tuple(Outcome("S","T",k,1095,None,definitions[k],True) for k in ENDPOINTS)
    c=Record("S","T",1,True,350,rr,ends)
    def val(k,**kw):
        return replace(c,observations=tuple(replace(r,**kw) if r.field==k and r.visit=="repeat" else r for r in rr))
    def ev(k,**kw):
        return replace(c,outcomes=tuple(replace(r,**kw) if r.name==k else r for r in ends))
    scenarios=[
      ("complete",c,"ok"),("same local code at another site",val("NT",site="R"),"cross_link"),
      ("two people",val("NT",subject="Q"),"cross_link"),("duplicate",replace(c,observations=rr+(rr[-1],)),"duplicate"),
      ("absent assay",replace(c,observations=rr[:-2]),"incomplete"),("late",val("BMP9",known=366),"late_or_invalid"),
      ("inverted dates",val("BMP9",known=349),"late_or_invalid"),("wide",val("TAPSE",day=341),"span"),
      ("at span limit",val("RVEDV",day=343),"ok"),("wrong visit",val("RVEDV",day=30),"outside_visit"),
      ("distinct blood dates",val("GFR",day=349),"blood_date"),("albumin scale",val("ALB",unit="g/L"),"unit"),
      ("percent width",val("RDW_SD",unit="%"),"unit"),("centimetres",val("TAPSE",unit="cm"),"unit"),
      ("consent only",replace(c,genetic_result_reviewed=False),"no_genetic_result"),
      ("different case",replace(c,confirmed_group=4),"wrong_group"),
      ("plasma species",val("BMP10",method="other"),"method"),("matrix panel",val("MATRIX",method="post_hoc"),"method"),
      ("undefined ratio",val("GFR",value=0),"value"),("no albumin",val("ALB",value=None,reason="unavailable"),"missing"),
      ("no reason",val("NT",value=None),"unexplained"),("nonfinite",val("NT",value=float("nan")),"value"),
      ("pressure convention",val("MPAP",method="expiratory"),"method"),("volume order",val("RVESV",value=2),"order"),
      ("incomplete event list",replace(c,outcomes=ends[:-1]),"endpoints"),
      ("unverified bleed",ev("bleed",verified=False),"endpoint_definition"),
      ("at index",ev("death",first=365),"endpoint_date"),("censored",ev("bleed",through=870),"ok"),
      ("early loss",ev("death",through=360),"landmark"),("loss at day 365",ev("death",through=365),"landmark"),("at 3 years",ev("bleed",first=1095),"ok"),
      ("competing event",ev("death",first=430),"ok"),
      ("event after death",replace(c,outcomes=tuple(replace(t,first={"bleed":600,"death":500}.get(t.name)) for t in ends)),"post_death")]
    rows=[]
    for label,q,target in scenarios:
        bad,res=audit(q,methods,definitions)
        assert (not bad if target=="ok" else target in bad),(label,bad)
        if res:
            for nt,rgr in res["ratios"].values():assert abs(nt-1)<1e-14 and rgr==.5
            if label=="censored":assert res["events"]["bleed"]=="censored"
            if label=="at 3 years":assert res["events"]["bleed"]=="event"
            if label=="competing event":assert res["events"]["bleed"]=="death_before_event"
        rows.append(dict(synthetic_case=label,expected=target,observed=" ".join(sorted(bad)) or "ok"))
    assert totals([c],methods,definitions)["endpoints_known"]==1
    try:totals([c,c],methods,definitions)
    except ValueError:pass
    else:raise AssertionError
    with Path("results/chain_tests.csv").open("w") as w:
        wr=csv.DictWriter(w,fieldnames=rows[0],lineterminator="\n")
        wr.writeheader()
        wr.writerows(rows)


if __name__=="__main__":
    tests()
