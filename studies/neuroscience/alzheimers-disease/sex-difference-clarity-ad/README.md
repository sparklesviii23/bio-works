# The Sex-Difference Mystery in CLARITY AD

**Screening-Gate Selection, Nonlinear Tau Saturation, and an In-Silico Comparison with TRAILBLAZER-ALZ 2**

---

## Plain-Language Summary (What We Asked & What We Found)

Here it is in plain everyday English — imagine **Alzheimer's is a leaky roof** and **memory tests are buckets catching the water**:

### 1. The Mystery We Looked Into
In the big lecanemab trial (**CLARITY AD**, FDA Study 301 Table 11), **men got almost 4 times more benefit** than women (`0.73` points vs `0.19` points, `p = 0.016`).
Meanwhile, in the big donanemab trial (**TRAILBLAZER-ALZ 2**), **men and women got basically the same benefit**.

Why on earth would two similar amyloid drugs look so different for women?

### 2. What Happened at the Front Door of the Trial
- Women naturally have a **bigger verbal memory "bucket"** than men (they are better at remembering word lists and stories even when brain damage has already started).
- **CLARITY AD** let people into the trial based on a **word-story memory test** (`WMS-IV Logical Memory II`) — *without* checking a tau brain scan first.
- Because women's verbal memory bucket is bigger, **a woman's roof has to be leaking much harder** before her bucket finally overflows enough to fail that memory test and enter the trial.
- **TRAILBLAZER-ALZ 2**, on the other hand, **actually looked inside the roof with a tau brain scan** and balanced men and women to have the same level of tau damage. And the sex gap vanished.

### 3. The Two Surprises Our Math Discovered
1. **Why "later" only hurts if the brain is already near maxing out (`Theorem 1`):**
   - If brain damage grew in a straight line forever, entering later wouldn't reduce how many points the drug saves — you'd still save `0.73` points (`spread < 1.5 × 10⁻¹⁴`).
   - Entering later **only** shrinks the drug's benefit if the brain region is starting to **max out / saturate** (so much damage is already locked in that taking away amyloid can't stop it anymore).
2. **Reserve explains *part* of the gap, not 100% of it:**
   - Even with that "bigger bucket" effect, our `12,000`-person digital-brain simulation says it only explains **part** (~16–19%) of the huge `0.73 vs 0.19` gap (cutting female benefit by ~38% relative to men under the CLARITY AD gate, while collapsing to near zero under the TRAILBLAZER-ALZ 2 tau-PET gate).
   - The rest is likely a mix of:
     - **Plain trial noise / winner's curse** (the 95% confidence interval for the Male−Female gap runs from `0.10` to `0.97` points), and
     - **Real biology or dosing differences** (2025–2026 global studies show amyloid triggers **higher baseline tau and faster tau buildup in women**, and lecanemab is dosed by body weight whereas donanemab is a fixed dose).

### The Bottom Line (in One Sentence)
**Lecanemab probably didn't "fail in women" because women can't respond to amyloid drugs — instead, testing people with a verbal memory test *without* a tau scan let women enter the trial biologically further along than men, which is why the trial that *did* balance tau scans (donanemab) saw no sex gap at all.**

---

## Direct Falsifiable Test
Check baseline regional **MK-6240 tau PET by sex** inside CLARITY AD's own tau substudy (`N = 257`, FDA Study 301 Table 12):
- If enrolled women had higher baseline meta-temporal tau than men and adjusting for baseline tau shrinks the sex interaction, **screening-gate reserve masking** is directly confirmed.
- If baseline tau was identical between sexes, the gap must come from **post-entry biology**, **drug clearance kinetics**, or **sampling fluctuation**.

---

## Repository Structure

```text
sex-difference-clarity-ad/
├── README.md                                  # Plain-language summary and reproduction guide
├── reproduce_all.sh                           # One-command full reproduction script
├── manuscript/
│   ├── sex_difference_clarity_ad.{tex,pdf}    # Standalone publication-quality manuscript
│   └── bibliography.bib                       # Verified PubMed references
├── scripts/
│   └── sex_difference_analysis.py             # FDA Table 11 math, Theorem 1 check, N=12,000 virtual gate simulation
├── tests/
│   └── test_sex_difference.py                 # Automated pytest verification suite
├── figures/
│   └── fig_sex_difference_mystery.{png,pdf}   # 3-panel publication figure
└── results/
    └── sex_difference_results.json            # Machine-readable verified outputs
```

## One-Command Reproduction

```bash
chmod +x reproduce_all.sh
./reproduce_all.sh
```

Requires `uv` and `tectonic`. All simulated cohorts are explicitly labeled `SYNTHETIC_DIGITAL_BRAIN_NOT_HUMAN_DATA` and require prospective validation in participant-level trial data.

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)
