# 从上游 release 同步元数据，生成本站 docs/versions.json
# 用法：
#   .\tools\sync.ps1                 # 只读上游 API，重写 docs/versions.json
#   .\tools\sync.ps1 -Download       # 顺带把资产拉到 _assets 并校验 SHA-256
#   .\tools\sync.ps1 -Tag v1.2.36    # 指定版本（默认取上游 latest）
param(
  [string]$Owner    = 'IvanXxxxyyuffff',
  [string]$Repo     = 'hongguo-player',
  [string]$Upstream = 'yangbin1322/hongguo-player',
  [string]$Tag,
  [string]$Token,
  [string]$TokenFile = "$env:USERPROFILE\.dsh\secrets\github.token",
  [switch]$Download
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $Token) { $Token = (Get-Content $TokenFile -Raw).Trim() }
$h = @{ Authorization = "token $Token"; 'User-Agent' = 'sync'; Accept = 'application/vnd.github+json' }

$uri = if ($Tag) { "https://api.github.com/repos/$Upstream/releases/tags/$Tag" }
       else      { "https://api.github.com/repos/$Upstream/releases/latest" }
$rel = Invoke-RestMethod -Uri $uri -Headers $h
$tagName = $rel.tag_name
if (-not $rel.assets -or $rel.assets.Count -eq 0) { throw "上游 $tagName 没有资产" }

function Get-Platform($name) {
  if ($name -match 'windows') { return 'windows' }
  if ($name -match 'macos|darwin') { return 'macos' }
  return 'other'
}
function Get-Kind($name) {
  if ($name -match '\.exe$') { return 'exe' }
  if ($name -match '\.zip$') { return 'zip' }
  if ($name -match '\.dmg$') { return 'dmg' }
  return 'file'
}

$assetsDir = Join-Path $root '_assets'
$rows = @()
foreach ($a in $rel.assets) {
  $sha = ($a.digest -replace '^sha256:', '')
  if ($Download) {
    if (-not (Test-Path $assetsDir)) { New-Item -ItemType Directory -Path $assetsDir | Out-Null }
    $dst = Join-Path $assetsDir $a.name
    $need = $true
    if (Test-Path $dst) {
      $cur = (Get-FileHash $dst -Algorithm SHA256).Hash
      if ($cur -ieq $sha -and (Get-Item $dst).Length -eq $a.size) { $need = $false }
    }
    if ($need) {
      Write-Host "下载 $($a.name) ($([math]::Round($a.size/1MB,2)) MB) ..."
      & curl.exe --ssl-no-revoke -sSL --retry 3 --max-time 600 -o $dst $a.browser_download_url
      $got = (Get-FileHash $dst -Algorithm SHA256).Hash
      if ($got -ine $sha) { throw "校验失败 $($a.name): $got != $sha" }
      Write-Host "  OK sha256=$($got.Substring(0,16))..."
    } else { Write-Host "已存在且校验通过 $($a.name)" }
    if ($sha -eq '') { $sha = (Get-FileHash $dst -Algorithm SHA256).Hash }
  }
  $rows += [ordered]@{
    name     = $a.name
    size     = $a.size
    sha256   = $sha.ToUpper()
    platform = Get-Platform $a.name
    kind     = Get-Kind $a.name
    url      = "https://github.com/$Owner/$Repo/releases/download/$tagName/$($a.name)"
    upstream = $a.browser_download_url
  }
}

$doc = [ordered]@{
  tag          = $tagName
  name         = $rel.name
  published_at = $rel.published_at
  upstream     = "https://github.com/$Upstream"
  page         = "https://$($Owner.ToLower()).github.io/$Repo/"
  assets       = $rows
}
$json = $doc | ConvertTo-Json -Depth 6
$outPath = Join-Path $root 'docs\versions.json'
[IO.File]::WriteAllText($outPath, $json, [Text.UTF8Encoding]::new($false))
Write-Host "已写入 $outPath  ($tagName, $($rows.Count) 个资产)"
