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

# 13. IoT-23 (preprocessed all-columns parquet, 261.5 MB)
Get-DatasetFile "13_IoT-23" "train-00000-of-00003.parquet" "https://huggingface.co/datasets/19kmunz/iot-23-preprocessed-allcolumns/resolve/main/data/train-00000-of-00003-47134d3a10206e3c.parquet"
Get-DatasetFile "13_IoT-23" "train-00001-of-00003.parquet" "https://huggingface.co/datasets/19kmunz/iot-23-preprocessed-allcolumns/resolve/main/data/train-00001-of-00003-7fb0937ba34dd762.parquet"
Get-DatasetFile "13_IoT-23" "train-00002-of-00003.parquet" "https://huggingface.co/datasets/19kmunz/iot-23-preprocessed-allcolumns/resolve/main/data/train-00002-of-00003-78be3fca5c692525.parquet"

# 6b. ToN-IoT IoT Telemetry + Linux/Windows OS CSVs (~57 MB)
$tonOs = @(
    "Train_Test_IoT_Fridge.csv", "Train_Test_IoT_GPS_Tracker.csv", "Train_Test_IoT_Garage_Door.csv",
    "Train_Test_IoT_Modbus.csv", "Train_Test_IoT_Motion_Light.csv", "Train_Test_IoT_Thermostat.csv",
    "Train_Test_IoT_Weather.csv", "Train_Test_Linux_process.csv", "Train_Test_Windows_10.csv",
    "Train_Test_Windows_7.csv", "Train_test_linux_disk.csv", "Train_test_linux_memory.csv"
)
foreach ($f in $tonOs) {
    Get-DatasetFile "06_ToN-IoT\telemetry_os" $f "https://huggingface.co/datasets/SilverDragon9/UNSW_TON-IoT_Train_Test_OS_Datasets/resolve/main/$f"
}

# 23. Federated OCPP 1.6 Multi-Org Intrusion Detection (Client 1-3 + Combined, ~5 MB)
foreach ($layer in @("Balanced_OCPP16_APP_Layer", "Balanced_OCPP16_TCP-IP_Layer")) {
    foreach ($client in @("Client_1", "Client_2", "Client_3", "Combined")) {
        foreach ($split in @("Train.csv", "Test.csv")) {
            Get-DatasetFile "23_Federated-OCPP1.6-IDS\$layer\$client" $split "https://huggingface.co/datasets/init5iv3/Federated-OCPP1.6-Intrusion-Detection/resolve/main/$layer/$client/$split"
        }
    }
}

Write-Output "EXTRA_FETCH_COMPLETE"
