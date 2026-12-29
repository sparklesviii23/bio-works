"""Numerical and provenance checks for the channel and tau tables."""

from pathlib import Path
from importlib.util import spec_from_file_location, module_from_spec
import json
import numpy as np
import pandas as pd
import pytest
from scipy.stats import maxwell

spec = spec_from_file_location("channel_model", Path(__file__).with_name("run.py"))
m = module_from_spec(spec)
spec.loader.exec_module(m)


def read(name):
    return pd.read_csv(m.RES / (name + ".csv"))


@pytest.fixture(scope="module")
def models():
    return m.catalog()


def test_archive_manifest():
    m.verify()
    records = pd.read_csv(m.ROOT / "sources.csv")
    assert set(records.file) == {
        f.name for f in m.DATA.iterdir() if f.is_file() and not f.name.startswith(".")
    }
    assert records.coordinate_sha256.notna().sum() == 19
    assert records.file.nunique() == len(records)
    assert records.sha256.str.fullmatch("[a-f0-9]{64}").all()
    assert records.offset.notna().sum() == 10


def test_local_coordinates_and_register(models):
    t = read("helices")
    assert len(t) == 7 * 109
    ref = models["9O1M"][2]
    sham = read("alignment_controls")
    assert (sham.pocket_gate_equal == 8).all() and (sham.tm_equal == 109).all()
    for k, (_, seq, at, mp, ions, conf) in models.items():
        rr = t[t.model == k]
        x = rr[["x_A", "y_A", "z_A"]].to_numpy()
        y = np.array([at[mp[i]]["CA"] for i in m.TM])
        refx = np.array([ref[i]["CA"] for i in m.TM])
        assert np.allclose(np.linalg.norm(x - refx, axis=1), rr.residual_A, atol=2e-6)
        assert np.allclose(
            np.linalg.norm(x - x[0], axis=1), np.linalg.norm(y - y[0], axis=1), atol=2e-6
        )
        assert list(rr.target) == [seq[mp[i] - 1] + str(mp[i]) for i in m.TM]


def test_fits_vs_sham(models):
    for row in read("fit").itertuples():
        _, seq, at, mp, _, _ = models[row.model]
        ref = models[row.ref][2]
        group = {"all": [4, 5, 6, 7, 8], "pocket": [6, 7, 8], "groove": [4, 5, 6]}[row.domain]
        ids = [i for i in m.TM if m.TM[i] in group and mp[i] + row.register_shift in at]
        x = np.array([at[mp[i] + row.register_shift]["CA"] for i in ids])
        y = np.array([ref[i]["CA"] for i in ids])
        from scipy.spatial.transform import Rotation

        r, e = Rotation.align_vectors(y - y.mean(0), x - x.mean(0))
        assert np.isclose(e / np.sqrt(len(ids)), row.rms_A, atol=1e-6)
        assert np.isclose(np.linalg.det(r.as_matrix()), 1)
    t = read("fit").query('domain=="all" and register_shift==0 and model=="ANO3"').set_index("ref")
    assert t.loc["9O1M"].rms_A < 1.1 < t.loc["9O1N"].rms_A


def test_gate_and_pocket_distances(models):
    for g in read("gates").itertuples():
        _, seq, a, mp, _, _ = models[g.model]
        assert mp[g.ref1] == g.target1 and mp[g.ref2] == g.target2
        x = a[g.target1]
        y = a[g.target2]
        side = lambda xyz: [v for k, v in xyz.items() if k not in ("C", "O", "CA", "N")]
        assert np.isclose(min(np.linalg.norm(u - v) for u in side(x) for v in side(y)), g.side_A)
        assert np.isclose(np.linalg.norm(x["CA"] - y["CA"]), g.ca_A)
        assert np.isclose(np.linalg.norm(x[g.atom1] - y[g.atom2]), g.side_A)
    for row in read("calcium").itertuples():
        _, seq, at, mp, ions, _ = models[row.model]
        if not ions:
            assert pd.isna(row.distance_A)
            continue
        O = [v for s, v in at[row.target].items() if s.startswith(("OE", "OD"))]
        assert np.isclose(
            min(np.linalg.norm(u - ions[j]) for j in [1001, 1002] for u in O), row.distance_A
        )
    for row in read("acid_geometry").itertuples():
        for key, p, q, d in [
            (row.model, row.site1, row.site2, row.target_A),
            ("9O1M", row.ref1, row.ref2, row.reference_A),
        ]:
            at = models[key][2]
            center = lambda i: np.mean(
                [z for s, z in at[i].items() if s[0] == "O" and len(s) == 3], axis=0
            )
            assert np.isclose(np.linalg.norm(center(p) - center(q)), d)


def test_nonscrambling_counterexample_and_confidence():
    t = read("channels").set_index("model")
    assert t.acid_conserved.eq(5).all()
    assert t.loc["5OYB"].triad == "L547 S592 I641"
    assert t.loc["ANO3"].triad == "F604 L649 I698"
    assert 4 < t.loc["9O1M"].gate_A < 5 < 13 < t.loc["9O1N"].gate_A
    assert t.loc["ANO3"].plddt_min > 80 and t.loc["ANO6"].plddt_min > 70
    a = read("ano3_isoforms")
    assert a.identical_TM4_TM8.all() and m.fasta("Q9BYT9") == m.fasta("NP_113606.2")
    assert min(a.shared_C_tail) == 835


def test_unsupported_ion_positions():
    z = read("itpr")
    assert z.start.tolist() == list(range(1, 1402, 200)) and z.end.max() == 2758
    for row in z.itertuples():
        at, ids, ions, _ = m.pdb(f"AF-Q14643-F{row.fragment}-model_v6", offset=row.start - 1)
        assert not ions and all(m.fasta("Q14643")[i - 1] == v for i, v in list(ids.items())[::50])
        if row.start <= 1986 and row.end >= 2050:
            pairs = [(x, y) for x in ["OE1", "OE2"] for y in ["OE1", "OE2"]]
            assert np.isclose(
                row.oxygen_A, min(np.linalg.norm(at[1986][o] - at[2050][q]) for o, q in pairs)
            )
            assert np.isclose(row.CA_A, np.linalg.norm(at[1986]["CA"] - at[2050]["CA"]))
        else:
            assert pd.isna(row.oxygen_A)
    for name in ["8EAR", "8EAQ"]:
        import gzip

        raw = gzip.open(m.DATA / (name + ".cif.gz"), "rt").read().splitlines()
        d = {
            (int(t[16]), t[3]): np.array(t[10:13], float)
            for l in raw
            if l.startswith(("ATOM ", "HETATM "))
            for t in [l.split()]
            if t[18] == "A"
        }
        for row in read("itpr_cryo").query("pdb==@name").itertuples():
            assert np.isclose(
                np.linalg.norm(d[row.ion, "CA"] - d[row.rat, row.oxygen]), row.distance_A
            )
            assert np.isclose(
                row.pair_OO_A, min(np.linalg.norm(d[1978, x] - d[2042, y]) for x, y in pairs)
            )


def test_fyn_fragments():
    f = read("fyn")
    assert f.tau_441.between(212, 221).all()
    for (n, c, fyn), d in f.groupby(["pdb", "tau_chain", "fyn_chain"]):
        ta = m.pdb(n, c, 210 if n == "9GHK" else 0)[0]
        kin = m.pdb(n, fyn)[0]
        for r in d.itertuples():
            assert np.isclose(
                np.linalg.norm(ta[r.tau_441][r.tau_atom] - kin[r.fyn][r.fyn_atom]), r.nearest_A
            )
            assert r.within4 == (r.nearest_A <= 4)
        assert d[d.tau_441 == 216].within4.all()


def test_tau_domain_charge_and_baselines():
    t = read("tau_charges")
    d = read("tau_summary")
    for row in d.itertuples():
        group = t[(t.species == row.species) & (t.form == row.form)]
        seq = "".join(group.aa)
        assert len(seq) == row.n
        assert seq[row.Ypos - 1] == seq[row.Ypos - 1].upper() == "Y"
        assert seq[row.Ppos - 1] == "P" and seq[row.Spos - 1] == "S"
        q = np.array([m.q_side(a) for a in seq])
        assert np.allclose(q, group.q)
        assert np.allclose(np.convolve(q, np.ones(11), "same"), group.charge11)
        assert np.isclose(
            q.sum(), row.charge_N + row.charge_PR + row.charge_MT + row.charge_tail, atol=1e-6
        )
        for k, pos in [("P216", row.Ppos), ("S262", row.Spos)]:
            sd = np.sqrt(0.38 * 1.2 * (pos - row.Ypos) / 3)
            assert np.isclose(maxwell.cdf(2.0, scale=sd), getattr(row, "contact_" + k))
    assert np.isclose(d.iloc[1].charge_N - d.iloc[0].charge_N, -3.96, atol=0.001)
    a = read("tau_alignment")
    assert a.loc[17, "free_mouse"] == a.loc[28, "literature_mouse"] == 18
    assert a.literature_mouse.iloc[17:28].isna().all()
    assert d.contact_P216.iloc[1] < d.contact_P216.iloc[0]
    assert np.isclose(d.contact_P216.iloc[0], d.contact_P216.iloc[2])


def test_screening_and_ensemble_controls():
    e = read("electrostatics")
    a = e[e.condition == "native"]
    b = e[e.condition == "reverse_N"]
    assert np.allclose(a.N_MT_kBT, -b.N_MT_kBT) and np.allclose(a.N_PR_kBT, -b.N_PR_kBT)
    assert np.allclose(a.charge_MT - e[e.condition == "pS262"].charge_MT.to_numpy(), 1.8)
    q = read("shuffles")
    assert (q.scd < q.shamlo).all()
    p = read("paperclip")
    assert (p.both >= 0).all() and (p.both < p.Y_C + 0.003).all()
    assert (p.groupby(["species", "form", "kuhn_nm"]).both.diff().dropna() >= 0).all()


def test_browser_scene_coordinates_and_signs(models):
    data = json.loads((m.RES / "scenes.json").read_text())
    for name, v in data.items():
        atoms, aa, _, _ = m.pdb(v["pdb"], offset=1200 if name == "ITPR1" else 0)
        for x, y, z, i, label, charge in v["points"]:
            assert np.allclose([x, y, z], atoms[i]["CA"])
            assert aa[i] == m.AA[label]
            assert charge == int(aa[i] in "KR") - int(aa[i] in "DE")
        if name != "ITPR1":
            assert np.isclose(
                v["value"], read("channels").set_index("model").loc[name, "gate_A"], atol=0.00051
            )
