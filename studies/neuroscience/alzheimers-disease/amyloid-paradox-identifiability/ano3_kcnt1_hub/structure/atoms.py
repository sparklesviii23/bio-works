"""Heavy-atom parsing and global sequence alignment adapted from our channel analysis."""

from pathlib import Path
from scipy.spatial.distance import cdist
import csv, gzip
import numpy as np

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
RES = ROOT / "results"
SIM = "[IN-SILICO SIMULATION]"
OBS = "[OBSERVED 3D STRUCTURE]"
BIO = "[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL]"
TIS = "[OBSERVED HUMAN SINGLE-CELL/TISSUE]"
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
        if (DATA / (name + ".pdb.gz")).exists()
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
