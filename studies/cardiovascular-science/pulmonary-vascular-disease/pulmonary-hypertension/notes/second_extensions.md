# Further tests after the new data survey

GSE236251 has 15 PH-LHD artery samples, 5 LHD without PH, 8 donors. The prespecified contrast in this additional series is PH-LHD versus LHD without PH. Score the same seven transcripts on log2(CPM + 1), with exact label permutations and age and sex sensitivity. Donors are secondary. GSE229083 has 50 pre- and 50 postcapillary platelet samples, with no person-level arterial matching. Audit processing provenance, common feature availability and prediction on internal held-out blocks. Use a simple fixed regularized baseline and all filtered platelet genes, with training-only standardization. Check risk of batch leakage. No interpretation as true anatomical prediction or an externally validated diagnostic.

GSE335228 is a secondary check of transcript abundance for TGFBI and PUS7 in pulmonary fibrosis associated PH versus healthy lungs. This is separate from modification. Inspect donor-level coverage before using the pooled matrix.

The GSE335339 primary 11-site TGFBI contrast has now been calculated. Follow up with donor-mean signature tests, accounting for global shifts, depth and unrelated annotated sites. These checks are exploratory and do not replace the site-wise family. Use no sequence inference.
