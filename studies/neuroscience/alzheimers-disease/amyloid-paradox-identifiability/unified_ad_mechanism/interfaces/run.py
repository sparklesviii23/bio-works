"""Experimental coordinate audit and explicit null models, no network access."""

from pathlib import Path
from typing import NamedTuple
from functools import lru_cache
import gzip, json, hashlib, csv
import numpy as np
from scipy.spatial import cKDTree
from scipy.spatial.distance import cdist

ROOT = Path(__file__).resolve().parent
DATA, OUT = ROOT / "data", ROOT / "results"
OBS = "[OBSERVED 3D STRUCTURE]"
BOUND = "[INFERRED PHYSICAL BOUND]"
SIM = "[IN-SILICO SIMULATION]"
SCENES = {}


def emit(name, rows, tag=BOUND):
    with (OUT / (name + ".csv")).open("w", newline="") as f:
        writer = csv.DictWriter(f, [k for k in rows[0] if k != "evidence"] + ["evidence"])
        writer.writeheader()
        for row in rows:
            writer.writerow(
                {
                    k: round(float(v), 7) if isinstance(v, (float, np.floating)) else v
                    for k, v in dict(evidence=tag, **row).items()
                }
            )


def verify():
    with (DATA / "manifest.csv").open() as f:
        for record in csv.DictReader(f):
            buf = (DATA / (record["pdb"] + ".pdb.gz")).read_bytes()
            if (
                hashlib.sha256(buf).hexdigest() != record["sha256_gzip"]
                or hashlib.sha256(gzip.decompress(buf)).hexdigest() != record["sha256_pdb"]
            ):
                raise ValueError("Coordinate mismatch " + record["pdb"])


class Atom(NamedTuple):
    c: str
    n: int
    res: str
    atom: str
    el: str
    x: np.ndarray
    idx: int
    b: float


@lru_cache(None)
def read(code, alt="A"):
    models = {1: []}
    m = 1
    with gzip.open(DATA / (code + ".pdb.gz"), "rt") as f:
        for s in f:
            if s.startswith("MODEL"):
                m = int(s[10:14])
                models[m] = []
                continue
            if (
                s[:6] not in ("ATOM  ", "HETATM")
                or s[16] not in (" ", alt)
                or s[76:78].strip() in ("H", "D")
                or float(s[54:60]) <= 0
            ):
                continue
            if s.startswith("HETATM") and s[17:20] not in ("PSF", "PCA"):
                continue
            x = np.array([float(s[j : j + 8]) for j in (30, 38, 46)])
            models[m].append(
                Atom(
                    s[21],
                    int(s[22:26]),
                    s[17:20],
                    s[12:16].strip(),
                    s[76:78].strip(),
                    x,
                    int(s[6:11]),
                    float(s[60:66]),
                )
            )
    return models


def xyz(atoms):
    return np.array([a.x for a in atoms])


def ca(atoms):
    return {a.n: a.x for a in atoms if a.atom == "CA" and a.res != "PSF"}


def fit(mobile, fixed, positions):
    x, y = ca(mobile), ca(fixed)
    shared = sorted(set(x) & set(y) & set(positions))
    u, v = np.array([x[i] for i in shared]), np.array([y[i] for i in shared])
    a, b = u.mean(0), v.mean(0)
    left, _, right = np.linalg.svd((u - a).T @ (v - b))
    rot = left @ np.diag([1, 1, np.linalg.det(left @ right)]) @ right
    transform = lambda points: (points - a) @ rot + b
    rms = float(np.mean(np.sum((transform(u) - v) ** 2, axis=1)) ** 0.5)
    return transform, rms, len(shared)


def groups(atoms, prop=lambda a: a.n):
    out = {}
    for a in atoms:
        out.setdefault(prop(a), []).append(a)
    return out


def nearest(left, right):
    mat = cdist(xyz(left), xyz(right))
    i, j = np.unravel_index(mat.argmin(), mat.shape)
    return left[i], right[j], mat[i, j]


def scene(key, pdb, atoms, scores, metric, value, unit, summary, tag, rename=None):
    points = [
        [
            *(round(x, 3) for x in a.x),
            a.n,
            (rename or {}).get(a.n, a.res),
            round(float(scores[a.n]), 3) if a.n in scores else None,
        ]
        for a in atoms
        if a.atom == "CA" and a.res != "PSF"
    ]
    SCENES[key] = dict(
        pdb=pdb,
        chain=atoms[0].c,
        points=points,
        metric=metric,
        value=round(float(value), 3),
        unit=unit,
        summary=summary,
        evidence=tag,
    )


def sphere(n):
    k = np.arange(n) + 0.5
    z = 1 - 2 * k / n
    angle = np.pi * (3 - np.sqrt(5)) * k
    return np.column_stack(
        (np.sqrt(1 - z * z) * np.cos(angle), np.sqrt(1 - z * z) * np.sin(angle), z)
    )


VDW = {"C": 1.7, "N": 1.55, "O": 1.52, "S": 1.8}


def surface(atoms, keep, n=384):
    # First non-overlapping water probe centers on the expanded van der Waals surface.
    x = xyz(atoms)
    tree = cKDTree(x)
    radii = np.array([VDW[a.el] + 1.4 for a in atoms])
    sample = sphere(n)
    for i, a in enumerate(atoms):
        if not keep(a):
            continue
        r = radii[i]
        points = x[i] + sample * r
        neighbors = tree.query_ball_point(x[i], r + radii.max())
        neighbors.remove(i)
        if neighbors:
            hit = cdist(points, x[neighbors], "sqeuclidean") < radii[neighbors] ** 2
            points = points[~hit.any(axis=1)]
        yield a, points, 4 * np.pi * r * r / n


HEAD = {"N", "CA", "CB", "C", "OT1", "OT2", "P", "O1", "O2", "O3", "O4"}
HYDRO = {41, 44, 69, 70, 74}
BASIC = {46, 47, 48, 62, 67, 68, 76, 77}
CDR1 = set(range(39, 49))
CDR2 = set(range(65, 77))
CORE = set(range(22, 126)) - CDR1 - CDR2 - set(range(77, 83)) - set(range(99, 110))


def trem2():
    atoms = read("6B8O")[1]
    prot = [a for a in atoms if a.res != "PSF"]
    ligands = groups([a for a in atoms if a.res == "PSF"], lambda a: a.c)
    rows = []
    for chain, sub in groups(prot, lambda a: a.c).items():
        for num, residue in groups(sub).items():
            for lig, ps in ligands.items():
                a, b, d = nearest(residue, ps)
                h, j, dh = nearest(residue, [z for z in ps if z.atom in HEAD])
                rows.append(
                    dict(
                        chain=chain,
                        n=num,
                        residue=a.res,
                        lig_chain=lig,
                        lig_num=b.n,
                        protein_atom=a.atom,
                        ps_atom=b.atom,
                        nearest_A=d,
                        ps_B=b.b,
                        head_protein_atom=h.atom,
                        head_ps_atom=j.atom,
                        head_A=dh,
                        full4=int(d <= 4),
                        head4=int(dh <= 4),
                        apoE_scan=int(num in HYDRO),
                        basic_or_adjacent=int(num in BASIC),
                    )
                )
    emit("ps_contacts", rows, OBS)
    summary = []
    for n in sorted(CDR1 | CDR2 | BASIC | HYDRO | {88, 89}):
        rr = [r for r in rows if r["n"] == n]
        if not rr:
            continue
        summary.append(
            dict(
                n=n,
                residue=rr[0]["residue"],
                min_heavy_A=min(r["nearest_A"] for r in rr),
                min_head_A=min(r["head_A"] for r in rr),
                pairs_le35=sum(r["nearest_A"] <= 3.5 for r in rr),
                pairs_le4=sum(r["full4"] for r in rr),
                pairs_le5=sum(r["nearest_A"] <= 5 for r in rr),
                head_pairs_le4=sum(r["head4"] for r in rr),
                apoE_scan=int(n in HYDRO),
            )
        )
    emit("ps_patch", summary, OBS)
    ref = [a for a in prot if a.c == "B"]
    ref_ca = ca(ref)
    ps = [a for a in ligands["B"] if a.atom in HEAD]
    models = []
    displacement = []
    for code, chains in [
        ("6B8O", "ABCDEF"),
        ("5UD7", "ABCDEF"),
        ("5UD8", "AB"),
        ("6Y6C", "AB"),
        ("5ELI", "AB"),
    ]:
        for c in chains:
            native = [a for a in read(code)[1] if a.c == c and a.res != "PSF"]
            trans, rms, k = fit(native, ref, CORE)
            transformed = [a._replace(x=trans(a.x)) for a in native]
            dev = {
                i: np.linalg.norm(x - ref_ca[i]) for i, x in ca(transformed).items() if i in ref_ca
            }
            summary_rms = lambda ids: np.sqrt(np.mean([dev[i] ** 2 for i in ids if i in dev]))
            by_num = groups(transformed)
            offsets = {i: nearest(z, ps)[2] for i, z in by_num.items()}
            for i in sorted(dev):
                displacement.append(
                    dict(
                        code=code,
                        chain=c,
                        n=i,
                        residue=by_num[i][0].res,
                        ca_shift_A=dev[i],
                        aligned_to_PSF_B_head_A=offsets[i],
                    )
                )
            inter = nearest(
                [a for a in by_num[47] if a.atom not in ("CA", "C", "O", "N")],
                [a for i in CDR2 if i in by_num for a in by_num[i]],
            )
            models.append(
                dict(
                    code=code,
                    chain=c,
                    variant=by_num[47][0].res,
                    core_atoms=k,
                    core_rms_A=rms,
                    window1_rms_A=summary_rms(CDR1),
                    window2_rms_A=summary_rms(CDR2),
                    window2_ca=sum(i in dev for i in CDR2),
                    r47_side_min_to_window2_A=inter[2],
                    r47_neighbor=inter[1].n,
                    head_contacts4=sum(d <= 4 for d in offsets.values()),
                    r47_to_head_A=offsets[47],
                    n68_to_head_A=offsets[68],
                )
            )
            if (code, c) in [("6B8O", "B"), ("5UD8", "A")]:
                wt = code == "6B8O"
                scene(
                    "WT" if wt else "R47H",
                    code,
                    transformed,
                    offsets,
                    "Asn68 to PS head",
                    offsets[68],
                    "Å",
                    "PSF B204 in the deposited complex."
                    if wt
                    else "WT lipid pose transferred to apo R47H by core alignment.",
                    OBS if wt else SIM,
                )
    emit("trem2_fit", models, SIM)
    emit("trem2_residues", displacement, SIM)
    sham = [p._replace(x=p.x + np.array([100.0, 0.0, 0.0])) for p in ps]
    emit(
        "ps_null",
        [
            dict(
                shift_A=d,
                min_A=nearest(ref, lig)[2],
                contacting_residues=sum(nearest(z, lig)[2] <= 4 for z in groups(ref).values()),
            )
            for d, lig in [(0, ps), (100, sham)]
        ],
        SIM,
    )


def sasa(atoms, chain, n=384):
    out = {}
    for a, dots, factor in surface(atoms, lambda a: a.c == chain, n):
        out[a.n] = out.get(a.n, 0) + len(dots) * factor
    return out


FABS = [
    ("4XXD", "C", "AB", 0, "solanezumab"),
    ("4XXD", "F", "DE", 0, "solanezumab"),
    ("3BAE", "A", "LH", 0, "WO2"),
    ("5MYX", "E", "AB", 2, "c24"),
    ("5MYX", "F", "CD", 2, "c24"),
]
FIBERS = [("7Q4B", "I", "BC", "DEHI"), ("7Q4M", "II", "AB", "EFIJ")]


def amyloid():
    contacts = []
    transfer = []
    exposure = []
    summary = []
    refs = []
    for code, chain, fab, shift, label in FABS:
        v = read(code)[1]
        peptide = [a._replace(n=a.n + shift) for a in v if a.c == chain]
        antibody = [a for a in v if a.c in fab]
        refs.append((code, chain, peptide, antibody, label))
        for i, sub in groups(peptide).items():
            a, b, d = nearest(sub, antibody)
            contacts.append(
                dict(
                    code=code,
                    fab=label,
                    peptide_chain=chain,
                    abeta=i,
                    residue=a.res,
                    atom=a.atom,
                    closest_A=d,
                    fab_chain=b.c,
                    fab_res=b.res,
                    fab_n=b.n,
                    fab_atom=b.atom,
                    fab_atom_serial=b.idx,
                    contact4=int(d <= 4),
                )
            )
    emit("fab_contacts", contacts, OBS)
    for code, label, middle, edges in FIBERS:
        atoms = read(code)[1]
        for c in middle + edges:
            strand = [a for a in atoms if a.c == c]
            az = sasa(atoms, c)
            free = sasa(strand, c)
            charges = {a.n for a in strand if a.res in ("GLU", "ASP", "LYS", "ARG")}

            def summed(vals, rr):
                return sum(vals[n] for n in rr if n in vals)

            for i, r in groups(strand).items():
                exposure.append(
                    dict(
                        code=code,
                        form=label,
                        chain=c,
                        layer="interior" if c in middle else "end",
                        n=i,
                        residue=r[0].res,
                        charged_sidechain=int(i in charges),
                        accessible_A2=az[i],
                        isolated_A2=free[i],
                        shielded_A2=free[i] - az[i],
                    )
                )
            mid = range(16, 25)
            summary.append(
                dict(
                    code=code,
                    form=label,
                    chain=c,
                    layer="interior" if c in middle else "end",
                    first=min(az),
                    resolved_1_8=sum(i <= 8 for i in az),
                    all_A2=sum(az.values()),
                    charged_residue_A2=summed(az, charges),
                    first_four_resolved_A2=summed(az, range(min(az), min(az) + 4)),
                    common_12_15_A2=summed(az, range(12, 16)),
                    k16_v24_A2=summed(az, mid),
                    core17_21_A2=summed(az, range(17, 22)),
                    k16_v24_isolated_A2=summed(free, mid),
                    k16_v24_ratio=summed(az, mid) / summed(free, mid),
                )
            )
            if c == middle[0]:
                scene(
                    label,
                    code,
                    strand,
                    az,
                    "Aβ16–24 surface",
                    summed(az, mid),
                    "Å²",
                    f"Internal chain in a ten-chain stack. Residues 1–{min(az) - 1} unresolved.",
                    BOUND,
                )
            if c not in middle:
                continue
            for src, chain, peptide, fab, name in refs:
                overlap = set(ca(strand)) & set(ca(peptide))
                if len(overlap) >= 6:
                    trans, rms, k = fit(peptide, strand, overlap)
                    mobile = trans(xyz(fab))
                    other = xyz([a for a in atoms if a.c != c])
                    near = cKDTree(other).query(mobile)[0]
                    target = cKDTree(xyz(strand)).query(mobile)[0]
                    clash = int((near < 2).sum())
                    clim = int((target < 2).sum())
                    translated = int((cKDTree(other).query(mobile + [200, 0, 0])[0] < 2).sum())
                    native = int((cKDTree(xyz(peptide)).query(xyz(fab))[0] < 2).sum())
                else:
                    rms = clash = clim = translated = native = None
                transfer.append(
                    dict(
                        pdb=code,
                        fiber_chain=c,
                        fab=name,
                        source=src,
                        source_chain=chain,
                        shared_ca=len(overlap),
                        rms_A=rms,
                        native_lt2=native,
                        central_lt2=clim,
                        other_chains_lt2=clash,
                        translated_lt2=translated,
                    )
                )
    emit("fab_transfer", transfer, SIM)
    emit("filament_surface", exposure)
    emit("filament_summary", summary)


SITES = {"ARG": ("CZ", 1), "LYS": ("NZ", 1), "ASP": ("CG", -1), "GLU": ("CD", -1)}


def charge_map(atoms):
    return {
        a.n: (a, SITES[a.res][1]) for a in atoms if a.res in SITES and a.atom == SITES[a.res][0]
    }


def christchurch(atoms):
    """Fixed-backbone short Ser side chain with OG along CB to CG."""
    cb, cg = [next(a.x for a in atoms if a.n == 136 and a.atom == s) for s in ("CB", "CG")]
    og = cb + 1.41 * (cg - cb) / np.linalg.norm(cg - cb)
    keep = {"C", "N", "O", "CA", "CB", "CG"}
    out = []
    for a in atoms:
        if a.n != 136:
            out.append(a)
        elif a.atom in keep:
            b = a._replace(res="SER")
            if a.atom == "CG":
                b = b._replace(atom="OG", el="O", x=og)
            out.append(b)
    return out


def probes(atoms, n):
    pts = []
    idx = []
    wt = []
    for a, x, f in surface(atoms, lambda a: 136 <= a.n <= 150, n):
        pts.extend(x)
        wt.extend([f] * len(x))
        idx.extend([a.n] * len(x))
    return np.array(pts), np.array(idx), np.array(wt)


def contributions(points, sites, salt):
    # q/(4 pi epsilon0 epsilon_r r) * exp(-r/lambda), with r in angstroms and output mV.
    distances = cdist(points, xyz([a for a, q in sites.values()]))
    charges = np.array([q for a, q in sites.values()])
    return (14399.64548 / 78.5) * np.exp(-distances * np.sqrt(salt) / 3.04) * charges / distances


def apoe():
    rows = []
    local = []
    charges = []
    fit_log = []
    for code, alt in [("1NFN", "A"), ("1GS9", "A"), ("1GS9", "B"), ("2L7B", "A")]:
        for model, v in read(code, alt).items():
            atoms = [a for a in v if a.c == "A" and a.n > 0]
            key = dict(code=code, model=model, alt=alt)
            base = "E4" if code == "1GS9" else "E3"
            mutant = christchurch(atoms)
            sites = charge_map(atoms)
            for i, (a, q) in sites.items():
                charges.append(
                    dict(
                        **key,
                        n=i,
                        res=a.res,
                        atom=a.atom,
                        serial=a.idx,
                        x=a.x[0],
                        y=a.x[1],
                        z=a.x[2],
                        q=q,
                        q_Ch=q if i != 136 else 0,
                    )
                )
            wt_pts = probes(atoms, 384)
            ch_pts = probes(mutant, 384)
            rot, rms, n = fit(atoms, read("1NFN")[1], range(136, 151))
            p = next(a.x for a in atoms if a.n == 112 and a.atom == "CA")
            fit_log.append(
                dict(
                    **key,
                    rms_helix_to_1NFN_A=rms,
                    ca_count=n,
                    ca112_to_136_A=np.linalg.norm(p - ca(atoms)[136]),
                    ca112_to_nearest_helix_A=min(
                        np.linalg.norm(p - ca(atoms)[j]) for j in range(136, 151)
                    ),
                    helix_charge=sum(q for i, (_, q) in sites.items() if 136 <= i <= 150),
                    ch_helix_charge=sum(
                        q for i, (_, q) in charge_map(mutant).items() if 136 <= i <= 150
                    ),
                )
            )
            for salt in [0.05, 0.15, 0.30] if code != "2L7B" else [0.15]:
                points, idx, wt = wt_pts
                parts = contributions(points, sites, salt)
                native = parts.sum(1)

                def knockout(i):
                    if i not in sites:
                        return native.copy()
                    return native - parts[:, list(sites).index(i)]

                fixed = knockout(136)
                cg_site = charge_map(mutant)
                other = contributions(ch_pts[0], cg_site, salt).sum(1)

                def avg(a):
                    return np.average(a, weights=wt)

                mean = avg(native)
                delta = avg(fixed) - mean
                roi = idx == 136
                local_delta = (
                    np.average((fixed - native)[roi], weights=wt[roi]) if roi.any() else None
                )
                ch_mean = np.average(other, weights=ch_pts[2])
                rows.append(
                    dict(
                        **key,
                        isoform=base,
                        salt_M=salt,
                        surface_A2=wt.sum(),
                        native_mV=mean,
                        neutral136_mV=avg(fixed),
                        delta136_mV=delta,
                        delta_at136_mV=local_delta,
                        mutated136_mV=ch_mean,
                        geometry_and_charge_delta_mV=ch_mean - mean,
                        mutated_area_A2=ch_pts[2].sum(),
                        neutral25_delta_mV=avg(knockout(25)) - mean,
                        neutral112_delta_mV=avg(knockout(112)) - mean,
                        null139_delta_mV=avg(knockout(139)) - mean,
                        monoanion_Kd_ratio_at_mean=np.exp(-delta / 26.72),
                        monoanion_Kd_ratio_at136=np.exp(-local_delta / 26.72)
                        if local_delta is not None
                        else None,
                    )
                )
                if salt != 0.15:
                    continue
                for state, (pts, num, weights), pot in [
                    ("native", wt_pts, native),
                    ("neutral136", wt_pts, fixed),
                    ("R136S", ch_pts, other),
                ]:
                    scores = {}
                    for i in range(136, 151):
                        mask = num == i
                        if mask.any():
                            scores[i] = np.average(pot[mask], weights=weights[mask])
                        local.append(
                            dict(
                                **key,
                                state=state,
                                n=i,
                                area_A2=weights[mask].sum(),
                                potential_mV=scores.get(i),
                            )
                        )
                    if (
                        alt == "A"
                        and code != "2L7B"
                        and (state == "native" or (base == "E3" and state == "R136S"))
                    ):
                        variant = base if state == "native" else "Ch"
                        text = (
                            "Fixed-backbone R136S model on E3."
                            if variant == "Ch"
                            else "Deposited apo domain, screened charge model."
                        )
                        scene(
                            variant,
                            code,
                            atoms,
                            scores,
                            "Helix 136–150",
                            np.average(pot, weights=weights),
                            "mV",
                            text,
                            SIM,
                            {136: "SER"} if variant == "Ch" else {},
                        )
    emit("apo_potential", rows, SIM)
    emit("apo_patch", local, SIM)
    emit("apo_charges", charges, SIM)
    emit("apo_fit", fit_log, BOUND)


PRE = "[OBSERVED BIOCHEMISTRY/PRECLINICAL]"


def match_gold(points, segments):
    # For each point, project onto finite segments, clamp, then retain only its nearest segment.
    if not len(points):
        return np.array([]), np.array([], int)
    if not len(segments):
        return np.full(len(points), np.inf), np.full(len(points), -1)
    delta = segments[:, 1] - segments[:, 0]
    offset = points[:, None, :] - segments[None, :, 0, :]
    fraction = np.einsum("ijk,jk->ij", offset, delta) / (delta * delta).sum(1)
    distance = np.linalg.norm(offset - np.clip(fraction, 0, 1)[:, :, None] * delta, axis=2)
    return distance.min(1), distance.argmin(1)


ANGPIX = 2.475217
CUTOFF = 56 + 300 / ANGPIX
PREPS = {
    "ArcSwe": "I-like",
    "APP23": "II",
    "Swe": "II",
    "APPPS1": "III",
    "ARTE10": "II/III",
    "SwDI": "DI mixture",
}


def immunogold():
    fields = []
    summary = []
    traces = []
    with (DATA / "gold_manifest.csv").open() as fp:
        for r in csv.DictReader(fp):
            if hashlib.sha256((DATA / r["file"]).read_bytes()).hexdigest() != r["sha256"]:
                raise ValueError(r["file"])
    for model, fold in PREPS.items():

        def coords(k):
            with (DATA / (model + "_" + k + ".csv")).open() as fp:
                a = list(csv.DictReader(fp))
            return np.array([[float(r["axis-" + str(i)]) for i in range(3)] for r in a])

        points = coords("Points")
        lines = coords("Shapes").reshape(-1, 2, 3)
        assert np.all(lines[:, 0, 0] == lines[:, 1, 0])
        ids = np.union1d(points[:, 0], lines[:, 0, 0])
        lengths = np.linalg.norm(lines[:, 0, 1:] - lines[:, 1, 1:], axis=1) * ANGPIX / 1e4
        if not (lengths > 0).all():
            raise ValueError(model)
        point_sets = [points[points[:, 0] == i, 1:] for i in ids]
        line_sets = [lines[lines[:, 0, 0] == i, :, 1:] for i in ids]
        nulls = np.zeros(31, int)
        counts = []
        insides = 0
        accepted = []
        for j, (i, pts, segs) in enumerate(zip(ids, point_sets, line_sets)):
            ds, which = match_gold(pts, segs)
            inside = ((pts >= 0) & (pts < 4096)).all(axis=1)
            insides += int(np.sum((ds < CUTOFF) & inside))
            labels = np.bincount(which[ds < CUTOFF], minlength=len(segs))
            counts.extend(labels)
            accepted.extend(ds)
            for x, length, k in zip(range(len(segs)), lengths[lines[:, 0, 0] == i], labels):
                traces.append(dict(model=model, image=int(i), segment=x, um=length, labels=k))
            fields.append(
                dict(
                    model=model,
                    fold=fold,
                    image=int(i),
                    n_points=len(pts),
                    segments=len(segs),
                    accepted=int(labels.sum()),
                    outside=int(sum(~inside)),
                )
            )
            for k in range(1, len(nulls) + 1):
                shadow = point_sets[(j + k) % len(ids)]
                nulls[k - 1] += int(sum(match_gold(shadow, segs)[0] < CUTOFF))
        accepted = np.array(accepted)
        total = lengths.sum()
        counts = np.array(counts)
        assert len(counts) == len(lengths)
        summary.append(
            dict(
                model=model,
                fold=fold,
                animals=1,
                fields_with_annotation=len(ids),
                particles=len(points),
                segments=len(lines),
                total_um=total,
                labels=int(counts.sum()),
                positive_segments=int(sum(counts > 0)),
                labels_per_um=counts.sum() / total,
                labels_no_outside_per_um=insides / total,
                small30nm_per_um=sum(accepted < 300 / ANGPIX) / total,
                large55nm_per_um=sum(accepted < 550 / ANGPIX) / total,
                shift_mean_per_um=nulls.mean() / total,
                shift_max_per_um=nulls.max() / total,
                shift_adjusted_per_um=(counts.sum() - nulls.mean()) / total,
            )
        )
    emit("gold_fields", fields, PRE)
    emit("gold_segments", traces, PRE)
    emit("gold_summary", summary, BOUND)
    # Independent negative-control structure from one of the rigid folds observed in SwDI.
    atoms = read("8OLN")[1]
    ref = [a for a in read("3BAE")[1] if a.c == "A"]
    fab = [a for a in read("3BAE")[1] if a.c in "LH"]
    controls = []
    for c in "EF":
        mono = [a for a in atoms if a.c == c]
        full = sasa(atoms, c)
        free = sasa(mono, c)
        trans, rms, k = fit(ref, mono, range(2, 9))
        crowd = cKDTree(xyz([a for a in atoms if a.c != c])).query(trans(xyz(fab)))[0]
        controls.append(
            dict(
                pdb="8OLN",
                chain=c,
                first=min(full),
                last=max(full),
                n_terminal_1to9_A2=sum(full[n] for n in range(1, 10)),
                n_terminal_1to9_isolated_A2=sum(free[n] for n in range(1, 10)),
                WO2_overlap_ca=k,
                WO2_rms_A=rms,
                WO2_other_lt2=int((crowd < 2).sum()),
            )
        )
    emit("gold_DI1_surface", controls, SIM)


def heparin():
    with (DATA / "heparin.csv").open() as fp:
        raw = list(csv.DictReader(fp))
    with (OUT / "apo_potential.csv").open() as fp:
        fields = [r for r in csv.DictReader(fp) if r["code"] == "1NFN"]
    rates = []
    challenge = []
    for r in raw:
        ka, koff = map(float, (r["kon_Ms"], r["koff_s"]))
        ratio = float(r["k2_s"]) / float(r["kminus2_s"]) if r["k2_s"] else 0
        kd = koff / ka / (1 + ratio) * 1e9
        rates.append(
            dict(
                method=r["method"],
                variant=r["variant"],
                KD_nM=float(r["KD_nM"]),
                both_bound_states_nM=kd,
                final_bound_state_nM=koff / ka / ratio * 1e9 if ratio else kd,
            )
        )
    for method in ("BLI", "SPR"):
        d = {r["variant"]: r["KD_nM"] for r in rates if r["method"] == method}
        observed = d["Ch"] / d["E3"]
        for field in fields:
            for site, col in [("helix", "delta136_mV"), ("Arg136", "delta_at136_mV")]:
                potential = float(field[col])
                predicted = np.exp(-potential / 26.72)
                challenge.append(
                    dict(
                        method=method,
                        salt_scenario_M=float(field["salt_M"]),
                        site=site,
                        ratio_Ch_E3=observed,
                        log_ratio_kBT=np.log(observed),
                        monoanion_ratio=predicted,
                        required_negative_unit_charges=np.log(observed) / np.log(predicted),
                        sign_match=int(np.log(predicted) * np.log(observed) > 0),
                    )
                )
    emit("apo_kd_checks", rates, BOUND)
    emit("apo_assay_challenges", challenge, SIM)


def charged_surfaces():
    out = []
    rigid = []
    bridge = []
    for code, form, middle, edges in FIBERS:
        v = read(code)[1]
        for c in middle:
            a, b, d = nearest(
                [a for a in v if a.c == c and a.n == 28 and a.atom == "NZ"],
                [a for a in v if a.c != c and a.n == 42 and a.el == "O"],
            )
            bridge.append(
                dict(
                    pdb=code,
                    form=form,
                    K28_chain=c,
                    K28_atom=a.atom,
                    A42_chain=b.c,
                    A42_atom=b.atom,
                    distance_A=d,
                )
            )
            ion_atoms = {"NZ", "OD1", "OD2", "OE1", "OE2", "NH1", "NH2"}
            site = lambda a: a.c == c and a.res in SITES and a.atom in ion_atoms
            for a, x, f in surface(v, site):
                out.append(
                    dict(
                        code=code,
                        form=form,
                        chain=c,
                        n=a.n,
                        res=a.res,
                        atom=a.atom,
                        charge_group=SITES[a.res][1],
                        ion_site_A2=len(x) * f,
                    )
                )
            for src, chain, fab, _, label in FABS[:2]:
                p = read(src)[1]
                trans, rms, k = fit(
                    [a for a in p if a.c == chain], [a for a in v if a.c == c], range(16, 25)
                )
                near = cKDTree(xyz([a for a in v if a.c != c])).query(
                    trans(xyz([a for a in p if a.c in fab]))
                )[0]
                rigid.append(
                    dict(
                        pdb=code,
                        fiber_chain=c,
                        fab=label,
                        source_chain=chain,
                        shared_ca=k,
                        K16_V24_rms_A=rms,
                        other_lt1_5=int(sum(near < 1.5)),
                        other_lt2=int(sum(near < 2)),
                    )
                )
    emit("K28_A42", bridge, OBS)
    emit("fibril_ions", out)
    emit("contact_only_transfer", rigid, SIM)
    out = []
    # Only the term contributed by the side chain at 47, at a fixed ligand pose.
    # Exclude mutant overlap from any proposed binding energy calculation.
    prot = read("6B8O")[1]
    ref = [a for a in prot if a.c == "B" and a.res != "PSF"]
    sites = {a.atom: a.x for a in prot if a.res == "PSF" and a.c == "B"}
    head = np.array([sites["P"], sites["C"], sites["N"]])
    for code, c in [("6B8O", "B"), ("5UD8", "A"), ("5UD8", "B")]:
        v = [a for a in read(code)[1] if a.c == c and a.res != "PSF"]
        trans, rms, k = fit(v, ref, CORE)
        atom_names = {"CZ"} if code == "6B8O" else {"ND1", "NE2"}
        center = trans(xyz([a for a in v if a.n == 47 and a.atom in atom_names]).mean(axis=0))
        distances = np.linalg.norm(head - center, axis=1)
        for q in [1.0, 0.0] if code == "6B8O" else [0.0, 1.0 / (1.0 + 10 ** (7.4 - 6.0)), 1.0]:
            values = (
                14399.64548 * q / (78.5 * distances) * np.exp(-distances * np.sqrt(0.15) / 3.04)
            )
            out.append(
                dict(
                    code=code,
                    chain=c,
                    assumed_charge47=q,
                    to_phosphate_A=distances[0],
                    to_carboxyl_A=distances[1],
                    to_amino_A=distances[2],
                    mV_phosphate=values[0],
                    mV_carboxyl=values[1],
                    mV_amino=values[2],
                )
            )
    emit("trem2_charge47", out, SIM)


def main():
    OUT.mkdir(exist_ok=True)
    verify()
    trem2()
    amyloid()
    apoe()
    immunogold()
    heparin()
    charged_surfaces()
    (OUT / "scenes.json").write_text(
        json.dumps(SCENES, ensure_ascii=False, allow_nan=False, separators=(",", ":")) + "\n"
    )
    print("TREM2, antibody contacts, filament surfaces and apoE fields rebuilt.")


if __name__ == "__main__":
    main()
