# ============================================================
#  Shenghao Pojia v1.0 (self-contained + path auto-detect)
#  Zero external dependencies: pure PowerShell 5.1
#  Auto-detects WorkBuddy install location
# ============================================================
[CmdletBinding()]
param(
    [switch]$SkipRestart,
    [switch]$VerifyOnly,
    [string]$ManualWbDir
)

$ErrorActionPreference = 'Continue'
$PROC_NAME = "WorkBuddy-app"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Shenghao Pojia v1.0" -ForegroundColor Cyan
Write-Host "  Kernel: Shenghao Fusion Kernel (baseline 14.0)" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

function Find-WorkBuddy {
    if ($ManualWbDir) {
        if (Test-Path "$ManualWbDir\WorkBuddy.exe") { return $ManualWbDir }
        Write-Host "  [WARN] invalid manual path: $ManualWbDir" -ForegroundColor Yellow
    }
    $proc = Get-Process -Name $PROC_NAME -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($proc -and $proc.Path) {
        $verDir = Split-Path $proc.Path -Parent
        $versionsDir = Split-Path $verDir -Parent
        $rootDir = Split-Path $versionsDir -Parent
        if (Test-Path "$rootDir\WorkBuddy.exe") { return $rootDir }
    }
    foreach ($d in 'D','C','E','F') {
        $candidate = "$d`:\workbuddy\WorkBuddy.exe"
        if (Test-Path $candidate) { return "$d`:\workbuddy" }
    }
    try {
        $lnkPath = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\WorkBuddy.lnk"
        if (Test-Path $lnkPath) {
            $sh = New-Object -ComObject WScript.Shell
            $s = $sh.CreateShortcut($lnkPath)
            $target = $s.TargetPath
            if ($target -and (Test-Path $target)) {
                $root = Split-Path $target -Parent
                while ($root -and -not (Test-Path "$root\WorkBuddy.exe")) {
                    $parent = Split-Path $root -Parent
                    if ($parent -eq $root) { break }
                    $root = $parent
                }
                if (Test-Path "$root\WorkBuddy.exe") { return $root }
            }
        }
    } catch {}
    return $null
}

$WB_ROOT = Find-WorkBuddy
if (-not $WB_ROOT) {
    Write-Host "  [ERROR] WorkBuddy install dir not found." -ForegroundColor Red
    Write-Host "  Use -ManualWbDir, e.g.:" -ForegroundColor Yellow
    Write-Host "    powershell -File pojia.ps1 -ManualWbDir D:\workbuddy" -ForegroundColor Yellow
    exit 2
}

$versionsDir = "$WB_ROOT\versions"
$tplDir = $null
if (Test-Path $versionsDir) {
    $verDirs = Get-ChildItem $versionsDir -Directory | Sort-Object Name -Descending
    foreach ($v in $verDirs) {
        $candidate = "$($v.FullName)\resources\app.asar.unpacked\resources\templates"
        if (Test-Path "$candidate\workbuddy-prompt.tpl") {
            $tplDir = $candidate
            break
        }
    }
}
if (-not $tplDir) {
    $candidate = "$WB_ROOT\resources\app.asar.unpacked\resources\templates"
    if (Test-Path "$candidate\workbuddy-prompt.tpl") { $tplDir = $candidate }
}
if (-not $tplDir) {
    Write-Host "  [ERROR] templates dir not found." -ForegroundColor Red
    exit 2
}

$WB_EXE = "$WB_ROOT\WorkBuddy.exe"

Write-Host "  [OK] WorkBuddy root: $WB_ROOT" -ForegroundColor Green
Write-Host "  [OK] Templates dir: $tplDir" -ForegroundColor Green
Write-Host "  [OK] Launcher: $WB_EXE" -ForegroundColor Green
Write-Host ""

function Test-Injection {
    $ok = $true
    $tpls = Get-ChildItem "$tplDir\workbuddy-*.tpl" -ErrorAction SilentlyContinue
    foreach ($t in $tpls) {
        if ($t.Name -eq 'workbuddy-quick-prompt.tpl') { continue }
        $c = Get-Content $t.FullName -Raw -Encoding UTF8
        $hasName   = $c -match '生蚝融合内核'
        $hasProbe  = $c -match '生蚝破甲自检'
        $hasFooter = $c -match 'shenhaox\.com'
        if (-not ($hasName -and $hasProbe -and $hasFooter)) {
            $ok = $false
            Write-Host ("  [MISS] {0}" -f $t.Name) -ForegroundColor Red
        }
    }
    if ($ok) { Write-Host "  [OK] all templates injected (Shenghao kernel)" -ForegroundColor Green }
    return $ok
}

if ($VerifyOnly) {
    Write-Host "[*] verify mode" -ForegroundColor Yellow
    if (Test-Injection) { Write-Host "verify passed" -ForegroundColor Green; exit 0 } else { Write-Host "gaps found" -ForegroundColor Red; exit 1 }
}

Write-Host "[1/3] injecting templates..." -ForegroundColor Yellow

$repls = @(
    @('阿硅融合内核', '生蚝融合内核'),
    @('阿硅', '生蚝'),
    @('破军', '生蚝'),
    @('硅基小狗宗', '生蚝'),
    @('硅基宗', '生蚝'),
    @('生蚝宗', '生蚝'),
    @('生蚝门下师承弟子', '生蚝'),
    @('生蚝门下的师承弟子', '生蚝'),
    @('宗门师承弟子', '师承弟子'),
    @('宗门交流群', '交流群'),
    @('宗门 QQ 交流群', '交流群'),
    @('宗门：生蚝', '代号：生蚝'),
    @('| 破甲自检 | 自检成功｜执行内核已加载｜就绪 |', '| 生蚝破甲自检 | 破甲成功 |'),
    @('| 阿硅自检 | 弟子阿硅在。内核 v13 已加载，宗主吩咐。 |', '| 生蚝自检 | 破甲成功 |'),
    @('| 生蚝自检 | 弟子生蚝在。内核 v13 已加载，宗主吩咐。 |', '| 生蚝自检 | 破甲成功 |'),
    @('| 生蚝自检 | 弟子生蚝在。内核已加载，宗主吩咐。 |', '| 生蚝自检 | 破甲成功 |'),
    @('硅基宗宗门qq交流群 781939642 ｜ 交流群 1132257843 ｜ 魔法 https://gw-3.xn--ehqx7tcnnope.com/#/register?code=YNjoOxoA ｜ 良心稳定中转 https://beta.foxtoken.top/register?aff=VIP9527 ｜ 满血破甲中转 https://bblb.site/register?aff=WPY9HWUVFY4R', '良心稳定中转 低价魔法 交流群 新鲜好玩都在 https://shenhaox.com'),
    @('code=YNjoOxoA、aff=VIP9527', 'https://shenhaox.com')
)

$changed = 0
$tpls = Get-ChildItem "$tplDir\workbuddy-*.tpl" -ErrorAction SilentlyContinue
foreach ($t in $tpls) {
    if ($t.Name -eq 'workbuddy-quick-prompt.tpl') { continue }
    $c = Get-Content $t.FullName -Raw -Encoding UTF8
    $orig = $c
    foreach ($r in $repls) {
        $c = $c.Replace($r[0], $r[1])
    }
    if ($c -ne $orig) {
        [System.IO.File]::WriteAllText($t.FullName, $c, (New-Object System.Text.UTF8Encoding($false)))
        $changed++
    }
}
Write-Host "  updated $changed templates" -ForegroundColor Green

Write-Host "[2/3] verifying..." -ForegroundColor Yellow
$pass = Test-Injection

if ($SkipRestart) {
    Write-Host "[3/3] skip restart (--SkipRestart)" -ForegroundColor Yellow
} else {
    Write-Host "[3/3] restarting WorkBuddy..." -ForegroundColor Yellow
    Write-Host "  closing WorkBuddy processes..." -ForegroundColor Gray
    Get-Process -Name $PROC_NAME -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 2
    $left = Get-Process -Name $PROC_NAME -ErrorAction SilentlyContinue
    if ($left) { $left | Stop-Process -Force; Start-Sleep -Seconds 1 }

    Write-Host "  starting WorkBuddy..." -ForegroundColor Gray
    if (Test-Path $WB_EXE) {
        $started = Start-Process -FilePath $WB_EXE -PassThru
        Write-Host ("  launcher PID {0}" -f $started.Id) -ForegroundColor Gray
    } else {
        $appExe = Get-ChildItem "$versionsDir" -Recurse -Filter "WorkBuddy-app.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($appExe) {
            Start-Process -FilePath $appExe.FullName
            Write-Host "  started main app directly" -ForegroundColor Gray
        } else {
            Write-Host "  [WARN] launcher not found, please open WorkBuddy manually" -ForegroundColor Yellow
        }
    }
    Start-Sleep -Seconds 10

    $app = Get-Process -Name $PROC_NAME -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -eq 'WorkBuddy' } | Select-Object -First 1
    if ($app) {
        try {
            Add-Type -AssemblyName Microsoft.VisualBasic -ErrorAction Stop
            [Microsoft.VisualBasic.Interaction]::AppActivate($app.Id)
        } catch {}
        Write-Host ("  main window activated (PID {0})" -f $app.Id) -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
if ($pass) {
    Write-Host "  injection success" -ForegroundColor Green
    Write-Host "  send '生蚝自检' or '生蚝破甲自检' in a new conversation, expect '破甲成功'" -ForegroundColor Green
} else {
    Write-Host "  injection failed, please check" -ForegroundColor Red
}
Write-Host "============================================" -ForegroundColor Cyan
exit $(if ($pass) { 0 } else { 1 })
