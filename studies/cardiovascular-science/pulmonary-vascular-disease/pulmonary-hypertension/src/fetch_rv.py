from geo import geo

for s, f in [
    (345645, "gene_counts.csv.gz"),
    (345645, "subseries1_adult_bulk_surrogate_variables.csv.gz"),
    (345645, "transcript_to_gene.csv.gz"),
    (345643, "RV_Xenium_ambient_corrected_568651cells.rds"),
]:
    print(geo(s, f), flush=True)
