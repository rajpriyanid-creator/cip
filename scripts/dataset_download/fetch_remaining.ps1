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

# Remaining small/medium university + Zenodo datasets
Get-DatasetFile "11_HIKARI-2021" "ALLFLOWMETER_HIKARI2021.csv.zip" "https://zenodo.org/api/records/6463389/files/ALLFLOWMETER_HIKARI2021.csv.zip/content"
Get-DatasetFile "11_HIKARI-2021" "ALLFLOWMETER_HIKARI2022.csv" "https://zenodo.org/api/records/6463389/files/ALLFLOWMETER_HIKARI2022.csv/content"
Get-DatasetFile "12_WUSTL-IIoT-2021" "wustl_iiot_2021.zip" "https://www.cse.wustl.edu/~jain/iiot2/ftp/wustl_iiot_2021.zip"
Get-DatasetFile "14_DoHBrw_and_Tunnel" "CIRA-CIC-DoHBrw-2020-and-DoH-Tunnel-Traffic-HKD.zip" "https://eprints.lib.hokudai.ac.jp/repo/huscap/all/88092/CIRA-CIC-DoHBrw-2020-and-DoH-Tunnel-Traffic-HKD.zip"
Get-DatasetFile "15_DoH-Tunnel-HKD" "DoH-Tunnel-Traffic-HKD.zip" "https://eprints.lib.hokudai.ac.jp/repo/huscap/all/88092/DoH-Tunnel-Traffic-HKD.zip"
Get-DatasetFile "09_CIDDS-001" "CIDDS-001.zip" "https://www.hs-coburg.de/wp-content/uploads/2024/11/CIDDS-001.zip"
Get-DatasetFile "10_CIDDS-002" "CIDDS-002.zip" "https://www.hs-coburg.de/wp-content/uploads/2024/11/CIDDS-002.zip"

# Remaining ToN-IoT telemetry_os (from Thermostat onwards)
$tonOsRem = @(
    "Train_Test_IoT_Thermostat.csv", "Train_Test_IoT_Weather.csv",
    "Train_Test_Linux_process.csv", "Train_Test_Windows_10.csv",
    "Train_Test_Windows_7.csv", "Train_test_linux_disk.csv", "Train_test_linux_memory.csv"
)
foreach ($f in $tonOsRem) {
    Get-DatasetFile "06_ToN-IoT\telemetry_os" $f "https://huggingface.co/datasets/SilverDragon9/UNSW_TON-IoT_Train_Test_OS_Datasets/resolve/main/$f"
}

# Federated OCPP 1.6 Multi-Org Intrusion Detection (~5 MB)
foreach ($layer in @("Balanced_OCPP16_APP_Layer", "Balanced_OCPP16_TCP-IP_Layer")) {
    foreach ($client in @("Client_1", "Client_2", "Client_3", "Combined")) {
        foreach ($split in @("Train.csv", "Test.csv")) {
            Get-DatasetFile "23_Federated-OCPP1.6-IDS\$layer\$client" $split "https://huggingface.co/datasets/init5iv3/Federated-OCPP1.6-Intrusion-Detection/resolve/main/$layer/$client/$split"
        }
    }
}

# Larger remaining tabular datasets
Get-DatasetFile "02_UNSW-NB15" "full_train-00000-of-00002.parquet" "https://huggingface.co/datasets/Mouwiya/UNSW-NB15/resolve/main/data/train-00000-of-00002.parquet"
Get-DatasetFile "02_UNSW-NB15" "full_train-00001-of-00002.parquet" "https://huggingface.co/datasets/Mouwiya/UNSW-NB15/resolve/main/data/train-00001-of-00002.parquet"
Get-DatasetFile "22_SIMARGL2021" "dataset-part1.csv.zip" "https://huggingface.co/datasets/shivamjaisingh/SIMARGL2021-Intrusion-Detection-Systems/resolve/main/dataset-part1.csv.zip"
Get-DatasetFile "22_SIMARGL2021" "dataset-part2.csv.zip" "https://huggingface.co/datasets/shivamjaisingh/SIMARGL2021-Intrusion-Detection-Systems/resolve/main/dataset-part2.csv.zip"
Get-DatasetFile "22_SIMARGL2021" "dataset-part3.csv.zip" "https://huggingface.co/datasets/shivamjaisingh/SIMARGL2021-Intrusion-Detection-Systems/resolve/main/dataset-part3.csv.zip"
Get-DatasetFile "08_BoT-IoT" "bot_final.csv" "https://huggingface.co/datasets/GoelPriyanka22/BoT_IoT_5percent_merged/resolve/main/bot_final.csv"
Get-DatasetFile "06_ToN-IoT" "NF-ToN-IoT-v2-train.csv" "https://huggingface.co/datasets/Nora9029/NF-ToN-IoT-v2/resolve/main/NF-ToN-IoT-v2-train.csv"
Get-DatasetFile "06_ToN-IoT" "NF-ToN-IoT-v2-test.csv" "https://huggingface.co/datasets/Nora9029/NF-ToN-IoT-v2/resolve/main/NF-ToN-IoT-v2-test.csv"

Write-Output "REMAINING_FETCH_COMPLETE"
