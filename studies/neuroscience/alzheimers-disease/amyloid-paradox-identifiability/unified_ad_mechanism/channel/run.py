"""Conformation, shared family controls and tau ensemble sensitivity."""

import csv, gzip, json, sys
from itertools import combinations
from pathlib import Path
import numpy as np
from scipy.special import gammainc
from scipy.spatial.distance import cdist

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
from channel_sources import DATA, verify

sys.path.pop(0)
RES = ROOT / "results"
SIM = "[IN-SILICO SIMULATION]"
OBS = "[OBSERVED 3D STRUCTURE]"
BIO = "[OBSERVED BIOCHEMISTRY/PRECLINICAL]"
INF = "[INFERRED PHYSICAL BOUND]"
AA = dict(
    zip(
        "ALA ARG ASN ASP CYS GLN GLU GLY HIS ILE LEU LYS MET PHE PRO SER THR TRP TYR VAL".split(),
        "ARNDCQEGHILKMFPSTWYV",
    )
)
ONE = {v: k for k, v in AA.items()}


def save(name, rows, tag=None):
    if tag:
        for r in rows:
            r["evidence"] = tag
    with (RES / (name + ".csv")).open("w", newline="") as f:
        out = csv.DictWriter(f, fieldnames=rows[0])
        out.writeheader()
        for row in rows:
            out.writerow({k: f"{v:.9g}" if isinstance(v, float) else v for k, v in row.items()})


def fasta(name):
    return "".join((DATA / (name + ".fasta")).read_text().splitlines()[1:])


def align(a, b, opening=11, extension=1):
    """Global BLOSUM62 affine alignment. Trace with M, vertical and horizontal scores."""
    rows = [r.split() for r in (DATA / "BLOSUM62").read_text().splitlines() if r and r[0] != "#"]
    matrix = np.array([r[1:] for r in rows[1:]], int)
    m, n = len(a), len(b)
    score = np.full((m + 1, n + 1), -(10**6), int)
    up = score.copy()
    left = score.copy()
    score[0, 0] = 0
    score[1:, 0] = up[1:, 0] = -opening - extension * np.arange(m)
    score[0, 1:] = left[0, 1:] = -opening - extension * np.arange(n)
    cols = [rows[0].index(x) for x in b]
    steps = np.arange(n) * extension
    for i, c in enumerate(a, 1):
        up[i, 1:] = np.maximum(score[i - 1, 1:] - opening, up[i - 1, 1:] - extension)
        v = np.maximum(score[i - 1, :-1] + matrix[rows[0].index(c), cols], up[i, 1:])
        left[i, 1:] = np.maximum.accumulate(np.r_[score[i, 0], v[:-1]] + steps) - steps - opening
        score[i, 1:] = np.maximum(v, left[i, 1:])
    i, j = m, n
    pairs = {}
    while i or j:
        if i and score[i, j] == up[i, j]:
            while i > 1 and up[i, j] == up[i - 1, j] - extension:
                i -= 1
            i -= 1
        elif j and score[i, j] == left[i, j]:
            while j > 1 and left[i, j] == left[i, j - 1] - extension:
                j -= 1
            j -= 1
        else:
            assert i * j
            pairs[i] = j
            i -= 1
            j -= 1
    return dict(sorted(pairs.items()))


def pdb(name, chain="A", offset=0):
    raw = (
        gzip.decompress((DATA / (name + ".pdb.gz")).read_bytes()).decode()
        if name.startswith("AF-")
        else (DATA / (name + ".pdb")).read_text()
    )
    atoms, ids, ions, conf = {}, {}, {}, {}
    for r in raw.splitlines():
        if (
            not r.startswith(("ATOM  ", "HETATM"))
            or r[21] != chain
            or r[16] not in " A"
            or r[76:78].strip() == "H"
        ):
            continue
        pos = np.array([float(r[k : k + 8]) for k in (30, 38, 46)])
        i = int(r[22:26]) + offset
        name3 = r[17:20].strip()
        atom = r[12:16].strip()
        if r.startswith("HETATM"):
            if name3 == "CA":
                ions[i] = pos
            continue
        if name3 not in AA:
            continue
        ids[i] = AA[name3]
        atoms.setdefault(i, {})[atom] = pos
        if atom == "CA":
            conf[i] = float(r[60:66])
    return atoms, ids, ions, conf


def fit(x, y):
    """Map row coordinates x onto y with a proper rotation."""
    x, y = np.array(x), np.array(y)
    m, n = x.mean(0), y.mean(0)
    u, s, vt = np.linalg.svd((x - m).T @ (y - n))
    u[:, -1] *= np.sign(np.linalg.det(u @ vt))
    r = u @ vt
    return r, n - m @ r


def dist(a, b, part="all"):
    def selected(x):
        return [
            (k, v)
            for k, v in x.items()
            if part == "all"
            or (part == "O" and k.startswith("O"))
            or (part == "side" and k not in ("N", "CA", "C", "O"))
        ]

    x, y = selected(a), selected(b)
    if not x or not y:
        return ("", "", None)
    mat = cdist([v for _, v in x], [v for _, v in y])
    i, j = np.unravel_index(mat.argmin(), mat.shape)
    return x[i][0], y[j][0], mat[i, j]


HEL = {4: (511, 531), 5: (553, 573), 6: (603, 632), 7: (665, 681), 8: (687, 706)}
TM = {i: k for k, (a, b) in HEL.items() for i in range(a, b + 1)}
TRIAD = [518, 563, 612]
ACID = [624, 667, 670, 699, 703]
SETS = {
    "6QP6": "Q6P9J9",
    "9O1I": "Q6P9J9",
    "9O1M": "Q6P9J9",
    "9O1N": "Q6P9J9",
    "5OYB": "Q8BHY3",
    "ANO3": "Q9BYT9",
    "ANO6": "Q4KMQ2",
}


def catalog():
    m = fasta("Q6P9J9")
    out = {}
    for k, acc in SETS.items():
        name = f"AF-{acc}-F1-model_v6" if k.startswith("ANO") else k
        at, ids, ions, conf = pdb(name)
        seq = fasta(acc)
        mp = align(m, seq) if m != seq else {i: i for i in range(1, len(seq) + 1)}
        assert all(seq[i - 1] == v for i, v in ids.items()), k
        out[k] = (name, seq, at, mp, ions, conf)
    return out


def label(seq, j):
    return seq[j - 1] + str(j)


def scene(name, at, seq, included, metric, val, unit, summary, tag):
    """Atomic trace with a charge-sign color channel, no ligand placement."""
    points = []
    for i in sorted(included):
        aa = seq[i - 1]
        q = int(aa in "KR") - int(aa in "DE")
        points.append([*at[i]["CA"].tolist(), i, ONE[aa], q])
    return dict(
        pdb=name,
        chain="A",
        points=points,
        metric=metric,
        value=round(float(val), 3),
        unit=unit,
        summary=summary,
        evidence=tag,
    )


def structure_tables(scenes):
    models = catalog()
    summary = []
    sites = []
    edges = []
    fits = []
    aln = []
    linings = []
    checks = []
    m = fasta("Q6P9J9")
    for k, (name, seq, at, mp, ions, conf) in models.items():
        pred = name.startswith("AF-")
        tag = SIM if pred else OBS

        def ca(i):
            return at[mp[i]]["CA"]

        def labs(q):
            return " ".join(label(seq, mp[i]) for i in q)

        for ref in ["9O1M", "9O1N"]:
            a = models[ref][2]
            for group, tt in [
                ("groove", [4, 5, 6]),
                ("pocket", [6, 7, 8]),
                ("all", [4, 5, 6, 7, 8]),
            ]:
                ids = [i for i in TM if TM[i] in tt]
                for shift in [-1, 0, 1]:
                    chosen = [i for i in ids if mp[i] + shift in at]
                    x = np.asarray([at[mp[i] + shift]["CA"] for i in chosen])
                    y = np.asarray([a[i]["CA"] for i in chosen])
                    r, t = fit(x, y)
                    rms = np.sqrt(np.mean(np.sum((x @ r + t - y) ** 2, axis=1)))
                    fits.append(
                        dict(
                            model=k,
                            ref=ref,
                            domain=group,
                            n=len(chosen),
                            register_shift=shift,
                            rms_A=rms,
                            identity=np.mean([seq[mp[i] + shift - 1] == m[i - 1] for i in chosen]),
                            evidence=tag,
                        )
                    )
                    if ref == "9O1M" and group == "all" and shift == 0:
                        rot, tr = r, t
        for i in TM:
            j = mp[i]
            p = ca(i) @ rot + tr
            aln.append(
                dict(
                    model=k,
                    helix=TM[i],
                    reference=label(m, i),
                    target=label(seq, j),
                    plddt=conf[j] if pred else None,
                    x_A=p[0],
                    y_A=p[1],
                    z_A=p[2],
                    residual_A=np.linalg.norm(p - models["9O1M"][2][i]["CA"]),
                    evidence=tag,
                )
            )
        if k in ["ANO3", "ANO6", "5OYB"]:
            for gap in (8, 11, 14):
                alt = align(m, seq, gap)
                checks.append(
                    dict(
                        model=k,
                        opening=gap,
                        tm_equal=sum(mp[i] == alt.get(i) for i in TM),
                        total=len(TM),
                        pocket_gate_equal=sum(mp[i] == alt.get(i) for i in TRIAD + ACID),
                    )
                )
        for i in [620, 621] + ACID:
            j = mp[i]
            ox = {l: z for l, z in at[j].items() if l.startswith("O") and l != "O"}
            if ions:
                d = {i: z for i, z in ions.items() if i in (1001, 1002)}
                assert len(d) == 2
                best = min(
                    (np.linalg.norm(z - y), s, h) for s, z in ox.items() for h, y in d.items()
                )
            else:
                best = (None, None, None)
            sites.append(
                dict(
                    model=k,
                    ref=i,
                    target=j,
                    aa=seq[j - 1],
                    nearest_side_O=best[1],
                    ion=best[2],
                    distance_A=best[0],
                    plddt=conf[j] if pred else None,
                    evidence=tag,
                )
            )
        for i, j in list(combinations(TRIAD, 2)) + [
            (i, j) for i in [518, 522] for j in [623, 627, 631]
        ]:
            s, h, d = dist(at[mp[i]], at[mp[j]], "side")
            edges.append(
                dict(
                    model=k,
                    ref1=i,
                    ref2=j,
                    target1=mp[i],
                    target2=mp[j],
                    aa1=seq[mp[i] - 1],
                    aa2=seq[mp[j] - 1],
                    atom1=s,
                    atom2=h,
                    side_A=d,
                    ca_A=np.linalg.norm(ca(i) - ca(j)),
                    evidence=tag,
                )
            )
        # A geometric descriptor inside the three-helix bundle. It is not a lipid path.
        line = np.array(
            [
                np.mean(
                    [ca(i) for j in (520 + u, 563 - u, 613 + u) for i in range(j - 1, j + 2)], 0
                )
                for u in range(-8, 10)
            ]
        )
        polar = "STNQHYKRDE"
        for rad in [4.5, 5.5, 6.5]:
            near = []
            for i, h in TM.items():
                if h > 6:
                    continue
                side = [v for s, v in at[mp[i]].items() if s not in ("CA", "C", "O", "N")]
                if side and cdist(side, line).min() <= rad:
                    near.append(i)
            hyd = [i for i in near if seq[mp[i] - 1] in polar]
            linings.append(
                dict(
                    model=k,
                    radius_A=rad,
                    n=len(near),
                    polar=len(hyd),
                    fraction=len(hyd) / len(near),
                    residues=labs(near),
                    polar_residues=labs(hyd),
                    evidence=tag,
                )
            )
        gate = dist(at[mp[518]], at[mp[612]], "side")[2]
        summary.append(
            dict(
                model=k,
                accession=SETS[k],
                triad=labs(TRIAD),
                acid=labs(ACID),
                acid_conserved=sum(seq[mp[i] - 1] == m[i - 1] for i in ACID),
                gate_A=gate,
                plddt_min=min(conf[mp[i]] for i in TM) if pred else None,
                evidence=tag,
            )
        )
        scenes[k] = scene(
            name,
            at,
            seq,
            [mp[i] for i in TM],
            labs([518, 612]) + " gap",
            gate,
            "Å",
            labs(TRIAD)
            + " · nearest side-chain atoms across TM4 and TM6. "
            + ("Predicted monomer." if pred else "Cryo-EM structure."),
            tag,
        )
    for n, rows in [
        ("channels", summary),
        ("helices", aln),
        ("calcium", sites),
        ("gates", edges),
        ("fit", fits),
        ("lining", linings),
    ]:
        save(n, rows)
    save("alignment_controls", checks, INF)
    ref = fasta("Q9BYT9")
    iso = []
    for idx, acc in enumerate(["NP_001300655.1", "NP_113606.2", "NP_001300656.1"], 1):
        alt = fasta(acc)
        common = 0
        for a, b in zip(alt[::-1], ref[::-1]):
            if a != b:
                break
            common += 1
        iso.append(
            dict(
                paper_isoform=idx,
                refseq=acc,
                n=len(alt),
                shared_C_tail=common,
                reference_start=len(ref) - common + 1,
                identical_TM4_TM8=common >= len(ref) - min(models["ANO3"][3][i] for i in TM) + 1,
            )
        )
    save("ano3_isoforms", iso, BIO)


def itpr(scenes):
    seq = fasta("Q14643")
    rows = []
    for k in range(1, 9):
        name = f"AF-Q14643-F{k}-model_v6"
        at, ids, ions, conf = pdb(name, offset=200 * (k - 1))
        assert not ions and all(seq[i - 1] == v for i, v in ids.items())
        row = dict(
            fragment=k,
            start=min(ids),
            end=max(ids),
            n=len(ids),
            mean_plddt=np.mean(list(conf.values())),
            p1986=conf.get(1986),
            p2050=conf.get(2050),
            oxygen_A=None,
            CA_A=None,
        )
        if 1986 in at and 2050 in at:
            row["CA_A"] = np.linalg.norm(at[1986]["CA"] - at[2050]["CA"])
            row["oxygen_A"] = min(
                np.linalg.norm(at[1986][o] - at[2050][q])
                for o in ("OE1", "OE2")
                for q in ("OE1", "OE2")
            )
        rows.append(row)
        if k == 7:
            scenes["ITPR1"] = scene(
                name,
                at,
                seq,
                range(1940, 2091),
                "E1986 E2050 gap",
                row["oxygen_A"],
                "Å",
                "Nearest carboxyl oxygens in fragment 7. No calcium ion modeled.",
                SIM,
            )
    save("itpr", rows, SIM)


def fyn():
    rows = []
    h = fasta("P10636-8")
    for k, c, delta in [("8KDX", "B", 0), ("9GHK", "Q", 210)]:
        tau, ts, _, _ = pdb(k, c, delta)
        assert all(h[i - 1] == v for i, v in ts.items())
        for partner in "AB" if k == "9GHK" else "A":
            kin, ks, _, _ = pdb(k, partner)
            for i in tau:
                d, j, s, t = min((d, j, s, t) for j in kin for s, t, d in [dist(tau[i], kin[j])])
                rows.append(
                    dict(
                        pdb=k,
                        tau_chain=c,
                        fyn_chain=partner,
                        tau_441=i,
                        tau_aa=ts[i],
                        tau_atom=s,
                        fyn=j,
                        fyn_aa=ks[j],
                        fyn_atom=t,
                        nearest_A=d,
                        within4=d <= 4,
                    )
                )
    save("fyn", rows, OBS)


def q_side(aa, ph=7.4):
    pka = {"D": 3.9, "E": 4.2, "C": 8.3, "Y": 10.1, "K": 10.5, "R": 12.5, "H": 6.0}
    if aa not in pka:
        return 0.0
    z = 1 if aa in "KRH" else -1
    return z / (1 + 10 ** (z * (ph - pka[aa])))


def contact(n, kuhn=1.2, cut=2.0):
    return gammainc(1.5, cut**2 * 3 / (2 * n * 0.38 * kuhn))


def scd(q):
    corr = np.correlate(q, q, "full")[len(q) - 1 :]
    return np.dot(corr, np.sqrt(np.arange(len(q)))) / len(q)


def screened(q, ids1, ids2, I, kuhn):
    """Gaussian expectation of screened Coulomb interaction between sequence blocks."""
    from scipy.special import erfcx

    i, j = np.array(list(ids1)) - 1, np.array(list(ids2)) - 1
    sep = np.abs(i[:, None] - j[None, :])
    assert sep.min() >= 1
    sigma = np.sqrt(0.38 * kuhn * sep / 3)
    kappa = np.sqrt(I) / 0.304
    coeff = 0.71 * (np.sqrt(2 / np.pi) / sigma - kappa * erfcx(kappa * sigma / np.sqrt(2)))
    return np.sum(coeff * q[i, None] * q[j])


def tau():
    h = fasta("P10636-8")
    m = fasta("P10637-2")
    assert h[:73] + h[102:] == fasta("P10636-7")
    noshift = align(h, m)
    anchored = dict(noshift)
    # Both human Tyr18 and Tyr29 align equally to mouse Tyr18. Report both registers.
    assert anchored.pop(18) == 18
    anchored[29] = 18
    save(
        "tau_alignment",
        [
            dict(
                ref=i,
                human=a,
                free_mouse=noshift.get(i),
                literature_mouse=anchored.get(i),
                anchored_aa=m[anchored[i] - 1] if i in anchored else None,
            )
            for i, a in enumerate(h, 1)
        ],
        INF,
    )
    rng = np.random.default_rng(4137)
    noise = rng.normal(size=(100000, 4, 3))
    summary = []
    sensitivity = []
    profile = []
    charge = []
    reshuffles = []
    for species, base, mp in [
        ("human", h, {i: i for i in range(1, len(h) + 1)}),
        ("mouse", m, anchored),
    ]:
        for form in ("1N4R", "2N4R"):
            exon = range(mp[74], mp[102] + 1) if form == "1N4R" else []
            seq = "".join(a for i, a in enumerate(base, 1) if i not in exon)

            def index(i):
                return mp[i] - len(exon) * (i > 102)

            pos = [index(i) for i in (29, 216, 262, 291, 432)]
            assert "".join(seq[i - 1] for i in pos) == "YPSCV"
            y, p, s, r, c = pos
            n, j, u = index(150), index(243), index(368)
            q = np.array(list(map(q_side, seq)))
            key = dict(species=species, form=form)

            def q_blocks(q):
                return dict(
                    charge_N=sum(q[:n]),
                    charge_PR=sum(q[n:j]),
                    charge_MT=sum(q[j:u]),
                    charge_tail=sum(q[u:]),
                )

            summary.append(
                dict(
                    **key,
                    n=len(seq),
                    **q_blocks(q),
                    contact_P216=contact(p - y),
                    contact_S262=contact(s - y),
                    Ypos=y,
                    Ppos=p,
                    Spos=s,
                    scd=scd(q),
                )
            )
            for l, a in enumerate(seq, 1):
                profile.append(
                    dict(
                        **key, position=l, aa=a, q=q[l - 1], charge11=sum(q[max(0, l - 6) : l + 5])
                    )
                )
            null = [scd(rng.permutation(q)) for _ in range(1000)]
            lo, med, hi = np.percentile(null, [2.5, 50, 97.5])
            reshuffles.append(dict(**key, scd=scd(q), shamlo=lo, shammed=med, shamhi=hi, n=1000))
            for b in [0.7, 1.2, 2.0]:
                z = noise * np.sqrt(0.38 * b * np.diff(pos) / 3)[None, :, None]
                yc = np.linalg.norm(z.sum(1), axis=1)
                rc = np.linalg.norm(z[:, -1], axis=1)
                for cutoff in [3, 5, 7]:
                    sensitivity.append(
                        dict(
                            **key,
                            kuhn_nm=b,
                            cut_nm=cutoff,
                            Y_C=contact(c - y, b, cutoff),
                            R_C=contact(c - r, b, cutoff),
                            both=np.mean((yc < cutoff) & (rc < cutoff)),
                            trials=len(yc),
                            Y_P_at_2=contact(p - y, b),
                            Y_S_at_2=contact(s - y, b),
                        )
                    )
                for salt in [0.05, 0.15, 0.30]:
                    for condition in ["native", "neutral_exon3", "pS262", "reverse_N"]:
                        x = q.copy()
                        if condition == "pS262":
                            x[s - 1] -= 1.8
                        if condition == "neutral_exon3" and form == "2N4R":
                            x[index(74) - 1 : index(102)] = 0
                        if condition == "reverse_N":
                            x[:n] *= -1
                        charge.append(
                            dict(
                                **key,
                                condition=condition,
                                kuhn_nm=b,
                                salt_M=salt,
                                **q_blocks(x),
                                N_PR_kBT=screened(x, range(1, n + 1), range(n + 1, j + 1), salt, b),
                                N_MT_kBT=screened(x, range(1, n + 1), range(j + 1, u + 1), salt, b),
                            )
                        )
    for name, rows in [
        ("tau_summary", summary),
        ("paperclip", sensitivity),
        ("electrostatics", charge),
        ("shuffles", reshuffles),
    ]:
        save(name, rows, SIM)
    save("tau_charges", profile, INF)


def rat_structures():
    """Read the fixed, checksum-verified PDBx atom-site loops in 8EAR and 8EAQ."""
    seq = fasta("P29994")
    targets = align(fasta("Q14643")[1750:2300], seq[1750:2300])
    assert [targets[x - 1750] + 1750 for x in [1986, 2050]] == [1978, 2042]
    rows = []
    for name in ["8EAQ", "8EAR"]:
        atoms = {}
        ions = {}
        columns = []
        with gzip.open(DATA / (name + ".cif.gz"), "rt") as f:
            for line in f:
                if line.startswith("_atom_site."):
                    columns.append(line.strip()[11:])
                if not line.startswith(("ATOM ", "HETATM ")):
                    continue
                tok = line.split()
                assert len(tok) == len(columns) == 21
                if tok[18] != "A" or tok[4] not in [".", "A"] or tok[20] != "1":
                    continue
                i = int(tok[16])
                v = np.array(tok[10:13], float)
                if tok[0] == "HETATM" and tok[2] == "CA":
                    ions[i] = v
                if tok[0] == "ATOM":
                    assert seq[i - 1] == AA[tok[5]]
                    atoms.setdefault(i, {})[tok[3]] = v
        assert columns[16:19] == ["auth_seq_id", "auth_comp_id", "auth_asym_id"]
        for k in [1978, 2042]:
            d, o, j = min(
                (np.linalg.norm(atoms[k][o] - ion), o, j)
                for o in ("OE1", "OE2")
                for j, ion in ions.items()
            )
            gap = min(
                np.linalg.norm(atoms[1978][x] - atoms[2042][y])
                for x in ("OE1", "OE2")
                for y in ("OE1", "OE2")
            )
            rows.append(
                dict(pdb=name, rat=k, human=k + 8, ion=j, oxygen=o, distance_A=d, pair_OO_A=gap)
            )
    save("itpr_cryo", rows, OBS)


def pocket_control():
    """Compare local C-alpha and carboxyl oxygen geometry. No imputed calcium positions."""
    models = catalog()
    ref = models["9O1M"][2]
    rows = []
    for key, (name, seq, at, mp, ions, conf) in models.items():

        def center(o):
            return np.mean([v for s, v in o.items() if s.startswith(("OE", "OD"))], axis=0)

        refpt = [center(ref[i]) for i in ACID]
        testpt = [center(at[mp[i]]) for i in ACID]
        for j, k in combinations(range(len(ACID)), 2):
            rows.append(
                dict(
                    model=key,
                    ref1=ACID[j],
                    ref2=ACID[k],
                    site1=mp[ACID[j]],
                    site2=mp[ACID[k]],
                    reference_A=np.linalg.norm(refpt[j] - refpt[k]),
                    target_A=np.linalg.norm(testpt[j] - testpt[k]),
                    evidence=SIM if key.startswith("ANO") else OBS,
                )
            )
    save("acid_geometry", rows)


def run():
    verify()
    RES.mkdir(exist_ok=True)
    scenes = {}
    structure_tables(scenes)
    itpr(scenes)
    rat_structures()
    pocket_control()
    fyn()
    tau()
    (RES / "scenes.json").write_text(json.dumps(scenes, separators=(",", ":"), allow_nan=False))


if __name__ == "__main__":
    run()
