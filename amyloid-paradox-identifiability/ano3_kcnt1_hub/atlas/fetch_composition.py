"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Independent composition model on overlapping donors."""

import pandas as pd

from fetch import DATA, get, ledger, save


def main():
    key = "https://sea-ad-single-cell-profiling.s3.amazonaws.com/Multiregion_2026/model_outputs/pertpy_compositional_modeling/CPS_Local/Neuronal%3A%20Glutamatergic%20Neuronal%3A%20GABAergic_Supertype_results.csv"
    path = get("composition.csv", key)
    df = pd.read_csv(path, low_memory=False)
    print(df.Covariate.value_counts(), flush=True)
    t = df[df.Covariate == "CPS_Local"]
    if t.empty:
        return
    print(t.head())
    print(t.groupby(["Region", "Cell Type"]).size().describe())
    agg = (
        t.groupby(["Region", "Cell Type"])
        .agg(
            n=("Final Parameter", "size"),
            median=("Final Parameter", "median"),
            negative=("Final Parameter", lambda z: (z < 0).mean()),
            positive=("Final Parameter", lambda z: (z > 0).mean()),
        )
        .reset_index()
    )
    save(agg, "cps_local")
    pd.DataFrame(ledger).to_csv(DATA / "composition_sources.csv", index=False)


if __name__ == "__main__":
    main()
