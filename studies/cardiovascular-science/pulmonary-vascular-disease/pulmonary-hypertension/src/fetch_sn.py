from geo import geo, meta, grab

d = meta(geo(345646))
for r in d.loc[d["qc status"] == "included", "supplementary_file_1"]:
    print(grab(r.replace("ftp://", "https://")), flush=True)
