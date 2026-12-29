"""Public-source acquisition. Run separately from the frozen analysis."""

import os, subprocess, concurrent.futures as cf, json, zlib, hashlib, struct, gzip
from pathlib import Path
import pandas as pd
from urllib.parse import urlencode

ROOT = Path(__file__).resolve().parent
os.chdir(ROOT)
TMP = ROOT / ".tmp"
DATA = ROOT / "data"
TMP.mkdir(exist_ok=True)
DATA.mkdir(exist_ok=True)
genes = "ANO3 ATP11A ATP11C ATP8A1 ANO6".split()
evidence = "[OBSERVED HUMAN GENETICS]"


def get(key, url, byte_range=None):
    dst = TMP / key
    if not dst.exists():
        cmd = ["curl", "-sSfL", "--retry", "2", "--max-time", "90"]
        if byte_range:
            cmd += ["-r", str(byte_range[0]) + "-" + str(byte_range[1])]
        raw = subprocess.check_output([*cmd, url])
        dst.write_bytes(raw)
    raw = dst.read_bytes()
    (TMP / (key + ".source")).write_text(
        json.dumps(
            dict(
                key=key,
                url=url,
                byte_range=byte_range,
                bytes=len(raw),
                sha256=hashlib.sha256(raw).hexdigest(),
                evidence=evidence,
            )
        )
    )
    return raw


def gz(df, name):
    x = df.copy()
    x["evidence"] = evidence
    (DATA / (name + ".csv.gz")).write_bytes(gzip.compress(x.to_csv(index=False).encode(), mtime=0))


base = "https://gtexportal.org/api/v2/"


def gtex(arg):
    version, gene = arg
    g = json.loads(
        get(
            "gene_" + version + gene,
            base
            + "reference/gene?geneId="
            + gene
            + "&gencodeVersion="
            + dict(v10="v39", v8="v26")[version],
        )
    )["data"]
    g = next(t for t in g if t["geneSymbol"] == gene)
    eq = []
    for kind in ["independentEqtl", "singleTissueEqtl"]:
        r = json.loads(
            get(
                kind + version + gene,
                base
                + "association/"
                + kind
                + "?gencodeId="
                + g["gencodeId"]
                + "&datasetId=gtex_"
                + version
                + "&itemsPerPage=100000",
            )
        )
        assert r["paging_info"]["numberOfPages"] <= 1
        e = [
            {**a, "version": version, "gene": gene, "kind": kind}
            for a in r["data"]
            if a["tissueSiteDetailId"].startswith("Brain_")
        ]
        eq.extend(e)
        print(gene, version, kind, len(e), str(e[:1])[:410], flush=True)
    return dict(g, version=version), eq


def getgtex():
    with cf.ThreadPoolExecutor(6) as pool:
        out = list(pool.map(gtex, [(v, g) for v in ["v10", "v8"] for g in genes]))
    gz(pd.DataFrame([g for g, e in out]), "genes")
    gz(pd.DataFrame([i for g, e in out for i in e]), "eqtls")


fgbase = "https://storage.googleapis.com/finngen-public-data-r12/"
endpoints = ["G6_ALZHEIMER", "F5_ALZHDEMENT", "AD_EO_EXMORE", "AD_LO_EXMORE"]
gtbase = "https://storage.googleapis.com/adult-gtex/bulk-qtl/v10/single-tissue-cis-qtl/"
tarurl = gtbase + "GTEx_Analysis_v10_eQTL.tar"


def chromosomes(raw):
    a = gzip.decompress(raw)
    n = struct.unpack_from("<8i", a, 4)[-1]
    names = a[36 : 36 + n].decode().strip("\0").split("\0")
    offset = 36 + n
    out = {}
    for c in names:
        nb = struct.unpack_from("<i", a, offset)[0]
        offset += 4
        for i in range(nb):
            b, nk = struct.unpack_from("<Ii", a, offset)
            offset += 8 + 16 * nk
        ni = struct.unpack_from("<i", a, offset)[0]
        offset += 4
        out[c] = [e >> 16 for e in struct.unpack_from("<" + "Q" * ni, a, offset)]
        offset += 8 * ni
    return out


def tbi(bounds, chrom, a, b, url, key):
    arr = bounds[str(chrom)]
    i = (a - 1) // 16384
    j = (b - 1) // 16384 + 1
    assert 0 <= i <= j < len(arr)
    f = arr[i]
    l = arr[j] + 65535
    binstr = get(key, url, (f, l))
    output = b""
    while len(binstr) >= 18:
        n = int.from_bytes(binstr[16:18], "little") + 1
        if n > len(binstr):
            break
        output += gzip.decompress(binstr[:n])
        binstr = binstr[n:]
    return [
        s.decode().split("\t")
        for s in output.splitlines()[1:-1]
        if s.split(b"\t")[0].decode() == str(chrom) and a <= int(s.split(b"\t")[1]) <= b
    ]


def locs():
    return {
        r.geneSymbol: (r.chromosome[3:].replace("X", "23"), r.tss - 1100000, r.tss + 1100000)
        for r in pd.read_csv(DATA / "genes.csv.gz").iloc[:5].itertuples()
    } | {"APOE": ("19", 44908650, 44908900)}


def fg(ep):
    url = fgbase + "summary_stats/release/finngen_R12_" + ep + ".gz"
    ix = chromosomes(get("tbi_" + ep, url + ".tbi"))
    header = (
        zlib.decompressobj(31)
        .decompress(get("head_" + ep, url, (0, 3999)))
        .splitlines()[0]
        .decode()
        .strip("#")
        .split("\t")
    )
    output = []
    for gene, (chrom, a, b) in locs().items():
        z = pd.DataFrame(tbi(ix, chrom, a, b, url, "gw_" + ep + gene), columns=header)
        print(ep, gene, len(z), flush=True)
        z["gene"] = gene
        z["outcome"] = ep
        output.append(z)
    return pd.concat(output)


def gwas():
    from io import BytesIO

    n = pd.read_csv(BytesIO(get("pheno", fgbase + "finngen_R12_pheno_n.tsv")), sep="\t")
    gz(n[n.phenocode.isin(endpoints)], "samples")
    with cf.ThreadPoolExecutor(4) as pool:
        ys = pd.concat(pool.map(fg, endpoints))
    gz(ys, "raw_outcomes_TMP")


def eqtl():
    return (
        pd.read_csv(DATA / "eqtls.csv.gz").query("kind=='singleTissueEqtl'").reset_index(drop=True)
    )


def dynamic(row):
    from time import sleep

    params = dict(
        gencodeId=row.gencodeId,
        variantId=row.variantId,
        tissueSiteDetailId=row.tissueSiteDetailId,
        datasetId=row.datasetId,
    )
    key = (
        "dynamic_"
        + row.version
        + "_"
        + row.gene
        + "_"
        + row.tissueSiteDetailId
        + "_"
        + row.variantId
    )
    if not (TMP / key).exists():
        sleep(0.8)
    try:
        d = json.loads(get(key, base + "association/dyneqtl?" + urlencode(params)))
    except Exception as e:
        print(key, str(e)[:130], flush=True)
        return {}
    return {**params, **{k: v for k, v in d.items() if k not in ["genotypes", "data"]}}


def dyns():
    v = eqtl().sort_values("pValue")
    with cf.ThreadPoolExecutor(4) as pool:
        out = list(pool.map(dynamic, v.itertuples()))
    gz(pd.DataFrame([x for x in out if x]), "dynamic")


def foreign(arg):
    version, vid = arg
    key = "foreign_" + version + "_" + vid
    try:
        d = json.loads(
            get(
                key,
                base
                + "association/singleTissueEqtl?variantId="
                + vid
                + "&datasetId=gtex_"
                + version
                + "&itemsPerPage=100000",
            )
        )
        assert d["paging_info"]["numberOfPages"] <= 1
    except Exception as e:
        print(key, str(e)[:130], flush=True)
        return []
    return d["data"]


def external():
    v = eqtl().sort_values("pValue").groupby(["version", "gene", "tissueSiteDetailId"]).head(1)
    with cf.ThreadPoolExecutor(4) as pool:
        result = list(pool.map(foreign, sorted(set(zip(v.version, v.variantId)))))
    gz(pd.DataFrame([t for r in result for t in r]), "neighbors")


def func(row):
    c = row.chromosome[3:]
    url = f"https://rest.ensembl.org/overlap/region/human/{c}:{row.start}-{row.end}?feature=variation;content-type=application/json"
    key = "ensembl_" + row.geneSymbol
    result = json.loads(get(key, url))
    return [
        dict(
            gene=row.geneSymbol,
            chrom=c.replace("X", "23"),
            pos=x["start"],
            ref=x["alleles"][0],
            alt=x["alleles"][1],
            rs=x["id"],
            consequence=x["consequence_type"],
        )
        for x in result
        if x.get("consequence_type")
        in {
            "stop_gained",
            "missense_variant",
            "start_lost",
            "splice_donor_variant",
            "splice_acceptor_variant",
            "stop_lost",
        }
        and x["assembly_name"] == "GRCh38"
        and x["strand"] == 1
        and x["end"] == x["start"]
        and len(x.get("alleles", [])) == 2
        and all(a in ["A", "C", "G", "T"] for a in x["alleles"])
    ]


def coding():
    v = pd.read_csv(DATA / "genes.csv.gz").iloc[:5]
    with cf.ThreadPoolExecutor(3) as pool:
        out = list(pool.map(func, v.itertuples()))
    z = pd.DataFrame([t for r in out for t in r])
    gz(z, "candidate")
    print(z.groupby("gene").size())


def vep(row):
    from time import sleep

    url = (
        "https://rest.ensembl.org/vep/human/id/"
        + row.rs
        + "?content-type=application/json;canonical=1"
    )
    if not (TMP / ("vep_" + row.rs)).exists():
        sleep(0.4)
    d = json.loads(get("vep_" + row.rs, url))[0]
    assert d["assembly_name"] == "GRCh38" and d["start"] == row.pos and d["strand"] == 1
    return [
        dict(
            gene=row.gene,
            rs=row.rs,
            pos=row.pos,
            ref=row.ref,
            alt=row.alt,
            transcript=j.get("transcript_id"),
            canonical=j.get("canonical", 0),
            consequences="|".join(j["consequence_terms"]),
            aa=j.get("amino_acids"),
            position=j.get("protein_start"),
            impact=j.get("impact"),
        )
        for j in d["transcript_consequences"]
        if j.get("gene_symbol") == row.gene and j["variant_allele"] == row.alt
    ]


def vep_calls(extra=[]):
    y = pd.read_csv(DATA / "raw_outcomes_TMP.csv.gz", low_memory=False)
    cc = pd.read_csv(DATA / "candidate.csv.gz")
    v = y[y.outcome == endpoints[0]].merge(cc, on=["chrom", "pos", "ref", "alt", "gene"])
    rows = list(v.itertuples()) + list(extra)
    unique = {r.rs: r for r in rows}
    with cf.ThreadPoolExecutor(4) as pool:
        out = list(pool.map(vep, unique.values()))
    gz(pd.DataFrame([t for r in out for t in r]), "vep")


def acd():
    from types import SimpleNamespace
    from xml.etree import ElementTree as ET

    s = get("acd", "https://pmc-oa-opendata.s3.amazonaws.com/PMC11497727.1/PMC11497727.1.xml")
    row = next(r for r in ET.fromstring(s).iter("tr") if "rs7118826" in "".join(r.itertext()))
    cols = ["".join(i.itertext()).replace("‐", "-") for i in row.iter("td")]
    gz(
        pd.DataFrame(
            [cols], columns="rsid gene chromosome pos EA_NEA EAF beta pval I2 chisq hetp".split()
        ),
        "acd",
    )
    regions = json.loads(get("gtex_tissue", base + "dataset/tissueSiteDetail?datasetId=gtex_v10"))[
        "data"
    ]
    items = [
        SimpleNamespace(
            variantId=vid,
            version="v10",
            gene="ANO3",
            datasetId="gtex_v10",
            gencodeId="ENSG00000134343.14",
            tissueSiteDetailId=i["tissueSiteDetailId"],
        )
        for vid in ["chr11_26173988_C_G_b38", "chr11_26339669_G_A_b38", "chr11_26328673_G_A_b38"]
        for i in regions
        if i["tissueSiteDetailId"].startswith("Brain_")
    ]
    with cf.ThreadPoolExecutor(4) as pool:
        out = list(pool.map(dynamic, items))
    gz(pd.DataFrame([x for x in out if x]), "crossbrain")


def ld_gene(g):
    e = eqtl().query("gene==@g")
    vids = set(e.variantId)
    if g == "ANO3":
        vids.add("chr11_26173988_C_G_b38")
    c = e.chromosome.iloc[0][3:]
    path = fgbase + "ld_matrix/finngen_r12_chr" + c + "_ld.tsv.gz"
    ix = chromosomes(get("tbi_ld_" + c, path + ".tbi"))
    print("ld_gene", c, list(ix), flush=True)
    locs = sorted(set((int(v.split("_")[1]) - 1) // 16384 for v in vids))
    seen = {}
    pairs = []
    for i in locs:
        z = tbi(ix, list(ix)[0], i * 16384 + 1, i * 16384 + 16384, path, "ld_" + c + "_" + str(i))
        for _, _, x, y, r, r2 in z:
            x = x.replace("chr23_", "chrX_") + "_b38"
            if x in vids:
                seen[x] = seen.get(x, 0) + 1
                y = y.replace("chr23_", "chrX_") + "_b38"
                if y in vids:
                    pairs.append(dict(gene=g, left=x, right=y, r=r, r2=r2))
    print(c, len(seen), len(pairs), flush=True)
    return pairs, [dict(gene=g, variantId=v, partners=seen.get(v, 0)) for v in sorted(vids)]


def ld():
    with cf.ThreadPoolExecutor(5) as pool:
        out = list(pool.map(ld_gene, genes))
    gz(pd.DataFrame([i for k, _ in out for i in k]), "ld")
    gz(pd.DataFrame([i for _, k in out for i in k]), "ld_coverage")


bellbase = "https://ftp.ebi.ac.uk/pub/databases/gwas/summary_statistics/GCST90027001-GCST90028000/GCST90027158/"
bell_url = bellbase + "GCST90027158_buildGRCh38.tsv.gz"


def readbell():
    full = TMP / "bellfull"
    if not full.exists():
        subprocess.run(
            [
                "curl",
                "-sSfL",
                "--retry",
                "8",
                "--retry-all-errors",
                "--retry-delay",
                "2",
                "-o",
                str(full),
                bell_url,
            ],
            check=True,
        )
    with full.open("rb") as f:
        assert hashlib.file_digest(f, "md5").hexdigest() == "9d23b9ba23532da38ab83fb061bab18f"
    with full.open("rb") as f:
        h = hashlib.file_digest(f, "sha256").hexdigest()
    (TMP / "bellfull.source").write_text(
        json.dumps(
            dict(
                key="bellfull", url=bell_url, bytes=full.stat().st_size, sha256=h, evidence=evidence
            )
        )
    )
    sub = TMP / "bell.tsv"
    conditions = " || ".join(
        "($3==" + str(c) + " && $4>=" + str(a) + " && $4<=" + str(b) + ")"
        for c, a, b in locs().values()
    )
    if not sub.exists():
        r = subprocess.Popen(["gzip", "-dc", str(full)], stdout=subprocess.PIPE)
        with sub.open("wb") as f:
            subprocess.run(
                ["awk", "-F", "\t", "NR==1 || " + conditions],
                stdin=r.stdout,
                stdout=f,
                env=dict(os.environ, LC_ALL="C"),
                check=True,
            )
        assert r.wait() == 0
    z = pd.read_csv(sub, sep="\t", low_memory=False)
    print(z.groupby("chromosome").size())
    return z


def extract():
    bell = readbell()
    e = eqtl()
    el = set(e.pos)
    cand = pd.read_csv(DATA / "candidate.csv.gz")
    keys = el | set(cand.pos) | {26173988, 44908684, 44908822}
    y = pd.read_csv(DATA / "raw_outcomes_TMP.csv.gz", low_memory=False)
    gz(y[y.pos.isin(keys)], "finngen")
    b = bell[bell.base_pair_location.isin(keys)]
    gz(b, "bellenguez")
    m = cand.merge(
        b,
        left_on=["chrom", "pos", "rs"],
        right_on=["chromosome", "base_pair_location", "variant_id"],
    )
    matched = m[
        ((m.effect_allele == m.ref) & (m.other_allele == m.alt))
        | ((m.effect_allele == m.alt) & (m.other_allele == m.ref))
    ]
    vep_calls(list(matched.itertuples()))
    print("Bell VEP count", len(matched))


def sources():
    rows = [
        json.loads(i.read_text())
        for i in sorted(TMP.glob("*.source"))
        if i.name not in ["ld_11demo.source", "ld_head.source"]
    ]
    pd.DataFrame(rows).to_csv(DATA / "sources.csv", index=False)


if __name__ == "__main__":
    getgtex()
    external()
    dyns()
    acd()
    coding()
    gwas()
    ld()
    extract()
    sources()
    from local_coloc import acquire

    acquire()
    (DATA / "raw_outcomes_TMP.csv.gz").unlink()
