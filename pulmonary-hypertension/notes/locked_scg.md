# External check of pressure-model assumptions

Local plan on 15 December 2026 after the model derivations, review of SCG-RHC documentation and inspection of timing, headers and reference pressure summaries. No pressure sample had been evaluated at the time of writing. This is a feasibility check in heart failure. Clinical relevance to idiopathic pulmonary arterial hypertension requires separate data.

## Source and input

Use the twenty records with the study's dedicated PA and wedge baseline timestamps in PhysioNet SCG-RHC v1.0.0, mapped to the matching Baseline row of RHC_values.csv. Repeat in the subset with post-challenge timestamps and measured wedge. Use only the processed catheter pressure track. Check the original header units, range offsets and sample rate. Record hashes. Do not select additional subjects based on the visual quality of the waveform.

Use a 20-second window beginning at the listed time. The release gives one timestamp per position rather than both ends. Include centered and preceding windows as separate alignment sensitivities. The primary downstream pressure is the independently tabulated wedge mean. Latency and respiratory variation between two catheter positions are real limitations. Plot and report agreement of the raw window means with reference means, but do not select an alignment by that agreement.

## Reconstruction and test

Reduce lung-artery pressure to a median cycle. Low-pass the signal (zero-phase fourth order, 12 Hz), find pulse upstrokes and choose preceding troughs, then use beats from 0.6 to 1.4 times the tabulated heart-rate period. Require at least five complete cycles, without picking the most regular cycle. Equalize duration, sample 32 points per beat and take pointwise medians. Summarize count, variability, pulse size and discrepancy with separately recorded mean, peak and trough. Include low-pass and resolution sensitivities. Every record contributes at most one median cycle per phase.

Assume a two-element circuit with constant downstream pressure, an upper bound on resistance times flow equal to four times the observed mean gradient and one contiguous zero-inflow interval of at least half the cycle. Test whether any positive time constant can generate data inside pointwise ±2 mmHg intervals. Also evaluate exact samples, ±1, ±3 and ±5 mmHg, alternative downstream assumptions, alternative peak flow limits and shorter off periods. These are tolerances, not instrument accuracy claims. Exclude no record simply because its minimum is below the wedge. Report boundary failures separately. A failure of the assumed model or alignment is not evidence that the actual patient or the clinical pressure measurement is impossible.

At 32 points, test both 16 full no-inflow edges and the weaker 15-edge necessary condition for arbitrary phase. A positive construction gives a feasible discrete trajectory. A negative result must rest on necessary inequalities checked over all relevant parameter values. Otherwise label the record unresolved. Check formulas against independent linear programs and constructed signals. Separate exact consequences of the equations from sensitivity to sampling, catheter artifacts and the choice of median cycle.
