# Reproduction and audit

**Sole author — Pomirleanu Vlad-Andrei**

## Quick replay

Run from the root containing `formal/` and `capacity_tightening_r14/`. The primary check uses Python 3.9 or later and its standard library. The document build needs Tectonic. A local TeX resource bundle is sufficient.

```sh
cd capacity_tightening_r14
python3 -I -B verify_all_certificates_r14.py
tectonic --keep-logs article_r14.tex
```

The default paths are relative to the script. `--model`, `--data` and `--graph` permit relocation of the same three files. The expected digests are literal constants in the verifier.

| SHA-256 | Input |
|---|---|
| `1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789` | `../formal/DNA/SantaLucia.lean` |
| `5173ae312badb91502b2f5961c37e0e6ad51cf5a77156209379fe47c6b00feaf` | `certificates/inputs.json` |
| `de39616250224e0043009fc1001629fe03b7770c0e0ec0724399d631297636b8` | `../capacity_tightening_r9/certificates/graph.bin` |

The reader first verifies all bytes. It cross-checks the stacks, terminal charge and loop formula against the pinned source. A separate computation of small admissible counts uses independent comparison logic for the loop, match, run and GC tests. The main checks enforce strict inequalities, including acceptance at energy equality and the charge on the first base of the left arm. Each of three subprocesses receives a single-bit change in a temporary input copy. The parent requires status 1 and the appropriate invalid-digest message. Original bytes are never edited.

## Arithmetic and proof boundary

- Numeric inequalities use integers and `fractions.Fraction`. Exponents are cleared by raising positive quantities to common integer powers. Large powers, polynomial sums, the conflict count and the integer division in the loop table use arbitrary precision. No result depends on native fixed-width arithmetic or floating logarithms. Bitmap indices use 22 bits, with each record read from a fixed byte position. Ordinary loop indices remain within the explicitly finite enumerations.
- The verifier checks the supervector and the edited-arm exponents, the four-letter chain, loop and marker facts, periodic witnesses, the two halves with a hole, the original one-sided failure, opposite gluing examples, scans and orientation data, the auxiliary phase example and the renewable witness construction. Finite reductions to residues or to a maximum length require the corresponding mathematical proofs.
- The 11-letter table check reads the old bitmap directly. It counts relevant patterns and short joins and makes no new power iteration. The already certified unrestricted lower factor, lower path counts on the live graph and exceptional composition upper factors remain prior inputs. The Round 14 check alone does not derive those earlier growth exponents. The original Round 9 replay is independent of the structural proof here.
- The measure construction, conditional expectation identities, entropy comparisons, limit operations, recurrence and formal implications are paper proofs. The contract, dependencies and qualifications are in [the theorem insert](LATEX_THEOREMS_DROPIN_R14.tex) and [the result map](PROVED.md). No new theorem is claimed as a Lean formalization.

## Prior evidence

Before the change of research scope the original verifiers were run in isolated copies, each returning status 0. No transfer search beyond an archived certificate is needed for this record. The original growth proof can be inspected with `capacity_tightening_r9/verify_all_certificates_r9.py` and its original independent GC check `verify_gc_r9.py`, using Python and a C++17 compiler. The timings are wall seconds and maximum resident bytes reported by `/usr/bin/time -l` on the host. A maximum for a single command is not a sum of simultaneous child resident sets.

| Original verifier | Seconds | Maximum resident bytes |
|---|---:|---:|
| Initial `verify_all_certificates.py` | 33.02 | 3,234,873,344 |
| R2 | 114.55 | 5,221,187,584 |
| R3 | 195.77 | 4,372,774,912 |
| R4 | 288.83 | 5,609,635,840 |
| R5 | 108.52 | 3,187,834,880 |
| R6 | 384.47 | 6,678,282,240 |
| R7 | 138.18 | 3,188,424,704 |
| R8 | 195.77 | 3,086,155,776 |
| R9 | 374.77 | 3,562,586,112 |
| R9 GC | 18.25 | 152,535,040 |
| R10 | 1.85 | 57,966,592 |
| R11 | 12.98 | 102,612,992 |
| R12 | 63.23 | 3,993,567,232 |
| `verify_local_criterion.py` | 0.02 | 16,056,320 |
| `verify_span.py` | 0.04 | 16,531,456 |

The separate Round 13 replay before the scope change took 3.50 seconds and 293,912,576 maximum resident bytes. It included two deliberate input changes and a warning-free article build. Round 13 is preserved as it stood when research moved to this directory.

## Logical review

1. **Finite words.** Pressure uses the submultiplicative count of locally legal words. Translation-averaged laws prove the variational lower direction even with dead ends. A single finite word is never presumed extendible.
2. **Equilibrium face.** The proof takes extreme points when ergodic averaging is needed. It uses no mixing of the original process. A weighted mixture of means alone does not yield filtered growth.
3. **Averaging and conditioning.** List size is independent of the future because lists are selected from the past. Sparse substitutions are accepted on a set of good starts before packing. In (9a) selected intervals are hidden before checking their freedom. Infinite arrays of labels never contribute a difference of two infinite entropies.
4. **Long and short tests.** A change decreasing a gap needs separate analysis. Equation (4) only treats expansions and equal-length changes. The two-change argument for (9b) needs one positive expansion. It does not derive simultaneous positive-density shortening.
5. **Loop boundaries.** The integer formula is used even between listed entries. Gap 3 to 5 is exceptional for increases of at least two. The proof of the periodic substitution treats it separately. The periodic examples use bounded representatives of gap residues only after proving the reduction.
6. **Pressure lower bounds.** In (18) the spacing factor is fixed first. The family supremum is taken before sending the scan spacing to infinity. In (19) the length of an alternating continuation is charged. In (19a) endpoint compositions are approached from inside using two different singleton families. The upper and lower inequalities concern exactly the same prescribed ends.
7. **Computability.** The graph searches are termination arguments with no claimed tractable size. They allow reducible presentations by splitting into strongly connected components. No uniformity of a Perron eigenvector on all vertices is presumed. A pressure upper approximation minus an unverified lower limit is never reported as a vanishing error.
8. **Scope.** The stationary entropy theorem, endpoint law and fixed-collar construction have different quantifiers. Neither first moments under a stationary maximizer nor positive average collar ratios follow from combining them formally. The auxiliary systems and counterexamples in altered models are identified explicitly.


## Round 14 replay

The Python 3.15.2 replay in isolated mode exited successfully in 5.12 wall seconds, 4.94 user seconds and 0.11 system seconds, with 55,525,376 maximum resident bytes. All three temporary tamper checks failed as required. The article wrapper produced 60 pages with Tectonic 0.17.0, with no build warning and no overfull or underfull box. The paper and the verifier have different jobs. A successful replay certifies the enumerations and integer comparisons implemented there.

**[EXACT BOUND]** Two independent small counts at lengths through nine give 242,078 unfiltered and 124,662 filtered words at length nine. The directed tests for append and prepend use the transposed stack matrix for the latter and keep the terminal charge at the left exterior end in the directed order. The earlier finite check compared this with the independent identity obtained by complementing each letter without reversing the list of scores.

**[EXACT BOUND]** The one-GC separator obstruction explores 40 directed cases in 3,745 nodes. The two-GC reader covers 24 directed cases with 1,193,572 retained records in total, at most 33,852 in a layer. The pure AT tests reduce 26 and 74 candidate run types to zero and 18, respectively, in two elimination steps. The remaining six-letter case uses a 12-type predecessor bound. These are counts of the stated finite constructions, with no claim about typical probabilities.

## Relationship to Round 13

**[EXACT THEOREM]** The prior recurrent-core argument equates pressure from locally legal finite words, the two-sided shift, and the closure of recurrent sequences. It removes the need to treat all dead ends individually. Its separate covering argument gives a partial word after deleting a controlled fraction of right-arm sites. Locally supported tests on what remains do not make those sites fillable. This distinction motivates the conditional law, fixed-width vacancies and prescribed-end results here.

**[DISPROVED]** Round 13 also gives an actual nonmonotone relative-pressure example using the all-GC face. A universal monotonicity of the omitted pressure at all positive tilts is unavailable. The example does not settle a local inequality near zero. The Round 13 source, checker and ledger were frozen at the change of scope. The present notes record their role without editing them.


## Auxiliary family in (24)–(26)

**[EXACT BOUND]** The integer count of length-128 chunks with both boundary tests passes $L^8 2^{1048}>7^{1048}$. The replay verifies the gap envelope, energy comparisons, GC margins, sample sums with computed infinite geometric tails and actual pair matching on 726 level strings for two synthetic finite choices of stage increments. It also checks the dead ends and longer dyadic strings. Program halting, its diagonal obstruction and all limiting statements are handled analytically. Neither the noncomputable sum nor the modified late-height root construction enters the locked verification as an assumption.


## Cyclic scan audit

The small identity check enumerates all $4^6$ circular inputs with spacing four and threshold 125, including inputs failing the biological word rules. Among 69,711 qualifying alignments, 45,895 cross the cut, 6,533 have an opposite and 1,880 input circles have a common label on the two lists. A separate exact sum checks three-valued labels. These are tests of the finite alignment and retention identities. The coverage estimate, the limit of the loss, sufficiency of the score-weighted sum and the implication for periodic growth are mathematical arguments. The enumeration makes no estimate of the full growth of periodic words.
