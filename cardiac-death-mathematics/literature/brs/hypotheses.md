# B-HYP • endpoint contrasts before any new fitting
Sun Dec 27 21:28:41 UTC 2026

Prior exposure as in research_logs/lock.md plus V1 Paper B. Literature is targeted replication and exploratory triangulation. No blinded or held-out human outcomes here. Predictions below apply to future independent evaluation. Separate stable substrate, momentary state, trigger, onset and sustained VF.

    ancestry, family → genotype G → excitability → A (activation) → recovery time T
                          ↓             ↓          ↘
    age, exposures → structure S → conduction      Y (endpoint)
                          ↓             ↓          ↗
    rate, autonomic state, drugs → intrinsic recovery R → T
    trigger + substrate + acute state → VF onset → VF persistence
    previous episodes → remodeling, treatment → S,A,R,Y at next visit
    ECG, family history, symptoms, access → diagnosis/referral → mapped
    geometry, signal quality, filtering → measured A*, T*, ECG*, observable episodes
    disease severity + duration + treatment → observable episodes

The graph is a union of possible arrows, indexed by time. S includes microarchitecture distinct from voltage proxies. A and R are latent local processes, represented here by excess delay and recovery duration/dispersion at fixed rate and load. T=A+R at a site with commensurate fiducials. Measured proxies include reconstructed timing, invasive electrograms, CMR, tissue, ECG and device logs. Conditioning on referral or map quality can induce associations. Treatment acts on several nodes and ascertainment. Common causes include state, ancestry, age and sex. Temporal order matters for mediation.

Use an endpoint-specific mean/link predictor b(X)+d A+r R+s S+c AR with separate upstream paths S→A,R and person effects. X includes shared design, state and trigger variables as appropriate. For variation the target is stable person differences in endpoint propensity after accounting for repeats. D0 sets r=s=c=0, R0 d=s=c=0. S0 requires an upstream structural lesion for the excess endpoint (possibly fully mediated), S+ tests extra conditional information s≠0. C0 requires both conditional electrical effects within the same people, C× additionally c≠0, C-S also requires structural effects. M0 is a stable mixture of disjoint pure D0/R0 classes with no joint effect in any person. M can include mixed classes. N is observational equivalence or insufficient precision under declared operators, nuisance and measurement errors. These models overlap. Dominance requires a prespecified contrast on comparable scales and support, e.g. change in standardized endpoint risk over matched physiological shifts. No threshold or transport population is available here. The table challenges strong restrictions, not mere presence. Positive effects require temporality and confounding control, nulls require equivalence margins and adequate power.

|Endpoint|D0 challenged by|R0 challenged by|S0 / S+ challenged by|C0 challenged by|M0 challenged by|N challenged by|
|---|---|---|---|---|---|---|
|Type 1 ECG|ST change tracking isolated R at fixed A|converse isolated A|pattern with intact tissue / no S increment beyond A,R|reproducible single-axis sufficiency with other axis inert|both independent ST responses in one person|independent prediction of state changes by one calibrated model only|
|Electrical substrate|independent duration gradient at matched activation explaining abnormal signal|independent block at matched recovery explaining signal|normal sensitive tissue assay / no conditional information|joint effect excluded on paired local maps|both local effects repeatedly in one heart|blinded orthogonal maps resolve competing latent states|
|VF initiation|R predicts first wavebreak at fixed A and trigger|A predicts onset at fixed R and trigger|onset without lesion / S adds nothing|one conditional effect excluded before onset|both independent onset effects in one person|preregistered prospective onset localization beats anatomy-preserving null and rivals|
|VF persistence|R alone alters subsequent duration given onset and A|A alone alters duration given onset and R|confirmed sustained VF without lesion / no S increment|one conditional duration effect excluded|within-person duration responds to both|independent prediction of later propagation and termination beyond onset|
|Between-person variation|stable R differences explain residual risk|stable A differences explain residual risk|reliable excess risk without lesion / no S contribution|only disjoint person-specific effects|reliable paired dual effects beyond cross-talk|repeat joint distributions separate stable classes from state variation|

Test within-person slopes and joint residuals across states, with family/site holdout, class stability and independent error calibration. Co-abnormality alone challenges only a mixture forbidding co-abnormal markers, not one with pure causal drivers and secondary changes. Distinguish S upstream by earlier tissue changes, S mediator by intervening temporal sequence, S consequence by appearance after events, and S marker by conditional prediction only. Failure of an insensitive assay is not evidence of absence. A selective causal contrast requires validated specificity or explicit bounds on off-pathway effects. No human perturbations proposed here.
