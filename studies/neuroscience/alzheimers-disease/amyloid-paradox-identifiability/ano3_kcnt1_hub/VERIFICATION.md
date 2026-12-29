# Verification record

[IN-SILICO SIMULATION] The full analysis was executed from the project directory and repeated after unpacking a copy inside an isolated temporary directory. The clean copy had all four results directories, the figures directory and the HTML file removed before execution. The interpreter path was supplied explicitly. All 84 rebuilt output files matched their counterparts byte for byte. External data acquisition was unnecessary.

| [IN-SILICO SIMULATION] Test suite | Tests passed |
|---|---:|
| [Variant mapping and assay extraction](variants/test_variants.py) | 6 |
| [Structural coordinates](structure/test_structure.py) | 9 |
| [Adult tissue statistics](atlas/test_atlas.py) | 10 |
| [Model, numerical checks and integration](test_hub.py) | 12 |
| Total | 37 |

[IN-SILICO SIMULATION] The [browser check](browser_check.py) ran with networking disabled. It exercised the controls, checked 36 pairs against Python, tested desktop and narrow widths, and recorded no external requests or script errors. Desktop and mobile screenshots were inspected. The four 3600 × 2550 PNG figures and their four single-page PDF equivalents were visually inspected.

[INFERRED PHYSICAL BOUND] Software checks cannot validate a causal interpretation. Structural uncertainty, incomplete publication coverage, donor overlap, clinical endpoint limitations, cell injury and the transfer of rodent parameters to modeled neurons remain material restrictions on inference. The strongest functional comparison used separate assays and the key crossed human-neuron experiment remains unperformed.
