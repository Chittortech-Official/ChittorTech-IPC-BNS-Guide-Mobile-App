$ErrorActionPreference = "Stop"
$chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

function Render-Html {
    param([string]$HtmlName, [string]$OutPath, [int]$Width, [int]$Height)
    $htmlUri = ([System.Uri](Join-Path $PSScriptRoot $HtmlName)).AbsoluteUri
    & $chrome --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 "--window-size=$Width,$Height" "--screenshot=$OutPath" $htmlUri | Out-Null
}

Render-Html "feature_graphic.html" (Join-Path $root "feature_graphic\play_store_feature_graphic_1024x500.png") 1024 500

$shots = @(
    "01_app_introduction",
    "02_legal_search",
    "03_ipc_bns_converter",
    "04_legal_changes",
    "05_quick_book",
    "06_situation_finder",
    "07_offline_reference",
    "08_hindi_english"
)

foreach ($s in $shots) {
    Render-Html "$s.html" (Join-Path $root "phone_screenshots\$s.png") 1080 1920
}

Render-Html "contact_sheet.html" (Join-Path $root "reports\play_store_contact_sheet.png") 2200 1750

Write-Output "RENDER_COMPLETE"

