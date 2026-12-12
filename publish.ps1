# 首次发布：建仓库 + 推送 + 打开 Pages 设置
# 用法：
#   .\publish.ps1
#   .\publish.ps1 -Token ghp_xxx          # 或用环境变量 GITHUB_TOKEN
#   .\publish.ps1 -RepoName gezi -Private:$false

param(
    [string]$RepoName = "gezi",
    [string]$Token = "",
    [string]$Owner = "xiaoyang-plus999",
    [switch]$Private
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

# ---- 找 git ----
$git = @(
    "$env:LOCALAPPDATA\GitHubDesktop\app-3.6.7\resources\app\git\cmd\git.exe",
    "$env:ProgramFiles\Git\cmd\git.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $git) { throw "没找到 git.exe" }

Set-Location $root

# ---- token ----
if (-not $Token -and $env:GITHUB_TOKEN) { $Token = $env:GITHUB_TOKEN }
$tokenFile = Join-Path $env:USERPROFILE '.dsh\..\.dsh-tmp-gh-token'
if (-not $Token) {
    $cand = 'D:\Documents\deepseek-harness\default-workspace\.tmp\gh_token.txt'
    if (Test-Path $cand) { $Token = (Get-Content $cand -Raw).Trim() }
}

# ---- 本地仓库 ----
if (-not (Test-Path (Join-Path $root '.git'))) {
    & $git init -b main | Out-Null
    & $git add -A
    & $git -c user.name=$Owner -c user.email="$Owner@users.noreply.github.com" commit -m "init: gezi static site" | Out-Null
    "本地仓库已初始化并提交"
}

$remote = & $git remote
if ($remote -notcontains 'origin') {
    & $git remote add origin "https://github.com/$Owner/$RepoName.git"
}

# ---- 有 token：自动建仓库 + 推送 ----
if ($Token) {
    $headers = @{ Authorization = "token $Token"; 'User-Agent' = 'gezi-publish'; Accept = 'application/vnd.github+json' }
    $exists = $true
    try {
        Invoke-WebRequest "https://api.github.com/repos/$Owner/$RepoName" -Headers $headers -UseBasicParsing -TimeoutSec 20 | Out-Null
    } catch { $exists = $false }

    if (-not $exists) {
        $body = @{ name = $RepoName; private = [bool]$Private; auto_init = $false } | ConvertTo-Json
        Invoke-WebRequest "https://api.github.com/user/repos" -Method Post -Headers $headers -Body ([Text.Encoding]::UTF8.GetBytes($body)) -UseBasicParsing -TimeoutSec 30 | Out-Null
        "已创建仓库 $Owner/$RepoName"
    } else {
        "仓库已存在 $Owner/$RepoName"
    }

    $url = "https://x-access-token:$Token@github.com/$Owner/$RepoName.git"
    & $git push -u $url main 2>&1 | ForEach-Object { $_ }
    "推送完成"
} else {
    "没有 token，走 Credential Manager（浏览器会弹一次授权）"
    & $git push -u origin main 2>&1 | ForEach-Object { $_ }
}

"---- 下一步 ----"
"1) 打开 https://github.com/$Owner/$RepoName/settings/pages"
"2) Source 选 GitHub Actions"
"3) 站点地址： https://$Owner.github.io/$RepoName/"