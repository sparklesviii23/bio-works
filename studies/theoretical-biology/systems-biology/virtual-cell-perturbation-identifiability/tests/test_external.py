"""Checks that separate matched arm results from incomplete training."""
from types import SimpleNamespace
import numpy as np
import pytest

from src.common import RESULTS, read_json
from src.external_static import splits
from src.full_inputs import split_cells
from src.full_query import query_groups
from src.full_scores import score
from src.scale_summary import check


def load(tag):
    return read_json(RESULTS/f"module11_{tag}.json")


def test_external_holdouts_and_cap():
    labels = np.repeat(np.arange(8),[400,40,45,46,72,48,55,33])
    for train,val,test in splits(np.array(["ctrl","A","B","A+B","A+C","B+C","D+C","A+D"])):
        pop, fit,valid,hold = split_cells(labels,train)
        combined = np.r_[fit,valid,hold]
        assert len(np.unique(combined))==len(combined)
        assert np.bincount(labels[combined]).max()==300
        assert not np.isin(labels[combined],np.r_[val,test]).any()
        assert len(pop)-len(combined)==100
    d = load("inputs")
    assert d["total_steps"]==467680
    for ds,count in zip(("norman","wessels23","replogle20"),(84143,29561,35981)):
        item=d["datasets"][ds]
        assert item["processed"]["n"]==count
        assert item["paired_steps"]==20*sum((x["training_cells"]+11)//12 for x in item["folds"])
        with pytest.raises(ValueError,match="Incomplete folds"):
            check([],ds,"pretrained",d)


def test_native_query_equivalence():
    seq = np.array([2,10,9,12,8,3])
    ids = np.array([[-1,-1],[9,-1],[9,20],[20,21],[9,12]])
    items = list(query_groups(seq,ids,True))
    assert len(items)==3
    assert {k:list(x) for x,group in items for k in group}=={
        1:[2,10,12,8,3],2:[2,10,12,8,3],3:list(seq),4:[2,10,8,3]}
    queries = list(query_groups(np.r_[2,np.arange(30,4124),3],ids,False))
    assert all(len(x)==4096 and x[0]==2 and x[-1]==3 for x,_ in queries)


def test_tuning_does_not_depend_on_test_outcomes(monkeypatch):
    from src import full_scores
    keys,y,order,n,v=full_scores.rows("norman",1)
    rng=np.random.default_rng(42)
    x=rng.normal(size=(len(keys),512))
    x[keys=="ctrl"]=0
    a=score("norman",1,x)
    y[order[n+v:]]+=7
    monkeypatch.setattr(full_scores,"rows",lambda *_:(keys,y,order,n,v))
    b=score("norman",1,x)
    for k in ["penalties","mixed_gf_weight","slope","calibration_slope"]:
        assert a[k]==b[k]
    assert b["loss"]["mixed"]>a["loss"]["mixed"]


def test_external_baselines_and_pilot():
    a,b=load("external_static"),load("frozen_pilot")
    for ds,n in [("wessels23",142),("replogle20",36)]:
        src=a[ds]
        assert src["n_pairs"]==n
        assert np.isclose(src["mixed_full"]["baseline"]["loss"],
                          src["primary"]["scores"]["sum_full"]["measured"]["loss"])
        for arm in b[ds].values():
            assert arm["controls"]==15
            assert len({k for f in arm["folds"] for k in f["pairs"]})==n
            assert sum(len(f["pairs"]) for f in arm["folds"])==n
            for key,mu in arm["loss"].items():
                assert np.isclose(mu,np.mean([x for f in arm["folds"] for x in f["losses"][key]]))
            assert np.isclose(arm["loss"]["additive"],src["primary"]["baselines"]["additive"]["loss"])
        assert b[ds]["pretrained"]["passes"]==b[ds]["random"]["passes"]
        assert len(src["split_stability"]["permuted"]["gains_by_draw"])==99


def test_mask_contrasts_and_alias_counts():
    d=load("external_factorial")["datasets"]
    panels=[v["primary"] for v in d.values() if "primary" in v]
    assert sum(x["matched_pairs"] for x in panels)==56
    assert len(set(k for x in panels for k in x["pair_labels"]))==40
    for x in panels:
        c=x["cross_fit"]
        assert c["contrasts"]["mask_l2"]["positive_pairs"]==x["matched_pairs"]
        for loss in ("l2","l4"):
            assert np.isclose(c["contrasts"]["mask_"+loss]["mean"],
                       c["arms"]["masked_"+loss]["loss"]-c["arms"]["retained_"+loss]["loss"])
    a=load("alias")
    assert set(a["background_absent"])==set(load("inputs")["datasets"]["norman"]["mapping"]["lost_symbols"])
    assert [a["primary"]["group"][str(k)]["pairs"] for k in range(3)]==[7,46,44]


def test_microbatch_checkpoint_resume(tmp_path,monkeypatch):
    """Use a tiny classifier to exercise the real ten-epoch restart and scoring logic."""
    torch=pytest.importorskip("torch")
    from src import full_train as train, full_scores
    torch.set_num_threads(1)
    monkeypatch.setattr(train,"STOP",tmp_path/"PAUSE")
    class Tiny(torch.nn.Module):
        def __init__(self):
            super().__init__()
            self.bert=torch.nn.Embedding(50,5)
            self.fc=torch.nn.Linear(5,3)
        def forward(self,x,attention_mask=None):
            h=self.bert(x).mean(1)
            return SimpleNamespace(logits=self.fc(torch.nn.functional.dropout(h,.1,self.training)))
    def build(*_):
        torch.manual_seed(27)
        model=Tiny()
        return model,torch.optim.AdamW(model.parameters()),list(model.parameters())
    keys=np.array(["ctrl","A","B","A+B","B+C"])
    order=np.arange(5)
    a=dict(labels=np.arange(24)%3,train_1=np.arange(16),valid_1=np.arange(16,21),
           holdout_1=np.arange(21,24),controls=np.zeros(150,int),conditions=keys,
           order_1=order,lengths_1=[3,1,1],tokens=np.arange(48),ptr=np.arange(0,49,2))
    monkeypatch.setattr(train,"network",build)
    monkeypatch.setattr(full_scores,"rows",lambda *_:(keys,None,order,3,1))
    monkeypatch.setattr(train,"query",lambda model,*_:model.weight.detach().numpy())
    monkeypatch.setattr(full_scores,"score",lambda dataset,f,x:dict(embedding=x))
    options=SimpleNamespace(microbatch=3,device="cpu",save_every=20,until=3)
    def run(folder):
        folder.mkdir(exist_ok=True)
        return train.fit(a,"replogle20",1,"pretrained",folder,"dummy",options)
    interrupted=tmp_path/"split"
    assert not run(interrupted) and not (interrupted/"result.json").exists()
    options.until=None
    assert run(interrupted) and run(tmp_path/"whole")
    assert read_json(interrupted/"result.json")==read_json(tmp_path/"whole"/"result.json")


def test_stopped_training_has_no_published_performance():
    schedule, snapshot = load("inputs"),load("training_snapshot")
    started = snapshot["starts"]
    assert snapshot["completed_fits"] == 0
    assert len(started)==6
    assert snapshot["planned_fits"] == 2*sum(len(d["folds"]) for d in schedule["datasets"].values())
    assert snapshot["planned_updates"]==schedule["total_steps"]==467680
    assert snapshot["completed_updates"]==sum(x["completed_updates"] for x in started)==16
    assert {(x["dataset"], x["arm"]) for x in started}=={
        (ds,arm) for ds in schedule["datasets"] for arm in schedule["arms"]}
    for x in started:
        fold=schedule["datasets"][x["dataset"]]["folds"][x["fold"]-1]
        assert x["phase"]=="paused" and x["completed_epochs"]==0
        assert x["planned_updates"]==fold["updates"] and x["completed_updates"]<fold["updates"]


def test_cross_screen_publication():
    from src.common import ROOT, PAPER
    from src.build_external import evidence, readme, article
    d=evidence()
    assert d["n"]==178 and d["cells"]==65542
    main=(PAPER/"virtual_cell_perturbation_identifiability.tex").read_text()
    supplement=(PAPER/"external_validation.tex").read_text()
    assert article(d) in main
    assert readme(d) in (ROOT/"README.md").read_text()
    assert main.split(r"\title{")[0] == supplement.split(r"\title{")[0]
    for screen in d["rows"]:
        for key in ("pre","random"):
            for method in ("fixed","recomposed","tuned","gf_calibrated","mixed"):
                assert f"{screen[key][method]:.4f}" in supplement
        gains=screen["stability"]["gain_by_partition"]
        assert len(gains)==20
        assert sum(x>1e-9 for x in gains)==screen["stability"]["n_improved"]
        assert np.isclose(np.mean(gains),screen["stability"]["measured"]-screen["stability"]["mixed"])
