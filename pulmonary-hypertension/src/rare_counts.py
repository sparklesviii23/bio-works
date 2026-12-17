"""Aggregate count checks for Dutch panel testing and the PAH Biobank.
Data transcribed from PMC7602048, Figure 1 and Table 1, and PMID 40878867, Figure 1.
"""
from common import np, pd, stats, save

def fisher(k, n, j, m):
    table = np.array([[k,n-k],[j,m-j]])
    exact=stats.fisher_exact(table).pvalue
    pearson=stats.chi2_contingency(table,correction=False).pvalue
    odds=stats.contingency.odds_ratio(table)
    lower, upper=odds.confidence_interval()
    return dict(case_count=k,cases=n,reference_count=j,reference_n=m,carrier_fraction_ratio=(k/n)/(j/m),conditional_OR=odds.statistic,lower=lower,upper=upper,Fisher_two_sided=exact,Pearson=pearson)

def main():
    rows=[]
    for group,k,n,j,m in [('germline_EUR',6,1832,6,7509),('germline_or_somatic_all',33,2572,613,141456)]:
        for i in range(k):
            # A downward reclassification in the case group. Denominators remain fixed.
            x=fisher(k-i,n,j,m)
            rows.append(dict(group=group,reclassified=i,**x))
            if x['Fisher_two_sided']>=.05:break
    df=pd.DataFrame(rows)
    assert round(df.iloc[0].Fisher_two_sided,3)==.018
    assert np.isclose(df[df.group=='germline_or_somatic_all'].iloc[0].Pearson,1.65e-10,rtol=.005,atol=0)
    save(df,'rare_counts')
    summary=[]
    for s,k,n in [('all',32,126),('initial_two_genes',22,70),('previous_negative_panel_extension',3,28),('new_referral_panel',7,56),('panel_either_route',10,84),('non_BMPR2_in_panel',6,84),('non_BMPR2_in_all_observed',6,126),('family_positive',9,17),('family_negative',13,68),('family_missing_or_other',10,41),('IPAH',30,114),('PVOD',2,12)]:
        ci=stats.binomtest(k,n).proportion_ci()
        summary.append(dict(group=s,positive=k,tested=n,fraction=k/n,low=ci.low,high=ci.high))
    save(summary,'dutch_yields')
    # Primary recorded diagnosis by the same sequential testing rules. 20 previously negative persons had no expanded test.
    missing=48-28
    r=[dict(additional_positive=k,missing=missing,missing_fraction=k/missing,non_BMPR2=(6+k)/126,any_cause=(32+k)/126,non_BMPR2_given_no_recorded_BMPR2=(6+k)/100) for k in range(missing+1)]
    assert [x['additional_positive'] for x in r if .15<=x['non_BMPR2']<=.20]==list(range(13,20))
    save(r,'dutch_missing')
if __name__=='__main__':
    main()
