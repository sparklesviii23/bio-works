# Plaque clearance and early vascular effects

[The simulation](clearance.py) produces two **sensitivity signals**. Neither has a measured conversion to synapse loss or CDR-SB. The model keeps them separate because MRI-detected edema and microglial activity have different evidence and timing.

## Plaque-linked response

For supplied antibody concentration `D` in nM, estimated coating is `θ = D/(1.8 + D)`. [Söderberg et al., Table 6](https://pmc.ncbi.nlm.nih.gov/articles/PMC10119362/) measured an apparent fibril affinity of 1.8 ± 0.93 nM by surface plasmon resonance. Applying this to human plaques assumes equilibrium and accessible binding sites. This calculation takes exposure as given and omits antibody consumption by plaques.

Starting from zero with time in days, the model uses

```text
A′ = (θ − A) / activation_days
P′ = rate × A × (cap − P)
Z′ = P′ / cap − Z / recovery_days
```

`A` is delayed coating, `P` is the PET difference in Centiloids (placebo minus treated change), and `Z` is a dimensionless transient response to recent clearance. A zero activation time sets `A = θ`. Each step uses the mean endpoint coating, integrates activation and depletion analytically, then spreads the PET increment uniformly over that step for recovery.

Each run fits the asymptote `cap` (Centiloids) and `rate` (per day) by unweighted least squares. The four targets are approximately 21.2 at day 91 from [sponsor slide CO-21](https://www.fda.gov/media/169338/download#page=21) and 36.214, 52.014 and 59.118 at days 189, 371 and 553 from [PMDA Table 52](https://www.pmda.go.jp/files/000267068.pdf#page=73). The fit can compensate for lower exposure by increasing the rate. Its error describes agreement with those same data. With no exposure both parameters are set to zero as placeholders.

The default 3-day activation and 28-day recovery are assumptions. [Albertini et al., Figs. 2–3 and Extended Data 3](https://doi.org/10.1038/s41593-025-02125-8) found clearance in a three-day tissue assay and Fc-dependent plaque removal in mice carrying human microglia. After eight weeks there was no detected decrease in paired synaptic puncta within 5 µm of plaques. These experiments establish neither a human response time nor a clinical penalty.

## MRI-detected edema or effusion (ARIA-E)

[Honig et al., Table 2, Fig. 1 and accompanying text](https://doi.org/10.1186/s13195-024-01441-8) report ARIA-E in 113/898 treated and 15/897 placebo participants in the core trial, with symptoms in 25/898 treated. We apply the reported core-plus-extension onset timing to the core treated proportion. The cumulative share among cases rises linearly from zero to 71%, 92% and 100% on days 91, 189 and 553.

Convolving those first detections with survival of unresolved MRI findings gives the active treated fraction. Exponential resolution rates of `ln(111/51)/90` per day through day 90 after detection and `ln(51/21)/30` thereafter match the reported 60/111 and 90/111 resolutions by 90 and 120 days. Continuing the second rate beyond day 120 is an extrapolation.

At day 189 the model gives **2.90% active** versus **11.58% ever detected** in the treated group. This template is independent of the supplied drug curve, even in a zero-exposure control. It omits recurrence, MRI scheduling, treatment pauses and placebo subtraction. It cannot infer individual risk, symptomatic prevalence, microglial damage or a causal treatment effect.
