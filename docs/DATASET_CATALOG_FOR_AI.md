# XAI-Sentinel — Complete Downloaded Dataset Catalog (AI Implementation Reference)

**Purpose:** Hand this file (alongside `docs/03_AI_Agent_Instructions/XAI_Sentinel_AI_Agent_Project_Brief.md`) to any AI coding agent so it has **100% verified, exact local paths, schemas, column names, row counts, label distributions, data-quality traps, and stage mappings** for every downloaded dataset in `D:\projects\xai-sentinel\data\raw\`.

**Generated & verified from actual files on disk:** 2026-12-31 (`reports/dataset_profiles.json`).  
**Workspace root:** `D:\projects\xai-sentinel\`  
**Total raw dataset size:** ~109.62 GB across 23 folders (556 files).  
**Primary config:** `configs/datasets.yaml` (all paths relative to repo root).

---

## 0. Critical Project & Domain Rules (Read First)

1. **Two-Level Architecture:**
   - **Level 1 — Core Hybrid IDS (Build & verify FIRST):** Preprocessing → XGBoost (known-attack classification) + benign-trained Isolation Forest + K-Means behavioural clustering/centroid distance + calibrated decision fusion (`KNOWN_ATTACK`, `SUSPICIOUS_CANDIDATE`, `LIKELY_BENIGN`, `REVIEW_REQUIRED`) + SHAP explanations (for XGBoost).
   - **Level 2 — Advanced XAI-Sentinel (Build ONLY after Level 1 is measured):** Benign-trained PyTorch Autoencoder (ablation-gated) → versioned Shared Evidence Vector → HDBSCAN suspicious-family discovery → NetworkX Temporal Incident Graph (with typed edge rationales) → rule-based progression analysis → factorised Incident Risk → Drift Monitoring → governed analyst feedback / champion-challenger retraining.
   - **Future (Optional):** Multi-organization federated learning (`23_Federated-OCPP1.6-IDS`), GNNs, real-time deployment.
2. **Base Paper Domain Distinction:**
   - Base paper: Sendil Vadivu et al., *"Hybrid Zero-Day Malware Detection using XGBoost, Isolation Forest, and K-Means with Explainable AI,"* IEEE ICNDIA 2026, DOI: `10.1109/ICNDIA68971.2026.11794246`.
   - Base paper uses **CIC-MalMem-2022** (memory-forensic features: processes, handles, services).
   - XAI-Sentinel adapts that **methodology** to **network-flow telemetry**. Do **not** mix memory/host-OS/text columns with network-flow columns unless building a separate multimodal adapter. Do **not** copy the base paper's metrics as XAI-Sentinel results.
3. **Claim Discipline:**
   - Anomaly ≠ confirmed zero-day attack.
   - Graph edge correlation ≠ proven causation.
   - SHAP contribution ≠ causal explanation (it explains XGBoost's output only).
   - Leave-one-attack-family-out recall ≠ guaranteed detection of all real-world zero-days.
4. **Safety Warning (`04_CTU-13`):**
   - `data/raw/04_CTU-13/extracted/CTU-13-Dataset/` contains **raw malware `.exe` binaries** (e.g., `Neris.exe`, `rbot.exe`, `svchosta.exe`). **NEVER execute any `.exe` file.** Use only the `.binetflow` tabular flow files.
5. **Do NOT merge incompatible schemas blindly.** Build one dataset adapter per schema and document label mappings.

---

## 1. Master Dataset Inventory (All 23 Folders)

| # | Folder (`data/raw/...`) | Size | Format | Domain | Verified Rows (Tabular) | Cols | Time? | IPs? | Incident ID? | Recommended XAI-Sentinel Role |
|---|---|---|---|---|---:|---:|:---:|:---:|:---:|---|
| 01 | `01_CICIDS2017` | 1.05 GB | CSV (8) | Enterprise flow (CICFlowMeter) | 2,830,743 | 79 | No* | No* | No | **Level 1 Primary** (XGBoost, IF, K-Means, Fusion, SHAP, LOFO) |
| 02 | `02_UNSW-NB15` | 0.36 GB | CSV / Parquet | Enterprise flow (Argus/Bro) + mispackaged NF-BoT-IoT | 2,537,763 + 600,100 | 45 / 49 / 14 | Full parquet | Full parquet | No | **Level 1 Secondary** / cross-dataset generalization |
| 03 | `03_CSE-CIC-IDS2018` | 6.41 GB | CSV (10) | Enterprise/AWS flow (CICFlowMeter) | 16,233,002 | 80 (9) / 84 (1) | Yes | Tue only | No | **Temporal / cross-year generalization** & drift vs CICIDS2017 |
| 04 | `04_CTU-13` | 76.13 GB | `.binetflow` (13) + PCAP + `.exe` | Botnet NetFlow (Argus) | 19,976,700 | 15 | Yes | Yes | Scenario | **Botnet validation** (use `.binetflow` only; 67.4 GB PCAP in #10) |
| 05 | `05_UGR16` | 7.18 GB | `tar.gz` + CSV | Real ISP NetFlow v9 | 6,382 ts rows (+52.1 GB csv inside `.tar.gz`) | 10 (ts) | Yes | Inside gz | No | **Long-term real ISP drift** (keep compressed; stream chunks) |
| 06 | `06_ToN-IoT` | 2.56 GB | CSV (15) | Zeek flow + NF-v2 + IoT/OS telemetry | 17,700,078 total | 44 / 45 / var | Varies | Yes (net/NF) | No | **IoT/IIoT multi-attack** + standardized 43-feat NetFlow v2 |
| 07 | `07_CICIoT2023` | 0.06 GB | Parquet (3) | IoT network flow | 1,342,314 | 42 | No | No | No | **Modern IoT 33+ attack** & unseen-family testing |
| 08 | `08_BoT-IoT` | 0.96 GB | CSV (1) | IoT botnet flow (5% sample) | 3,668,522 | 46 | Yes | Yes | No | **Large-scale botnet/DoS** (only 477 Normal rows!) |
| 09 | `09_CIDDS-001` | 4.43 GB | CSV (8) | Enterprise OpenStack + Ext NetFlow | 31,959,174 | 16 | Yes | Yes | **`attackID`** | **Level 2 Primary Temporal Incident Graph** & multi-org sim |
| 10 | `10_CIDDS-002` | 2.21 GB | CSV (2) | Enterprise OpenStack NetFlow | 16,161,183 | 16 | Yes | Yes | **`attackID`** | **Level 2 Incident Graph** & scan detection validation |
| 11 | `11_HIKARI-2021` | 0.46 GB | CSV (2) | Encrypted HTTPS flow (CICFlowMeter) | 783,531 | 88 | No (`uid`) | Yes | No | **Encrypted traffic** + 2021→2022 temporal drift |
| 12 | `12_WUSTL-IIoT-2021` | 0.48 GB | CSV (1) | Industrial IoT / SCADA flow | 1,194,464 | 49 | Yes | Yes | No | **IIoT/SCADA attack** evaluation (CommInj, Backdoor, DoS) |
| 13 | `13_IoT-23` | 0.26 GB | Parquet (3) | IoT Zeek conn.log | 6,046,623 | 21 | Yes | Yes | No | **IoT malware / C&C** (Okiru, Mirai, Torii, PortScan) |
| 14 | `14_DoHBrw_and_Tunnel` | 0.97 GB | CSV (3) | Encrypted DoH / DNS tunnel (DoHlyzer) | 2,002,095 | 35 | Yes | Yes | No | **3-level encrypted DNS tunneling** detection |
| 15 | `15_DoH-Tunnel-HKD` | 1.25 GB | CSV (296) | DoH tunnel tools (DoHlyzer) | 110,418 (2 merged) | 35 | Yes | Yes | No | **Tunnel-tool fingerprinting** (`dnstt`, `tcp-over-dns`, `tuns`) |
| 16 | `16_MQTTset` | 0.23 GB | CSV (1) | IoT MQTT flow (CICFlowMeter) | 541,071 | 85 | Yes | Yes | No | **MQTT protocol attacks** (Flood, Slowite, MalariaDoS) |
| 17 | `17_Edge-IIoTset` | 0.08 GB | CSV (1) | IoT/IIoT packet+protocol features | 157,800 | 63 | Yes | Yes | No | **15-class IIoT attacks** (Ransomware, SQLi, XSS, MITM) |
| 18 | `18_NSL-KDD` | 0.06 GB | CSV (2) / TXT (4) | Legacy KDD connection records | 185,559 (CSV) | 42 | No | No | No | **Fast unit/smoke tests** & classic IDS baseline |
| 19 | `19_CIC-DDoS2019` | 0.04 GB | CSV (2) | DDoS flow subset (14 features) | 600,000 | 15 | No | No | No | **Balanced 12-class DrDoS/DDoS** (50k/class) |
| 20 | `20_Phishing-URLs` | 0.04 GB | CSV (1) | Text — URLs | 886,188 | 2 | No | No | No | **Separate modality** (app-layer phishing URL classifier) |
| 21 | `21_SQL-Injection` | 0.002 GB | CSV (1) | Text — SQL queries | 30,919 | 2 | No | No | No | **Separate modality** (app-layer SQLi payload classifier) |
| 22 | `22_SIMARGL2021` | 4.38 GB | CSV (3) | Enterprise NetFlow extended | 13,538,565 | 50 | Yes | Yes | No | **Large-scale enterprise NetFlow** (SYN/NULL/XMAS, RUDY, Slowloris) |
| 23 | `23_Federated-OCPP1.6-IDS` | 0.01 GB | CSV (16) | EV charging OCPP1.6 + TCP/IP | 17,460 | 55 / 94 | Yes | Yes | No | **Future Extension:** pre-split 3-client federated IDS |

\*`01_CICIDS2017/MachineLearningCVE/` has no timestamps/IPs; use `03_CSE-CIC-IDS2018`, `09_CIDDS-001`, `10_CIDDS-002`, `02_UNSW-NB15` full parquets, or `22_SIMARGL2021` for temporal splitting and entity graphs.

---

## 2. Which Dataset to Use for Each XAI-Sentinel Milestone

| Milestone / Component | Recommended Dataset(s) | Why |
|---|---|---|
| **M0–M1: Adapter, Preprocessing, Baseline** | `01_CICIDS2017` (primary) + `18_NSL-KDD` (fast pytest fixtures) | Standard CICFlowMeter benchmark with 15 classes; NSL-KDD is tiny for CI/unit tests |
| **M2–M5: Core Hybrid IDS (XGBoost, IF, K-Means, Fusion, SHAP)** | `01_CICIDS2017` | 2.27M benign rows (plenty for benign-only IF/K-Means) + 557k diverse attack rows |
| **M6: Leave-One-Attack-Family-Out (LOFO)** | `01_CICIDS2017`, `02_UNSW-NB15`, `07_CICIoT2023`, `17_Edge-IIoTset` | Rich, distinct attack families; exclude 1 family completely from supervised train & threshold tuning |
| **Cross-Dataset / Temporal Generalization** | Train `01_CICIDS2017` → Eval `03_CSE-CIC-IDS2018` (schema-mapped CICFlowMeter) | Same extractor family across years (note column rename mapping required) |
| **M7–M9: Autoencoder + Shared Evidence + HDBSCAN** | `01_CICIDS2017` / `02_UNSW-NB15` / `03_CSE-CIC-IDS2018` / `11_HIKARI-2021` | Abundant benign data for AE training; diverse attack families for HDBSCAN coherence |
| **M10–M11: Temporal Incident Graph & Risk Scoring** | **`09_CIDDS-001`**, **`10_CIDDS-002`**, `12_WUSTL-IIoT-2021`, `22_SIMARGL2021` | Have **timestamps + Src/Dst IPs + ports**; **CIDDS-001/002 uniquely include `attackID`** as incident-level ground truth! |
| **M12: Drift Monitoring** | `11_HIKARI-2021` (2021→2022), `01_CICIDS2017`→`03_CSE-CIC-IDS2018`, `05_UGR16` (ISP stream) | Real year-over-year and continuous ISP distribution shifts |
| **Encrypted / Specialized Threat Modules** | `11_HIKARI-2021`, `14_DoHBrw_and_Tunnel`, `15_DoH-Tunnel-HKD`, `16_MQTTset` | Encrypted HTTPS, DNS-over-HTTPS tunneling, and MQTT IoT protocol anomalies |
| **IoT / IIoT Generalization** | `06_ToN-IoT` (`NF-ToN-IoT-v2` + `train_test_network.csv`), `07_CICIoT2023`, `12_WUSTL-IIoT-2021`, `13_IoT-23`, `17_Edge-IIoTset` | Broad IoT/SCADA attack surface including ransomware, Mirai/Okiru, CommInj |
| **Future: Federated / Multi-Org Collaboration** | `23_Federated-OCPP1.6-IDS` (`Client_1..3`), `09_CIDDS-001` (`OpenStack` vs `ExternalServer`) | Pre-partitioned multi-client / dual-environment splits |
| **Separate App-Layer Modality (Optional)** | `20_Phishing-URLs`, `21_SQL-Injection` | Standalone text classifiers; never merge into flow feature matrix |

---

## 3. Detailed Per-Dataset Specifications (Verified)

### 01_CICIDS2017 — Primary Core IDS Benchmark
- **Local path:** `data/raw/01_CICIDS2017/MachineLearningCVE/*.csv` (8 files, 843.66 MB CSV; plus `csvs/MachineLearningCSV.zip` 224.21 MB & `csvs/GeneratedLabelledFlows.zip` 5.83 MB)
- **Source:** UNB CIC (via Hugging Face mirror `bencorn/CICIDS2017`; UNB `cicresearch.ca` form returned server error).
- **Rows:** **2,830,743** | **Columns:** **79** (78 features + `Label`).
- **Key columns (stripped):** `Destination Port`, `Flow Duration`, `Total Fwd Packets`, `Total Backward Packets`, `Total Length of Fwd Packets`, `Total Length of Bwd Packets`, `Fwd/Bwd Packet Length {Max,Min,Mean,Std}`, `Flow Bytes/s`, `Flow Packets/s`, `Flow/Fwd/Bwd IAT {Total,Mean,Std,Max,Min}`, TCP flag counts (`FIN`, `SYN`, `RST`, `PSH`, `ACK`, `URG`, `CWE`, `ECE`), `Fwd/Bwd Header Length`, `Down/Up Ratio`, `Average Packet Size`, `Subflow *`, `Init_Win_bytes_{forward,backward}`, `act_data_pkt_fwd`, `min_seg_size_forward`, `Active/Idle {Mean,Std,Max,Min}`, `Label`.
- **Label distribution (`Label` — 15 classes):**
  `BENIGN`: 2,273,097 | `DoS Hulk`: 231,073 | `PortScan`: 158,930 | `DDoS`: 128,027 | `DoS GoldenEye`: 10,293 | `FTP-Patator`: 7,938 | `SSH-Patator`: 5,897 | `DoS slowloris`: 5,796 | `DoS Slowhttptest`: 5,499 | `Bot`: 1,966 | `Web Attack  Brute Force`: 1,507 | `Web Attack  XSS`: 652 | `Infiltration`: 36 | `Web Attack  Sql Injection`: 21 | `Heartbleed`: 11
- **Critical preprocessing gotchas:**
  1. **Leading/trailing whitespace** on ALL 8 CSV headers (must run `df.columns = df.columns.str.strip()`).
  2. **Duplicate column:** `Fwd Header Length.1` duplicates `Fwd Header Length` — drop it.
  3. **Infinity / NaN values:** Known to exist in `Flow Bytes/s` and `Flow Packets/s` — convert `±inf` to `NaN` and handle using train-only imputer.
  4. **Encoding mojibake:** `Web Attack  *` contains U+FFFD replacement char (originally en-dash `–`). Normalize to ASCII hyphens.
  5. **Extreme minority classes:** `Heartbleed` (11), `Web Attack - Sql Injection` (21), `Infiltration` (36) — handle carefully in CV/LOFO.
  6. **No timestamps/IPs** in `MachineLearningCVE` CSVs (so check for duplicate flow rows before splitting!).

---

### 02_UNSW-NB15 — Secondary Enterprise Benchmark (plus mispackaged `NF-BoT-IoT.csv`)
- **Local paths:**
  - `data/raw/02_UNSW-NB15/train.csv` — **82,332 rows**, 45 cols (30.80 MB? **Actually 14.67 MB — SWAPPED!**)
  - `data/raw/02_UNSW-NB15/test.csv` — **175,341 rows**, 45 cols (30.80 MB — **SWAPPED!**)
  - `data/raw/02_UNSW-NB15/UNSW-NB15_extracted/UNSW-NB15/UNSW_NB15_{training,testing}-set.csv` (matches above)
  - `data/raw/02_UNSW-NB15/full_train-00000-of-00002.parquet` (1,140,045 rows, 49 cols, 118.66 MB) & `full_train-00001-of-00002.parquet` (1,140,045 rows, 49 cols, 100.71 MB) — **2,280,090 full raw flows**
  - `data/raw/02_UNSW-NB15/NUSW-NB15_features.csv` — official feature dictionary (49 features)
  - `data/raw/02_UNSW-NB15/NF-UNSW-NB15_extracted/NF-UNSW-NB15/data/NF-BoT-IoT.csv` — **600,100 rows**, 14 cols (**MISPACKAGED — see warning!**)
- **Source:** UNSW Canberra (via HF mirrors `Mireu-Lab/UNSW-NB15`, `Mouwiya/UNSW-NB15`; `research.unsw.edu.au` returned HTTP 503).
- **Schema (45-col official split):** `id`, `dur`, `proto`, `service`, `state`, `spkts`, `dpkts`, `sbytes`, `dbytes`, `rate`, `sttl`, `dttl`, `sload`, `dload`, `sloss`, `dloss`, `sinpkt`, `dinpkt`, `sjit`, `djit`, `swin`, `stcpb`, `dtcpb`, `dwin`, `tcprtt`, `synack`, `ackdat`, `smean`, `dmean`, `trans_depth`, `response_body_len`, `ct_srv_src`, `ct_state_ttl`, `ct_dst_ltm`, `ct_src_dport_ltm`, `ct_dst_sport_ltm`, `ct_dst_src_ltm`, `is_ftp_login`, `ct_ftp_cmd`, `ct_flw_http_mthd`, `ct_src_ltm`, `ct_srv_dst`, `is_sm_ips_ports`, `attack_cat`, `label`.
- **Schema (49-col full parquet):** Adds `srcip`, `sport`, `dstip`, `dsport`, `Stime`, `Ltime` (great for temporal splitting & incident graphs!); drops `id`, `rate`. Uses `Sload/Dload`, `Spkts/Dpkts`, `smeansz/dmeansz`, `res_bdy_len`, `Sjit/Djit`, `Sintpkt/Dintpkt`.
- **Verified label counts (`train.csv`, 82,332 rows / `test.csv`, 175,341 rows):**
  - `train.csv` (official testing-set size!): `Normal`: 37,000 | `Generic`: 18,871 | `Exploits`: 11,132 | `Fuzzers`: 6,062 | `DoS`: 4,089 | `Reconnaissance`: 3,496 | `Analysis`: 677 | `Backdoor`: 583 | `Shellcode`: 378 | `Worms`: 44
  - `test.csv` (official training-set size!): `Normal`: 56,000 | `Generic`: 40,000 | `Exploits`: 33,393 | `Fuzzers`: 18,184 | `DoS`: 12,264 | `Reconnaissance`: 10,491 | `Analysis`: 2,000 | `Backdoor`: 1,746 | `Shellcode`: 1,133 | `Worms`: 130
  - `NF-BoT-IoT.csv` (600,100 rows, 14 cols NetFlow v1): `Reconnaissance`: 470,655 | `DDoS`: 56,844 | `DoS`: 56,833 | `Benign`: 13,859 | `Theft`: 1,909
- **Critical gotchas:**
  1. **Swapped splits!** `Mireu-Lab/UNSW-NB15` `train.csv` (82,332) and `test.csv` (175,341) are reversed relative to the standard UNSW split (175,341 train / 82,332 test). Use `test.csv` (175,341) as train and `train.csv` (82,332) as test, or re-split explicitly.
  2. **Mispackaged NetFlow zip:** `NF-UNSW-NB15.zip` actually contains **`NF-BoT-IoT.csv`** (BoT-IoT attacks, NOT UNSW-NB15!). Label/load it as NF-BoT-IoT v1.
  3. **Benign label inconsistency:** Full parquet encodes benign `attack_cat` as `'None'` (NaN) instead of `'Normal'`, and mixes `'Backdoor'` vs `'Backdoors'`. Strip whitespace and canonicalize.

---

### 03_CSE-CIC-IDS2018 — Large-Scale Temporal & Cross-Year Benchmark
- **Local path:** `data/raw/03_CSE-CIC-IDS2018/*.csv` (10 daily CSVs, 6.41 GB)
- **Source:** Official AWS Open Data (`s3://cse-cic-ids2018/Processed Traffic Data for ML Algorithms/`).
- **Rows:** **16,233,002** | **Columns:** **80** on 9 files; **84** on `Thuesday-20-02-2018_TrafficForML_CICFlowMeter.csv` (adds `Flow ID`, `Src IP`, `Src Port`, `Dst IP`).
- **Label distribution (`Label` — 15 classes + 59 stray header rows!):**
  `Benign`: 13,484,708 | `DDOS attack-HOIC`: 686,012 | `DDoS attacks-LOIC-HTTP`: 576,191 | `DoS attacks-Hulk`: 461,912 | `Bot`: 286,191 | `FTP-BruteForce`: 193,360 | `SSH-Bruteforce`: 187,589 | `Infilteration`: 161,934 | `DoS attacks-SlowHTTPTest`: 139,890 | `DoS attacks-GoldenEye`: 41,508 | `DoS attacks-Slowloris`: 10,990 | `DDOS attack-LOIC-UDP`: 1,730 | `Brute Force -Web`: 611 | `Brute Force -XSS`: 230 | `SQL Injection`: 87 | **`Label` (repeated header rows!): 59**
- **Critical gotchas:**
  1. **Filter out `df['Label'] == 'Label'`** (59 embedded header rows across the CSVs will break numeric casting!).
  2. **Schema difference:** `Thuesday-20-02-2018` (note spelling `Thuesday`) is 3.87 GB and has 84 columns (includes IPs & `Flow ID`); drop those 4 columns when aligning with the other 9 files (80 cols).
  3. **Column name mapping vs CICIDS2017:** CICIDS2018 abbreviates names (`Tot Fwd Pkts` vs `Total Fwd Packets`, `Flow Byts/s` vs `Flow Bytes/s`, `Dst Port` vs `Destination Port`) and adds `Protocol` & `Timestamp`. Build an explicit rename map for cross-dataset experiments.
  4. **Spelling:** `Infilteration` (not `Infiltration`).

---

### 04_CTU-13 — Botnet Multi-Scenario Dataset
- **Local path:** `data/raw/04_CTU-13/extracted/CTU-13-Dataset/{1..13}/*.binetflow` (plus `CTU-13-Dataset.tar.bz2`, raw PCAPs, and `.exe` malware samples)
- **Source:** Stratosphere Laboratory (`mcfp.felk.cvut.cz`).
- **Rows (13 `.binetflow` files):** **19,976,700** | **Columns:** **15**: `StartTime`, `Dur`, `Proto`, `SrcAddr`, `Sport`, `Dir`, `DstAddr`, `Dport`, `State`, `sTos`, `dTos`, `TotPkts`, `TotBytes`, `SrcBytes`, `Label`.
- **Coarse label breakdown (`Label` substring match):** `Background`: 19,175,568 | `Botnet`: 444,699 | `Normal`: 356,433.
- **Gotchas & SAFETY:**
  1. **CONTAINS LIVE MALWARE `.exe` BINARIES** inside scenarios 1–13 (`Neris.exe`, `rbot.exe`, `svchosta.exe`, etc.). **NEVER execute them.**
  2. Scenario 10 includes a **67.4 GB PCAP** (`botnet-capture-20110818-bot.pcap`). Ignore PCAPs unless doing raw packet extraction.
  3. Distinguish `Background` (unlabeled/ambiguous background) from verified `Normal` flows when fitting benign-only anomaly detectors.

---

### 05_UGR16 — Real ISP NetFlow v9 (Drift / Long-Term Traffic)
- **Local paths:**
  - `data/raw/05_UGR16/july_week5_csv.tar.gz` (7.18 GB compressed — contains `uniq/july.week5.csv.uniqblacklistremoved`, **52.10 GB uncompressed**)
  - `data/raw/05_UGR16/attack_ts_july_week5.csv` (6,382 minute-level timestamp rows, 10 cols: `counter(mins)`, `Dos`, `scan44`, `scan11`, `nerisbotnet`, `blacklist`, `anomaly-udpscan`, `anomaly-sshscan`, `anomaly-spam`)
- **Source:** University of Granada (`nesg.ugr.es`).
- **Gotcha:** Keep `july_week5_csv.tar.gz` **compressed** to preserve disk space; stream chunks via Python `tarfile` + `pandas.read_csv(chunksize=...)`.

---

### 06_ToN-IoT — Network + Standardized NetFlow v2 + IoT/OS Telemetry
- **Local paths:**
  - `data/raw/06_ToN-IoT/train_test_network.csv` — **211,043 rows**, 44 cols (Zeek network flow, 28.52 MB)
    - `type`: `normal`: 50,000 | `backdoor`: 20,000 | `ddos`: 20,000 | `dos`: 20,000 | `injection`: 20,000 | `password`: 20,000 | `ransomware`: 20,000 | `scanning`: 20,000 | `xss`: 20,000 | `mitm`: 1,043
  - `data/raw/06_ToN-IoT/NF-ToN-IoT-v2-train.csv` — **13,552,396 rows**, 45 cols (2.03 GB, NetFlow v2!)
    - `Attack`: `Benign`: 4,880,476 | `scanning`: 3,024,550 | `xss`: 1,963,578 | `ddos`: 1,621,220 | `password`: 922,329 | `dos`: 570,077 | `injection`: 547,856 | `backdoor`: 13,445 | `mitm`: 6,128 | `ransomware`: 2,737
  - `data/raw/06_ToN-IoT/NF-ToN-IoT-v2-test.csv` — **3,388,100 rows**, 45 cols (507.28 MB, NetFlow v2!)
    - `Attack`: `Benign`: 1,218,993 | `scanning`: 756,869 | `xss`: 491,442 | `ddos`: 405,014 | `password`: 230,994 | `dos`: 142,532 | `injection`: 136,609 | `backdoor`: 3,364 | `mitm`: 1,595 | `ransomware`: 688
  - `data/raw/06_ToN-IoT/telemetry_os/*.csv` — 12 IoT sensor & Host OS telemetry CSVs (57.24 MB total): `IoT_Fridge`, `IoT_GPS_Tracker`, `IoT_Garage_Door`, `IoT_Modbus`, `IoT_Motion_Light`, `IoT_Thermostat`, `IoT_Weather`, `Linux_process`, `linux_disk`, `linux_memory`, `Windows_7`, `Windows_10`.
- **Gotcha:** Do **NOT** mix `telemetry_os/` host/sensor columns directly with network-flow columns (`train_test_network.csv` or `NF-ToN-IoT-v2`).

---

### 07_CICIoT2023 — Modern IoT 33+ Attack Scenarios
- **Local paths:** `data/raw/07_CICIoT2023/{train,validation,test}.parquet` (64.03 MB total)
- **Source:** HF mirror `lacg030175/CIC-IoT-2023` (clean pre-split 3-way parquet).
- **Rows:** **1,342,314** | **Columns:** **42** (39 flow features + `Label` + `attack_class` + binary `label`).
- **Coarse `attack_class` (8 classes):** `DDoS`: 452,195 | `Recon`: 202,257 | `DoS`: 199,992 | `Benign`: 199,988 | `Mirai`: 149,991 | `Spoofing`: 99,999 | `Web-based`: 24,828 | `BruteForce`: 13,064.
- **Fine `Label`:** 33+ specific scenarios (`DDoS-*`, `DoS-*`, `Mirai-*`, `Recon-*`, `MITM-ArpSpoofing`, `DNS_Spoofing`, `VulnerabilityScan`, `BenignTraffic`, etc.).

---

### 08_BoT-IoT (5% Sample) — IoT Botnet Flows
- **Local path:** `data/raw/08_BoT-IoT/bot_final.csv` (985.21 MB)
- **Rows:** **3,668,522** | **Columns:** **46** (includes `stime`, `ltime`, `saddr`, `daddr`, `sport`, `dport`, rolling stats `TnBP*`, `AR_P_*`, `attack`, `category`, `subcategory`).
- **Labels (`category`):** `DDoS`: 1,926,624 | `DoS`: 1,650,260 | `Reconnaissance`: 91,082 | **`Normal`: 477** | `Theft`: 79.
- **Subcategories:** `UDP` (1.98M), `TCP` (1.59M), `Service_Scan` (73k), `OS_Fingerprint` (17.9k), `HTTP` (2,474), `Normal` (477), `Keylogging` (73), `Data_Exfiltration` (6).
- **CRITICAL gotcha:** Only **477 benign rows**! Never fit a benign-only Isolation Forest / Autoencoder / K-Means on `BoT-IoT` alone.

---

### 09_CIDDS-001 — **PRIMARY Level 2 Temporal Incident Graph Benchmark**
- **Local paths:** `data/raw/09_CIDDS-001/extracted/CIDDS-001/traffic/{OpenStack,ExternalServer}/*.csv` (8 weekly CSVs, 4.43 GB total incl. client/attack logs & `Technical Report.pdf`).
- **Rows:** **31,959,174** | **Columns:** **16**: `Date first seen`, `Duration`, `Proto`, `Src IP Addr`, `Src Pt`, `Dst IP Addr`, `Dst Pt`, `Packets`, `Bytes`, `Flows`, `Flags`, `Tos`, `class`, `attackType`, **`attackID`**, `attackDescription`.
- **Labels:**
  - `class`: `normal`: 28,186,146 | `attacker`: 1,668,865 | `victim`: 1,588,329 | `suspicious`: 437,911 | `unknown`: 77,923
  - `attackType`: `---`: 28,701,980 | `dos`: 2,959,027 | `portScan`: 284,637 | `bruteForce`: 7,440 | `pingScan`: 6,090
- **Why it is uniquely valuable for XAI-Sentinel:** Has **true multi-stage `attackID`**, exact **timestamps**, **anonymized entity IPs/ports**, AND **`OpenStack` (internal) vs `ExternalServer` (external)** views for realistic incident-graph & multi-org experiments!
- **Gotcha:** `Bytes` column may contain string suffixes like `'M'` (e.g., `"2.1 M"`). Parse cleanly before scaling!

---

### 10_CIDDS-002 — Secondary Incident Graph & Scan Dataset
- **Local paths:** `data/raw/10_CIDDS-002/extracted/CIDDS-002/traffic/week{1,2}.csv` (2.21 GB)
- **Rows:** **16,161,183** | **Columns:** **16** (same as CIDDS-001, **except label column is named `label`, NOT `class`**!).
- **Labels:** `label`: `normal`: 15,598,543 | `attacker`: 351,753 | `victim`: 210,887. `attackType`: `---`: 15,598,543 | `scan`: 562,640. Also has **`attackID`**.

---

### 11_HIKARI-2021 & HIKARI-2022 — Encrypted Traffic & Year-over-Year Drift
- **Local paths:**
  - `data/raw/11_HIKARI-2021/extracted/ALLFLOWMETER_HIKARI2021.csv` (288.42 MB, 88 cols, uses `traffic_category`, has `Unnamed: 0.1` + `Unnamed: 0`)
  - `data/raw/11_HIKARI-2021/ALLFLOWMETER_HIKARI2022.csv` (119.11 MB, 88 cols, uses `attack_category`, has `bwd_last_window_size`)
- **Combined rows:** **783,531** (`Label` `0`: 732,486 | `1`: 51,045)
- **2021 `traffic_category`:** `Benign`: 347,431 | `Background`: 170,151 | `Probing`: 23,388 | `Bruteforce`: 5,884 | `Bruteforce-XML`: 5,145 | `XMRIGCC CryptoMiner`: 3,279.
- **2022 `attack_category`:** `Benign`: 214,904 | `XMRIGCC CryptoMiner`: 7,595 | `Bruteforce-XML`: 3,650 | `Bruteforce`: 2,104.
- **Note:** Ideal for real 2021 → 2022 drift monitoring (note `Probing` absent in 2022; CryptoMiner volume increases).

---

### 12_WUSTL-IIoT-2021 — Industrial IoT / SCADA Attacks
- **Local path:** `data/raw/12_WUSTL-IIoT-2021/extracted/wustl_iiot_2021.csv` (390.82 MB)
- **Rows:** **1,194,464** | **Columns:** **49** (includes `StartTime`, `LastTime`, `SrcAddr`, `DstAddr`, `Sport`, `Dport`, Argus/QoS stats, `Traffic`, `Target`).
- **Labels (`Traffic`):** `normal`: 1,107,448 | `DoS`: 78,305 | `Reconn`: 8,240 | `CommInj`: 259 | `Backdoor`: 212.

---

### 13_IoT-23 — IoT Malware & Botnet C&C (Zeek `conn.log`)
- **Local path:** `data/raw/13_IoT-23/train-0000{0,1,2}-of-00003.parquet` (261.51 MB total)
- **Rows:** **6,046,623** | **Columns:** **21** (`ts`, `uid`, `id.orig_h`, `id.orig_p`, `id.resp_h`, `id.resp_p`, `proto`, `service`, `duration`, `orig_bytes`, `resp_bytes`, `conn_state`, `local_orig`, `local_resp`, `missed_bytes`, `history`, `orig_pkts`, `orig_ip_bytes`, `resp_pkts`, `resp_ip_bytes`, `label`).
- **Labels (`label`):** `PartOfAHorizontalPortScan`: 3,389,036 | `Okiru`: 1,313,012 | `Benign`: 688,812 | `DDoS`: 638,506 | `C&C`: 15,286 | `C&C-HeartBeat`: 1,332 | `Attack`: 538 | `C&C-FileDownload`: 46 | `C&C-Torii`: 30 | `FileDownload`: 13 | `C&C-HeartBeat-FileDownload`: 8 | `Okiru-Attack`: 3 | `C&C-Mirai`: 1.

---

### 14_DoHBrw_and_Tunnel — 3-Level Encrypted DNS-over-HTTPS
- **Local path:** `data/raw/14_DoHBrw_and_Tunnel/extracted/l{1,2,3}-total-add.csv` (786.50 MB CSVs; Hokkaido Univ. combined dataset)
- **Rows:** **2,002,095** | **Columns:** **35** (DoHlyzer statistical features + `SourceIP`, `DestinationIP`, `SourcePort`, `DestinationPort`, `TimeStamp`, `Label`).
- **Levels:**
  - `l1-total-add.csv`: `NonDoH` (897,493) vs `DoH` (374,803)
  - `l2-total-add.csv`: `Benign` DoH (19,807) vs `Malicious` DoH (354,996)
  - `l3-total-add.csv`: `dns2tcp` (167,486), `iodine` (46,580), `dnstt` (46,080), `dnscat2` (35,770), `tcp-over-dns` (30,040), `tuns` (29,040).

---

### 15_DoH-Tunnel-HKD — DNS Tunnel Tool Fingerprinting
- **Local path:** `data/raw/15_DoH-Tunnel-HKD/extracted/Total-48h-Augmentation.csv` (35.71 MB) + `DoH-CSVs/` (hourly + 48h CSVs)
- **Merged rows profiled:** **110,418** | **Columns:** **35** (same DoHlyzer schema as #14).
- **Labels:** `dnstt`: 48,384 | `tcp-over-dns`: 31,542 | `tuns`: 30,492 (**no benign class**; pair with #14 `l2` Benign DoH if doing anomaly detection).

---

### 16_MQTTset — IoT MQTT Protocol Attacks
- **Local path:** `data/raw/16_MQTTset/MQTTset.csv` (232.61 MB, official Google Drive folder)
- **Rows:** **541,071** | **Columns:** **85** (CICFlowMeter snake_case + `label`, `Cat`).
- **Labels (`Cat`):** `Normal`: 440,699 | `Flood`: 77,793 | `MalariaDoS`: 11,408 | `Bruteforce`: 4,547 | `Malformed`: 3,580 | `Slowite`: 3,044.

---

### 17_Edge-IIoTset — 15-Class IoT/IIoT Attacks
- **Local path:** `data/raw/17_Edge-IIoTset/ML-EdgeIIoT-dataset.csv` (78.38 MB; **community HF mirror — cite original Edge-IIoTset paper**)
- **Rows:** **157,800** | **Columns:** **63** (multi-protocol packet/header fields: ARP, ICMP, HTTP, TCP, UDP, DNS, MQTT, Modbus + `Attack_label`, `Attack_type`).
- **Labels (`Attack_type`):** `Normal`: 24,301 | `DDoS_UDP`: 14,498 | `DDoS_ICMP`: 14,090 | `Ransomware`: 10,925 | `DDoS_HTTP`: 10,561 | `SQL_injection`: 10,311 | `Uploading`: 10,269 | `DDoS_TCP`: 10,247 | `Backdoor`: 10,195 | `Vulnerability_scanner`: 10,076 | `Port_Scanning`: 10,071 | `XSS`: 10,052 | `Password`: 9,989 | `MITM`: 1,214 | `Fingerprinting`: 1,001.

---

### 18_NSL-KDD — Legacy Classic IDS Baseline (Great for Fast Unit Tests)
- **Local paths:**
  - `data/raw/18_NSL-KDD/{train,test}.csv` (185,559 total rows, 42 cols, binary `class`: `anomaly`: 92,904 | `normal`: 92,655)
  - `data/raw/18_NSL-KDD/extracted/KDD/KDDTrain+.txt` (**125,973 rows**, 23 fine-grained attack labels: `normal`, `neptune`, `satan`, `ipsweep`, `portsweep`, `smurf`, `nmap`, `back`, `teardrop`, `warezclient`, `pod`, etc.) + `KDDTest+.txt`, `KDDTest-21.txt`, `KDDTrain+_20Percent.txt`.

---

### 19_CIC-DDoS2019 — Balanced 12-Class DrDoS / DDoS Subset
- **Local paths:** `data/raw/19_CIC-DDoS2019/{train,test}.csv` (45.25 MB total)
- **Rows:** **600,000** (perfectly balanced **50,000 rows per class** across 12 classes!) | **Columns:** **15** (14 top CICFlowMeter features + `Label`).
- **Classes:** `BENIGN`, `DrDoS_DNS`, `DrDoS_LDAP`, `DrDoS_MSSQL`, `DrDoS_NTP`, `DrDoS_NetBIOS`, `DrDoS_SNMP`, `DrDoS_SSDP`, `DrDoS_UDP`, `Syn`, `TFTP`, `UDP-lag`.

---

### 20_Phishing-URLs & 21_SQL-Injection — Supplemental App-Layer Text Modalities
- **`20_Phishing-URLs/PhishBenignDataset.csv`** (40.94 MB): **886,188 lines** (`label` `0`: 610,832 benign URLs | `1`: 275,349 phishing URLs; 7 malformed/blank rows). Columns: `['url', 'label']`.
- **`21_SQL-Injection/Modified_SQL_Dataset.csv`** (2.18 MB): **30,919 rows** (`Label` `0`: 19,537 normal | `1`: 11,382 SQLi). Columns: `['Query', 'Label']`.
- **Rule:** Keep as **separate NLP/character-feature models**; never mix into network-flow matrices.

---

### 22_SIMARGL2021 — Large-Scale Enterprise NetFlow IDS
- **Local path:** `data/raw/22_SIMARGL2021/extracted/dataset-part{1,2,3}.csv` (3.95 GB CSVs)
- **Rows:** **13,538,565** | **Columns:** **50** (rich NetFlow v9/IPFIX fields including `FIRST_SWITCHED`, `LAST_SWITCHED`, `IPV4_SRC_ADDR`, `IPV4_DST_ADDR`, TCP window/retrans/MSS/TOS, `L7_PROTO_NAME`, `LABEL`).
- **Labels (`LABEL`):** `Normal flow`: 7,885,095 | `SYN Scan - aggressive`: 2,496,814 | `Denial of Service R-U-Dead-Yet`: 2,276,947 | `Denial of Service Slowloris`: 864,054 | `NULL Scan`: 8,497 | `XMAS Scan`: 7,158.

---

### 23_Federated-OCPP1.6-IDS — Pre-Partitioned Multi-Org EV-Charging IDS (Future)
- **Local path:** `data/raw/23_Federated-OCPP1.6-IDS/Balanced_OCPP16_{APP_Layer,TCP-IP_Layer}/{Client_1,Client_2,Client_3,Combined}/{Train,Test}.csv` (16 CSVs, 9.59 MB)
- **Rows:** **17,460** total | **Cols:** **55** (APP Layer, `label`) / **94** (TCP-IP Layer, `Label`).
- **Balanced 5 classes:** `normal`, `cyberattack_ocpp16_doc_idtag`, `cyberattack_ocpp16_unauthorized_access`, `cyberattack_ocpp16_fdi_chargingprofile`, `cyberattack_ocpp16_dos_flooding_heartbeat`.

---

## 4. Not Downloaded (Login-Gated)
- **UQ NetFlow v3** (`NF-UNSW-NB15-v3`, `NF-ToN-IoT-v3`, `NF-BoT-IoT-v3`, `NF-CSE-CIC-IDS2018-v3`): `api.rdm.uq.edu.au` returned `401 Unauthorized` and `espace.library.uq.edu.au` returned `403`. **Unauthenticated alternative already downloaded:** `06_ToN-IoT/NF-ToN-IoT-v2-{train,test}.csv` (16.94M standardized NetFlow v2 flows).

---

## 5. Copy-Paste Prompt for Any AI Coding Agent

```text
You are implementing XAI-Sentinel in D:\projects\xai-sentinel.

Read these two files first:
1. docs/03_AI_Agent_Instructions/XAI_Sentinel_AI_Agent_Project_Brief.md
2. docs/DATASET_CATALOG_FOR_AI.md
(Also check configs/datasets.yaml and docs/05_Architecture/XAI_Sentinel_Architecture.mmd.)

Rules:
- Start with Level 1 (Core Hybrid IDS) using data/raw/01_CICIDS2017/MachineLearningCVE/ as the primary dataset and data/raw/18_NSL-KDD/ for fast unit tests.
- Follow all data-cleaning gotchas in DATASET_CATALOG_FOR_AI.md (strip whitespace in CICIDS2017 headers, drop Fwd Header Length.1, fix Web Attack mojibake, replace inf with NaN using train-only imputation; filter Label=='Label' in CSE-CIC-IDS2018; NEVER execute .exe files in CTU-13; note UNSW-NB15 train/test swap).
- Use data/raw/09_CIDDS-001/ and 10_CIDDS-002/ (which contain attackID, timestamps, and IPs) when implementing Level 2 Temporal Incident Graphs.
- Work milestone by milestone (M0 -> M14), writing clean typed Python modules under src/xai_sentinel/, pytest unit tests, and verification reports with REAL measured metrics only.
- Do not copy base-paper (CIC-MalMem-2022) numbers as project results. Never conflate anomaly with confirmed zero-day, correlation with causation, or SHAP with causality.

Begin with Milestone 0: inspect the workspace, confirm installed packages, and propose a concise implementation plan before writing code.
```
