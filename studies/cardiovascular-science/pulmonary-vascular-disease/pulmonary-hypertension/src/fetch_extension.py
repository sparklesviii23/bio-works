from geo import *

NEW = {
    272776: "gene_fpkm.txt.gz",
    325715: "FPKM_allSamples.csv.gz",
    325416: "mature_counts-allSamples.csv.gz",
    317316: "raw_counts_All_Samples.txt.gz",
    293580: "RAW.tar",
    335339: "mRNA_Profiling.xlsx",
}


def source(n):
    return geo(n, NEW[n])


if __name__ == "__main__":
    for n in NEW:
        print(geo(n), source(n), flush=True)
