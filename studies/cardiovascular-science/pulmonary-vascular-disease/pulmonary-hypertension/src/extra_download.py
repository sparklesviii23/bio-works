from geo import *


def platform(s):
    s = "GPL" + str(s)
    return grab(
        "https://ftp.ncbi.nlm.nih.gov/geo/platforms/"
        + s[:-3]
        + "nnn/"
        + s
        + "/soft/"
        + s
        + "_family.soft.gz"
    )


if __name__ == "__main__":
    for s, k in [
        (256539, "matrix_raw.txt.gz"),
        (163456, "YAP_TAZ_processedRNAseqData.xlsx"),
        (243193, "PAEC_RNAseq_Counts_GEO1.09.11.23.csv.gz"),
        (243193, "PAEC_RNAseq_Counts_GEO2.09.11.23.csv.gz"),
    ]:
        print(geo(s, k), flush=True)
