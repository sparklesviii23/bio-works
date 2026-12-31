"""Frozen, position-free scBERT replay on Norman. No benchmark fine-tuning.

Inference follows TencentAILabHealthcare/scBERT@262fd4b9. With positions
off, identical tokens have identical states throughout. Compress keys by
multiplicity, retaining all six blocks, ten heads and random projections.
"""
from pathlib import Path
import h5py
import numpy as np

from src.adapter_experiments import SEED, GRID, N, V, substitutions, bin_features, fit
from src.common import DATA, RESULTS, ROOT, sha256_file, write_json
from src.input_audit import source_data, read_cells, H5_SHA256, PANEL_SHA256
from src.prepare_prediction_moments import read_vectors, verified_download, MD5, PARAMS_MD5

CACHE = ROOT / ".cache" / "scbert"
REV = "88256813cc7cdd241c02798c35b6477369f883c0"
URL = f"https://huggingface.co/kaichenxu/cape_scbert/resolve/{REV}/model.safetensors"
SHA = "8cb157a323a8097e22bba3400593d83f0d65b860d40361c406c7ef55fe01626f"
BUNDLE = DATA / "scbert_frozen_scores.npz"
OUTPUT = RESULTS / "module10_scbert.json"


def encoder():
    import torch
    import torch.nn.functional as F
    from safetensors.torch import load_file
    torch.set_num_threads(2)
    CACHE.mkdir(parents=True, exist_ok=True)
    file = CACHE / "frozen.safetensors"
    verified_download(URL, file, "sha256", SHA)
    w = {k.removeprefix("scbert."): v.double() for k,v in load_file(file, device="cpu").items()}

    def linear(x, k):
        return F.linear(x, w[k+".weight"], w.get(k+".bias"))

    def norm(x, k):
        return F.layer_norm(x, (200,), w[k+".weight"], w[k+".bias"])

    @torch.no_grad()
    def run(hist, tokens=None, positions=False):
        explicit = tokens is not None
        mult = torch.as_tensor(hist, dtype=torch.float64)
        b, length = mult.shape
        ids = torch.as_tensor(tokens) if explicit else torch.arange(6).expand(b,-1)
        x = w["token_emb.weight"][ids]
        if positions:
            x = x + w["pos_emb.emb.weight"][:length]
        for i in range(6):
            root = f"performer.net.layers.{i}."
            key = root + "0.fn."
            inp = norm(x, root+"0.norm")
            projection = w[key+"fast_attention.projection_matrix"]
            def head(name):
                return linear(inp, key+"to_"+name).reshape(b,length,10,64).transpose(1,2)

            def kernel(t, query):
                reduced = t * 64**(-.25)
                z = reduced @ projection.T
                if query:
                    m = z.amax(-1, keepdim=True)
                else:
                    # Published adapter calls the model one cell at a time.
                    masked = z.masked_fill(mult[:,None,:,None] == 0, -torch.inf)
                    m = masked.amax((1,2,3), keepdim=True)
                log_weight = z - .5*reduced.square().sum(-1, keepdim=True) - m
                return (log_weight.exp() + 1e-4) * projection.shape[0]**(-.5)
            q, k, v = kernel(head("q"), True), kernel(head("k"), False), head("v")
            if explicit:
                # Reference path uses the original linear attention contractions.
                y = q @ (k.transpose(-1,-2) @ v)
                y /= (q * k.sum(-2, keepdim=True)).sum(-1, keepdim=True)
            else:
                attn = (q @ k.transpose(-1,-2)) * mult[:,None,None,:]
                y = (attn/attn.sum(-1,keepdim=True)) @ v
            x = x + linear(y.transpose(1,2).reshape(b,length,-1), key+"to_out")
            ff = root + "1.fn.fn."
            x = x + linear(F.gelu(linear(norm(x, root+"1.norm"), ff+"w1")), ff+"w2")
        pooled = (norm(x, "norm") * mult[:,:,None]).sum(1)/mult.sum(1, keepdim=True)
        return pooled.numpy()
    return run


def verify_model(run):
    a = np.array([3,5,0,2,0,3,5,2,3,3,0])
    tokens = np.stack([a, a[::-1]])
    explicit = run(np.ones_like(tokens), tokens)
    compressed = run(np.stack([np.bincount(t,minlength=6) for t in tokens]))
    positioned = run(np.ones_like(tokens), tokens, positions=True)
    delta = abs(compressed-explicit).max()
    swap = np.linalg.norm(positioned[0]-positioned[1])
    if not delta < 1e-8 or not swap > 1e-8:
        raise ArithmeticError("Frozen encoder reference check failed")
    return delta, swap


def histograms(f, panel, bins, targets, n, subs):
    control, idx, cols, sources = subs
    genes = f["var/gene_name"].asstr()[:].tolist()
    in_panel = np.array([g in panel for g in genes])
    target_idx = [genes.index(g) for g in targets]
    x = f["X"]
    ptr = x["indptr"][:]
    base = []
    for row in control:
        sl = slice(ptr[row],ptr[row+1])
        ids = x["indices"][sl]
        keep = in_panel[ids]
        v = np.expm1(x["data"][sl])/1e4
        unit = v.min()
        norm = (v[keep]/unit)*(1e4/(np.sum(v*keep,dtype=float)/unit))
        codes = np.zeros(len(genes), dtype=np.int8)
        codes[ids[keep]] = np.minimum(np.log2(1+norm),5).astype(np.int8)
        if not np.array_equal(codes[target_idx], bins[row]):
            raise ValueError("Inconsistent target bins")
        counts = np.bincount(codes[in_panel], minlength=6)
        counts[0] += 16907 - in_panel.sum()  # unmapped genes and trailing zero
        base.append(counts)
    result = np.broadcast_to(np.array(base), (n,len(control),6)).copy()
    eye = np.eye(6,dtype=int)
    np.add.at(result, idx, eye[bins[sources,cols[:,None]]] - eye[bins[control,cols[:,None]]])
    if np.min(result)<0 or not np.all(result.sum(-1)==16907):
        raise ValueError("Invalid token counts")
    return result


def prepare_frozen(vectors_dir):
    vectors = Path(vectors_dir)
    run = encoder()
    explicit_error, swap = verify_model(run)
    h5, panel = source_data()
    pairs, losses, penalties, scales = [], [], [], []
    with h5py.File(h5, "r") as f:
        alignment, rows, targets, _, _, bins = read_cells(f,panel,vectors)
        for split in range(1,6):
            groups = [(vectors/f"split-{split}-{k}.txt").read_text().splitlines()
                      for k in ("train","val","test")]
            keys = sum(groups, [])
            truth = read_vectors(vectors,split,"ground_truth")
            if list(map(len,groups)) != [N,V,V] or len(set(keys)) != 225 or set(keys)!=truth.keys():
                raise ValueError("Invalid benchmark split")
            pairs.append(groups[2])
            y = np.stack([truth[k][:1000] for k in keys])
            # Match the first single-only draw of the reduced experiments.
            subs = substitutions(keys, rows, targets, "single_only",
                                 np.random.default_rng(SEED+200*split))
            h = histograms(f, panel, bins, targets, len(keys), subs)
            unique, index = np.unique(h.reshape(-1,6),axis=0,return_inverse=True)
            out = np.vstack([run(unique[i:i+64]) for i in range(0,len(unique),64)])
            features = out[index.ravel()].reshape(len(keys),100,200)
            err, ratio, scale = {}, {}, {}
            def score(name, x):
                pred, r, s, _ = fit(x,y)
                err[name] = pred(r*s)
                err[name+"_fixed"] = pred(1.)
                ratio[name], scale[name] = r,s
                return pred
            err["train_mean"] = np.sum((y[N+V:]-y[:N].mean(0))**2,axis=1)
            pred = score("frozen_3",features[:,:3].mean(1))
            err["frozen_3_diluted_fixed"] = pred(1/.03**2)
            score("frozen_100",features.mean(1))
            for name, x in bin_features(len(keys),bins,*subs):
                score(name,x)
            losses.append(np.stack(list(err.values())))
            penalties.append(list(ratio.values()))
            scales.append(list(scale.values()))
            print(f"Frozen encoder: split {split}, {len(unique)} distinct inputs",flush=True)
    np.savez_compressed(BUNDLE, names=np.array(list(err)), loss=np.stack(losses),
                        pairs=np.array(pairs), tuned=np.array(list(ratio)),
                        penalty=np.array(penalties), scale=np.array(scales),
                        alignment=alignment["max_abs_mean_error"], explicit_error=explicit_error,
                        positioned_swap=swap, seed=SEED, grid=GRID)


def main():
    with np.load(BUNDLE, allow_pickle=False) as d:
        loss = d["loss"]
        if (loss.shape != (5,len(d["names"]),31) or not np.isfinite(loss).all()
                or d["explicit_error"]>1e-8 or d["alignment"]>1e-5 or d["positioned_swap"]<1e-8
                or d["seed"] != SEED or not np.array_equal(d["grid"],GRID)):
            raise ValueError("Invalid frozen replay bundle")
        result = dict(
            scope="Public converted Panglao checkpoint with positions disabled. No benchmark fine-tuning.",
            design="First matched single-only draw per split, 100 controls, 163 train, 31 validation, 31 test",
            conventions="Fixed alpha 1. Otherwise validation-tuned ridge on a training-scaled penalty grid.",
            metric="Mean squared L2 over 1,000 genes. Tagged and histogram are reduced controls.",
            source=URL, weights_sha256=SHA, h5_sha256=H5_SHA256, panel_sha256=PANEL_SHA256,
            reference="https://github.com/TencentAILabHealthcare/scBERT/blob/262fd4b9/performer_pytorch/performer_pytorch.py",
            rds_md5=MD5, params_md5=PARAMS_MD5, bundle_sha256=sha256_file(BUNDLE),
            seed=SEED, penalty_grid=GRID, explicit_max_error=float(d["explicit_error"]),
            positioned_swap_l2=float(d["positioned_swap"]),
            loss=dict(zip(d["names"], loss.mean(axis=(0,2)))),
            by_split=dict(zip(d["names"],loss.mean(axis=2).T)),
            penalty_ratio=dict(zip(d["tuned"],d["penalty"].T)),
            train_variance=dict(zip(d["tuned"],d["scale"].T)))
    write_json(OUTPUT,result)
    return result


if __name__=="__main__":
    main()
