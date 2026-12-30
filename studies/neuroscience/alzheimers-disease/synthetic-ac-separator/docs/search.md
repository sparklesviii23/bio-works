# Why these twelve days?

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

The difficult comparison for this experiment is **slow A versus B**. In the first days of a gap both retain much of the benefit. The late gap reveals how far A has fallen, and restart separates it from C. The search also reserves readings before the gap and near the end so a simple drift cannot explain every change.

## Scope of the optimization

The numerical optimum below is for a particular synthetic discovery population, observation model, fixed budget, search library and objective. It is not a universal biological optimum or a recommendation about treatment.

- The library has six gaps of length 28, 42, 56, 70, 84 and 90 days, six corresponding 25%-amplitude step programs, four 14/42-day interval programs, one variable-interval program, and the 14-day and 28-day reference programs. The variable-interval sequence is a discrete probe, not a continuously swept sinusoid.
- D4 has 12 paired digital and rapid visits. The candidate calendar contains every integer day from −28 to the program end. The first, −16, 0 and last days are fixed. Any two dates must be at least three days apart. For gap90 the end is 146. No cost adjustment equalizes the differing horizons across programs.
- The other budgets of 8, 16 and 20, and the regular weekly and fortnightly schedules, are comparisons. D2 and D3 compete among regular cadences for the main results. Their additional 12-visit searches hold −28, −14, 0 and the last regular visit fixed, with at least seven days between observations. D1 is fixed.
- The discovery population contains 2,048 synthetic people. The main 12-visit certificate uses the empirical moments of the complete daily candidate panel. A subset takes its principal submatrix. On these dense grids jitter can reorder neighboring candidate days, so the error process is generated in actual time order. Dates retained under the three-day constraint retain their order. The selected schedules are later generated afresh for training and held-out comparisons.

For each of three pairwise differences Δ and five half-times h, calculate the per-person squared Mahalanobis distance after removing unknown linear trends. For a schedule S the discovery criterion is

    J(S) = min over the 15 comparisons of sqrt(Δₛᵀ Pₛ Δₛ).

For a common Gaussian covariance, the information for the mixing coordinate between a pair of means is ΔᵀPΔ. This gives a concrete Fisher-information objective. For N independent people the squared distance scales by N. Maximizing this objective need not maximize accuracy under a different model, an unknown sensor, adversarial error or a different outcome.

## Search one, build and exchange

[design.py](../lab/design.py) uses a Schur complement to evaluate the information added by one more day after profiling out the drift. It adds the day that maximizes the weakest comparison, then exchanges optional days for improvements. Each recorded schedule is evaluated directly with a fresh submatrix inverse as a check. The [screen](../results/screen.csv) contains 162 schedules × 5 speeds. The locked winner was found before the independent validation.

| Paired observation plan within gap90 | Visits | Weakest distance |
|---|---:|---:|
| Every 14 days | 13 | 0.17653 |
| Every 7 days | 25 | 0.22318 |
| Selected | 8 | 0.20008 |
| Selected | 12 | **0.24196** |
| Selected | 16 | 0.26708 |
| Selected | 20 | 0.28236 |

More observations can improve the score. The result at 12 is conditional on the budget. The selected 12 can also beat the regular 25 because the calendars differ. A regular weekly grid ends on 140, six days before the last mandatory day in the 12-visit design. The comparison does not imply that discarding observations from a nested schedule creates information.

## Search two, bound all allowed calendars

The [independent search](../lab/certify.py) starts without the selected answer for gap90. It can use the A/B distance at h = 90 as an upper bound because every schedule's minimum across all 15 comparisons is no larger than this one. At the winning dates this pair is the minimum, so attaining its largest possible value solves the original maximin problem for the fixed moments. The code reevaluates all 15 distances to check this last step.

### Eliminate the mandatory observations and the trend

Take Δ for slow A versus B, V the stabilized covariance and D the nuisance columns from the [inference notes](inference.md). Let I index the nonbaseline changes at required dates and J the still-admissible optional changes. Define

    R = Vᵢᵢ⁻¹
    C = (Dᵢᵀ R Dᵢ)⁻¹
    a = C Dᵢᵀ R Δᵢ
    f = R(Δᵢ − Dᵢ a)
    B₀ = Δᵢᵀ f
    b = Δⱼ − Dⱼ a − Vⱼᵢ f
    Z = Dⱼ − Vⱼᵢ R Dᵢ
    K = Vⱼⱼ − Vⱼᵢ R Vᵢⱼ + Z C Zᵀ.

For any optional set S, the exact profiled information is B₀ + bₛᵀKₛₛ⁻¹bₛ. Diagonal standardization of b and K leaves this unchanged. Each day contributes two coordinates. Conditioning on another included day repeats the block Schur update.

### A bound that covers unvisited sets of dates

Choose d strictly smaller than the minimum eigenvalue of K and set L = K − dI. A Cholesky test checks positive definiteness with a numerical margin. All descendants after conditioning retain K ≥ dI, because minimizing a quadratic over the eliminated coordinates cannot lower it below d times the squared norm of the remaining coordinates.

For any real vector λ, write e = b − Lλ. For z supported on S,

    2 bᵀz − zᵀKz
      = λᵀLλ − (z−λ)ᵀL(z−λ) + 2eᵀz − d‖z‖²
      ≤ λᵀLλ + Σ over days i in S of ‖eᵢ‖²/d.

Maximizing the left side over z gives the exact remaining information. Maximizing the sum on the right over all remaining admissible calendars is a weighted interval dynamic program with a fixed cardinality. Dates are sorted. Either skip the last date or include it and take one fewer date from the prefix ending at least three days earlier. This bound holds for **every** λ. The numerical search for a good λ only affects speed.

The [C++17 solver](../tools/day_search.cpp) branches on including or excluding one optional day. Inclusion removes dates that are too close. It discards a branch only when its upper bound is below the incumbent with a numerical margin, or when there are no feasible calendars. At two remaining days it scores every permissible pair by a direct two-block update. An independent counting recurrence checks that pruned plus scored sets cover the full family.

### Results and scope of verification

The selected days are **−28, −16, 0, 17, 25, 83, 87, 91, 94, 103, 143, 146**. They achieve J = 0.241961453357 in the discovery moments. For the other 18 waveforms the solver starts from a comparison threshold 0.0001 below the winning distance. No competitor exceeds that lower threshold. A separate [fractional relaxation](../lab/optimality.py) gives an additional upper bound for each waveform. For the 84-day gap the four mutually exclusive cases are no visit on days 83–85, or a visit on exactly one of those days. Their largest bound is 0.240834. The other nonwinning patterns have even lower bounds. Fractional optimization chooses a witness for the inequality above. Its numerical convergence flag is not used as a proof of optimality.

| Accounting | Result |
|---|---:|
| Feasible gap90 schedules | 4,044,456,138,606 |
| Feasible calendars across all 19 programs | 107,147,876,632,729 |
| Direct terminal comparisons in this build | 889,303,985 |
| Independent small exhaustive cases | 7 |

The [discrete search log](../results/discrete_search.csv) reports evaluated and pruned counts. The [independent cases](../results/discrete_checks.csv) verify the solver against brute force, and [the branch bounds](../results/branches.csv) and [program bounds](../results/optimality.csv) retain the alternate certificates. The number of leaves can vary with platform rounding. This is a floating-point computational certificate. The control identities have separate formal proofs. The combinatorial solver and its numerical arithmetic have no such formal verification.

## How stable are the exact days?

Eight new discovery cohorts favored the 90-day pattern over the 84-day pattern under the same greedy and exchange search. They chose zero to three of the original eight optional dates exactly. The locked design retained about 94–96% of the reselected distance in those cohorts and beat the 25-visit regular schedule in five of eight. This reveals selection noise in the exact day assignments. The strongest recurring pattern is to observe the early gap, late gap, first days back and a later reference event. See [the full stability check](../results/selection_stability.csv).
