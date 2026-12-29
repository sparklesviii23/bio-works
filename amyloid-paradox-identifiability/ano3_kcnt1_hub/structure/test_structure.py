"""Recalculate the geometry and challenge both assay and clinical-label tests."""

import json
from pathlib import Path
from importlib.util import spec_from_file_location, module_from_spec
import numpy as np
import pandas as pd
from scipy.spatial.distance import cdist
from scipy.stats import false_discovery_control

spec = spec_from_file_location("hub_structure", Path(__file__).with_name("run.py"))
m = module_from_spec(spec)
spec.loader.exec_module(m)


def read(s):
    return pd.read_csv(m.RES / (s + ".csv"))


def test_sources_and_inputs():
    m.verify()
    files = pd.read_csv(m.ROOT / "sources.csv")
    assert set(files.file) == {
        p.name for p in m.DATA.iterdir() if p.is_file() and not p.name.startswith(".")
    }
    assert files.coordinate_sha256.notna().sum() == 12
    assert files.sha256.str.fullmatch("[a-f0-9]{64}").all()
    assert len(files) == 24


def test_kcnt1_quaternary_geometry():
    d = read("kcnt1")
    for name in m.HUMAN + m.CHICK:
        seq, sub = m.assembly(name)
        assert len(sub) == 4
        for r in d[d.pdb == name].itertuples():
            pts = np.array([a[r.position]["CA"] for a in sub])
            targets = cdist(pts, pts)
            assert np.isclose(targets.max(1).mean(), r.opposite_CA_A)
            ds = []
            for i, a in enumerate(sub):
                j = targets[i].argmax()
                sides = lambda x: np.array(
                    [v for k, v in x[r.position].items() if k not in ("C", "O", "CA", "N")]
                )
                ds.append(cdist(sides(a), sides(sub[j])).min())
            assert np.isclose(np.mean(ds), r.opposite_side_A)
            assert (
                seq[r.position - 1]
                == r.aa
                == m.fasta("Q5JUK3" if name in m.HUMAN else "Q8QFV0")[r.canonical - 1]
            )
    met = d[d.aa == "M"].set_index("pdb")
    assert met.loc["5U70", "opposite_CA_A"] > met.loc["5U76", "opposite_CA_A"]
    assert np.isclose(met.loc["8HIR", "opposite_CA_A"], 19.46044)


def test_anogates_and_ions():
    sites = read("ano_sites")
    gate = read("ano_gates").set_index("model")
    for model, raw in [("ANO3", m.A3), ("ANO6", m.A6), ("9O1M", "9O1M"), ("9O1N", "9O1N")]:
        at, aa, ions, _ = m.pdb(raw)
        sel = sites[sites.model == model].set_index("reference")
        for q in sel.itertuples():
            assert aa[q.position] == q.aa
            if not ions or q.Index in (518, 563, 612):
                assert pd.isna(q.ion)
            else:
                value = np.linalg.norm(at[q.position][q.oxygen] - ions[q.ion])
                assert np.isclose(value, q.distance_A)
        sides = lambda i: [
            v for k, v in at[sel.loc[i].position].items() if k not in ("C", "N", "CA", "O")
        ]
        assert np.isclose(cdist(sides(518), sides(612)).min(), gate.loc[model].gate_A)
    assert 4 < gate.loc["9O1M"].gate_A < 5 < 13 < gate.loc["9O1N"].gate_A


def test_mapped_and_low_confidence():
    d = read("variants")
    c = pd.read_csv(m.V / "catalog.csv")
    assert list(d.key) == list(c.key)
    assert d.key.is_unique and d.position.between(1, 981).all()
    seq = m.fasta("Q9BYT9")
    assert all(seq[i.position - 1] == i.ref for i in d.itertuples())
    assert d.interface_A.isna().all()
    assert d[d.key == "S116L"].iloc[0].plddt < 50
    assert d[(d.key.isin(["W490C", "E510K", "R494W"]))].in_ICL1.all()
    assert d[d.key == "R494W"].iloc[0].motif_A == 0


def test_all_distances_and_surface():
    a, aa, _, _ = m.pdb(m.A3)
    d = read("residues").set_index("position")
    assert np.allclose(list(m.sasa(a).values()), d.accessibility_A2)
    for row in read("targets").itertuples():
        ids = [int(s[1:]) for s in row.positions.split()]
        assert row.n == len(ids)
        if row.target in ("N", "C", "cyto", "tm"):
            assert (d.loc[ids].accessibility_A2 >= 20).all() and (d.loc[ids].plddt >= 70).all()
        for side in ["", "side_"]:
            col = side + row.target + "_A"
            if col not in d:
                continue

            def coords(i):
                return [
                    v for k, v in a[i].items() if not side or k not in ("C", "CA", "N", "O")
                ] or [a[i]["CA"]]

            cloud = [v for j in ids for v in coords(j)]
            assert np.allclose([cdist(coords(i), cloud).min() for i in d.index], d[col])


def test_isoform_falsifiers():
    z = read("isoforms")
    u = z[z.tag == "none"].set_index("isoform")
    assert z.shared_groove.all() and z.shared_C.min() == 835
    assert u.loc[1].rxr == u.loc[2].rxr and u.loc[1].dxe == u.loc[2].dxe
    assert u.loc[1].ps_per_ratio / u.loc[3].ps_per_ratio > 2
    for i in [1, 2]:
        tag = z[(z.tag == "GFP") & (z.isoform == i)].iloc[0]
        assert tag.surface > u.loc[i].surface and tag.ps < u.loc[i].ps
    pred = read("isoform_predictions")
    for row in read("isoform_tests").itertuples():
        q = pred[(pred.model == row.model) & (pred.endpoint == row.endpoint)]
        for t, score in [("none", row.leave_one_out), ("GFP", row.tag_rmse)]:
            v = q[q.tag == t]
            assert np.isclose(np.sqrt(np.mean((v.observed - v.prediction) ** 2)), score)


def test_icl_provenance():
    t = read("shroff_domains").set_index("row")
    assert t.loc[17].sequence == "IWATVFL" + t.loc[4].sequence
    assert t.loc[17].length == 62 and t.loc[4].length == 55
    b = read("icl_blocks")
    assert len(b) == 6 and b.n.sum() == 16
    for _, z in b.groupby("date"):
        assert z.loc[z.mean_fraction.idxmax()].target == "ITPR1-ANO3_ICL1"


def test_permutation_and_matching():
    p = read("proximity")
    for _, d in p.groupby(["scheme", "family", "role"]):
        assert np.allclose(false_discovery_control(d.p_closer), d.q)
    assert np.allclose(false_discovery_control(p.p_closer), p.q_all)
    z = p[(p.family == "catalog") & (p.feature == "groove_A")].set_index("scheme")
    assert z.loc["unmatched"].q < 0.05 < z.loc["matched"].q
    a = read("ps_tests")
    assert (a.p_binary >= 0.25).all() and a.q_rank.min() > 0.05
    assert set(read("ps_positions").key) == {"S116L", "S651N", "V561L", "A599D"}


def test_scenes_from_coordinates():
    s = json.loads((m.RES / "scenes.json").read_text())
    assert len(s) == 12
    for name, r in s.items():
        a, aa, _, conf = m.pdb(r["pdb"])
        for x, y, z, i, label, score in r["points"]:
            assert np.allclose([x, y, z], a[i]["CA"]) and aa[i] == m.AA[label]
            if score is not None:
                assert score == conf[i]
