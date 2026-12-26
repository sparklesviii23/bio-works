"""Registry snapshot. No outcomes are imputed to an incomplete study."""
from geo import grab
from common import np,save,stats
import json

def main():
    rows=[]
    for number,N,design,dt in [
        ("07700303",78,"PARALLEL","2026-12-02"),
        ("07266519",25,"SINGLE_GROUP","2026-11-19"),
        ("07357974",15,"SINGLE_GROUP","2026-12-14"),
        ("07487441",30,"OBSERVATIONAL","2026-03-23")]:
        key="NCT"+number
        j=json.loads(grab("https://clinicaltrials.gov/api/v2/studies/"+key,key+".json").read_bytes())
        h=j["protocolSection"]; d=h["designModule"]
        st=h["statusModule"]
        primary=h["outcomesModule"]["primaryOutcomes"]
        assert d["enrollmentInfo"]["count"]==N
        assert d["designInfo"].get("interventionModel",d["studyType"])==design
        assert st["lastUpdatePostDateStruct"]["date"]==dt and not j["hasResults"],"Registry has changed. Check the version and the trial outcomes."
        if number=="07700303":
            assert d['designInfo']['allocation']=='RANDOMIZED'
            assert '24 Weeks' in primary[0]['measure'] and 'mPAP' in primary[0]['measure']
            assert 'Death or Clinical Worsening' in h["outcomesModule"]["secondaryOutcomes"][0]['measure']
        rows.append(dict(identifier=key,name=h["identificationModule"].get('acronym',''),study=d['studyType'],
                         design=design,planned=N,registry_date=dt,status=st["overallStatus"],
                         results_posted=j['hasResults'],primary_count=len(primary)))
    save(rows,"study_status")
    trials=[]
    for k in (7,14,25,39,58,59,78):
        one=1-.05**(1/k)
        two=1-.025**(1/k)
        assert np.isclose(two,stats.binomtest(0,k).proportion_ci().high)
        trials.append(dict(observed_events=0,n=k,upper_one_sided=one,upper_two_sided=two))
    save(trials,"zero_event_precision")
if __name__=="__main__":main()
