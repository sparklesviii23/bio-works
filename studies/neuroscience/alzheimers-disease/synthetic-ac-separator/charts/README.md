# [SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

[charts.npz](charts.npz) contains 12,000 synthetic profiles for the selected 90-day gap at a nominal 14-day response half-time and 15% residual floor. [example.csv](example.csv) is a readable long-form extract of the first ten. The [offline viewer](../explore.html) displays them. No rows come from real participants.

## Read the arrays

```python
import numpy as np
with np.load('charts/charts.npz', allow_pickle=False) as t:
    print(t['label'].item())
    print(t['mechanisms'])                  # A, B, C
    print(t['rapid_day'][4] + 0.5)          # synthetic record 005
    print(t['rapid'][0, 4])                 # its noisy A readings
    print(t['rapid_seen'][4])               # availability
```

All mechanisms reuse a person's profile and error draws. They are alternate potential charts. No classifier receives multiple potential outcomes of the same individual together. The simulator retains every requested mechanism at every speed in its scoring runs. The exported individual example cohort fixes one speed to keep the portable archive small. Use [the generator](../lab/charts.py) and [the experiment module](../lab/experiment.py) for other speeds.

| Field | Axes | Meaning |
|---|---|---|
| label, mechanisms, n, seed, response_half_days | Metadata | Generation label, model order, cohort size, seed and nominal half-time |
| id | Person | Synthetic integers 1–12,000 |
| rapid, digital | Mechanism × person × 12 | Paired rapid full-effect units and digital point-equivalents |
| weekly | Mechanism × person × 25 | Extra continuous digital series at weekly dates |
| cdr | Mechanism × person × 5 | Additional half-point CDR-SB series at nominal days −28, 14, 70, 105 and 146 with ±8-day windows. D1 has a different calendar |
| p_tau217, GFAP, YWHAG_NPTX2, TMS_EEG_P30 | Mechanism × person × 12 | Hypothetical signed change indices in percentage points on rapid-channel dates |
| Any channel plus _nominal | Visit | Scheduled relative day |
| Any channel plus _day or _seen | Person × visit | Actual day index and availability. Times are day index + 0.5. Unobserved measurements are NaN |
| planned_pulses | Event | Nominal input times including run-in |
| pulse_days | Person × event | Delivered time, with −999 for a skipped pulse. Events after exit can still exist in the simulator |
| exit_day | Person | End of observation. 10000 means no loss within the horizon |
| CL_L_per_hour, V1_L, V2_L | Person | Individual clearance and volumes |
| PK_terminal_half_days, PK_fast_half_days, individual_half_days | Person | Two serum decay half-lives and one biological half-time |
| baseline, background_slope, relative_gain, marker_gain, potency, usual_target | Person | Latent severity, slope per day, gains, K and μ |
| serum_mid, effective_input, A_state | Person × 12 | Latent serum at the last integration midpoint before observation, normalized input and delayed response at the rapid visit. They exist even if the measurement is missed |

Only the actual noisy channel values and dates enter the decision rules. Recorded return dates are additionally used by the simple contrasts. Personal exposure and states are exported to inspect the simulator. The plotted example of a clinical series in the gap is separate from the deliberately forced [six-month synthetic profiles](../anchors/coarse.npz).

The script [charts.py](../lab/charts.py) reconstructs the scored within-person changes from the raw export and checks agreement before finishing. The [model guide](../docs/model.md) lists assumptions for each proxy. Real biomarker concentrations or directions should never be inferred from these signed indices.

## Replay a group from the stored readings

Run `python -B -m lab.read_group --group 1` from the laboratory directory using the prepared environment. Choose a number from 1 to 93. The [standalone reader](../lab/read_group.py) takes one matrix of noisy rapid readings, a nominal calendar, actual dates and event records. It never needs a second potential outcome. It derives the paired differences directly, looks up the frozen centers and cutoffs, and reveals the hidden label only after scoring.

The [three-comparison replay](../results/replay_full.csv) partitions 11,904 of the 12,000 records into 93 blocks of 128. It uses each of the three outcomes separately in each block. Of 279 decisions, 278 were right. In block 36, records 4,481–4,608 under B had an unusually negative rebound of −0.1395. The squared distances were 0.0327 to A and 0.0353 to B, so the group narrowly crossed the boundary. The [four-reading replay](../results/replay_four.csv) extracts only four rapid dates from 46 blocks of 256. All 138 decisions were right. In each replay an incomplete final block is unused.

These checks use the exported 14-day population for reproducibility. The [independent confirmation](../results/compact_confirmation.csv) provides the larger five-speed test, with four-reading attendance simulated separately. The offline viewer selects one class per 128-person block for the hidden examples. The chosen class is balanced by a fixed random permutation, with 31 blocks per mechanism. A separate button explicitly selects the recorded error.

## Two ordered intervals

[ordered_example.csv](ordered_example.csv) contains the first group of 1,024 profiles from a separate [test of nondecreasing direct responses](../docs/order.md). Each row contains an artificial record number, return event time if observed, reported early and return exposure bounds in synthetic concentration units, the four actual sensor times and up to four readings under each alternative. A3.5 through A90 are lagged cases at different population half-times. C and B are direct and retained. Only one alternative enters a decision. A blank is unavailable. The [independent reader](../lab/order_read.py) reads the saved fields and recomputes 28 decisions without the latent trajectories.

## Three ordered intervals

[bracket_example.csv](bracket_example.csv) contains the first group of 4,096 under the combined challenge. It stores three event times, three exposure reports with up to 10% relative error, actual endpoint times for three windows, and noisy rapid readings for each of the seven counterfactual settings. Unavailable fields are blank. The [reader](../lab/bracket_read.py) forms a decision from one outcome channel at a time. Run `python lab/bracket_read.py` with standard Python to reproduce all 14 outcomes across two calibration ranges.

## Digital scores without a fast sensor

[digital_features.npz](digital_features.npz) contains the first 20,000-person group of the longer synthetic experiment. The `projected` array has shape 20,000 × 7 × 6. The second axis, `channels`, selects a possible observed outcome. The final axis, `features`, is the six weighted sums derived from that single trajectory. Use a single outcome for a decision. The first ten people also have all 575 raw scheduled scores, with actual times and recorded event times. Blank observations are encoded as NaN. Only known input events through the last observation enter the raw reconstruction. No fast channel is used.

The [independent calculation](../lab/digital_read.py) uses a dense covariance solve on those ten records. It compares all 70 series to the time-ordered algorithm and replays the [group decisions](../results/digital_replay.csv) at each tested size. See [the methods](../docs/digital.md) before interpreting the bounds.
