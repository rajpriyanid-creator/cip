# XAI-Sentinel

**An Explainable, Adaptive Zero-Day Intrusion Detection and Incident Intelligence System**

> **Master Plan (follow this first):** [`XAI_Sentinel_AGENT_PLAN.md`](XAI_Sentinel_AGENT_PLAN.md)  
> **Zero-Mobile-Data Dataset Access:** [`docs/CLOUD_DATASET_ACCESS_ZERO_MOBILE_DATA.md`](docs/CLOUD_DATASET_ACCESS_ZERO_MOBILE_DATA.md)

Base paper inspiration: Sendil Vadivu et al., *"Hybrid Zero-Day Malware Detection using XGBoost, Isolation Forest, and K-Means with Explainable AI,"* IEEE ICNDIA 2026, DOI: [10.1109/ICNDIA68971.2026.11794246](https://doi.org/10.1109/ICNDIA68971.2026.11794246).

## Project Structure

```text
xai-sentinel/
├── XAI_Sentinel_AGENT_PLAN.md                     # Master plan (Part A/B/C: M0 -> M15, T01 -> T24)
├── README.md
├── .gitignore                                     # Excludes raw datasets, archives, binaries, secrets
├── .github/workflows/
│   └── download_datasets_cloud.yml                # Manual cloud dataset downloader (0 MB mobile data)
├── configs/
│   └── datasets.yaml                              # Relative paths & adapter metadata for all 23 datasets
├── docs/
│   ├── 00_PACKAGE_README.md                       # Original package README
│   ├── 01_Project_Description.txt                 # Formal project description
│   ├── 02_Full_Research_Documentation.md          # Complete research & methodology doc
│   ├── 03_AI_Agent_Instructions/
│   │   └── XAI_Sentinel_AI_Agent_Project_Brief.md # Original AI agent brief
│   ├── 04_Research_Papers/
│   │   ├── Base_Paper_Reading_Notes.pdf           # Reading notes (not publisher PDF)
│   │   └── BASE_PAPER_RETRIEVAL_NOTE.md
│   ├── 05_Architecture/
│   │   ├── Architecture_Explanation.md
│   │   └── XAI_Sentinel_Architecture.mmd          # Mermaid architecture diagram
│   ├── DATASET_CATALOG_FOR_AI.md                  # Verified catalog of all 23 datasets
│   ├── DATASET_CARD.md                            # Milestone 0 Dataset Card
│   └── CLOUD_DATASET_ACCESS_ZERO_MOBILE_DATA.md   # Cloud/Colab/GitHub Actions download guide
├── data/
│   ├── raw/                                       # 23 datasets (~109.6 GB locally; gitignored!)
│   ├── processed/                                 # Cleaned/split outputs (gitignored)
│   └── README_download_log.md                     # Original download log
├── scripts/dataset_download/                      # PowerShell scripts (paths & URL fixed for P8)
├── reports/dataset_profiles.json                  # Automated schema, row-count & label profile JSON
├── src/xai_sentinel/                              # Python package layout (Level 1 + Level 2)
└── tests/
```

## Two-Level Hierarchy
- **Level 1 (Priority, M0–M6):** Core Hybrid IDS — XGBoost + benign-trained Isolation Forest + K-Means centroid distance + calibrated decision fusion (routing ALL non-`KNOWN_ATTACK` flows, including confident `BENIGN`, to anomaly detectors) + SHAP explanations.
- **Level 2 (Extension, M7–M14):** Autoencoder (ablation-gated) + Shared Evidence Vector + HDBSCAN suspicious-family discovery + Temporal Incident Graph (with typed edge rationales) + explainable Incident Risk + Drift Monitoring + governed analyst feedback.
- **Future:** Federated/collaborative multi-org learning (`23_Federated-OCPP1.6-IDS/`), GNNs, production deployment.
