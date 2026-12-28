# Paper A evidence and independent analysis

Start with the [clinical and methods report](report.md) for study definitions, exact source locations, results, figures, directed graphs, validation limits and commands. The [input table](inputs.json) is a manual aggregate transcription. [Document hashes](source_hashes.csv), [data access inventory](access.csv), [search snapshot](search_snapshot.json) and [screening decisions](screen.csv) distinguish the evidence sources. No row-level records are stored here.

From project root run `uv run --with numpy --with scipy --with matplotlib python statistical_analysis/run.py`. This checks the public MUSIC file, recomputes [participant-derived summaries](../statistical_analysis/music.json) and [summary-statistic analyses](../statistical_analysis/aggregates.json), and tests both. See the report for the pinned command and optional source verification.
