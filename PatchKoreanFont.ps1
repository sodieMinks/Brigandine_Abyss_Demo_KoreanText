$ErrorActionPreference = "Stop"
try {
  $utf8 = New-Object System.Text.UTF8Encoding $false
  [Console]::OutputEncoding = $utf8
  [Console]::InputEncoding = $utf8
  $OutputEncoding = $utf8
  $null = & chcp.com 65001
} catch {}

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $here

Write-Host "============================================================"
Write-Host "Brigandine Abyss Korean font patch"
Write-Host "브리간딘 어비스 한글 폰트 패치"
Write-Host "============================================================"
Write-Host ""
Write-Host "How to use / 사용법"
Write-Host " 1. Put this whole folder inside the Steam game directory:"
Write-Host "    steamapps\common\HPN_NPJ"
Write-Host "    이 폴더 전체를 Steam 게임 설치 폴더 안에 넣으세요."
Write-Host " 2. Double-click PatchKoreanFont.bat"
Write-Host "    PatchKoreanFont.bat 을 더블클릭하세요."
Write-Host " 3. In Options, set language to Korean."
Write-Host "    게임 옵션에서 언어를 한국어로 설정하세요."
Write-Host ""
Write-Host "The folder name does not matter."
Write-Host "폴더 이름은 상관없습니다."
Write-Host ""

$pakName = "BrigandineAbyss-Windows.pak"
$relPak = Join-Path "BrigandineAbyss\Content\Paks" $pakName
$uiNames = @("z0KoreanUI_P.pak", "z0KoreanUI_P.ucas", "z0KoreanUI_P.utoc")
$stockSize = 41646580
$patchedSize = 72373400

function Find-ExistingFile {
  param([string[]]$Paths)
  foreach ($p in $Paths) {
    if ($p -and (Test-Path -LiteralPath $p -PathType Leaf)) {
      return (Resolve-Path -LiteralPath $p).Path
    }
  }
  return $null
}

function Find-Pak {
  $roots = [System.Collections.Generic.List[string]]::new()
  foreach ($r in @($here, (Split-Path $here -Parent), (Get-Location).Path)) {
    if ($r -and -not $roots.Contains($r)) { $roots.Add($r) }
  }
  $candidates = foreach ($root in $roots) {
    Join-Path $root $relPak
    Join-Path $root "Content\Paks\$pakName"
    Join-Path $root "Paks\$pakName"
    Join-Path $root $pakName
  }
  $found = Find-ExistingFile $candidates
  if (-not $found) {
    throw @"
Could not find $pakName.
$pakName 파일을 찾을 수 없습니다.

Put this folder inside the Steam game directory:
이 폴더를 Steam 게임 설치 폴더 안에 넣으세요:
  steamapps\common\HPN_NPJ

Then double-click PatchKoreanFont.bat again.
그다음 PatchKoreanFont.bat 을 다시 더블클릭하세요.
"@
  }
  return $found
}

function Find-KoreanUiFiles {
  $searchDirs = @(
    $here,
    (Join-Path $here "ui"),
    (Join-Path $here "Paks")
  )
  foreach ($dir in $searchDirs) {
    if (-not $dir -or -not (Test-Path -LiteralPath $dir -PathType Container)) { continue }
    $hits = foreach ($n in $uiNames) { Join-Path $dir $n }
    $missing = $false
    foreach ($h in $hits) {
      if (-not (Test-Path -LiteralPath $h -PathType Leaf)) { $missing = $true; break }
    }
    if (-not $missing) { return $hits }
  }
  throw @"
z0KoreanUI_P.pak / .ucas / .utoc are missing next to this script.
이 스크립트와 같은 폴더에 z0KoreanUI_P.pak / .ucas / .utoc 파일이 없습니다.
"@
}

$pak = Find-Pak
$gamePaks = Split-Path $pak -Parent
$hpatchz = Find-ExistingFile @(
  (Join-Path $here "hpatchz.exe"),
  (Join-Path $here "windows64\hpatchz.exe")
)
$diff = Find-ExistingFile @(
  (Join-Path $here "BrigandineAbyss-Windows.pak.hdiff")
)
if (-not $hpatchz) {
  throw @"
hpatchz.exe is missing next to this script.
이 스크립트와 같은 폴더에 hpatchz.exe가 없습니다.
"@
}
if (-not $diff) {
  throw @"
BrigandineAbyss-Windows.pak.hdiff is missing next to this script.
이 스크립트와 같은 폴더에 BrigandineAbyss-Windows.pak.hdiff 파일이 없습니다.
"@
}

Write-Host "Pak:   $pak"
Write-Host "Patch: $diff"

$pakLen = (Get-Item -LiteralPath $pak).Length
if ($pakLen -eq $patchedSize) {
  Write-Host "Fonts already patched; skipping font step."
  Write-Host "폰트가 이미 패치되어 있어 폰트 단계를 건너뜁니다."
} elseif ($pakLen -ne $stockSize) {
  throw @"
This $pakName is $pakLen bytes.
이 $pakName 파일은 $pakLen 바이트입니다.
The Hangul patch only applies to the stock Steam file ($stockSize bytes).
한글 패치는 Steam 원본 파일($stockSize 바이트)에만 적용됩니다.
Use Steam 'Verify integrity of game files' so Windows.pak is restored, then run this again.
Steam에서 '게임 파일의 무결성 확인'으로 Windows.pak를 복원한 뒤 다시 실행하세요.
"@
} else {
  $backup = "$pak.stock.bak"
  if (-not (Test-Path -LiteralPath $backup)) {
    Write-Host "Backing up stock pak..."
    Write-Host "원본 pak을 백업하는 중..."
    Copy-Item -LiteralPath $pak -Destination $backup
  } else {
    Write-Host "Stock backup already exists."
    Write-Host "원본 백업이 이미 있습니다."
  }
  $outTmp = "$pak.patched.tmp"
  if (Test-Path -LiteralPath $outTmp) { Remove-Item -LiteralPath $outTmp -Force }
  Write-Host "Applying Hangul font patch (no game files unpacked)..."
  Write-Host "한글 폰트 패치를 적용하는 중 (게임 파일을 풀지 않습니다)..."
  $old = Get-Location
  try {
    Set-Location -LiteralPath (Split-Path $hpatchz -Parent)
    $output = & $hpatchz $pak $diff $outTmp 2>&1
    $code = $LASTEXITCODE
  } finally {
    Set-Location -LiteralPath $old
  }
  if ($code -ne 0) {
    throw @"
hpatchz failed with exit $code
hpatchz가 종료 코드 $code 로 실패했습니다.
$output
"@
  }
  Move-Item -LiteralPath $outTmp -Destination $pak -Force
}

Write-Host "Installing Korean UI files..."
Write-Host "한국어 UI 파일을 설치하는 중..."
foreach ($src in (Find-KoreanUiFiles)) {
  Copy-Item -LiteralPath $src -Destination (Join-Path $gamePaks (Split-Path $src -Leaf)) -Force
  Write-Host "Installed / 설치됨: $(Split-Path $src -Leaf)"
}

$info = Get-Item -LiteralPath $pak
Write-Host ""
Write-Host "Done. $($info.Name) is now $([int]($info.Length / 1MB)) MB."
Write-Host "완료. $($info.Name) 크기가 이제 $([int]($info.Length / 1MB)) MB입니다."
Write-Host "Set language to Korean once in Options."
Write-Host "게임 옵션에서 언어를 한국어로 한 번 설정하세요."
Write-Host "Steam verify restores the stock font pak; run this again after a verify."
Write-Host "Steam 무결성 확인을 하면 원본 폰트 pak이 복원됩니다. 확인 후에는 이 패치를 다시 실행하세요."
