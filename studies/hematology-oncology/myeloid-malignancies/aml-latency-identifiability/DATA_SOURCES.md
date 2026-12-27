# Public data sources

The current analysis uses the cache under `work/`. Keep participant-level files local. Each digest covers the bytes on disk, including gzip or workbook packaging where applicable.

Run `python download.py` to fetch missing current files with curl and verify all current files. Use `--verify-only` for an offline check or add `--include-prior` for the earlier inputs. Run `python download.py --docs` to regenerate this page offline from the manifests.

Existing files are never replaced. A checksum mismatch stops installation of that file and returns a failing exit status. Live APIs can change record order or content. Review differences against the archived response before using a newer release.

## Request details

All requests use GET except `sv.json`, which uses POST with `Content-Type: application/json` and the following body.

```json
{"molecularProfileIds": ["aml_ohsu_2022_structural_variants", "laml_tcga_pan_can_atlas_2018_structural_variants"]}
```

The TCGA mutation and clinical releases use `laml_tcga`. Structural variants use `laml_tcga_pan_can_atlas_2018` and link by patient ID. MSK 2020 `XRT_TX` records radiation and `RADIOTHERAPY_TX` records radioisotopes. The MSK 2023 supplement and portal roster have different denominators and cannot be linked by workbook row number.

## Archive copies

Three inputs came from existing archive copies. Their public retrieval URLs appear below. Their checksums describe the cached files. The remote copies were not downloaded again.

- `uk_calls.csv` came from `Medical-Studies/Leukemia/01-Confirmation/Files/leukemia/data/UKCTOCS_non-germline_variants_calls_SNVs_indels_mCAs_rounded_ages.csv`
- `epic-1.xlsx` came from `Medical-Studies/Leukemia/02-Variant-transfer/Files/extensions/leukemia/epic-1.xlsx`
- `epic-2.xlsx` came from `Medical-Studies/Leukemia/02-Variant-transfer/Files/extensions/leukemia/epic-2.xlsx`

## Current public inputs (72)

URLs in `sources.json` and local digests frozen in `raw_manifest.csv`.

| Cache file | Accession or source | Bytes | SHA-256 | Request |
|---|---|---:|---|---|
| `AX001_4.tree` | Mitchell · 23d221e8 | 11055 | `7a4e3b07cd63b6c9b01cb2b3505c7d23f8c86fb0aba92d178972fa7334ee639b` | GET <https://raw.githubusercontent.com/emily-mitchell/normal_haematopoiesis/23d221e8d125d78c1e8bcbe05d41d0f3594b0cfb/8_driver_modelling/input/tree_AX001_4_01_standard_rho01.tree> |
| `KX001_4.tree` | Mitchell · 23d221e8 | 8297 | `9554e4cedf38b1fe24af304d018fef158545cd9d67614ad9da3f81deace101df` | GET <https://raw.githubusercontent.com/emily-mitchell/normal_haematopoiesis/23d221e8d125d78c1e8bcbe05d41d0f3594b0cfb/8_driver_modelling/input/tree_KX001_4_01_standard_rho01.tree> |
| `KX002_2.tree` | Mitchell · 23d221e8 | 7734 | `e6ab936ec465f427dd332b97cb74fd39d5548fdec992ccbc46a0a8e41087ea99` | GET <https://raw.githubusercontent.com/emily-mitchell/normal_haematopoiesis/23d221e8d125d78c1e8bcbe05d41d0f3594b0cfb/8_driver_modelling/input/tree_KX002_2_01_standard_rho01.tree> |
| `KX003_5.tree` | Mitchell · 23d221e8 | 7188 | `ea04fd56a3d8ecd4a80d5c385b72919a7b0093dff7291f3a82df10a867bd83c9` | GET <https://raw.githubusercontent.com/emily-mitchell/normal_haematopoiesis/23d221e8d125d78c1e8bcbe05d41d0f3594b0cfb/8_driver_modelling/input/tree_KX003_5_01_standard_rho01_final.tree> |
| `KX004_4.tree` | Mitchell · 23d221e8 | 10073 | `f4b5ba31c977764f4a2784962308b0f084020293ef8dcb010e65352ad4268730` | GET <https://raw.githubusercontent.com/emily-mitchell/normal_haematopoiesis/23d221e8d125d78c1e8bcbe05d41d0f3594b0cfb/8_driver_modelling/input/tree_KX004_4_01_standard_rho01.tree> |
| `KX007_2.tree` | Mitchell · 23d221e8 | 8733 | `477c1c1d43b69de3fba580af8764e013bfeb65acc6bb0cb50e130a528c6e0c3c` | GET <https://raw.githubusercontent.com/emily-mitchell/normal_haematopoiesis/23d221e8d125d78c1e8bcbe05d41d0f3594b0cfb/8_driver_modelling/input/tree_KX007_2_01_standard_rho01.tree> |
| `KX008_2.tree` | Mitchell · 23d221e8 | 10201 | `bb0b83b31e733db089f14f562212d28b183e0ace5cc17462813c87992fac77d9` | GET <https://raw.githubusercontent.com/emily-mitchell/normal_haematopoiesis/23d221e8d125d78c1e8bcbe05d41d0f3594b0cfb/8_driver_modelling/input/tree_KX008_2_01_standard_rho01.tree> |
| `SX001_5.tree` | Mitchell · 23d221e8 | 9560 | `0840f6bb495d7ee7ade5c39d0dfce8f708dcd6174b768191f94d9280dc6a1ef2` | GET <https://raw.githubusercontent.com/emily-mitchell/normal_haematopoiesis/23d221e8d125d78c1e8bcbe05d41d0f3594b0cfb/8_driver_modelling/input/tree_SX001_5_01_standard_rho01.tree> |
| `beatFLT3_ITD` | aml_ohsu_2022 | 272312 | `dfc3aacce039469866422cb0e93db1ad36c52477de43c5cbe7782b184e50b42d` | GET <https://www.cbioportal.org/api/studies/aml_ohsu_2022/clinical-data?clinicalDataType=SAMPLE&attributeId=FLT3_ITD> |
| `beatKARYOTYPE` | aml_ohsu_2022 | 271955 | `3372be6f5df88e6d67d3321795cb2ef994c4f1b2816b415192e51bfbda3ecab2` | GET <https://www.cbioportal.org/api/studies/aml_ohsu_2022/clinical-data?clinicalDataType=SAMPLE&attributeId=KARYOTYPE> |
| `beatONCOTREE_CODE` | aml_ohsu_2022 | 273218 | `e83461946e9dce4f92e6ac12df80dc6b14dd81cd6aa16ffee24a4d73c05f1599` | GET <https://www.cbioportal.org/api/studies/aml_ohsu_2022/clinical-data?clinicalDataType=SAMPLE&attributeId=ONCOTREE_CODE> |
| `beatUSED_IN_MANUSCRIPT` | aml_ohsu_2022 | 277694 | `de0e563b6edcd7b2d0f5808b52f89d12ce45f014f61ae1f6b0825d8c95f6dfe7` | GET <https://www.cbioportal.org/api/studies/aml_ohsu_2022/clinical-data?clinicalDataType=SAMPLE&attributeId=USED_IN_MANUSCRIPT> |
| `beat_ASXL1.json` | aml_ohsu_2022 | 81262 | `3f76ecb8202e0e120f4780e7c9f4a97810918f47c4086c487c339de3f46919eb` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=171023&projection=DETAILED&pageSize=10000> |
| `beat_DNMT3A.json` | aml_ohsu_2022 | 173892 | `5268cdf534d312a3feed1fee818dc5c75056e4f168c34f8faaccb130c4767cf4` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=1788&projection=DETAILED&pageSize=10000> |
| `beat_FLT3.json` | aml_ohsu_2022 | 249089 | `1abe72c980c133246d5c9c375bd5ebd58b296fa0c5d07bdba4f25d2a481de4e4` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=2322&projection=DETAILED&pageSize=10000> |
| `beat_IDH1.json` | aml_ohsu_2022 | 58441 | `231283c5bed5aff71388c2f1b1c958e9ec673e4731349dc7a7f6ac617011ca2b` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=3417&projection=DETAILED&pageSize=10000> |
| `beat_IDH2.json` | aml_ohsu_2022 | 92231 | `d122f749ef97c487be9110cb3cdafdab0fa10f374ebe8ae3f143739686f29cc8` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=3418&projection=DETAILED&pageSize=10000> |
| `beat_NPM1.json` | aml_ohsu_2022 | 183995 | `7229488e8cc23573e6692881dcecedbb9700cf5d1757e29ad28aae809d52abc3` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=4869&projection=DETAILED&pageSize=10000> |
| `beat_SF3B1.json` | aml_ohsu_2022 | 40543 | `b764016ed30b92ecee0fe45f46eb490939e39dd1fe3a0440934622152614b247` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=23451&projection=DETAILED&pageSize=10000> |
| `beat_SRSF2.json` | aml_ohsu_2022 | 89369 | `8572c436f1395981ef387994b9ce9a6fd37ac9a7ebdfe95f208d632c93722c91` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=6427&projection=DETAILED&pageSize=10000> |
| `beat_TET2.json` | aml_ohsu_2022 | 133491 | `65a9bb99f7e9e527f52639fe32501b118e71805f542a66444359def43bf7cbe0` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=54790&projection=DETAILED&pageSize=10000> |
| `beat_TP53.json` | aml_ohsu_2022 | 82450 | `7f52101b0a68d35b1b8fd8cf3d955e3bfdc019d1b1b4994cb2d814366221d8f7` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=7157&projection=DETAILED&pageSize=10000> |
| `beat_U2AF1.json` | aml_ohsu_2022 | 37779 | `d35e8860137e21f77b11746f9ca544ceb7b85232574af472b4c4f8cf72f18be7` | GET <https://www.cbioportal.org/api/molecular-profiles/aml_ohsu_2022_mutations/mutations?sampleListId=aml_ohsu_2022_all&entrezGeneId=7307&projection=DETAILED&pageSize=10000> |
| `beatage` | aml_ohsu_2022 | 267463 | `ad54de2851e081f146713ff156d93ca7e2af2a3819d2472cc7009d65d89f4d20` | GET <https://www.cbioportal.org/api/studies/aml_ohsu_2022/clinical-data?clinicalDataType=SAMPLE&attributeId=AGE_AT_DIAGNOSIS> |
| `beatsequenced` | aml_ohsu_2022 | 25286 | `c9a9cb4ff271d6f2ba69b49c1be9b0384e25f6c80ace3055b9e0f1b581a2441d` | GET <https://www.cbioportal.org/api/sample-lists/aml_ohsu_2022_sequenced/sample-ids> |
| `beatstage` | aml_ohsu_2022 | 295519 | `f558852230bba577d439cbd17036b0ef6b3a26fde8ff3b89e93d27247a4abef0` | GET <https://www.cbioportal.org/api/studies/aml_ohsu_2022/clinical-data?clinicalDataType=SAMPLE&attributeId=DISEASE_STAGE_AT_SPECIMEN_COLLECTION> |
| `bick.txt` | BioVU · bicklab/mtp | 88103 | `e1cc15bcf0b5bfbc27a2e85ef5a318954267165e31e4d535800a09fdf56654b9` | GET <https://raw.githubusercontent.com/bicklab/mtp/main/Mack_Pershad_s01.txt> |
| `epic-1.xlsx` | PMC6485381.1 | 94148 | `0130c6751740d29c017b4c7b70511325a1fa0f22c1c2178542fe95ab55b93815` | GET <https://pmc-oa-opendata.s3.amazonaws.com/PMC6485381.1/NIHMS77608-supplement-Supplementary_Table_1.xlsx> |
| `epic-2.xlsx` | PMC6485381.1 | 54592 | `fbe47289bf451871edcd14018f9147fffbfb976963937c2f877029bd5065fe03` | GET <https://pmc-oa-opendata.s3.amazonaws.com/PMC6485381.1/NIHMS77608-supplement-Supplementary_Table_2.xlsx> |
| `excluded.txt` | Fabre · Figshare 28917612 | 22 | `0d3627e88105edd0707a83646fde8e3fffe11f5fcf654b055e2973f4b81a71e7` | GET <https://ndownloader.figshare.com/files/28917612> |
| `excluded2.txt` | Fabre · Figshare 28917573 | 26 | `3e0c9920488d913939d109c5af200b083b9ce103a4a849952fb443613fa488ec` | GET <https://ndownloader.figshare.com/files/28917573> |
| `fabre.txt` | Fabre · Figshare 28917615 | 832702 | `12f2cb440fa3b37c407437cc7319fb16314be3a6419cdc7f0537364c088eeb93` | GET <https://ndownloader.figshare.com/files/28917615> |
| `lbc.tsv.gz` | GSE178936 | 576675 | `936cea3246e8e6de9dc89c040d524287951d43f934c9bbf5044d4c9a52c26ba7` | GET <https://ftp.ncbi.nlm.nih.gov/geo/series/GSE178nnn/GSE178936/suppl/GSE178936_LBC_ARCHER.1PCT_VAF.Feb22.non-synonymous.tsv.gz> |
| `life.xlsx` | NCHS NVSR 74(2) · Table 1 | 20569 | `04e961f8668f1e863ca5bcd53586eec4b65735c89eb1a4301361f71d35a9d0fd` | GET <https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Publications/NVSR/74-02/Table01.xlsx> |
| `msk23.xlsx` | PMC10875331.1 | 7943384 | `c4bd98656a2632c99a3e82dd010e7a110a759029c521427267c18dc0e496bfa5` | GET <https://pmc-oa-opendata.s3.amazonaws.com/PMC10875331.1/BLOODA_ADV-2023-011262-mmc2.xlsx> |
| `msk23ids.json` | msk_ch_2023 | 4271402 | `825a8bfe159ff5bd6d834bbd780271751ac9e8886810e822025a95b45be23061` | GET <https://www.cbioportal.org/api/studies/msk_ch_2023/patients?pageSize=50000> |
| `msk_ASXL1.json` | msk_ch_2020 | 250601 | `d7cbaaf0b2fb3499fc2dff58387bc8b77c09f17e564adbacb61ab1bfef2370b1` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=171023&projection=DETAILED&pageSize=10000> |
| `msk_DNMT3A.json` | msk_ch_2020 | 2373892 | `cabbd5d4742bf8a6d5595569cbffb53978c04037da757123daee266f5118eb99` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=1788&projection=DETAILED&pageSize=10000> |
| `msk_FLT3.json` | msk_ch_2020 | 4935 | `9e580a3739dbe0865415e3d38817c8a52819a1cc258fe5925f6c1b9f160810a4` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=2322&projection=DETAILED&pageSize=10000> |
| `msk_IDH1.json` | msk_ch_2020 | 6594 | `a921f87a2450a5d4f3e31acb5a644f15eebec70cab35ec742bb52bccc5fb5125` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=3417&projection=DETAILED&pageSize=10000> |
| `msk_IDH2.json` | msk_ch_2020 | 20551 | `45284991eb2d9ca2d5224eacadcef1722490c78d63e5b8187197706ca751de40` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=3418&projection=DETAILED&pageSize=10000> |
| `msk_NPM1.json` | msk_ch_2020 | 2479 | `6f403a8ac686f41505ef2414a039926f9c539ec5045ef76626ffac49fc994646` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=4869&projection=DETAILED&pageSize=10000> |
| `msk_SF3B1.json` | msk_ch_2020 | 93484 | `72fc70ad4e5d0e8c9bd1d25fa818621763d4daf0e3845d3c97ef61a1a3d801cd` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=23451&projection=DETAILED&pageSize=10000> |
| `msk_SRSF2.json` | msk_ch_2020 | 53541 | `fb66e7e6dbe6eb67116cc9fdbef34cbed9cabcb483817ac8a05823cc6b019035` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=6427&projection=DETAILED&pageSize=10000> |
| `msk_TET2.json` | msk_ch_2020 | 686932 | `baf974e2ba7501b0ef6ba4f84b8921ca758dc5f61d11481b01114d89cd2abe19` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=54790&projection=DETAILED&pageSize=10000> |
| `msk_TP53.json` | msk_ch_2020 | 226751 | `7ff7d584b83777325b36ee1628c4a8f659c62a9e00b51983ed493d0afa046dfd` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=7157&projection=DETAILED&pageSize=10000> |
| `msk_U2AF1.json` | msk_ch_2020 | 32906 | `ba86d76b301afb085b9f01471db8a7597b47cf96b7856b5f944e83eeb8cf635a` | GET <https://www.cbioportal.org/api/molecular-profiles/msk_ch_2020_mutations/mutations?sampleListId=msk_ch_2020_all&entrezGeneId=7307&projection=DETAILED&pageSize=10000> |
| `msk_a` | msk_ch_2020 | 3619104 | `d29c9467328d3db3f01d37275b073c645e6aa039cc8eb24dead6d55a88594408` | GET <https://www.cbioportal.org/api/studies/msk_ch_2020/clinical-data?clinicalDataType=PATIENT&attributeId=AGE&pageSize=50000> |
| `msk_c` | msk_ch_2020 | 2112197 | `0d64a563b3496981b30bd296d7061ee869591739a93b84e8e084666514683de9` | GET <https://www.cbioportal.org/api/studies/msk_ch_2020/clinical-data?clinicalDataType=PATIENT&attributeId=CHEMO_TX&pageSize=50000> |
| `msk_cnt` | msk_ch_2020 | 1549219 | `695ee80c982a9ab4399268f6dccaf71d84382c00b8a984db75d7133034226e5e` | GET <https://www.cbioportal.org/api/studies/msk_ch_2020/clinical-data?clinicalDataType=SAMPLE&attributeId=MUTATION_COUNT&pageSize=50000> |
| `msk_r` | msk_ch_2020 | 1569869 | `e5105e8a3ea6c156d461a6781a8e46d66493782b8b905bfcff7742b3980196b4` | GET <https://www.cbioportal.org/api/studies/msk_ch_2020/clinical-data?clinicalDataType=PATIENT&attributeId=RADIOTHERAPY_TX&pageSize=50000> |
| `msk_t` | msk_ch_2020 | 3847536 | `87dcdaeb3fb4c806f43c224bcf27cab880ed119b559d7ac223a2fcb92a8c7c30` | GET <https://www.cbioportal.org/api/studies/msk_ch_2020/clinical-data?clinicalDataType=PATIENT&attributeId=TREATMENT_STATUS&pageSize=50000> |
| `msk_xrt` | msk_ch_2020 | 1793355 | `db2b8e0fb9f18b2af4bfc1552988b988e8cf1ce5f988d91eaef4e6c5ce58f619` | GET <https://www.cbioportal.org/api/studies/msk_ch_2020/clinical-data?clinicalDataType=PATIENT&attributeId=XRT_TX&pageSize=50000> |
| `replicates.txt` | Fabre · Figshare 28917606 | 15844 | `456c0f1be3a4296a14eb58852f0abd28a1b838b0849477219c97b0d01d2e57c6` | GET <https://ndownloader.figshare.com/files/28917606> |
| `seer17.html` | SEER CSR 1975_2017 · table 13.13 | 54464 | `e1f281a34216808db3f4cce1dc81a837301f89ef1f20fd135c715cc07bcc41e2` | GET <https://seer.cancer.gov/archive/csr/1975_2017/browse_csr.php?pageSEL=sect_13_table.13&sectionSEL=13> |
| `summary.csv` | Mitchell · 23d221e8 | 369493 | `11b8660635df6d713c5333411fb8741bef550423193d2f870ab76ad3ad1cecfd` | GET <https://raw.githubusercontent.com/emily-mitchell/normal_haematopoiesis/23d221e8d125d78c1e8bcbe05d41d0f3594b0cfb/3_mutation_telomere_analysis/input/Summary_cut.csv> |
| `sv.json` | aml_ohsu_2022 + laml_tcga_pan_can_atlas_2018 | 348694 | `4973d3b07051626cffd45134d8ffd7bbb9885a8c3917607eeedd7d1d0768ab21` | POST <https://www.cbioportal.org/api/structural-variant/fetch?projection=DETAILED> |
| `tcga_ASXL1.json` | laml_tcga | 3895 | `96c9c4e23a8792c896f2cd1d8313a5d70eb85bfb43b69d84c43611231ba12d58` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=171023&projection=DETAILED&pageSize=10000> |
| `tcga_DNMT3A.json` | laml_tcga | 45098 | `494bb0f92299e97ad6a5fb37ce922184569b918a2c1775fb7195f06b8b33e34e` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=1788&projection=DETAILED&pageSize=10000> |
| `tcga_FLT3.json` | laml_tcga | 42279 | `92bf0294d468d6ee911673aaaa0faadbac29f6122f5645d3a9d324a1ed911506` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=2322&projection=DETAILED&pageSize=10000> |
| `tcga_IDH1.json` | laml_tcga | 15042 | `467ffcfb72706d8300f7ee066a114c87451ffdda11516a4fab77def9ad616a43` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=3417&projection=DETAILED&pageSize=10000> |
| `tcga_IDH2.json` | laml_tcga | 15803 | `d17a689594d58c9745dc854cf1cbce7dfc6adc3180b45f1acd71401aa5e70b2d` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=3418&projection=DETAILED&pageSize=10000> |
| `tcga_NPM1.json` | laml_tcga | 39693 | `0201bb45300196655ed24172e4d261f7b92feef08ff1b4f38093354a7e7a28c2` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=4869&projection=DETAILED&pageSize=10000> |
| `tcga_SF3B1.json` | laml_tcga | 796 | `ca3c985675c078b228f4d6968858ec3d6468dd12a055b9dcfdbdfae8c83bb53c` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=23451&projection=DETAILED&pageSize=10000> |
| `tcga_SRSF2.json` | laml_tcga | 710 | `309b151b4ca16576c1862e109a038da014f4846a4c44be2f12b924d1be6c3cf5` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=6427&projection=DETAILED&pageSize=10000> |
| `tcga_TET2.json` | laml_tcga | 22300 | `ed20e426728e8b1a33369a952f2a22c7bd9ce8b66b1f7213c0f4464cfc154226` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=54790&projection=DETAILED&pageSize=10000> |
| `tcga_TP53.json` | laml_tcga | 15610 | `bb78753cefb2455b55d61e11228d29e7ddc0eea985d96ae2e1bcdab59a0d99a2` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=7157&projection=DETAILED&pageSize=10000> |
| `tcga_U2AF1.json` | laml_tcga | 6306 | `42ed9e2b3c61c08b0387aa35f7e591459bda7425aca5c53ef696ef92bb2dfd22` | GET <https://www.cbioportal.org/api/molecular-profiles/laml_tcga_mutations/mutations?sampleListId=laml_tcga_all&entrezGeneId=7307&projection=DETAILED&pageSize=10000> |
| `tcgaage` | laml_tcga | 28802 | `16c651232b851493c9c6feea4b71268de51ef350aed51084e4535d03cd2e8c34` | GET <https://www.cbioportal.org/api/studies/laml_tcga/clinical-data?clinicalDataType=PATIENT&attributeId=AGE> |
| `tcgacyto` | laml_tcga | 33112 | `43f7ba507a16fe1dba7756ae3cd36a6ca6b7a76c3dc78d07607115c288f164c1` | GET <https://www.cbioportal.org/api/studies/laml_tcga/clinical-data?clinicalDataType=PATIENT&attributeId=CYTOGENETIC_ABNORMALITY_TYPE> |
| `tcgasequenced` | laml_tcga | 3548 | `7e1b75261e0ce186bd129c944c1f68a3e4d1f1cc94d9c06a46def19e7c40a285` | GET <https://www.cbioportal.org/api/sample-lists/laml_tcga_sequenced/sample-ids> |
| `uk_calls.csv` | UKCTOCS · 5a53fe78 | 436426 | `a8b6b61ae280fd82ef86bae51278cfc9d9a5b067c02f1e844de5780f74d876f8` | GET <https://raw.githubusercontent.com/the-blundell-lab/preAML_evolutionary_dynamics/5a53fe78c58956e0f2276ba1cac8422d0cfdc60d/Data_files/UKCTOCS_non-germline_variants_calls_SNVs_indels_mCAs_rounded_ages.csv> |

## Earlier analysis inputs (15)

Values transcribed from `data/sources.csv` for `prepare.py`. Rows can overlap the current inventory. Earlier digests were inherited from that extraction. Save the original manifest before running `prepare.py`, which rewrites it.

| Cache file | Accession or source | Bytes | SHA-256 | Request |
|---|---|---:|---|---|
| `clinical.csv` | UKCTOCS · 5a53fe78 | 6534 | `1c5e8cb194f7f2ecae2109a2c8c344772f45b6cea8abfa142b4b417eeb8cc1dc` | GET <https://raw.githubusercontent.com/the-blundell-lab/preAML_evolutionary_dynamics/5a53fe78c58956e0f2276ba1cac8422d0cfdc60d/Data_files/UKCTOCS_participant_clinical_characteristics_rounded.csv> |
| `optim.txt` | UKCTOCS · 5a53fe78 | 209516 | `814bede76a245aa291fd91a8eeb968576cd0bdf28a590b7ad3d5e843bc24289d` | GET <https://raw.githubusercontent.com/the-blundell-lab/preAML_evolutionary_dynamics/5a53fe78c58956e0f2276ba1cac8422d0cfdc60d/Data_files/Optimiser_results_v15.txt> |
| `allofus.pdf` | CDC stacks 231491 | 1168030 | `6fc6aaf0c233134eef9bfd398eba2e20a7fabfdd7aabd8db3954d29ceefe2679` | GET <https://stacks.cdc.gov/view/cdc/231491/cdc_231491_DS1.pdf> |
| `msk23.xlsx` | PMC10875331.1 | 7943384 | `c4bd98656a2632c99a3e82dd010e7a110a759029c521427267c18dc0e496bfa5` | GET <https://pmc-oa-opendata.s3.amazonaws.com/PMC10875331.1/BLOODA_ADV-2023-011262-mmc2.xlsx> |
| `AGE.json` | msk_ch_2020 | 3619104 | `d29c9467328d3db3f01d37275b073c645e6aa039cc8eb24dead6d55a88594408` | GET <https://www.cbioportal.org/api/studies/msk_ch_2020/clinical-data?clinicalDataType=PATIENT&attributeId=AGE&pageSize=50000> |
| `msk23ids.json` | msk_ch_2023 | 4271402 | `825a8bfe159ff5bd6d834bbd780271751ac9e8886810e822025a95b45be23061` | GET <https://www.cbioportal.org/api/studies/msk_ch_2023/patients?pageSize=50000> |
| `PMC7891089.xml` | PMC7891089 | 173089 | `98cc1e5a3091711013ab53e4f30decf8af8ac5ecaf80dce7100bcef2904ee2b2` | GET <https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7891089/fullTextXML> |
| `PMC12169786.xml` | PMC12169786 | 99454 | `f8b344bc74d126fd8d6e4cd109343de382474a156c5fceb1fb4504d91b70fea7` | GET <https://www.ebi.ac.uk/europepmc/webservices/rest/PMC12169786/fullTextXML> |
| `seer07.html` | SEER CSR 1975_2007 · table 13.13 | 49530 | `d60bf7d1f14c08fddca3e61c803e2b6e1fa871f27ba69f0b355a7164ff33d2a0` | GET <https://seer.cancer.gov/archive/csr/1975_2007/browse_csr.php?pageSEL=sect_13_table.13&sectionSEL=13> |
| `seer12.html` | SEER CSR 1975_2012 · table 13.13 | 49533 | `f546c67bad8ee7adaaa5e5249222e7440923eded403036244547b292173f24a1` | GET <https://seer.cancer.gov/archive/csr/1975_2012/browse_csr.php?pageSEL=sect_13_table.13&sectionSEL=13> |
| `seer17.html` | SEER CSR 1975_2017 · table 13.13 | 54464 | `e1f281a34216808db3f4cce1dc81a837301f89ef1f20fd135c715cc07bcc41e2` | GET <https://seer.cancer.gov/archive/csr/1975_2017/browse_csr.php?pageSEL=sect_13_table.13&sectionSEL=13> |
| `fabre.txt` | Fabre · Figshare 28917615 | 832702 | `12f2cb440fa3b37c407437cc7319fb16314be3a6419cdc7f0537364c088eeb93` | GET <https://ndownloader.figshare.com/files/28917615> |
| `excluded.txt` | Fabre · Figshare 28917612 | 22 | `0d3627e88105edd0707a83646fde8e3fffe11f5fcf654b055e2973f4b81a71e7` | GET <https://ndownloader.figshare.com/files/28917612> |
| `excluded2.txt` | Fabre · Figshare 28917573 | 26 | `3e0c9920488d913939d109c5af200b083b9ce103a4a849952fb443613fa488ec` | GET <https://ndownloader.figshare.com/files/28917573> |
| `uk.csv` | Fabre · Figshare 28917528 | 534 | `92b9498939f16072592fb68484fb7d8634371c14353bd78c2b35ee53cfa69b34` | GET <https://ndownloader.figshare.com/files/28917528> |
