# Rebuild the laboratory

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

Open [explore.html](../explore.html) directly for the working laboratory. It is a single file with scripts, data, fonts from the system and styles available offline. No server, account, network access or package installation is needed for viewing. The printable [atlas](../figures/atlas.pdf) and [scorecard](scorecard.md) are ready to read.

## Full replay

In the project directory on the prepared workstation run

```sh
./run.sh
```

The runner stops on an error. It redirects temporary files and build caches into the project, uses one numerical thread per process and needs no external patient data. Each run recalculates the numbers from the seeds in [the inference notes](inference.md). The only tabular inputs needed for a fresh build are [the published target values](../anchors/public.csv), [the archived summary counts](../anchors/legacy.csv) and [the measurement evidence table](../evidence/evidence.csv). Large tables and exported arrays are compared byte for byte before replacing an older copy. The external compiler and dependency installations are read-only inputs. A successful run ends with the integrity list and a message naming the viewer and atlas.

## Toolchain for a different workstation

Use Bash with a working C++17 compiler and Poppler's `pdftoppm` on PATH. The recorded build used Python 3.12.14, Apple Clang 21, Poppler 26.11.0, installed Chrome, and the versions in [requirements.txt](../requirements.txt). The proof check uses Lean 4.34.0-rc1 and its matching prebuilt Mathlib. The included code does not install packages or download a toolchain.

| Setting | Meaning |
|---|---|
| `SEPARATOR_JOBS` | Default 3 starts the core, three-window and digital experiments concurrently. Set to 1 to run those independent tracks sequentially |
| `SEPARATOR_PYTHON` | Python executable with the scientific and browser packages. The runner also recognizes a project-local `.venv` and the prepared workstation's installed environment |
| `SEPARATOR_PDF_PACKAGES` | Optional extra site-packages directory containing ReportLab and pypdf if outside that Python environment |
| `CXX` | Optional C++17 compiler executable. The default checks for c++ or clang++ |
| `SEPARATOR_LEAN` | Path to the matching Lean executable. Otherwise the checker looks under the installed toolchain directory |
| `SEPARATOR_PACKAGES` | Prebuilt Lake packages directory containing `mathlib/.lake/build/lib/lean/Mathlib` and the other dependencies, each under its own package directory |
| `SEPARATOR_BROWSER` | Chrome or Chromium executable. The verifier also recognizes the standard macOS installation, Chromium on PATH or a locally installed Playwright browser |
| `SEPARATOR_PROOFS=1` | Also save small page previews under `.tmp` when rendering the figures |

The test harness sends each Lean file to the compiler with dependency queries appended in memory. It checks every theorem and rejects unexpected foundations. The [proof log](../results/lean.txt) records the exact compiler. These checks cover mathematical statements only. The numerical search, simulation and presentation have separate checks.

## Replay order and checks

| Stage | What is rebuilt and checked |
|---|---|
| Mathematical and clinical baselines | [Lean sources](../proof/README.md), [scale checks](../evidence/README.md) and [exact printed matches](../anchors/README.md) |
| Design | All input patterns and time grids, bounds from continuous relaxations, independent C++ enumeration with pruning and seven small brute-force cross-checks |
| Measurement and power | Four designs at five speeds, fitted moments, half-point validation, noise and residual surfaces, adverse scenarios and independent instrument recalibration |
| Fresh populations | Separate calibration, disjoint groups, formal decision cutoffs, [three within-person comparisons](compact.md), shorter version, failures, new fixed-size confirmations |
| Record inspection | [Synthetic arrays](../charts/README.md), observed and hidden quantities, sign and timing checks, proxy assumptions, matched-filter experiment and integration convergence |
| Exposure ordering | [Two windows](order.md), fixed-size confirmation, uncertainty bands, alias controls and an independent reconstruction using exact integer tails |
| Six readings | [Drift correction](bracket.md), uncertainty bounds, shared eligibility checks and a standard-library reconstruction |
| Memory only | [Daily chart](digital.md), group-conditional probability bounds, raw chart reconstruction, [calendar errors and removal](calendar.md) |
| Continuous interval | [Bounds between response speeds](continuous.md) under two populations, timing errors and joint variation in noise and residual activity |
| Presentation | The explorer data, HTML, vector PDF, large PNGs, proof of offline execution, numerical tests and SHA-256 integrity list |

The [browser check](../results/browser_verification.json) launches a disposable browser with an offline page. It exercises every schedule and supported challenge pair, every example channel, 28 single-group sign counts across sensor uncertainty ranges, 40 drift checks, 300 digital control combinations, the speed and size controls, visit count, presets, missing signal, animated traces and six viewport widths. It compares five numerical outputs against Python at every [reference point](../results/viewer_checks.csv). Any uncaught browser error, request other than the local HTML file, horizontal overflow or discrepancy larger than 0.000001 stops the build. The live estimates interpolate between simulation grid points. Agreement with the Python implementation verifies the calculation, independently of biological assumptions.

To repeat just the source checks after a build, use the same prepared Python environment from the project directory. Keep temporary files local.

```sh
mkdir -p .tmp
export TMPDIR="$PWD/.tmp" MPLCONFIGDIR="$PWD/.tmp/mpl"
export PYTHONDONTWRITEBYTECODE=1 PYTEST_DISABLE_PLUGIN_AUTOLOAD=1
python -B proof/check.py
python -B -m lab.verify_viewer
python -B -m pytest -q -p no:cacheprovider --basetemp="$PWD/.tmp/pytest" tests anchors/test_anchors.py contrast/test_check.py
```

## Integrity

Check the delivered [manifest](../SHA256SUMS) before regenerating anything.

```sh
shasum -a 256 -c SHA256SUMS
```

For a new local copy after replay, run `python -B -m lab.inventory --package` with the project environment. This rebuilds the summary table and manifest, writes a ZIP with a single enclosing folder, checks every member against its hash and checks that the runner remains executable. Archives, caches, hidden folders and the integrity file itself are excluded from the hash list. The archive includes the manifest. On a different computer, numerical libraries, font rendering and run times can change file hashes. Compare the tables, checks and stated tolerances across builds.

