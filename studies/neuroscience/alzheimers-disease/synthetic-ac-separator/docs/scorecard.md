# Results across all twenty design and speed combinations

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

One decision applies to a whole synthetic group. D1 is the six-month clinical score, D2 a gap with weekly digital readings, D3 an interval crossover with weekly digital readings and D4 the selected paired chart. Half-time h is in days. See [the methods](inference.md) for what each estimate assumes.

## Held-out trials with speed hidden

5,000 resampled groups of 256 per class from 12,000 people. A value of 100 or 1 counts a finite run with no observed errors or ranking inversions. Accuracy and recall are percentages. AUROC is on a 0–1 scale. The three-way AUROC is the average over the three pairwise score differences.

| Plan | h | A/C % | A/C AUROC | A/B/C % | Mean AUROC | A recall % | B recall % | C recall % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| D1 | 3.5 | 49.54 | 0.50149 | 33.24 | 0.49907 | 35.50 | 27.90 | 36.32 |
| D1 | 7 | 49.93 | 0.49464 | 33.00 | 0.49361 | 36.20 | 28.14 | 34.66 |
| D1 | 14 | 49.86 | 0.49823 | 33.64 | 0.50484 | 36.86 | 28.22 | 35.84 |
| D1 | 30 | 50.88 | 0.51342 | 33.83 | 0.50828 | 36.24 | 28.26 | 37.00 |
| D1 | 90 | 50.29 | 0.50099 | 33.57 | 0.50043 | 37.60 | 27.48 | 35.64 |
| D2 | 3.5 | 54.03 | 0.55020 | 44.13 | 0.64254 | 26.36 | 56.54 | 49.48 |
| D2 | 7 | 56.44 | 0.59402 | 44.85 | 0.65270 | 29.50 | 54.50 | 50.54 |
| D2 | 14 | 60.05 | 0.64201 | 46.39 | 0.66974 | 34.50 | 55.62 | 49.06 |
| D2 | 30 | 64.46 | 0.69676 | 47.21 | 0.67753 | 36.02 | 55.66 | 49.94 |
| D2 | 90 | 63.44 | 0.68669 | 44.83 | 0.65561 | 29.02 | 55.64 | 49.84 |
| D3 | 3.5 | 52.15 | 0.53167 | 39.43 | 0.58300 | 32.32 | 45.28 | 40.68 |
| D3 | 7 | 54.42 | 0.56377 | 40.05 | 0.59384 | 34.74 | 44.90 | 40.50 |
| D3 | 14 | 55.99 | 0.58307 | 41.36 | 0.60556 | 37.20 | 45.70 | 41.18 |
| D3 | 30 | 55.68 | 0.58681 | 40.61 | 0.59978 | 36.96 | 44.90 | 39.98 |
| D3 | 90 | 56.20 | 0.58472 | 39.56 | 0.59277 | 32.22 | 45.36 | 41.10 |
| D4 | 3.5 | 100 | 1 | 99.47 | 1 | 100 | 98.40 | 100 |
| D4 | 7 | 100 | 1 | 99.42 | 1 | 100 | 98.26 | 100 |
| D4 | 14 | 100 | 1 | 99.26 | 1 | 100 | 97.78 | 100 |
| D4 | 30 | 100 | 1 | 99.35 | 1 | 100 | 98.04 | 100 |
| D4 | 90 | 100 | 1 | 98.00 | 0.99880 | 95.50 | 98.50 | 100 |

## Conditional Gaussian probabilities with speed supplied

Group size 256. These are distributional calculations given fitted moments. Values at numerical precision can round to 100 or 1. Accuracy and recall are percentages. AUROC is on a 0–1 scale. The three-way AUROC is the average over the three pairwise score differences.

| Plan | h | A/C % | A/C AUROC | A/B/C % | Mean AUROC | A recall % | B recall % | C recall % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| D1 | 3.5 | 50.01 | 0.50015 | 33.35 | 0.50023 | 27.60 | 40.77 | 31.68 |
| D1 | 7 | 50.02 | 0.50021 | 33.35 | 0.50025 | 29.88 | 36.90 | 33.28 |
| D1 | 14 | 50.03 | 0.50040 | 33.36 | 0.50035 | 38.30 | 29.17 | 32.61 |
| D1 | 30 | 50.08 | 0.50114 | 33.39 | 0.50083 | 46.17 | 23.37 | 30.64 |
| D1 | 90 | 50.23 | 0.50330 | 33.49 | 0.50226 | 48.96 | 19.67 | 31.84 |
| D2 | 3.5 | 53.70 | 0.55223 | 44.28 | 0.64713 | 35.15 | 60.20 | 37.48 |
| D2 | 7 | 56.69 | 0.59412 | 45.40 | 0.65934 | 38.06 | 56.73 | 41.40 |
| D2 | 14 | 60.58 | 0.64787 | 46.75 | 0.67428 | 42.11 | 51.69 | 46.45 |
| D2 | 30 | 63.79 | 0.69114 | 47.43 | 0.68216 | 44.76 | 45.94 | 51.60 |
| D2 | 90 | 64.52 | 0.70079 | 45.89 | 0.66530 | 41.10 | 39.44 | 57.14 |
| D3 | 3.5 | 53.09 | 0.54360 | 39.91 | 0.59022 | 32.45 | 52.15 | 35.14 |
| D3 | 7 | 54.62 | 0.56518 | 40.43 | 0.59648 | 34.57 | 48.91 | 37.80 |
| D3 | 14 | 55.86 | 0.58260 | 40.89 | 0.60216 | 36.84 | 46.30 | 39.52 |
| D3 | 30 | 56.60 | 0.59293 | 41.09 | 0.60466 | 37.73 | 44.47 | 41.08 |
| D3 | 90 | 56.64 | 0.59351 | 40.27 | 0.59429 | 32.17 | 42.00 | 46.63 |
| D4 | 3.5 | >99.99 | 1 | >99.99 | 1 | >99.99 | >99.99 | >99.99 |
| D4 | 7 | >99.99 | 1 | >99.99 | 1 | >99.99 | >99.99 | >99.99 |
| D4 | 14 | >99.99 | 1 | >99.99 | 1 | >99.99 | >99.99 | >99.99 |
| D4 | 30 | >99.99 | 1 | >99.99 | >.99999 | >99.99 | >99.99 | >99.99 |
| D4 | 90 | >99.99 | 1 | 97.64 | 0.99823 | 96.45 | 96.45 | >99.99 |

## Minimum N for power under the Gaussian model

Each column is a minimum integer in the stated reference model. The first three use a directional A against C test. The next three require a unique winner and both competing explanations rejected. The last column requires only 95% average accuracy. Very large D1 numbers reflect tiny model differences and are unstable. A forced exact tie never reaches these thresholds.

| Plan | h | A/C 80% | A/C 90% | A/C 95% | Three 80% | Three 90% | Three 95% | Three 95% accuracy |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| D1 | 3.5 | 5,270,774,472 | 7,300,879,928 | 9,226,155,997 | 6,799,718,851 | 9,042,816,853 | 11,147,077,503 | 7,646,596,644 |
| D1 | 7 | 2,751,591,491 | 3,811,401,757 | 4,816,486,167 | 3,896,752,644 | 5,001,573,653 | 6,193,638,329 | 5,115,200,567 |
| D1 | 14 | 789,093,425 | 1,093,022,738 | 1,381,257,929 | 2,184,823,755 | 2,884,218,579 | 3,554,585,897 | 2,744,883,183 |
| D1 | 30 | 97,602,682 | 135,195,590 | 170,847,297 | 2,070,249,144 | 2,771,476,018 | 3,427,531,844 | 2,186,337,909 |
| D1 | 90 | 11,580,191 | 16,040,448 | 20,270,389 | 2,070,253,203 | 2,771,481,662 | 3,427,538,826 | 2,186,342,060 |
| D2 | 3.5 | 45,900 | 63,579 | 80,345 | 58,271 | 78,008 | 96,474 | 61,538 |
| D2 | 7 | 13,954 | 19,328 | 24,425 | 17,773 | 23,743 | 29,342 | 19,042 |
| D2 | 14 | 5,493 | 7,608 | 9,614 | 7,643 | 9,902 | 12,234 | 9,856 |
| D2 | 30 | 3,178 | 4,401 | 5,562 | 6,510 | 8,453 | 10,464 | 8,743 |
| D2 | 90 | 2,854 | 3,952 | 4,995 | 16,084 | 21,491 | 26,561 | 17,267 |
| D3 | 3.5 | 65,982 | 91,396 | 115,498 | 83,786 | 112,143 | 138,685 | 88,566 |
| D3 | 7 | 29,378 | 40,693 | 51,424 | 37,828 | 50,341 | 62,077 | 42,508 |
| D3 | 14 | 18,195 | 25,203 | 31,849 | 24,329 | 32,140 | 39,628 | 30,865 |
| D3 | 30 | 14,321 | 19,836 | 25,067 | 20,712 | 26,436 | 32,644 | 27,672 |
| D3 | 90 | 14,140 | 19,586 | 24,750 | 31,368 | 40,806 | 50,209 | 38,360 |
| D4 | 3.5 | 16 | 22 | 27 | 21 | 28 | 34 | 27 |
| D4 | 7 | 12 | 16 | 20 | 16 | 21 | 25 | 22 |
| D4 | 14 | 10 | 14 | 17 | 16 | 20 | 24 | 22 |
| D4 | 30 | 10 | 14 | 18 | 25 | 33 | 41 | 31 |
| D4 | 90 | 10 | 13 | 16 | 155 | 207 | 255 | 163 |

## Noise and residual activity at 95% accuracy

Group size 256. Each limit varies only one quantity. Noise σ is the visit SD in the units of the varied channel. Residual r is a percentage of usual input at complete washout. A dash means the target was unattainable on that axis even at zero. Retuned values allow knowing speed and recalibrating to the changed noise or residual. Frozen values are the last consecutive passing grid point from zero, speed hidden, with 3,000 resampled groups per mechanism.

| Plan | h | Retuned A/C σ | r | Retuned three σ | r | Frozen A/C σ | r | Frozen three σ | r |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| D1 | 3.5 | — | — | — | — | — | — | — | — |
| D1 | 7 | — | — | — | — | — | — | — | — |
| D1 | 14 | — | — | — | — | — | — | — | — |
| D1 | 30 | — | — | — | — | — | — | — | — |
| D1 | 90 | — | — | — | — | — | — | — | — |
| D2 | 3.5 | — | — | — | — | — | — | — | — |
| D2 | 7 | 0.002205 | — | 0.007522 | — | — | — | — | — |
| D2 | 14 | 0.02826 | — | 0.03346 | — | — | — | — | — |
| D2 | 30 | 0.05288 | — | 0.03983 | — | 0.0455 | — | 0.0105 | — |
| D2 | 90 | 0.06141 | — | — | — | 0.0385 | — | — | — |
| D3 | 3.5 | — | — | — | — | — | — | — | — |
| D3 | 7 | — | — | — | — | — | — | — | — |
| D3 | 14 | 0.002427 | — | 0.001442 | — | — | — | — | — |
| D3 | 30 | 0.009617 | — | — | — | — | — | — | — |
| D3 | 90 | 0.01672 | — | — | — | — | — | — | — |
| D4 | 3.5 | 2.584 | 73.7% | 2.657 | 74.3% | 2.48 | 48.0% | 1.84 | 50.0% |
| D4 | 7 | 3.067 | 77.8% | 2.927 | 76.6% | 2.88 | 48.0% | 1.96 | 50.0% |
| D4 | 14 | 3.299 | 79.2% | 2.94 | 76.7% | 3 | 48.0% | 1.96 | 50.0% |
| D4 | 30 | 3.292 | 78.9% | 2.463 | 72.2% | 2.92 | 48.0% | 1.96 | 50.0% |
| D4 | 90 | 3.498 | 80.0% | 1.015 | 32.9% | 2.88 | 48.0% | 0.88 | 18.0% |

D1 varies latent clinical noise before half-point rounding. D2 and D3 vary digital point-equivalents. D4 varies rapid-channel noise in multiples of the assumed full modulated effect, keeping digital SD at 0.35. Baseline residual is 15%. Reference noise SDs are 0.83, 0.35, 0.35 and 0.80 respectively.

## Falsification suite

Each cell shows the lowest A/C accuracy followed by the lowest three-way accuracy, both in percent across the five speeds. Lows can occur at different speeds. The rule stays frozen. Each trial uses 256 people. A dot means that the attack only applies to the rapid channel.

| Scenario | D1 | D2 | D3 | D4 |
|---|---:|---:|---:|---:|
| two_speed | 48.19 / 32.00 | 53.53 / 43.43 | 51.92 / 38.91 | 99.93 / 99.67 |
| four_hill | 49.25 / 32.43 | 53.39 / 44.17 | 52.47 / 39.41 | 99.98 / 97.70 |
| up_5 | 49.25 / 32.93 | 52.22 / 42.59 | 53.25 / 39.44 | 100 / 95.86 |
| down_5 | 50.42 / 33.48 | 51.81 / 43.24 | 52.25 / 39.57 | 100 / 95.82 |
| up_10 | 49.86 / 32.33 | 53.61 / 43.04 | 53.28 / 39.69 | 100 / 96.07 |
| down_10 | 49.00 / 32.09 | 53.92 / 43.65 | 54.19 / 39.00 | 100 / 96.13 |
| up_20 | 48.81 / 32.98 | 53.00 / 43.59 | 53.72 / 40.24 | 100 / 96.41 |
| down_20 | 48.92 / 32.48 | 52.53 / 42.74 | 52.97 / 39.50 | 100 / 95.98 |
| informative | 49.72 / 32.30 | 51.67 / 41.30 | 52.11 / 36.72 | 100 / 94.97 |
| wide_windows | 49.64 / 32.85 | 53.11 / 42.91 | 51.50 / 39.19 | 83.33 / 85.54 |
| missed | 50.19 / 33.20 | 52.72 / 41.44 | 51.36 / 37.11 | 98.78 / 87.76 |
| early_PK | 49.22 / 32.87 | 53.14 / 43.63 | 51.78 / 38.98 | 100 / 97.08 |
| calendar | 49.39 / 33.50 | 51.83 / 42.76 | 51.33 / 37.46 | 100 / 96.37 |
| joint | 49.69 / 32.20 | 53.64 / 41.02 | 52.89 / 37.06 | 99.08 / 99.22 |
| joint_brutal | 48.50 / 32.50 | 53.33 / 36.67 | 50.42 / 33.70 | 50.40 / 40.90 |
| half_residual | 48.86 / 32.48 | 52.75 / 39.07 | 52.42 / 36.52 | 91.82 / 74.03 |
| high_residual | 49.06 / 32.72 | 50.97 / 34.44 | 49.28 / 32.35 | 50.00 / 33.82 |
| unit_residual | 48.67 / 32.37 | 50.14 / 33.04 | 49.47 / 32.70 | 50.00 / 33.20 |
| noise_x2 | 49.36 / 32.15 | 51.22 / 38.41 | 51.56 / 36.00 | 99.50 / 87.20 |
| noise_x5 | 48.31 / 31.67 | 49.81 / 34.78 | 50.19 / 34.20 | 84.27 / 67.20 |
| nonrestart | 49.31 / 32.39 | 53.64 / 41.72 | 52.03 / 37.80 | 99.85 / 90.56 |
| sensor3 | · | · | · | 50.75 / 62.21 |
| sensor14 | · | · | · | 50.00 / 44.10 |
| sensor45 | · | · | · | 50.00 / 33.60 |
| alias | · | · | · | 50.00 / 62.81 |
| input_only | · | · | · | 50.00 / 33.33 |
| half_coupling | · | · | · | 72.48 / 57.47 |
| joint_noise | · | · | · | 93.13 / 92.44 |
| sensor_trend | · | · | · | 100 / 95.68 |
| noise_x10 | · | · | · | 68.18 / 52.61 |

The [scenario definitions](../results/attacks.json) specify every switch. The [full results](../results/adversarial.csv) include AUROC and recall by class. The [noise grid](../results/frozen_limits.csv) also reports isolated threshold re-entries and whether the tested range ended before a collapse.

## Separate test of a monotone direct response

The [ordered windows](order.md) use four rapid readings plus two exposure reports. The result can be negative, inconclusive or positive. A flat direct response and a retained rate can coincide. The values below are percentages of groups at N = 1,024 in the reference simulation. See [the stress suite](../results/order_stress.csv) for the calibration failures.

| h | A detected as drop | B inconclusive | C detected as rise | Forced A/C | A/C AUROC | Minimum pattern bound |
|---|---:|---:|---:|---:|---:|---:|
| 3.5 | 99.56 | 99.00 | 100 | 100 | 1 | 98.50 |
| 7 | 100 | 99.00 | 100 | 100 | 1 | 98.50 |
| 14 | 100 | 99.00 | 100 | 100 | 1 | 98.50 |
| 30 | 100 | 99.00 | 100 | 100 | 1 | 98.50 |
| 90 | 98.39 | 99.00 | 100 | 100 | 1 | 97.78 |

## Three windows with a straight drift removed

Each value below is a percentage. A drop challenges a nondecreasing direct response, a rise challenges a constant rate and the middle remains inconclusive. The [six-reading method](bracket.md) includes the exposure reports, calibration band, simultaneous limits and drift failures.

| Calibration | N | h | A drop | B open | C rise | A/C AUROC | Worst lower bound |
|---|---:|---:|---:|---:|---:|---:|---:|
| Known | 2,048 | 3.5 | 99.46 | 99.07 | 99.71 | 1 | 98.13 |
| Known | 2,048 | 7 | 100 | 99.07 | 99.71 | 1 | 98.13 |
| Known | 2,048 | 14 | 100 | 99.07 | 99.71 | 1 | 98.13 |
| Known | 2,048 | 30 | 100 | 99.07 | 99.71 | 1 | 98.13 |
| Known | 2,048 | 90 | 99.90 | 99.07 | 99.71 | 1 | 98.13 |
| 0.65–0.85 | 4,096 | 3.5 | 99.90 | 100 | 100 | 1 | 99.01 |
| 0.65–0.85 | 4,096 | 7 | 100 | 100 | 100 | 1 | 99.24 |
| 0.65–0.85 | 4,096 | 14 | 100 | 100 | 100 | 1 | 99.24 |
| 0.65–0.85 | 4,096 | 30 | 100 | 100 | 100 | 1 | 99.24 |
| 0.65–0.85 | 4,096 | 90 | 100 | 100 | 100 | 1 | 99.24 |

## Longer digital chart without a fast sensor

The [575-day analysis](digital.md) profiles personal trends using only memory scores and recorded inputs. The primary confirmation uses groups of 20,000. Each estimate averages 512 error draws per realized group across 100 groups. The class bound is the smallest conditional lower bound over these realized groups. It is conservative at small sizes.

| N | h | A/C % | AUROC | Three % | Mean AUROC | Weakest % | Class bound % |
|---|---:|---:|---:|---:|---:|---:|---:|
| 128 | 3.5 | 56.08 | 0.58103 | 44.06 | 0.65360 | 38.29 | 0.00 |
| 128 | 7 | 58.79 | 0.62426 | 45.32 | 0.66695 | 38.29 | 0.00 |
| 128 | 14 | 61.21 | 0.66930 | 46.74 | 0.68401 | 38.29 | 0.00 |
| 128 | 30 | 64.28 | 0.73340 | 49.46 | 0.71953 | 38.29 | 0.00 |
| 128 | 90 | 68.51 | 0.83999 | 54.06 | 0.78643 | 38.29 | 0.00 |
| 1,024 | 3.5 | 68.27 | 0.74646 | 66.49 | 0.87146 | 61.88 | 0.00 |
| 1,024 | 7 | 74.39 | 0.83206 | 69.60 | 0.89572 | 61.88 | 0.00 |
| 1,024 | 14 | 78.13 | 0.89616 | 71.63 | 0.91629 | 61.88 | 0.00 |
| 1,024 | 30 | 81.19 | 0.95871 | 75.44 | 0.95117 | 61.88 | 0.00 |
| 1,024 | 90 | 82.66 | 0.99738 | 78.26 | 0.98081 | 61.88 | 0.00 |
| 5,000 | 3.5 | 86.06 | 0.93626 | 89.58 | 0.97842 | 85.70 | 74.88 |
| 5,000 | 7 | 91.53 | 0.98357 | 92.96 | 0.99391 | 85.70 | 74.88 |
| 5,000 | 14 | 92.70 | 0.99682 | 93.65 | 0.99824 | 85.70 | 74.88 |
| 5,000 | 30 | 92.92 | 0.99990 | 94.27 | 0.99985 | 85.70 | 74.88 |
| 5,000 | 90 | 92.92 | 1 | 94.33 | 0.99996 | 85.70 | 74.88 |
| 10,000 | 3.5 | 93.38 | 0.98389 | 95.49 | 0.99463 | 93.32 | 91.24 |
| 10,000 | 7 | 96.45 | 0.99854 | 97.51 | 0.99951 | 93.32 | 91.24 |
| 10,000 | 14 | 96.65 | 0.99993 | 97.63 | 0.99997 | 93.32 | 91.24 |
| 10,000 | 30 | 96.66 | >.99999 | 97.69 | >.99999 | 93.32 | 91.24 |
| 10,000 | 90 | 96.66 | 1 | 97.69 | >.99999 | 93.32 | 91.24 |
| 16,000 | 3.5 | 97.37 | 0.99680 | 98.24 | 0.99893 | 97.29 | 96.63 |
| 16,000 | 7 | 98.62 | 0.99991 | 99.08 | 0.99997 | 97.29 | 96.63 |
| 16,000 | 14 | 98.65 | >.99999 | 99.09 | >.99999 | 97.29 | 96.63 |
| 16,000 | 30 | 98.65 | 1 | 99.09 | 1 | 97.29 | 96.63 |
| 16,000 | 90 | 98.65 | 1 | 99.09 | 1 | 97.29 | 96.63 |
| 20,000 | 3.5 | 98.49 | 0.99891 | 99.00 | 0.99964 | 98.49 | 98.08 |
| 20,000 | 7 | 99.24 | 0.99998 | 99.50 | 0.99999 | 98.50 | 98.08 |
| 20,000 | 14 | 99.25 | >.99999 | 99.50 | >.99999 | 98.50 | 98.08 |
| 20,000 | 30 | 99.25 | 1 | 99.50 | 1 | 98.50 | 98.08 |
| 20,000 | 90 | 99.25 | 1 | 99.50 | 1 | 98.50 | 98.08 |

The [calendar analysis](calendar.md) studies common measurement changes, staggered starts and exact cancellation. It includes a further test of the fixed rule when the population differs from the original calibration.

## One calendar rule for two populations

Each decision uses 40,000 people, 575 planned daily scores and input timing. The classifier sees neither the speed nor the simulated population label. The combined challenge includes two speeds, nonlinear responses, trend changes and selective dropout. Both settings use the same 64 independent groups. Each group uses 2,048 Gaussian draws. The last column is the smallest conditional class bound over those groups.

| Setting | h | A/C % | AUROC | Three % | Mean AUROC | Weakest % | Class bound % |
|---|---:|---:|---:|---:|---:|---:|---:|
| Reference | 3.5 | 99.78 | 0.99997 | 99.25 | 0.99999 | 98.19 | 98.01 |
| Reference | 7 | 99.91 | >.99999 | 99.34 | >.99999 | 98.19 | 98.01 |
| Reference | 14 | 99.91 | 1 | 99.34 | 1 | 98.19 | 98.01 |
| Reference | 30 | 99.91 | 1 | 99.34 | >.99999 | 98.19 | 98.01 |
| Reference | 90 | 99.91 | 1 | 99.34 | >.99999 | 98.19 | 98.01 |
| Combined | 3.5 | 99.51 | 0.99988 | 99.29 | 0.99996 | 98.86 | 98.75 |
| Combined | 7 | 99.75 | >.99999 | 99.45 | >.99999 | 98.86 | 98.75 |
| Combined | 14 | 99.75 | >.99999 | 99.46 | >.99999 | 98.86 | 98.75 |
| Combined | 30 | 99.75 | 1 | 99.46 | >.99999 | 98.86 | 98.75 |
| Combined | 90 | 99.75 | 1 | 99.21 | 0.99985 | 98.86 | 98.75 |

**64 of 64 groups** cleared 95% for every conditional bound across both settings. The one-sided 95% lower confidence limit for the fraction of groups passing the entire check is **95.43%**. See the [independent confirmation](../results/clock_confirm.csv) and [group-level bounds](../results/clock_bounds.csv).
