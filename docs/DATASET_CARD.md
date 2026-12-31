# XAI-Sentinel — Dataset Card (Milestone 0)

This dataset card documents the primary and secondary network-flow datasets selected for XAI-Sentinel's initial implementation and evaluation. Full details for all 23 downloaded datasets live in [`DATASET_CATALOG_FOR_AI.md`](DATASET_CATALOG_FOR_AI.md).

## Primary Development Dataset: CICIDS2017 (`01_CICIDS2017`)
- **Location:** `data/raw/01_CICIDS2017/MachineLearningCVE/` (8 daily CSVs)
- **Origin / Mirror:** Canadian Institute for Cybersecurity (UNB), downloaded via Hugging Face mirror `bencorn/CICIDS2017` (UNB download form unavailable during acquisition).
- **Unit of Observation:** Bidirectional network flow extracted via CICFlowMeter.
- **Volume:** 2,830,743 rows × 79 columns (78 features + `Label`).
- **Benign vs Attack:** 2,273,097 `BENIGN` (80.3%) vs 557,646 attacks across 14 classes (19.7%).
- **Known Limitations & Cleaning Rules:**
  - Strip leading/trailing whitespace from all column headers.
  - Drop duplicate column `Fwd Header Length.1`.
  - Handle `±inf` / `NaN` in `Flow Bytes/s` and `Flow Packets/s` using train-only imputation.
  - Normalize mojibake `Web Attack  *` labels to ASCII hyphens.
  - Extreme class imbalance (`Heartbleed`: 11, `SQL Injection`: 21, `Infiltration`: 36).
  - No IP addresses or timestamps in `MachineLearningCVE` CSVs (check duplicate rows prior to splitting).
- **Base-Paper Domain Note:** Unlike CIC-MalMem-2022 (memory forensics), CICIDS2017 is strictly network-flow telemetry.

## Secondary / Generalization Datasets
1. **UNSW-NB15 (`02_UNSW-NB15`):** 9 attack categories + Normal (Argus/Bro flow features). **Note:** `train.csv` (82,332) and `test.csv` (175,341) in the HF mirror are **swapped** relative to the standard UNSW split; `full_train-*.parquet` (2.28M rows) includes `Stime`, `Ltime`, `srcip`, `dstip`. Also ignore/relabel `NF-BoT-IoT.csv` mistakenly bundled inside `NF-UNSW-NB15.zip`.
2. **CSE-CIC-IDS2018 (`03_CSE-CIC-IDS2018`):** 16,233,002 rows from official AWS Open Data (`s3://cse-cic-ids2018/`). Filter 59 repeated `Label=='Label'` rows; align 80 vs 84 columns (`Thuesday-20-02-2018` adds `Flow ID`, `Src IP`, `Src Port`, `Dst IP`).
3. **CIDDS-001 (`09_CIDDS-001`) & CIDDS-002 (`10_CIDDS-002`):** Primary benchmarks for **Level 2 Temporal Incident Graph** evaluation because they include `Date first seen`, `Src/Dst IP Addr`, `Src/Dst Pt`, and ground-truth `attackID`.
4. **NF-ToN-IoT-v2 (`06_ToN-IoT`):** 16.94M standardized 43-feature NetFlow v2 flows covering IoT/IIoT attacks (including ransomware, MITM, injection, XSS).
5. **HIKARI-2021/2022 (`11_HIKARI-2021`):** 783,531 encrypted HTTPS flows across two years — ideal for encrypted-traffic anomaly detection and real temporal drift.

## Governance & Usage Rules
- Datasets are **gitignored** under `data/` — never commit raw flows, PCAPs, or credentials.
- **Safety:** Do not execute any `.exe` files contained inside `data/raw/04_CTU-13/extracted/`.
- **Leakage prevention:** Fit all imputers, scalers, encoders, feature selectors, Isolation Forest, K-Means, and Autoencoder on **training data only**. Use validation data only for threshold calibration. Keep a final untouched test set.
- **Licensing / Citation:** Cite original university publishers for every dataset used in reports or publications (UNB CIC, UNSW Canberra, Stratosphere Lab, Univ. of Granada, Hochschule Coburg, Washington Univ., Hokkaido Univ.).
