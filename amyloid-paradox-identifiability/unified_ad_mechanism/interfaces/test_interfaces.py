"""Cross-check tables against deposited coordinates and analytical controls."""

from pathlib import Path
import math, json, csv, importlib.util
import numpy as np
from scipy.spatial.distance import cdist

DIR = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("interfaces_runner", DIR / "run.py")
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)


def tab(name):
    with (m.OUT / (name + ".csv")).open() as file:
        return list(csv.DictReader(file))


def test_structural_records_and_checksums():
    m.verify()
    with (m.DATA / "manifest.csv").open() as f:
        manifest = list(csv.DictReader(f))
    assert len(manifest) == 14
    for r in manifest:
        assert r["uniprot"]
        assert sorted(set(a.c for a in m.read(r["pdb"])[1])) == list(r["atom_chains"])
    assert len(m.read("2L7B")) == 20
    assert {a.res for a in m.read("5UD8")[1] if a.n == 47} == {"HIS"}
    assert {a.res for a in m.read("5UD7")[1] if a.n == 47} == {"ARG"}


def test_ps_contact_map_each_distance():
    v = m.read("6B8O")[1]
    aa = m.groups([a for a in v if a.res != "PSF"], lambda a: (a.c, a.n))
    ps = m.groups([a for a in v if a.res == "PSF"], lambda a: a.c)
    rows = tab("ps_contacts")
    assert len(rows) == len(aa) * len(ps) == 1929
    for r in rows:
        left = aa[r["chain"], int(r["n"])]
        right = ps[r["lig_chain"]]
        dist = cdist(m.xyz(left), m.xyz(right))
        assert abs(float(r["nearest_A"]) - dist.min()) < 1e-6
        assert abs(float(r["head_A"]) - dist[:, [a.atom in m.HEAD for a in right]].min()) < 1e-6
        assert int(r["full4"]) == (dist.min() <= 4)
    patch = {int(x["n"]): float(x["min_heavy_A"]) for x in tab("ps_patch")}
    assert 2.8 < patch[67] < 3 and 2.8 < patch[68] < 3
    assert min(patch[i] for i in [47, 48, 62]) > 5
    assert max(patch[i] for i in m.HYDRO) < 4
    assert [int(r["contacting_residues"]) for r in tab("ps_null")] == [3, 0]


def test_trem_alignment_rigidity_and_false_contacts():
    ref = [a for a in m.read("6B8O")[1] if a.c == "B" and a.res != "PSF"]
    for r in tab("trem2_fit"):
        src = [a for a in m.read(r["code"])[1] if a.c == r["chain"] and a.res != "PSF"]
        transform, en, n = m.fit(src, ref, m.CORE)
        assert np.isclose(en, float(r["core_rms_A"]), atol=1e-6)
        assert np.isclose(np.linalg.det(transform(np.eye(3)) - transform(np.zeros(3))), 1)
        if r["code"] == "5UD8":
            assert float(r["n68_to_head_A"]) < 1.1 and float(r["window2_rms_A"]) > 7
        else:
            assert float(r["window2_rms_A"]) < 0.52


def test_fab_distances_and_clashes():
    for code, chain, fab, shift, _ in m.FABS:
        v = m.read(code)[1]
        lig = m.groups([a for a in v if a.c == chain])
        rx = m.xyz([a for a in v if a.c in fab])
        rows = [r for r in tab("fab_contacts") if r["code"] == code and r["peptide_chain"] == chain]
        assert len(rows) == len(lig)
        for r in rows:
            d = cdist(m.xyz(lig[int(r["abeta"]) - shift]), rx).min()
            assert abs(float(r["closest_A"]) - d) < 1e-6 and int(r["contact4"]) == (d <= 4)
        if code == "4XXD":
            assert [int(r["abeta"]) for r in rows if int(r["contact4"])] == list(range(16, 25))
    for r in tab("fab_transfer"):
        if r["source"] == "4XXD":
            assert (
                int(r["native_lt2"]) == int(r["translated_lt2"]) == 0
                and int(r["other_chains_lt2"]) > 200
            )
        if r["source"] == "3BAE":
            assert r["rms_A"] == "" and r["shared_ca"] == "0"


def test_sasa_bounds_and_quadrature():
    for r in tab("filament_surface"):
        assert 0 <= float(r["accessible_A2"]) <= float(r["isolated_A2"])
    for code, _, center, _ in m.FIBERS:
        atoms = m.read(code)[1]
        a = m.sasa(atoms, center[0], n=960)
        rr = [r for r in tab("filament_summary") if r["code"] == code and r["layer"] == "interior"]
        assert len(rr) == 2 and all(r["resolved_1_8"] == "0" for r in rr)
        expected = float(rr[0]["k16_v24_A2"])
        assert abs(sum(a[i] for i in range(16, 25)) / expected - 1) < 0.025
        assert all(0.21 < float(r["k16_v24_ratio"]) < 0.24 for r in rr)


def test_apoe_all_charge_sites_and_helix():
    records = {}
    for r in tab("apo_charges"):
        key = (r["code"], r["alt"], int(r["model"]))
        if key not in records:
            records[key] = {a.idx: a for a in m.read(key[0], key[1])[key[2]]}
        a = records[key][int(r["serial"])]
        assert a.atom == r["atom"] and a.n == int(r["n"])
        assert np.allclose(a.x, [float(r[s]) for s in "xyz"])
        assert int(r["q"]) == {"ARG": 1, "LYS": 1, "ASP": -1, "GLU": -1}[a.res]
        assert int(r["q_Ch"]) == (0 if a.n == 136 else int(r["q"]))
    for r in tab("apo_fit"):
        assert int(r["helix_charge"]) == 7 and int(r["ch_helix_charge"]) == 6
    for model in m.read("2L7B").values():
        ch = m.christchurch(model)
        assert [a for a in ch if a.n > 150] == [a for a in model if a.n > 150]
        b, g = [next(a.x for a in ch if a.n == 136 and a.atom == name) for name in ("CB", "OG")]
        assert np.isclose(np.linalg.norm(b - g), 1.41)


def test_screened_field_and_null():
    atoms = m.read("1NFN")[1]
    pts, idx, wt = m.probes(atoms, 384)
    anchor = next(a.x for a in atoms if a.n == 136 and a.atom == "CZ")
    ds = np.linalg.norm(pts - anchor, axis=1)
    for r in tab("apo_potential"):
        assert (
            float(r["null139_delta_mV"]) == 0
            and float(r["delta136_mV"]) < float(r["neutral25_delta_mV"]) < 0
        )
        if r["code"] == "1NFN":
            local = -14399.64548 / 78.5 / ds * np.exp(-ds * math.sqrt(float(r["salt_M"])) / 3.04)
            assert np.isclose(np.average(local, weights=wt), float(r["delta136_mV"]), atol=1e-6)
            assert np.isclose(
                np.average(local[idx == 136], weights=wt[idx == 136]),
                float(r["delta_at136_mV"]),
                atol=1e-6,
            )


def test_apo_heparin_disagreement():
    for r in tab("apo_assay_challenges"):
        assert int(r["sign_match"]) == (r["method"] == "SPR")
    for r in tab("apo_kd_checks"):
        assert abs(float(r["final_bound_state_nM"]) / float(r["KD_nM"]) - 1) < 0.06


def test_gold_geometry_and_shams():
    dist, j = m.match_gold(
        np.array([[0, 1], [3, 3], [2, 4]]), np.array([[[0, 0], [0, 2]], [[2, 4], [4, 4]]])
    )
    assert np.allclose(dist, [0, 1, 0]) and j.tolist() == [0, 1, 1]
    rec = tab("gold_summary")
    assert sum(int(r["particles"]) for r in rec) == 9678
    assert sum(int(r["segments"]) for r in rec) == 3352
    for r in rec:
        assert int(r["animals"]) == 1 and int(r["labels"]) <= int(r["particles"])
        assert float(r["labels_per_um"]) > float(r["shift_max_per_um"])
        assert (
            float(r["small30nm_per_um"])
            <= float(r["labels_per_um"])
            <= float(r["large55nm_per_um"])
        )


def test_scene_coordinates_and_units():
    scene = json.loads((m.OUT / "scenes.json").read_text())
    assert set(scene) == {"WT", "R47H", "I", "II", "Ch", "E3", "E4"}
    for key, d in scene.items():
        p = [
            a
            for a in m.read(d["pdb"])[1]
            if a.c == d["chain"] and a.atom == "CA" and a.res != "PSF"
        ]
        x = np.array([v[:3] for v in d["points"]])
        assert x.shape == (len(p), 3) and np.allclose(
            cdist(x, x), cdist(m.xyz(p), m.xyz(p)), atol=0.002
        )
        assert d["unit"] in ["mV", "Å", "Å²"] and d["evidence"].startswith("[")


def test_trem2_screening_and_charge_null():
    for r in tab("trem2_charge47"):
        for site in ("phosphate", "carboxyl", "amino"):
            d = float(r["to_" + site + "_A"])
            value = (
                14399.64548
                * float(r["assumed_charge47"])
                / (78.5 * d)
                * math.exp(-d * 0.15**0.5 / 3.04)
            )
            assert np.isclose(value, float(r["mV_" + site]), atol=1e-6)


def test_ion_surface_and_common_fab_window():
    byform = {}
    for r in tab("fibril_ions"):
        if r["n"] == "28":
            assert r["atom"] == "NZ"
            byform.setdefault(r["form"], []).append(float(r["ion_site_A2"]))
    assert min(byform["I"]) > 40 and max(byform["II"]) == 0
    for r in tab("contact_only_transfer"):
        assert int(r["shared_ca"]) == 9
        assert int(r["other_lt2"]) >= int(r["other_lt1_5"]) > 100
    for r in tab("K28_A42"):
        v = m.read(r["pdb"])[1]
        a = next(a for a in v if a.c == r["K28_chain"] and a.n == 28 and a.atom == "NZ")
        distances = [
            np.linalg.norm(a.x - b.x) for b in v if b.c != a.c and b.n == 42 and b.el == "O"
        ]
        assert np.isclose(min(distances), float(r["distance_A"]))
        assert (min(distances) < 3.1) == (r["form"] == "II")
