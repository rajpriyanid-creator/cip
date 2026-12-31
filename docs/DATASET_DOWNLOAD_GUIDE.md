# Dataset Download Guide (for Teammates & Reproducibility)

This guide explains how to download and organize the datasets into `data/raw/` so that `configs/datasets.yaml` works out of the box.

> **Recommendation:** You do **not** need all 109.6 GB to build XAI-Sentinel. Start with **Option A (Core 4–5 datasets, ~8 GB)** matching `XAI_Sentinel_AGENT_PLAN.md`. Use **Option B** only if you want all 23 datasets (~109.6 GB uncompressed).

---

## Prerequisites

- **Disk space:** ~15 GB free for Option A; ~130 GB free for Option B (after extraction).
- **Tools:** `curl`, `tar`, `unzip` (or PowerShell `Expand-Archive`), Python 3.11+, and optionally `aws` CLI (or `boto3` in Python) for `CSE-CIC-IDS2018`.
- **Clone the repo first:**
  ```bash
  git clone git@github.com:rajpriyanid-creator/cip.git
  cd cip
  ```
  *(Or HTTPS: `git clone https://github.com/rajpriyanid-creator/cip.git`)*

---

## Option A — Core Datasets Only (Recommended for XAI-Sentinel, ~8 GB)

Run these from the repository root (`cip/`). Works on **Linux, WSL, macOS (Git Bash)**.

### 1. Unit Tests — `18_NSL-KDD` (~30 MB)
```bash
mkdir -p data/raw/18_NSL-KDD/extracted
curl -fL -o data/raw/18_NSL-KDD/train.csv "https://huggingface.co/datasets/Mireu-Lab/NSL-KDD/resolve/main/train.csv"
curl -fL -o data/raw/18_NSL-KDD/test.csv  "https://huggingface.co/datasets/Mireu-Lab/NSL-KDD/resolve/main/test.csv"
curl -fL -o data/raw/18_NSL-KDD/KDD.zip   "https://huggingface.co/datasets/Mireu-Lab/NSL-KDD/resolve/main/Archives/KDD.zip"
unzip -o data/raw/18_NSL-KDD/KDD.zip -d data/raw/18_NSL-KDD/extracted
```

### 2. Primary Core IDS — `01_CICIDS2017` (~1.05 GB extracted)
```bash
mkdir -p data/raw/01_CICIDS2017/csvs
curl -fL -C - -o data/raw/01_CICIDS2017/csvs/MachineLearningCSV.zip \
  "https://huggingface.co/datasets/bencorn/CICIDS2017/resolve/main/csvs/MachineLearningCSV.zip"
unzip -o data/raw/01_CICIDS2017/csvs/MachineLearningCSV.zip -d data/raw/01_CICIDS2017/
```
*(Official UNB page: https://www.unb.ca/cic/datasets/ids-2017.html — the Hugging Face mirror was used because UNB's request form returned a server error. See `XAI_Sentinel_AGENT_PLAN.md` P4 for Engelen et al.'s corrected CICIDS2017 pipeline.)*

### 3. Cross-Dataset / Temporal Transfer — `03_CSE-CIC-IDS2018` (~6.41 GB)
Public AWS Open Data bucket (no AWS account required):
```bash
mkdir -p data/raw/03_CSE-CIC-IDS2018
aws s3 sync --no-sign-request --region ca-central-1 \
  "s3://cse-cic-ids2018/Processed Traffic Data for ML Algorithms/" \
  data/raw/03_CSE-CIC-IDS2018/
```
Without AWS CLI (using Python `boto3`):
```bash
pip install boto3
python -c "
import os, boto3
from botocore import UNSIGNED
from botocore.config import Config
dest = 'data/raw/03_CSE-CIC-IDS2018'; os.makedirs(dest, exist_ok=True)
s3 = boto3.client('s3', region_name='ca-central-1', config=Config(signature_version=UNSIGNED))
for obj in s3.list_objects_v2(Bucket='cse-cic-ids2018', Prefix='Processed Traffic Data for ML Algorithms/').get('Contents', []):
    if obj['Size'] > 0 and not obj['Key'].endswith('/'):
        out = os.path.join(dest, os.path.basename(obj['Key']))
        print('Downloading', out); s3.download_file('cse-cic-ids2018', obj['Key'], out)
"
```

### 4. Incident Graph Benchmark — `09_CIDDS-001` (~4.43 GB extracted)
```bash
mkdir -p data/raw/09_CIDDS-001/extracted
curl -fL -C - -o data/raw/09_CIDDS-001/CIDDS-001.zip \
  "https://www.hs-coburg.de/wp-content/uploads/2024/11/CIDDS-001.zip"
unzip -o data/raw/09_CIDDS-001/CIDDS-001.zip -d data/raw/09_CIDDS-001/extracted
```

### 5. Drift Benchmark — `11_HIKARI-2021` & `2022` (~473 MB extracted)
```bash
mkdir -p data/raw/11_HIKARI-2021/extracted
curl -fL -C - -o data/raw/11_HIKARI-2021/ALLFLOWMETER_HIKARI2021.csv.zip \
  "https://zenodo.org/records/6463389/files/ALLFLOWMETER_HIKARI2021.csv.zip?download=1"
curl -fL -C - -o data/raw/11_HIKARI-2021/ALLFLOWMETER_HIKARI2022.csv \
  "https://zenodo.org/records/6463389/files/ALLFLOWMETER_HIKARI2022.csv?download=1"
unzip -o data/raw/11_HIKARI-2021/ALLFLOWMETER_HIKARI2021.csv.zip -d data/raw/11_HIKARI-2021/extracted
```

---

## Option B — Download ALL 23 Datasets (~109.6 GB)

### Step 1: Run the included PowerShell scripts (Windows)
> If your repo is **not** located at `D:\projects\xai-sentinel`, edit line 2 (`$base = ...`) in each `.ps1` file before running.

```powershell
powershell -ExecutionPolicy Bypass -File scripts\dataset_download\fetch_all.ps1
powershell -ExecutionPolicy Bypass -File scripts\dataset_download\fetch_extra.ps1
powershell -ExecutionPolicy Bypass -File scripts\dataset_download\fetch_remaining.ps1
```
These scripts fetch: `01_CICIDS2017`, `02_UNSW-NB15`, `06_ToN-IoT` (network, NF-v2, telemetry/OS), `07_CICIoT2023`, `08_BoT-IoT` (5%), `09_CIDDS-001`, `10_CIDDS-002`, `11_HIKARI-2021/2022`, `12_WUSTL-IIoT-2021`, `13_IoT-23`, `14_DoHBrw_and_Tunnel`, `15_DoH-Tunnel-HKD`, `17_Edge-IIoTset`, `18_NSL-KDD`, `19_CIC-DDoS2019`, `20_Phishing-URLs`, `21_SQL-Injection`, `22_SIMARGL2021`, and `23_Federated-OCPP1.6-IDS`.

*(Note: If Zenodo blocks `curl` with HTTP 403 on `11_HIKARI-2021`, download those two files with Python `requests` using the `?download=1` URLs from Option A step 5.)*

### Step 2: Fetch the 3 datasets handled separately

1. **`03_CSE-CIC-IDS2018` (~6.41 GB):** Run the AWS S3 command from **Option A, Step 3**.

2. **`04_CTU-13` (~1.86 GB archive; ~76 GB extracted):**
   ```bash
   mkdir -p data/raw/04_CTU-13/extracted
   curl -fL -C - -o data/raw/04_CTU-13/CTU-13-Dataset.tar.bz2 \
     "https://mcfp.felk.cvut.cz/publicDatasets/CTU-13-Dataset/CTU-13-Dataset.tar.bz2"
   tar -xjf data/raw/04_CTU-13/CTU-13-Dataset.tar.bz2 -C data/raw/04_CTU-13/extracted
   ```
   > **SAFETY WARNING:** The extracted CTU-13 archive contains **live malware `.exe` binaries** (`Neris.exe`, `rbot.exe`, `svchosta.exe`, etc.) and a 67.4 GB PCAP in scenario 10. **NEVER execute any `.exe` file.** Delete/quarantine the `.exe` files and use only the `.binetflow` files.

3. **`05_UGR16` — July Week 5 Labeled Test Set (~7.18 GB compressed):**
   ```bash
   mkdir -p data/raw/05_UGR16
   curl -fL -C - -o data/raw/05_UGR16/attack_ts_july_week5.csv \
     "https://nesg.ugr.es/nesg-ugr16/download/attack/july/week5/attack_ts_july_week5.csv"
   curl -fL -C - -o data/raw/05_UGR16/july_week5_csv.tar.gz \
     "https://nesg.ugr.es/nesg-ugr16/download/attack/july/week5/july_week5_csv.tar.gz"
   ```
   > Keep `july_week5_csv.tar.gz` **compressed** — the inner CSV (`uniq/july.week5.csv.uniqblacklistremoved`) is **52.1 GB uncompressed**. Stream chunks in Python.

4. **`16_MQTTset` (~233 MB):**
   ```bash
   mkdir -p data/raw/16_MQTTset
   curl -fL -o data/raw/16_MQTTset/MQTTset.csv \
     "https://drive.usercontent.google.com/download?id=1AmvA8TPU14xffcA_HItlMRa7q6iP-i0H&export=download&confirm=t"
   ```

### Step 3: Extract ZIP archives
Extract downloaded ZIP files into `<dataset_folder>/extracted/` (except `01_CICIDS2017/csvs/MachineLearningCSV.zip`, which extracts into `01_CICIDS2017/MachineLearningCVE/`):
```powershell
Expand-Archive data\raw\02_UNSW-NB15\UNSW-NB15.zip -DestinationPath data\raw\02_UNSW-NB15\UNSW-NB15_extracted -Force
Expand-Archive data\raw\02_UNSW-NB15\NF-UNSW-NB15.zip -DestinationPath data\raw\02_UNSW-NB15\NF-UNSW-NB15_extracted -Force
Expand-Archive data\raw\09_CIDDS-001\CIDDS-001.zip -DestinationPath data\raw\09_CIDDS-001\extracted -Force
Expand-Archive data\raw\10_CIDDS-002\CIDDS-002.zip -DestinationPath data\raw\10_CIDDS-002\extracted -Force
Expand-Archive data\raw\11_HIKARI-2021\ALLFLOWMETER_HIKARI2021.csv.zip -DestinationPath data\raw\11_HIKARI-2021\extracted -Force
Expand-Archive data\raw\12_WUSTL-IIoT-2021\wustl_iiot_2021.zip -DestinationPath data\raw\12_WUSTL-IIoT-2021\extracted -Force
Expand-Archive data\raw\14_DoHBrw_and_Tunnel\CIRA-CIC-DoHBrw-2020-and-DoH-Tunnel-Traffic-HKD.zip -DestinationPath data\raw\14_DoHBrw_and_Tunnel\extracted -Force
Expand-Archive data\raw\15_DoH-Tunnel-HKD\DoH-Tunnel-Traffic-HKD.zip -DestinationPath data\raw\15_DoH-Tunnel-HKD\extracted -Force
Expand-Archive data\raw\18_NSL-KDD\KDD.zip -DestinationPath data\raw\18_NSL-KDD\extracted -Force
Get-ChildItem data\raw\22_SIMARGL2021\*.zip | ForEach-Object {
  Expand-Archive $_.FullName -DestinationPath data\raw\22_SIMARGL2021\extracted -Force
}
```

---

## Known Source Notes & Data Quirks

- **Not downloadable without login:** **UQ NetFlow v3** (`NF-UNSW-NB15-v3`, `NF-ToN-IoT-v3`, `NF-BoT-IoT-v3`, `NF-CSE-CIC-IDS2018-v3`) requires UQ RDM authentication (`401`/`403`). Use `06_ToN-IoT/NF-ToN-IoT-v2-{train,test}.csv` (16.94M flows) as the public NetFlow v2 alternative.
- **Official pages down during acquisition:** UNB `cicresearch.ca` form returned a server error and UNSW `research.unsw.edu.au` returned HTTP 503; Hugging Face mirrors were used for `CICIDS2017`, `UNSW-NB15`, `ToN-IoT`, `CICIoT2023`, and `BoT-IoT`.
- **Important dataset traps (read before training!):** See [`DATASET_CATALOG_FOR_AI.md`](DATASET_CATALOG_FOR_AI.md) and [`../XAI_Sentinel_AGENT_PLAN.md`](../XAI_Sentinel_AGENT_PLAN.md) for:
  - `01_CICIDS2017`: leading spaces on headers, duplicate `Fwd Header Length.1`, mojibake in `Web Attack` labels, `±inf`/`NaN` values.
  - `02_UNSW-NB15`: HF mirror `train.csv` (82,332) and `test.csv` (175,341) are **swapped** vs standard split; `NF-UNSW-NB15.zip` actually holds **`NF-BoT-IoT.csv`**.
  - `03_CSE-CIC-IDS2018`: 59 embedded header rows (`Label == 'Label'`); `Thuesday-20-02-2018` has 84 columns vs 80 in the other 9 files.
  - `08_BoT-IoT`: only **477 `Normal` rows** vs 3.67M attack rows.
  - `09_CIDDS-001`: internal weeks 3–4 contain no attacks; `class` is a role (`attacker`/`victim`), not an attack type.
  - `19_CIC-DDoS2019`: 12 balanced classes (50k/class), not 15.

## Verify Integrity
After downloading, compare row counts and column schemas against [`../reports/dataset_profiles.json`](../reports/dataset_profiles.json), and generate `data/CHECKSUMS.sha256` before starting Milestone 1.
