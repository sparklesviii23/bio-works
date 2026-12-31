"""Post hoc intervention on the geometry of double-perturbation embeddings."""
import numpy as np

from src.common import DATA, RESULTS, read_json, write_json
from src.geneformer_trial import DIR, SEEDS
from src.module10_pretraining import WIDE, FIRST, REGIMES
from src.module9_readout_interventions import center, make_design, sq
from src.prepare_readouts import BUNDLE, N, V

DATAFILE = DATA/"norman_composition_trials.json"
OUT = RESULTS/"module10_composition.json"
MODES = ("unchanged","queries_only","training_only","both")


def substitution(keys, k):
    """Learn a scale and intercept from paired features. No expression outcomes are fitted."""
    singles = {g:i for i,g in enumerate(keys[:N]) if "+" not in g and g!="ctrl"}
    sums = np.zeros((len(keys),N))
    pairs = []
    for i,name in enumerate(keys):
        if "+" in name:
            pairs.append(i)
            for gene in name.split("+"):
                sums[i,singles[gene]] = 1
        elif i<N:
            sums[i,i] = 1
        else:
            raise ValueError("Unexpected validation/test single")
    d = np.array([i for i in pairs if i<N])
    unit = np.eye(N)
    actual = center(unit[d])
    expected = center(sums[d])
    def product(a,b):
        return np.sum((a@k)*b)
    slope = product(actual,expected)/product(expected,expected)
    error = actual-slope*expected
    share = product(error,error)/product(actual,actual)
    sums[pairs] = unit[d].mean(0) + slope*(sums[pairs]-sums[d].mean(0))
    if not np.allclose(sums.sum(1),1) or not -1e-8<=share<=1+1e-8:
        raise ArithmeticError("Invalid feature projection")
    return sums, slope, share


def path(train_k, query_k, y, val, test):
    """Recenter kernel on the given training features after each intervention."""
    k = center(center(train_k).T).T
    q = query_k-train_k.mean(0)
    q -= q.mean(1,keepdims=True)
    # Match the original comparison's kernel scale after normalizing to mean diagonal 1.
    scale = N/np.trace(k)
    eig,u = np.linalg.eigh((k+k.T)*(.5*scale))
    w = ((q*scale @ u)[None,:,:]/(np.maximum(eig,0)[None,None,:]+WIDE[:,None,None])) @ u.T + 1/N
    w_val = w[:,:V]
    costs = np.sum((w_val@(y@y.T))*w_val-2*w_val*(val@y.T),axis=(1,2))
    chosen = [FIRST+np.argmin(costs[FIRST:]),np.argmin(costs)]
    return dict(penalty=WIDE[chosen],loss=[sq(w[i,V:]@y-test).mean() for i in chosen])


def contrast(keys, k, q, truth):
    y,val,test = truth[:N],truth[N:N+V],truth[-V:]
    repl, slope, err = substitution(keys,k)
    out = {}
    for mode in MODES:
        left = repl[:N] if mode in ("training_only","both") else np.eye(N)
        right = repl[N:]@k if mode in ("queries_only","both") else q
        out[mode] = path(left@k@left.T,right@left.T,y,val,test)
    # Keep every trained weight, intercept and original ridge penalty fixed.
    # This substitution is representable entirely as a linear combination of training fits.
    coef = np.linalg.solve(k+np.eye(N),center(y))
    direct = y.mean(0)+q@coef
    recombined = repl[N:]@(y.mean(0)+k@coef)
    direction = direct-recombined
    denominator = np.sum(direction[:V]**2)
    fraction = np.clip(np.sum((val-recombined[:V])*direction[:V])/denominator,0,1)
    fixed = {tag:sq(z[-V:]-test) for tag,z in
             [("direct",direct),("recombined",recombined),
              ("mixture",recombined+fraction*direction)]}
    # Post hoc sensitivity: the artificial zero row may dominate kernel normalization.
    # Keep that row's outcome and replace only its feature by the other training centroid.
    ix = list(keys[:N]).index("ctrl")
    other = np.arange(N)!=ix
    alt = np.eye(N)
    alt[ix] = other/other.sum()
    adjusted = path(alt@k@alt.T,q@alt.T,y,val,test)
    share = (N/(N-1))*k[ix,ix]/np.trace(k)
    return dict(fixed_penalty=fixed, fraction_direct=fraction, train_nonadditive_share=err,
                slope=slope,scores=out,control_trace_share=share,centroid_control=adjusted)


def record():
    runs = {}
    with np.load(BUNDLE) as b:
        names, orders, truth = b["conditions"],b["order"],b["truth"][:,:1000].astype(float)
        for i,order in enumerate(orders):
            a = b["operators"][i]
            gram = np.linalg.solve((np.eye(N)-a[:N]).T,a.T).T
            k = (gram[:N]+gram[:N].T)/2
            def add(name,k,q):
                runs.setdefault(name,[]).append(contrast(names[order],k,q,truth[order]))
            add("archived",k,gram[N:])
            for regime,arms in REGIMES.items():
                group,length = regime.split("_")
                for arm in arms:
                    for seed in SEEDS:
                        tag = f"-{i}" if group=="tuned" else ""
                        with np.load(DIR/f"{group}-{length}-{seed}{tag}-{arm}.npz") as r:
                            x = r["x"][0,order]
                            x -= x[:N].mean(0)
                            add(regime+"_"+arm,x[:N]@x[:N].T,x[N:]@x[:N].T)
    write_json(DATAFILE,dict(modes=MODES,order="Split first, then seeds 17,47,97 unless archived.",
                grids=["primary","extended"],runs=runs))


def main():
    data = read_json(DATAFILE)
    results = {}
    for name,rows in data["runs"].items():
        if len(rows)!=(5 if name=="archived" else 15):
            raise ValueError("Incomplete feature intervention")
        losses = np.array([[r["scores"][m]["loss"] for m in MODES] for r in rows])
        result = dict(mean_unexplained_share=np.mean([r["train_nonadditive_share"] for r in rows]),
                      mean_scale=np.mean([r["slope"] for r in rows]))
        for j,key in enumerate(data["grids"]):
            trial = losses[:,:,j]
            delta = trial[:,0]-trial[:,-1]
            result[key] = dict(loss=dict(zip(MODES,trial.mean(0))),
                             both_lower=(delta>0).sum(), split_gains=delta.reshape(5,-1).mean(1))
        fixed = {k:np.stack([r["fixed_penalty"][k] for r in rows]) for k in rows[0]["fixed_penalty"]}
        result["fixed_penalty"] = {k:v.mean() for k,v in fixed.items()}
        result["fixed_penalty_split_gains"] = (fixed["direct"]-fixed["recombined"]).reshape(5,-1).mean(1)
        result["direct_fraction"] = [r["fraction_direct"] for r in rows]
        result["mean_control_trace_share"] = np.mean([r["control_trace_share"] for r in rows])
        result["centroid_control_loss"] = np.mean([r["centroid_control"]["loss"] for r in rows],axis=0)
        results[name] = result
    write_json(OUT,dict(scope="Post hoc feature intervention, CLS full-response ridge. "
                        "Fit scalar times sum of singles plus vector offset using training pairs. "
                        "Change pair features only and retune penalty for each arm. "
                        "No observations from held-out pairs enter the feature substitution.",
                        results=results))


if __name__=="__main__":
    main()
