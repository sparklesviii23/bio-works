"""Spatial analysis of canonical ANO3, isoform and tag controls, and independent KCNT1 structures."""

from pathlib import Path
import itertools, json, re, sys, gzip
import pandas as pd
import numpy as np
from scipy.spatial import cKDTree
from scipy.spatial.distance import cdist
from scipy.stats import rankdata
from openpyxl import load_workbook

sys.path.insert(0, str(Path(__file__).resolve().parent))
from atoms import RES, ROOT, DATA, AA, ONE, align, pdb, save, fasta, dist, SIM, TIS, OBS, INF
from structure_sources import verify

sys.path.pop(0)
V = ROOT.parent / "variants" / "results"
A3 = "AF-Q9BYT9-F1-model_v6"
A6 = "AF-Q4KMQ2-F1-model_v6"
HUMAN = ["8HIR", "8HK6", "8HKF", "8HKK", "8HKM", "8HKQ"]
CHICK = ["5U70", "5U76"]
TM = [
    (302, 322),
    (377, 397),
    (457, 477),
    (511, 531),
    (553, 573),
    (603, 622),
    (665, 681),
    (687, 706),
    (724, 744),
    (838, 858),
]


def scene(code, at, seq, included, metric, val, unit, summary, tag, conf=None):
    points = [
        [*(at[i]["CA"].tolist()), i, ONE[seq[i - 1]], conf[i] if conf else None]
        for i in included
        if i in at
    ]
    return dict(
        pdb=code,
        chain="A",
        points=points,
        metric=metric,
        value=round(float(val), 3),
        unit=unit,
        summary=summary,
        evidence=tag,
    )


def assembly(name):
    """Expand deposited chicken asymmetric unit, retain full human tetramer."""
    ch = name in CHICK
    sequence = fasta("Q8QFV0" if ch else "Q5JUK3-3")
    text = (
        (DATA / (name + ".pdb")).read_text()
        if ch
        else gzip.open(DATA / (name + ".pdb.gz"), "rt").read()
    )
    for sub in "A" if ch else "ABCD":
        seqres = "".join(
            "".join(AA.get(x, "?") for x in r[19:].split())
            for r in text.splitlines()
            if r.startswith("SEQRES") and r[11] == sub
        )
        assert seqres == sequence, (name, sub)
    a, seq, _, _ = pdb(name)
    assert all(sequence[i - 1] == s for i, s in seq.items())
    if not ch:
        return sequence, [a] + [pdb(name, sub)[0] for sub in "BCD"]
    rows = np.array(
        [
            [float(z) for z in s.split()[-4:]]
            for s in text.splitlines()
            if s.startswith("REMARK 350   BIOMT")
        ]
    ).reshape(4, 3, 4)
    return sequence, [
        {i: {k: v @ t[:, :3].T + t[:, 3] for k, v in res.items()} for i, res in a.items()}
        for t in rows
    ]


def channels(scenes):
    out = []
    for name in CHICK + HUMAN:
        seq, sub = assembly(name)
        gate = 333 if name in CHICK else 354
        assert seq[gate - 1] == "M"
        if name in HUMAN:
            assert fasta("Q5JUK3")[314:344] == seq[333:363]
        for j in [gate - 8, gate - 4, gate]:
            xyz = np.array([a[j]["CA"] for a in sub])
            opp = np.argmax(cdist(xyz, xyz), 1)
            assert all(i == opp[opp[i]] for i in range(4))
            ca = np.mean([np.linalg.norm(xyz[i] - xyz[opp[i]]) for i in range(4)])
            sep = np.mean([dist(a[j], sub[opp[i]][j], "side")[2] for i, a in enumerate(sub)])
            out.append(
                dict(
                    pdb=name,
                    position=j,
                    aa=seq[j - 1],
                    canonical=j - 19 if name in HUMAN else j,
                    species="human" if name in HUMAN else "chicken",
                    opposite_CA_A=ca,
                    opposite_side_A=sep,
                )
            )
        key = "KCNT1" if name == "8HIR" else name
        scenes[key] = scene(
            name,
            sub[0],
            seq,
            sorted(sub[0]),
            f"M{gate} span",
            ca,
            "Å",
            "Opposing Cα distance in tetramer. One chain shown.",
            OBS,
        )
    save("kcnt1", out, OBS)


def loop_data(seq):
    w = load_workbook(DATA / "shroff.xlsx", read_only=True, data_only=True)
    t = w["Supp Table 14"]
    data = []
    for i in [2, 3, 4, 17]:
        q = t[f"B{i}"].value
        if i == 17:
            codons = "".join(
                ["FFLLSSSSYY**CC*W", "LLLLPPPPHHQQRRRR", "IIIMTTTTNNKKSSRR", "VVVVAAAADDEEGGGG"]
            )
            alphabet = dict(zip(map("".join, itertools.product("TCAG", repeat=3)), codons))
            dna = t["C17"].value
            assert "".join(alphabet[dna[x : x + 3]] for x in range(0, len(dna), 3)) == q
        idx = seq.index(q) + 1
        data.append(
            dict(
                row=i,
                construct=t[f"A{i}"].value,
                assay="tested" if i == 17 else "modeled",
                sequence=q,
                start=idx,
                end=idx + len(q) - 1,
                length=len(q),
                evidence=TIS if i == 17 else SIM,
            )
        )
    save("shroff_domains", data)
    rows = []
    for i, r in enumerate(w["Supp Table 13"].iter_rows(values_only=True), 1):
        if r[5] in ["ITPR1-ANO3_ICL1", "ITPR1-ANO1_ICL1", "ITPR1-GFP"]:
            rows.append(
                dict(
                    sheet_row=i,
                    date=r[1],
                    well=r[3],
                    target=r[5],
                    amplitude=r[6],
                    fitted_fraction=r[9],
                )
            )
    save("icl_fields", rows, TIS)
    w.close()
    d = pd.DataFrame(rows)
    b = d.groupby(["target", "date", "well"], as_index=False).agg(
        n=("fitted_fraction", "size"),
        mean_fraction=("fitted_fraction", "mean"),
        mean_amplitude=("amplitude", "mean"),
    )
    save("icl_blocks", b.to_dict("records"), INF)
    return data


def anochannels(scenes):
    ref = fasta("Q6P9J9")
    out = []
    coord = []
    for label, code, acc in [
        ("ANO3", A3, "Q9BYT9"),
        ("ANO6", A6, "Q4KMQ2"),
        ("9O1M", "9O1M", "Q6P9J9"),
        ("9O1N", "9O1N", "Q6P9J9"),
    ]:
        x, ids, ions, conf = pdb(code)
        seq = fasta(acc)
        mp = align(ref, seq)
        assert all(seq[i - 1] == s for i, s in ids.items())
        gate = dist(x[mp[518]], x[mp[612]], "side")[2]
        tag = SIM if code.startswith("AF-") else OBS
        sites = [518, 563, 612, 624, 667, 670, 699, 703, 395, 854, 857, 859]
        for q in sites:
            j = mp[q]
            o, ion, d = "", None, None
            if ions and q not in [518, 563, 612]:
                target = [1001, 1002] if q in sites[3:8] else [1003]
                d, ion, o = min(
                    (np.linalg.norm(z - ions[k]), k, a)
                    for k in target
                    for a, z in x[j].items()
                    if a.startswith("O")
                )
            coord.append(
                dict(
                    model=label,
                    reference=q,
                    position=j,
                    aa=seq[j - 1],
                    oxygen=o,
                    ion=ion,
                    distance_A=d,
                    evidence=tag,
                )
            )
        out.append(
            dict(
                model=label,
                gate_A=gate,
                triad=" ".join(seq[mp[k] - 1] + str(mp[k]) for k in sites[:3]),
                evidence=tag,
            )
        )
        scenes[label] = scene(
            code,
            x,
            seq,
            sorted(x),
            "TM4 to TM6",
            gate,
            "Å",
            "Nearest side-chain atoms across the inner gate.",
            tag,
            conf if not ions else None,
        )
    save("ano_gates", out)
    save("ano_sites", coord)


def motif_sets(seq, regions):
    motifs = []
    for label, pattern in [("RxR", "R.R"), ("DxE", "D.E"), ("KKxx", "KK..$"), ("KxKxx", "K.K..$")]:
        for hit in re.finditer("(?=(" + pattern + "))", seq):
            i = hit.start() + 1
            n = len(hit.group(1))
            if all(regions[j] in ["N", "C", "ICL"] for j in range(i, i + n)):
                motifs.append((label, i, hit.group(1)))
    return motifs


def sasa(at, ns=128):
    """Shrake–Rupley surface area of the isolated, unliganded chain."""
    atoms = [(i, k, v) for i, res in at.items() for k, v in res.items()]
    r = np.array([1.4 + dict(C=1.70, S=1.80, N=1.55, O=1.52)[k[0]] for _, k, _ in atoms])
    xyz = np.array([x for _, _, x in atoms])
    tree = cKDTree(xyz)
    j = np.arange(ns) + 0.5
    z = 1 - 2 * j / ns
    theta = j * np.pi * (3 - np.sqrt(5))
    u = np.array([np.sqrt(1 - z * z) * np.cos(theta), np.sqrt(1 - z * z) * np.sin(theta), z]).T
    out = {i: 0.0 for i in at}
    for l, neigh in enumerate(tree.query_ball_point(xyz, r + r.max())):
        neigh.remove(l)
        dz = cdist(xyz[l] + u * r[l], xyz[neigh], "sqeuclidean")
        out[atoms[l][0]] += 4 * np.pi * r[l] ** 2 * np.mean(np.all(dz >= r[neigh] ** 2, axis=1))
    return out


def topology(seq):
    mp = align(fasta("Q6P9J9"), seq)
    windows = [(mp[a], mp[b]) for a, b in TM]
    regions = {}
    for i in range(1, len(seq) + 1):
        across = sum(i > b for a, b in windows)
        helix = next((k for k, (a, b) in enumerate(windows, 1) if a <= i <= b), None)
        regions[i] = (
            f"TM{helix}"
            if helix
            else "N"
            if across == 0
            else "C"
            if across == 10
            else "ECL"
            if across % 2
            else "ICL"
        )
    return regions


def distances(at, targets):
    xyz = np.array([v for res in at.values() for v in res.values()])
    ids = np.array([i - 1 for i, res in at.items() for v in res.values()])
    out = {}
    for k, indices in targets.items():
        cloud = [v for j in indices for v in at[j].values()]
        D = cKDTree(cloud).query(xyz)[0]
        closest = np.full(len(at), np.inf)
        np.minimum.at(closest, ids, D)
        out[k + "_A"] = closest
    return pd.DataFrame(out)


def spatial(seq, domains):
    at, aa, _, conf = pdb(A3)
    reg = topology(seq)
    assert len(at) == 981
    acc = sasa(at)
    motifs = motif_sets(seq, reg)

    def exposed(r, thr):
        return [i for i in at if reg[i] in r and conf[i] >= 70 and acc[i] >= thr]

    # Inner lining selected from the helical-axis centroid in the previous ANO3 comparison.
    line = np.array(
        [
            np.mean(
                [at[i]["CA"] for j in (606 + u, 649 - u, 699 + u) for i in range(j - 1, j + 2)], 0
            )
            for u in range(-8, 10)
        ]
    )
    lining = []
    for i in [*range(597, 618), *range(639, 660), *range(689, 719)]:
        side = [v for k, v in at[i].items() if k not in ("CA", "C", "N", "O")]
        if side and cdist(side, line).min() <= 5.5:
            lining.append(i)
    ix = lambda j: range(domains[j]["start"], domains[j]["end"] + 1)
    tmreg = {f"TM{k}" for k in range(1, 11)}
    targets = {
        "groove": lining,
        "acid": [710, 754, 757, 786, 790],
        "gate": [604, 649, 698],
        "auxiliary": [488, 932, 935, 937],
        "hinge": [700],
        "cyto": exposed({"N", "C"}, 20),
        "tm": exposed(tmreg, 20),
        "N": exposed({"N"}, 20),
        "C": exposed({"C"}, 20),
        "cyto40": exposed({"N", "C"}, 40),
        "tm40": exposed(tmreg, 40),
        "icl_model": ix(2),
        "icl_test": ix(3),
        "motif": [i + j for _, i, s in motifs for j in range(len(s))],
    }
    assert seq[699] == "F"
    save(
        "targets",
        [
            dict(target=k, n=len(v), positions=" ".join(seq[i - 1] + str(i) for i in v))
            for k, v in targets.items()
        ],
        SIM,
    )
    d = distances(at, targets)
    subsets = {
        i: ({k: x for k, x in xyz.items() if k not in ("C", "N", "CA", "O")} or {"CA": xyz["CA"]})
        for i, xyz in at.items()
    }
    for key, v in distances(
        subsets, {k: targets[k] for k in ("gate", "groove", "acid", "auxiliary", "hinge")}
    ).items():
        d["side_" + key] = v
    d["motif_sequence_gap"] = [min(abs(i - j) for j in targets["motif"]) for i in at]
    d["in_ICL1"] = [i in targets["icl_model"] for i in at]
    d.insert(0, "region", list(reg.values()))
    d.insert(0, "position", np.arange(1, len(at) + 1))
    d["ref"] = list(seq)
    d["plddt"] = list(conf.values())
    d["accessibility_A2"] = list(acc.values())
    d["confidence"] = np.select([d.plddt < 50, d.plddt < 70], ["very low", "low"], default="higher")
    d["interface_A"] = np.nan
    d["evidence"] = SIM
    d.to_csv(RES / "residues.csv", index=False, float_format="%.7g")
    cat = pd.read_csv(V / "catalog.csv").rename(columns={"evidence": "source_evidence"})
    mapped = cat.merge(d, how="left", on=["position", "ref"], validate="many_to_one")
    assert (mapped.position.isna() | mapped.plddt.notna()).all(), mapped[
        mapped.plddt.isna()
    ].key.tolist()
    mapped.to_csv(RES / "variants.csv", index=False, float_format="%.7g")
    ps = pd.read_csv(V / "ps.csv").rename(columns={"evidence": "assay_evidence"})
    merged = ps[~ps.key.isin(["WT", "mock"])].merge(mapped, on="key", validate="one_to_one")
    assert len(merged) == 4
    merged.to_csv(RES / "ps_positions.csv", index=False, float_format="%.7g")
    return mapped, merged, reg, conf


def bh(p):
    p = np.asarray(p)
    o = np.argsort(p)
    raw = p[o] * len(p) / np.arange(1, len(p) + 1)
    return np.minimum(1, np.minimum.accumulate(raw[::-1])[::-1])[np.argsort(o)]


def variant_tests(mapped, assays):
    feats = [
        "gate_A",
        "groove_A",
        "acid_A",
        "auxiliary_A",
        "hinge_A",
        "icl_model_A",
        "motif_A",
        "cyto_A",
        "tm_A",
    ]
    cols = feats + ["side_gate_A", "side_groove_A", "cyto40_A", "tm40_A", "motif_sequence_gap"]
    tests = []
    rng = np.random.default_rng(55041)
    B = 19999
    # Collapse substitutions at each observed position before generating exchangeable labels.
    for family, bg in [
        ("catalog", mapped),
        ("ClinVar", mapped[mapped.source.str.contains("ClinVar")]),
    ]:
        z = (
            bg[bg.change == "missense"]
            .sort_values(["P_LP", "key"], ascending=[False, True])
            .drop_duplicates("position")
            .sort_values("position")
            .reset_index(drop=True)
        )
        for scheme in ["unmatched", "matched"]:
            g = (
                z.region.str.startswith("TM").astype(int) + 2 * (z.plddt >= 70).astype(int)
                if scheme == "matched"
                else np.zeros(len(z), int)
            )
            choice = []
            for band, d in z.groupby(g):
                n = int(d.P_LP.sum())
                if n:
                    loc = np.argpartition(rng.random((B, len(d))), n - 1, axis=1)[:, :n]
                    choice.append(d.index.to_numpy()[loc])
            draws = np.hstack(choice)
            for feature in cols:
                ranks = rankdata(z[feature].to_numpy())
                pos = z.P_LP.to_numpy() == 1
                avg = ranks[pos].mean()
                rand = ranks[draws].mean(1)
                p = (1 + np.sum(rand <= avg + 1e-10)) / (B + 1)
                tests.append(
                    dict(
                        family=family,
                        scheme=scheme,
                        feature=feature,
                        sites=len(z),
                        positive=pos.sum(),
                        median_positive=z[feature][pos].median(),
                        median_other=z[feature][~pos].median(),
                        p_closer=p,
                        draws=B,
                        role="primary" if feature in feats else "sensitivity",
                    )
                )
    df = pd.DataFrame(tests)
    df["q"] = df.groupby(["family", "scheme", "role"]).p_closer.transform(bh)
    df["q_all"] = bh(df.p_closer)
    save("proximity", df.to_dict("records"), SIM)
    rows = []
    for feature in cols:
        scores = -assays[feature].to_numpy()
        # Ordinal relation to basal response. Test all assignments, keep ties.
        y = assays.basal.to_numpy()
        a = rankdata(scores)
        r = np.corrcoef(a, rankdata(y))[0, 1] if a.std() else 0
        null = (
            [np.corrcoef(a, rankdata(j))[0, 1] for j in itertools.permutations(y)]
            if a.std()
            else [0] * 24
        )
        positive = y > pd.read_csv(V / "ps.csv").set_index("key").loc["WT", "basal"]
        assert positive.sum() == 3
        obs = scores[~positive][0]
        rows.append(
            dict(
                feature=feature,
                spearman=r,
                p_rank=np.mean(np.array(null) >= r - 1e-9),
                pair_concordance=np.mean(
                    (scores[positive] > obs) + 0.5 * (scores[positive] == obs)
                ),
                p_binary=np.mean(scores <= obs),
                n=len(y),
            )
        )
    for row, q in zip(rows, bh([r["p_rank"] for r in rows])):
        row["q_rank"] = q
    save("ps_tests", rows, SIM)


def isoforms(seq, reg, conf):
    df = pd.read_csv(DATA / "isoform_ps.csv")
    rows = []
    motif = []
    perm = []
    rng = np.random.default_rng(111)
    B = 2000
    for s in df.itertuples():
        y = fasta(s.accession)
        common = 0
        for a, b in zip(y[::-1], seq[::-1]):
            if a != b:
                break
            common += 1
        start = len(seq) - common + 1
        assert common >= 835
        domains = {j: reg.get(j + len(seq) - len(y), "N") for j in range(1, len(y) + 1)}
        motifs = motif_sets(y, domains)
        if s.tag == "none":
            for name, j, string in motifs:
                ref = j + len(seq) - len(y)
                motif.append(
                    dict(
                        isoform=s.isoform,
                        pattern=name,
                        sequence=string,
                        start=j,
                        canonical=ref,
                        plddt=conf[ref] if ref >= start else np.nan,
                        location=domains[j],
                    )
                )
        n = len(y) - 835
        tail = y[:n]
        if s.tag == "none" and n > 0:
            residues = list(tail)
            for pattern, regex in [("RxR", "R.R"), ("DxE", "D.E")]:

                def count(s):
                    return len(re.findall("(?=" + regex + ")", s))

                null = [count("".join(rng.permutation(residues))) for _ in range(B)]
                perm.append(
                    dict(
                        isoform=s.isoform,
                        pattern=pattern,
                        observed=count(tail),
                        mean_shuffle=np.mean(null),
                        p=(1 + np.sum(np.array(null) >= count(tail))) / (B + 1),
                        B=B,
                    )
                )
        rows.append(
            dict(
                isoform=s.isoform,
                tag=s.tag,
                n=len(y),
                shared_C=common,
                prefix_n=n,
                canonical_start=start,
                rxr=sum(k == "RxR" for k, i, v in motifs),
                dxe=sum(k == "DxE" for k, i, v in motifs),
                shared_groove=common >= len(seq) - 596,
                prefix_KR_DE=tail.count("K") + tail.count("R") - tail.count("D") - tail.count("E"),
                surface=s.surface,
                ps=s.PS,
                ps_per_ratio=s.PS / s.surface,
                rate=-np.log1p(-s.PS / 100) / s.surface,
            )
        )
    save("motifs", motif, INF)
    save("shuffled_motifs", perm, SIM)
    save("isoforms", rows, INF)
    fitrows = []
    predict = []
    for endpoint in ["PS", "PS_alternate"]:
        t = df[df.tag == "none"]
        x = t.surface.to_numpy()
        y = t[endpoint].to_numpy()
        tagged = df[(df.tag == "GFP") & df.PS.notna()]
        for model in ["constant", "surface", "surface_saturating"]:

            def predict_arm(u, v, w):
                if model == "constant":
                    return np.full_like(w, v.mean())
                if model == "surface":
                    return np.minimum(100, w * (u @ v) / (u @ u))
                return 100 * (1 - np.exp(-w * (u @ (-np.log1p(-v / 100))) / (u @ u)))

            pred = predict_arm(x, y, x)
            left = np.array(
                [
                    predict_arm(np.delete(x, j), np.delete(y, j), x[j : j + 1])[0]
                    for j in range(len(x))
                ]
            )
            tags = predict_arm(x, y, tagged.surface.to_numpy())
            rmse = lambda v: np.sqrt(np.mean(v**2))
            fitrows.append(
                dict(
                    model=model,
                    endpoint=endpoint,
                    in_sample=rmse(pred - y),
                    leave_one_out=rmse(left - y),
                    tag_rmse=rmse(tags - tagged.PS.to_numpy()),
                )
            )
            for tag, ys, yp in [("none", y, left), ("GFP", tagged.PS.to_numpy(), tags)]:
                for j, (meas, val) in enumerate(zip(ys, yp)):
                    predict.append(
                        dict(
                            model=model,
                            endpoint=endpoint,
                            tag=tag,
                            isoform=j + 1,
                            observed=meas,
                            prediction=val,
                        )
                    )
    save("isoform_tests", fitrows, SIM)
    save("isoform_predictions", predict, SIM)


def run():
    verify()
    RES.mkdir(exist_ok=True)
    s = {}
    seq = fasta("Q9BYT9")
    channels(s)
    anochannels(s)
    domains = loop_data(seq)
    m, p, r, c = spatial(seq, domains)
    variant_tests(m, p)
    isoforms(seq, r, c)
    (RES / "scenes.json").write_text(json.dumps(s, separators=(",", ":"), allow_nan=False))


if __name__ == "__main__":
    run()
