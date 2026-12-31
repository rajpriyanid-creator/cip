# Zero-Mobile-Data Dataset Access Guide

GitHub **cannot** store the 109.6 GB raw datasets inside a Git repository (hard file limit: 100 MB per file; recommended repo limit: < 1 GB; LFS free tier: 1 GB/month). Because you are on mobile data, all raw data (`data/raw/`) is strictly `.gitignore`d so `git push` stays **under 1 MB**.

## 1. Local Work (Already Downloaded — 0 MB extra data!)
All 23 datasets (~109.6 GB) are already downloaded locally on this laptop at:
`D:\projects\xai-sentinel\data\raw\` (WSL path: `/mnt/d/projects/xai-sentinel/data/raw/`).

## 2. Direct Cloud Download on GitHub (0 MB mobile data!)
We included a **manual-only** GitHub Actions workflow:
`.github/workflows/download_datasets_cloud.yml`

- **How to run:** Open your repo on GitHub → **Actions** tab → **Cloud Dataset Download (Manual - Zero Mobile Data)** → **Run workflow** → pick a dataset (`nsl_kdd`, `unsw_nb15_split`, `cicids2017_ml_csv`, `cidds_001_external_only`, `hikari_2021_2022`).
- Runs entirely on **GitHub's servers**, generates `CHECKSUMS.sha256`, and stores the result temporarily as a downloadable Actions artifact (respect GitHub Free storage limits: ~500 MB free artifact quota; keep `retention_days` low).
- **Never triggers automatically on `git push`.**

## 3. Best Option for Training Large Models in the Cloud (0 MB mobile data!)
Use **Google Colab** or **Kaggle Notebooks** — both download directly from Hugging Face / AWS S3 (`s3://cse-cic-ids2018/`) on datacenter internet, consuming **0 MB** of your mobile data:

```bash
# In Colab / Kaggle cell (cloud-to-cloud, fast!)
git clone --depth 1 https://github.com/rajpriyanid-creator/cip.git
cd cip
mkdir -p data/raw/01_CICIDS2017/csvs
curl -fL -o data/raw/01_CICIDS2017/csvs/MachineLearningCSV.zip \
  "https://huggingface.co/datasets/bencorn/CICIDS2017/resolve/main/csvs/MachineLearningCSV.zip"
unzip -q data/raw/01_CICIDS2017/csvs/MachineLearningCSV.zip -d data/raw/01_CICIDS2017/
```

## 4. Tip for Low Mobile-Data Git Usage
Always clone shallowly when on mobile data:
```bash
git clone --depth 1 https://github.com/rajpriyanid-creator/cip.git
```
