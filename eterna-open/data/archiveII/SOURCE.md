# ArchiveII: source

* `archiveii.raw.txt` and `eterna_umfe_unsolved.csv` come from github.com/shanry/RNA-Undesign, folder `data`, commit `e53130be6135caa85dc173bc5545708af149dd68` (19 October 2026), the repository of the FastMotif paper (arXiv 2402.17206). They are not redistributed here; `tools/setup.sh` fetches them and checks their SHA-256 (`tools/EXTERNAL.tsv`).
* The original address of the dataset, rna.urmc.rochester.edu/pub/archiveII.tar.gz, answered with 404 on 8 December 2026.
* The raw file has 3,857 entries. The number 3,975 that is often given for ArchiveII does not apply to this file.
* Preprocessing: `tools/archive_prep.py`; result: `structures.tsv` (distinct pseudoknot-free structures with family, number of sequences and an example) and `targets.txt`.
