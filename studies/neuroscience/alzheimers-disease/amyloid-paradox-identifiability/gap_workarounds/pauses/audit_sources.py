"""Optional independent re-extraction of the 61 multi-column input records.
Needs network access and PyMuPDF, or a local directory argument with the
two original files named in data/sources.csv. Does not change frozen data.
"""

import hashlib
from pathlib import Path
import re
import sys
import urllib.request
import xml.etree.ElementTree as ET

import pandas as pd

data = Path(__file__).resolve().parent / "data"


def fetch(name):
    src = pd.read_csv(data / "sources.csv").set_index("file").loc[name]
    raw = (
        (Path(sys.argv[1]) / name).read_bytes()
        if len(sys.argv) > 1
        else urllib.request.urlopen(src.url, timeout=60).read()
    )
    if hashlib.sha256(raw).hexdigest() != src.sha256:
        raise ValueError(f"Updated or inaccessible source: {name}")
    return raw


def verify(d, name):
    target = pd.read_csv(data / (name + ".csv"))
    pd.testing.assert_frame_equal(d, target, check_dtype=False)
    print(f"{name} matched {len(d)} rows")


def main():
    import pymupdf

    with pymupdf.open(stream=fetch("don.pdf"), filetype="pdf") as pdf:
        source = [page.get_text() for page in pdf]
    chunks = "\n".join(source[13:17]).split("Week ")[1:]

    def nums(s):
        return [float(x) for x in re.findall(r"-?\d+(?:\.\d+)?", s)]

    out = []
    for j, c in enumerate(chunks):
        v = [x.strip() for x in c.split("\n") if x.strip()]
        # A split row on pages 15–16 leaves four labels above the page break.
        if j == 14:
            v = v[:1] + [x.strip() for x in source[14].strip().split("\n")[-4:]] + v[1:]
        a = v.index("LS Mean Change (SE), N")
        b = v.index("LS Mean Diff (95% CI) vs. placebo")
        d = v.index("LS Mean Diff (95% CI) vs. stopped")
        vals = [
            nums(v[a + 1]),
            nums(v[a + 2]),
            nums(v[a + 3]),
            nums(v[b + 1]),
            nums(v[b + 2]),
            nums(v[d + 1]),
        ]
        assert all(len(k) == 3 for k in vals)
        out.append([["p-tau217", "GFAP"][int(j / 6) % 2], int(j >= 12), int(v[0])] + sum(vals, []))
    assert len(out) == 24
    df = pd.DataFrame(
        out,
        columns="endpoint no_ARIA_E week p sp np t st nt c sc nc tvp tvpl tvpu cvp cvpl cvpu tvc tvcl tvcu".split(),
    )
    df["evidence"] = "[OBSERVED HUMAN TRIAL]"
    df.pipe(verify, "donanemab")
    t = ET.fromstring(fetch("PMC11567862.xml"))
    table = list(t.iter("table"))[1]
    lst = []
    vlist = iter(
        [("APCC", a) for a in ("W26", "last_on", "washout", "paired")]
        + [("RBANS", a) for a in ("W13", "W26", "last_on", "washout", "paired")]
        + [("CDR-SB", a) for a in ("W26", "last_on", "washout", "paired")]
    )
    for row in table.iter("tr"):
        a = [" ".join(" ".join(t.itertext()).split()).replace("−", "-") for t in row]
        if "Mean (SD)" not in a[0]:
            continue
        try:
            ep, visit = next(vlist)
        except StopIteration:
            break
        lst.append([ep, visit] + nums(a[6]) + nums(a[8]))
    d = pd.DataFrame(lst, columns="endpoint visit t sd_t nt p sd_p np".split())
    d["evidence"] = "[OBSERVED HUMAN TRIAL]"
    d.pipe(verify, "generation")
    t = "\n".join(source[10:13]).split("Week ")[1:]
    ls = []
    for j, rec in enumerate(t):
        v = [x.strip() for x in rec.split("\n") if x.strip()]
        a = v.index("LS Mean Change (SE), N")
        b = v.index("LS Mean Diff (95% CI) vs. placebo")
        pval = next(v[i + 1] for i, x in enumerate(v) if x.startswith("P-value"))
        ls.append(
            [["p-tau217", "GFAP", "NfL", "Ab42/40"][j // 6], int(v[0])]
            + nums(v[a + 1])
            + nums(v[a + 2])
            + nums(v[b + 1])
            + [pval]
        )
    d = pd.DataFrame(ls, columns="endpoint week p sp np t st nt tvp tvpl tvpu pvalue".split())
    d["evidence"] = "[OBSERVED HUMAN TRIAL]"
    d.pipe(verify, "pontecorvo")


if __name__ == "__main__":
    main()
