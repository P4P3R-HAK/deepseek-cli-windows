# deepseek 명령을 현재 Windows 사용자 계정에 설치합니다. 관리자 권한은 필요 없습니다.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
#
# 다시 실행하면 실행기만 새로 덮어쓰고, 등록한 API 키와 대화 기록은 그대로 둡니다.

$ErrorActionPreference = 'Stop'

$BinDir  = Join-Path $env:USERPROFILE '.local\bin'    # Claude Code도 설치되는 폴더
$DataDir = Join-Path $env:USERPROFILE '.deepseek'

function Write-Step([string]$Text) {
    Write-Host "==> $Text" -ForegroundColor Cyan
}

function Test-Claude {
    [bool](Get-Command claude -CommandType Application -ErrorAction SilentlyContinue)
}

# 1. Claude Code
$env:Path = "$BinDir;$env:Path"
if (-not (Test-Claude)) {
    Write-Step 'Claude Code가 없어서 공식 설치 프로그램으로 설치합니다.'
    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command 'irm https://claude.ai/install.ps1 | iex'
    if (-not (Test-Claude)) {
        Write-Host 'Claude Code를 설치하지 못했습니다. https://code.claude.com/docs/en/setup 을 보고 설치한 뒤 다시 실행하세요.' -ForegroundColor Red
        exit 1
    }
}

# 2. 실행기
Write-Step '실행기를 설치합니다.'
New-Item -ItemType Directory -Force -Path $BinDir, $DataDir | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'deepseek.ps1') -Destination $DataDir -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'deepseek.cmd') -Destination $BinDir -Force
Write-Host "    $DataDir\deepseek.ps1"
Write-Host "    $BinDir\deepseek.cmd"

# 3. PATH
$registered = 'Machine', 'User' |
    ForEach-Object { [Environment]::GetEnvironmentVariable('Path', $_) -split ';' } |
    ForEach-Object { $_.TrimEnd('\') }
if ($registered -notcontains $BinDir) {
    Write-Step "사용자 PATH에 $BinDir 폴더를 추가합니다."
    # %USERPROFILE% 같은 기존 항목이 풀린 값으로 바뀌지 않도록 레지스트리에서 원래 값을 읽어 뒤에 덧붙입니다.
    $registry = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    $current = $registry.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    $registry.SetValue('Path', "$current;$BinDir".Trim(';'), 'ExpandString')
    $registry.Close()
    # 없는 변수를 지우는 호출이지만, 이때 Windows가 새로 여는 창에 바뀐 환경 변수를 알려 줍니다.
    [Environment]::SetEnvironmentVariable('DEEPSEEK_CLI_REFRESH', $null, 'User')
}

# 4. API 키
if (Test-Path -LiteralPath (Join-Path $DataDir 'api-key.txt')) {
    Write-Step '등록된 API 키를 그대로 사용합니다. (바꾸려면 deepseek key)'
} else {
    Write-Step 'API 키를 등록합니다.'
    & (Join-Path $BinDir 'deepseek.cmd') key
}

Write-Step '설치가 끝났습니다. 새 PowerShell 창을 열고 deepseek 를 입력하세요.'
exit 0
