# Cybersecurity ML Datasets (`D:\projects\cyber-datasets`)

Downloaded on 2026-12-18 for the Privacy-Preserving Collaborative AI Cybersecurity Protection System.

## Inventory (23 Folders, ~109.6 GB Total)

### Original 8 Research Datasets
1. `01_CICIDS2017/` (~1.05 GB) — `MachineLearningCSV.zip` extracted into `MachineLearningCVE/` (8 labeled flow CSVs) from `bencorn/CICIDS2017`.
2. `02_UNSW-NB15/` (~0.36 GB) — `train.csv`, `test.csv`, `NUSW-NB15_features.csv`, extracted `UNSW-NB15.zip` + `NF-UNSW-NB15.zip`, and full 2-part parquet (`Mouwiya/UNSW-NB15`).
3. `03_CSE-CIC-IDS2018/` (~6.41 GB) — All 10 ML CSVs directly from AWS Open Data `s3://cse-cic-ids2018/Processed Traffic Data for ML Algorithms/`.
4. `04_CTU-13/` (~76.13 GB) — Official `CTU-13-Dataset.tar.bz2` (1.86 GB) + full extraction in `extracted/` from `mcfp.felk.cvut.cz`.
5. `05_UGR16/` (~7.18 GB) — Labeled July Week 5 test set (`july_week5_csv.tar.gz` + `attack_ts_july_week5.csv`) from `nesg.ugr.es` (kept `.tar.gz` compressed; inner CSV is 52.10 GB).
6. `06_ToN-IoT/` (~2.56 GB) — `train_test_network.csv`, all 12 IoT/Linux/Windows telemetry CSVs (`telemetry_os/`), and `NF-ToN-IoT-v2` train/test CSVs.
7. `07_CICIoT2023/` (~0.06 GB) — Clean 3-way parquet splits (`train.parquet`, `validation.parquet`, `test.parquet`) from `lacg030175/CIC-IoT-2023`.
8. `08_BoT-IoT/` (~0.96 GB) — `bot_final.csv` (5% merged dataset).

### Additional Specialized & Global Attack-Pattern Datasets
9. `09_CIDDS-001/` (~4.43 GB) — `CIDDS-001.zip` + `extracted/` from `hs-coburg.de`.
10. `10_CIDDS-002/` (~2.21 GB) — `CIDDS-002.zip` + `extracted/` from `hs-coburg.de`.
11. `11_HIKARI-2021/` (~0.46 GB) — `ALLFLOWMETER_HIKARI2021.csv.zip` + `extracted/` + `ALLFLOWMETER_HIKARI2022.csv` from Zenodo (`6463389`).
12. `12_WUSTL-IIoT-2021/` (~0.48 GB) — `wustl_iiot_2021.zip` + `extracted/` from `cse.wustl.edu`.
13. `13_IoT-23/` (~0.26 GB) — Preprocessed all-columns IoT-23 (3 parquet shards from `19kmunz/iot-23-preprocessed-allcolumns`).
14. `14_DoHBrw_and_Tunnel/` (~0.97 GB) — Combined `CIRA-CIC-DoHBrw-2020-and-DoH-Tunnel-Traffic-HKD.zip` + `extracted/` from Hokkaido Univ.
15. `15_DoH-Tunnel-HKD/` (~1.25 GB) — `DoH-Tunnel-Traffic-HKD.zip` + `extracted/` from Hokkaido Univ.
16. `16_MQTTset/` (~0.23 GB) — `MQTTset.csv` directly from official Google Drive folder.
17. `17_Edge-IIoTset/` (~0.08 GB) — `ML-EdgeIIoT-dataset.csv`.
18. `18_NSL-KDD/` (~0.06 GB) — `train.csv`, `test.csv`, `KDD.zip` + `extracted/`.
19. `19_CIC-DDoS2019/` (~0.04 GB) — 15-class `train.csv` & `test.csv`.
20. `20_Phishing-URLs/` (~0.04 GB) — `PhishBenignDataset.csv`.
21. `21_SQL-Injection/` (~2.18 MB) — `Modified_SQL_Dataset.csv`.
22. `22_SIMARGL2021/` (~4.38 GB) — 3-part enterprise NetFlow IDS CSVs + `extracted/`.
23. `23_Federated-OCPP1.6-IDS/` (~9.6 MB) — Pre-partitioned multi-organization (`Client_1`, `Client_2`, `Client_3`, `Combined`) APP & TCP-IP layer CSVs.

## Unavailable Without Interactive Login
- **UQ NetFlow v3 (`NF-UNSW-NB15-v3`, `NF-ToN-IoT-v3`, `NF-BoT-IoT-v3`, `NF-CSE-CIC-IDS2018-v3`)**: `api.rdm.uq.edu.au` returned `401 Unauthorized` (requires UQ RDM login/access request) and `espace.library.uq.edu.au` returned `403`. Use `06_ToN-IoT/NF-ToN-IoT-v2-*.csv` and `02_UNSW-NB15/NF-UNSW-NB15_extracted/` as unauthenticated standardized NetFlow alternatives.
