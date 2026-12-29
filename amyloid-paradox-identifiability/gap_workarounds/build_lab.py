"""Generate a self-contained, network-disabled evidence explorer."""

from shared import ROOT, read
import json


def records(table, query=None, cols=None):
    df = read(table)
    if query:
        df = df.query(query)
    if cols:
        df = df[cols.split()]
    return json.loads(df.to_json(orient="records"))


def run():
    data = dict(
        genes=records(
            "genetics/results/primary",
            "endpoint in ['G6_ALZHEIMER','Bellenguez']",
            "gene tissue rsid F endpoint OR lower upper p power90",
        ),
        atp=records("energy/results/capacity"),
        anchors=records("energy/data/anchors"),
        trials=records(
            "pauses/results/observations", cols="study endpoint visit gap se unit source comparison"
        ),
        curves=records("bridge/results/curves"),
        bridge=records("bridge/results/retention"),
        pulse=records("vascular/results/pulse"),
        lag=records("vascular/results/lag"),
        profile=records("dynamics/results/profile"),
        best=records("dynamics/results/best"),
        roc=records("circuits/results/roc"),
        strata=records("circuits/results/strata"),
        severe=records("circuits/data/severity", "scope=='severe_series'"),
        simulated=records("circuits/results/restoration", "regime=='different_infer' and loss<100"),
    )
    text = (ROOT / "lab.template").read_text()
    (ROOT / "lab.html").write_text(
        text.replace(
            "___DATA___",
            json.dumps(data, allow_nan=False, separators=(",", ":"), ensure_ascii=False).replace(
                "<", "\\u003c"
            ),
        )
    )


if __name__ == "__main__":
    run()
