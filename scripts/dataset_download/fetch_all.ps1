$ErrorActionPreference = 'Stop'
$base = 'D:\projects\xai-sentinel\data\raw'

function Get-DatasetFile {
    param([string]$Folder, [string]$FileName, [string]$Url)
    $dir = Join-Path $base $Folder
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $out = Join-Path $dir $FileName
    Write-Output ">>> [$Folder] $FileName"
    & curl.exe --ssl-no-revoke -fL -C - --retry 5 --retry-delay 5 --speed-limit 2048 --speed-time 30 -A "Mozilla/5.0" -o $out $Url
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "FAILED ($LASTEXITCODE): $Folder/$FileName"
    } else {
        $mb = [math]::Round((Get-Item $out).Length / 1MB, 2)
        Write-Output "<<< DONE [$Folder] $FileName ($mb MB)"
    }
}

# Smallest & high-priority first!
# 2. UNSW-NB15 (~60 MB CSV/ZIPs + ~220 MB full parquet)
Get-DatasetFile "02_UNSW-NB15" "NUSW-NB15_features.csv" "https://huggingface.co/datasets/Mouwiya/UNSW-NB15/resolve/main/NUSW-NB15_features.csv"
Get-DatasetFile "02_UNSW-NB15" "UNSW-NB15.zip" "https://huggingface.co/datasets/Mireu-Lab/UNSW-NB15/resolve/main/Archives/UNSW-NB15.zip"
Get-DatasetFile "02_UNSW-NB15" "NF-UNSW-NB15.zip" "https://huggingface.co/datasets/Mireu-Lab/UNSW-NB15/resolve/main/Archives/NF-UNSW-NB15.zip"
Get-DatasetFile "02_UNSW-NB15" "train.csv" "https://huggingface.co/datasets/Mireu-Lab/UNSW-NB15/resolve/main/train.csv"
Get-DatasetFile "02_UNSW-NB15" "test.csv" "https://huggingface.co/datasets/Mireu-Lab/UNSW-NB15/resolve/main/test.csv"

# 6. ToN-IoT network CSV (28.5 MB)
Get-DatasetFile "06_ToN-IoT" "train_test_network.csv" "https://huggingface.co/datasets/codymlewis/TON_IoT_network/resolve/main/train_test_network.csv"

# 18-21. Fast global attack-pattern datasets (<50 MB each)
Get-DatasetFile "18_NSL-KDD" "train.csv" "https://huggingface.co/datasets/Mireu-Lab/NSL-KDD/resolve/main/train.csv"
Get-DatasetFile "18_NSL-KDD" "test.csv" "https://huggingface.co/datasets/Mireu-Lab/NSL-KDD/resolve/main/test.csv"
Get-DatasetFile "18_NSL-KDD" "KDD.zip" "https://huggingface.co/datasets/Mireu-Lab/NSL-KDD/resolve/main/Archives/KDD.zip"
Get-DatasetFile "19_CIC-DDoS2019" "train.csv" "https://huggingface.co/datasets/RonaldoMPF/CIC-DDoS2019-15C/resolve/main/train.csv"
Get-DatasetFile "19_CIC-DDoS2019" "test.csv" "https://huggingface.co/datasets/RonaldoMPF/CIC-DDoS2019-15C/resolve/main/test.csv"
Get-DatasetFile "20_Phishing-URLs" "PhishBenignDataset.csv" "https://huggingface.co/datasets/Mitake/PhishingURLsANDBenignURLs/resolve/main/PhishBenignDataset.csv"
Get-DatasetFile "21_SQL-Injection" "Modified_SQL_Dataset.csv" "https://huggingface.co/datasets/zrmarine/sql_injection/resolve/main/Modified_SQL_Dataset.csv"

# 7. CICIoT2023 (clean parquet splits, ~77 MB total)
Get-DatasetFile "07_CICIoT2023" "train.parquet" "https://huggingface.co/datasets/lacg030175/CIC-IoT-2023/resolve/main/random_3way/train-00000-of-00001.parquet"
Get-DatasetFile "07_CICIoT2023" "validation.parquet" "https://huggingface.co/datasets/lacg030175/CIC-IoT-2023/resolve/main/random_3way/validation-00000-of-00001.parquet"
Get-DatasetFile "07_CICIoT2023" "test.parquet" "https://huggingface.co/datasets/lacg030175/CIC-IoT-2023/resolve/main/random_3way/test-00000-of-00001.parquet"

# 17, 11, 12, 14, 15, 09, 10: Direct university/Zenodo/HF files
Get-DatasetFile "17_Edge-IIoTset" "ML-EdgeIIoT-dataset.csv" "https://huggingface.co/datasets/Sunayanajagadesh/ML_EdgeIIoT_dataset/resolve/main/ML-EdgeIIoT-dataset.csv"
Get-DatasetFile "11_HIKARI-2021" "ALLFLOWMETER_HIKARI2021.csv.zip" "https://zenodo.org/api/records/6463389/files/ALLFLOWMETER_HIKARI2021.csv.zip/content"
Get-DatasetFile "11_HIKARI-2021" "ALLFLOWMETER_HIKARI2022.csv" "https://zenodo.org/api/records/6463389/files/ALLFLOWMETER_HIKARI2022.csv/content"
Get-DatasetFile "12_WUSTL-IIoT-2021" "wustl_iiot_2021.zip" "https://www.cse.wustl.edu/~jain/iiot2/ftp/wustl_iiot_2021.zip"
Get-DatasetFile "14_DoHBrw_and_Tunnel" "CIRA-CIC-DoHBrw-2020-and-DoH-Tunnel-Traffic-HKD.zip" "https://eprints.lib.hokudai.ac.jp/repo/huscap/all/88092/CIRA-CIC-DoHBrw-2020-and-DoH-Tunnel-Traffic-HKD.zip"
Get-DatasetFile "15_DoH-Tunnel-HKD" "DoH-Tunnel-Traffic-HKD.zip" "https://eprints.lib.hokudai.ac.jp/repo/huscap/all/88092/DoH-Tunnel-Traffic-HKD.zip"
Get-DatasetFile "09_CIDDS-001" "CIDDS-001.zip" "https://www.hs-coburg.de/wp-content/uploads/2024/11/CIDDS-001.zip"
Get-DatasetFile "10_CIDDS-002" "CIDDS-002.zip" "https://www.hs-coburg.de/wp-content/uploads/2024/11/CIDDS-002.zip"

# Larger tabular datasets (~220 MB to 2.5 GB)
Get-DatasetFile "02_UNSW-NB15" "full_train-00000-of-00002.parquet" "https://huggingface.co/datasets/Mouwiya/UNSW-NB15/resolve/main/data/train-00000-of-00002.parquet"
Get-DatasetFile "02_UNSW-NB15" "full_train-00001-of-00002.parquet" "https://huggingface.co/datasets/Mouwiya/UNSW-NB15/resolve/main/data/train-00001-of-00002.parquet"
Get-DatasetFile "22_SIMARGL2021" "dataset-part1.csv.zip" "https://huggingface.co/datasets/shivamjaisingh/SIMARGL2021-Intrusion-Detection-Systems/resolve/main/dataset-part1.csv.zip"
Get-DatasetFile "22_SIMARGL2021" "dataset-part2.csv.zip" "https://huggingface.co/datasets/shivamjaisingh/SIMARGL2021-Intrusion-Detection-Systems/resolve/main/dataset-part2.csv.zip"
Get-DatasetFile "22_SIMARGL2021" "dataset-part3.csv.zip" "https://huggingface.co/datasets/shivamjaisingh/SIMARGL2021-Intrusion-Detection-Systems/resolve/main/dataset-part3.csv.zip"
Get-DatasetFile "08_BoT-IoT" "bot_final.csv" "https://huggingface.co/datasets/GoelPriyanka22/BoT_IoT_5percent_merged/resolve/main/bot_final.csv"
Get-DatasetFile "06_ToN-IoT" "NF-ToN-IoT-v2-train.csv" "https://huggingface.co/datasets/Nora9029/NF-ToN-IoT-v2/resolve/main/NF-ToN-IoT-v2-train.csv"
Get-DatasetFile "06_ToN-IoT" "NF-ToN-IoT-v2-test.csv" "https://huggingface.co/datasets/Nora9029/NF-ToN-IoT-v2/resolve/main/NF-ToN-IoT-v2-test.csv"

Write-Output "ALL_FETCH_SCRIPT_FINISHED"
