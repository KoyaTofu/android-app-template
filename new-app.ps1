# テンプレートから新しいアプリのプロジェクトを作る ( 使い方は TEMPLATE.md )
# 使い方: powershell -ExecutionPolicy Bypass -File new-app.ps1 -AppName MyApp -PackageName com.example.myapp [-Destination <作る場所>]
#
# - AppName：英字で始まる英数字 ( 例：MemoApp )。プロジェクト名・テーマ名・アプリ名の仮の値になる
# - PackageName：英小文字のパッケージ名 ( 例：com.example.memoapp )
# - Destination：省略すると、このテンプレートと同じ階層に AppName のフォルダーを作る
# - new-app.ps1 と TEMPLATE.md と .git ( テンプレート自身の履歴 ) はコピーしない
param(
    [Parameter(Mandatory = $true)][string]$AppName,
    [Parameter(Mandatory = $true)][string]$PackageName,
    [string]$Destination
)
$ErrorActionPreference = "Stop"

if ($AppName -cnotmatch '^[A-Z][A-Za-z0-9]*$') { throw "AppName は英大文字で始まる英数字にしてください：$AppName" }
if ($PackageName -cnotmatch '^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$') { throw "PackageName は英小文字のパッケージ名 ( 例：com.example.myapp ) にしてください：$PackageName" }

$template = $PSScriptRoot
if (-not $Destination) { $Destination = Join-Path (Split-Path $template -Parent) $AppName }
if (Test-Path $Destination) { throw "作る場所がすでにあります。別の場所を指定してください：$Destination" }

$excluded = @("new-app.ps1", "TEMPLATE.md", ".git")
$binaryExt = @(".jar", ".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico")
$utf8 = New-Object System.Text.UTF8Encoding($false)
$utf8Bom = New-Object System.Text.UTF8Encoding($true)

# 1. コピーする ( テンプレートの直下の除外ファイルを除く )
New-Item -ItemType Directory -Path $Destination | Out-Null
Get-ChildItem -LiteralPath $template -Force | Where-Object { $excluded -notcontains $_.Name } | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination $Destination -Recurse -Force
}

# 2. パッケージのフォルダーを置き換える ( {{PACKAGE_PATH}} → com\example\myapp )
$packagePath = $PackageName -replace '\.', '\'
Get-ChildItem -LiteralPath $Destination -Recurse -Directory -Force |
    Where-Object { $_.Name -eq '{{PACKAGE_PATH}}' } |
    Sort-Object { $_.FullName.Length } -Descending |
    ForEach-Object {
        $target = Join-Path $_.Parent.FullName $packagePath
        New-Item -ItemType Directory -Path (Split-Path $target -Parent) -Force | Out-Null
        Move-Item -LiteralPath $_.FullName -Destination $target
    }

# 3. ファイルの中の目印を置き換える ( BOM の有無と改行はそのまま残す )
Get-ChildItem -LiteralPath $Destination -Recurse -File -Force | Where-Object { $binaryExt -notcontains $_.Extension.ToLower() } | ForEach-Object {
    $bytes = [System.IO.File]::ReadAllBytes($_.FullName)
    $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    $text = [System.IO.File]::ReadAllText($_.FullName, $utf8)
    $new = $text.Replace('{{APP_NAME}}', $AppName).Replace('{{PACKAGE_NAME}}', $PackageName)
    if ($new -cne $text) {
        $encoding = if ($hasBom) { $utf8Bom } else { $utf8 }
        [System.IO.File]::WriteAllText($_.FullName, $new, $encoding)
    }
}

# 4. 置き換え忘れがないか確かめる
$left = Get-ChildItem -LiteralPath $Destination -Recurse -File -Force | Where-Object { $binaryExt -notcontains $_.Extension.ToLower() } |
    Select-String -Pattern '\{\{[A-Z_]+\}\}' -List
if ($left) {
    $left | ForEach-Object { Write-Warning "置き換えていない目印があります：$($_.Path):$($_.LineNumber)" }
    exit 1
}

Write-Host "作りました：$Destination"
Write-Host "次は TEMPLATE.md の「作った後にすること」を行ってください"
