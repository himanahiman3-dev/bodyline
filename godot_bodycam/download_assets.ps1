$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$CharacterDir = Join-Path $Root "assets\characters"
$WeaponDir = Join-Path $Root "assets\weapons"
$TextureDir = Join-Path $Root "assets\textures"
$TempDir = Join-Path $env:TEMP "BODYCAM_2K_ASSETS"

New-Item -ItemType Directory -Force -Path $CharacterDir,$WeaponDir,$TextureDir,$TempDir | Out-Null

function Download-Asset([string]$Url, [string]$Destination, [int64]$MinimumBytes) {
    if ((Test-Path $Destination) -and (Get-Item $Destination).Length -ge $MinimumBytes) {
        Write-Host "[OK] $([IO.Path]::GetFileName($Destination)) уже скачан"
        return
    }
    Remove-Item $Destination -Force -ErrorAction SilentlyContinue
    Write-Host "[DOWNLOAD] $Url"
    try {
        Invoke-WebRequest -Uri $Url -OutFile $Destination -UseBasicParsing -TimeoutSec 180 -Headers @{ "User-Agent" = "Mozilla/5.0 BODYCAM-Asset-Installer" }
    } catch {
        if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
            & curl.exe -fL --retry 3 --connect-timeout 30 --max-time 300 -A "Mozilla/5.0 BODYCAM-Asset-Installer" -o $Destination $Url
            if ($LASTEXITCODE -ne 0) { throw "Не удалось скачать $Url" }
        } else {
            throw
        }
    }
    if (-not (Test-Path $Destination) -or (Get-Item $Destination).Length -lt $MinimumBytes) {
        throw "Файл скачан не полностью: $Destination"
    }
}

# Character: 1.5 MB rigged soldier with Idle/Walk/Run animations (CC BY 4.0).
Download-Asset "https://vinish-models.pages.dev/soldiers/infantry-soldier.glb" (Join-Path $CharacterDir "infantry_soldier.glb") 100000

# CC0 weapon models.
$Models = @(
    @{ Url = "https://cdn.3dassets.dev/assets/33323/v1/model.glb"; File = "ak47.glb" },
    @{ Url = "https://tevy.dev/models/assault-rifle/v1/lod0.glb"; File = "m4.glb" },
    @{ Url = "https://cdn.3dassets.dev/assets/33311/v1/model.glb"; File = "shotgun.glb" },
    @{ Url = "https://tevy.dev/models/service-pistol/v1/lod0.glb"; File = "pistol.glb" }
)
foreach ($Model in $Models) {
    Download-Asset $Model.Url (Join-Path $WeaponDir $Model.File) 50000
}

# 2K JPG PBR: base color, OpenGL normal and roughness maps.
$TexturePacks = @(
    "Asphalt010",
    "Concrete046",
    "Bricks002",
    "Wood002",
    "CorrugatedSteel006B"
)
foreach ($Name in $TexturePacks) {
    $Folder = Join-Path $TextureDir $Name
    $ColorOut = Join-Path $Folder ($Name + "_2K-JPG_Color.jpg")
    $NormalOut = Join-Path $Folder ($Name + "_2K-JPG_NormalGL.jpg")
    $RoughOut = Join-Path $Folder ($Name + "_2K-JPG_Roughness.jpg")
    if ((Test-Path $ColorOut) -and (Test-Path $NormalOut) -and (Test-Path $RoughOut)) {
        Write-Host "[OK] $Name 2K PBR уже установлен"
        continue
    }

    $Zip = Join-Path $TempDir ($Name + "_2K-JPG.zip")
    $Stage = Join-Path $TempDir $Name
    Remove-Item $Stage -Recurse -Force -ErrorAction SilentlyContinue
    Download-Asset ("https://ambientcg.com/get?file=" + $Name + "_2K-JPG.zip") $Zip 1000000
    Expand-Archive -LiteralPath $Zip -DestinationPath $Stage -Force
    New-Item -ItemType Directory -Force -Path $Folder | Out-Null

    $ColorFile = Get-ChildItem $Stage -Recurse -File | Where-Object { $_.Name -match "_Color\.jpg$" } | Select-Object -First 1
    $NormalFile = Get-ChildItem $Stage -Recurse -File | Where-Object { $_.Name -match "_NormalGL\.jpg$" } | Select-Object -First 1
    $RoughFile = Get-ChildItem $Stage -Recurse -File | Where-Object { $_.Name -match "_Roughness\.jpg$" } | Select-Object -First 1
    if (-not $ColorFile -or -not $NormalFile -or -not $RoughFile) {
        throw "В архиве $Name не найдены Color / NormalGL / Roughness JPG карты"
    }
    Copy-Item $ColorFile.FullName $ColorOut -Force
    Copy-Item $NormalFile.FullName $NormalOut -Force
    Copy-Item $RoughFile.FullName $RoughOut -Force
    Remove-Item $Stage -Recurse -Force
    Remove-Item $Zip -Force
    Write-Host "[OK] $Name — 2048x2048 PBR установлен"
}

Remove-Item $TempDir -Recurse -Force -ErrorAction SilentlyContinue
Write-Host ""
Write-Host "Все модели и 2K-текстуры установлены в godot_bodycam\assets."
