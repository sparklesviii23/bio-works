"""Reproduce the additional studies using the compact official split export and public weights."""
from pathlib import Path
import tempfile

import numpy as np

from src.common import ROOT, sha256_file, read_json
from src.prepare_prediction_moments import verified_download
from src.prepare_readouts import BUNDLE, MANIFEST, N, V
from src.input_audit import source_data
from src import (adapter_experiments, composition_trial, geneformer_trial, module10_pretraining,
                 neural_factorial, scbert_frozen, static_gene_trial)


def export_truth(directory):
    """Use exactly the observed profiles retained by the RDS extraction, without neural predictions."""
    if sha256_file(BUNDLE)!=read_json(MANIFEST)["sha256"]:
        raise ValueError("Check original readout checksum")
    with np.load(BUNDLE) as data:
        names = data["conditions"]
        def save(key,strings):
            (directory/key).write_text("\n".join(strings)+"\n")
        for i,ix in enumerate(data["order"],1):
            save(f"genes{i}.txt",data["genes"])
            save(f"{i}-ground_truth.txt",names)
            data["truth"].astype("<f8").tofile(directory/f"{i}-ground_truth.bin")
            for key,idx in zip(("train","val","test"),(ix[:N],ix[N:N+V],ix[-V:])):
                save(f"split-{i}-{key}.txt",names[idx])


def static_weights():
    directory = ROOT/".cache/static"
    directory.mkdir(exist_ok=True,parents=True)
    spec = static_gene_trial.ORIGIN
    for name,file_id,sha in (("best_model.pt",spec["best_model_id"],spec["best_model_sha256"]),
                             ("vocab.json",spec["vocab_id"],spec["vocab_sha256"])):
        url = f"https://drive.usercontent.google.com/download?id={file_id}&export=download&confirm=t"
        verified_download(url,directory/name,"sha256",sha)
    with np.load(BUNDLE) as b:
        genes = np.array(sorted(z for z in b["conditions"] if "+" not in z and z!="ctrl"))
    static_gene_trial.extract(directory,genes)


def main():
    h5,_ = source_data()
    static_weights()
    with tempfile.TemporaryDirectory() as temp:
        export_truth(Path(temp))
        adapter_experiments.prepare_trials(temp)
        scbert_frozen.prepare_frozen(temp)
    neural_factorial.main(h5)
    for length in (128,512):
        geneformer_trial.run(length, restart=True)
    module10_pretraining.pack()
    composition_trial.record()


if __name__=="__main__":
    main()
