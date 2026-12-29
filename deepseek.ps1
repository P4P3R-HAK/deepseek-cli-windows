# deepseek: Claude Code를 DeepSeek API에 연결해서 실행합니다.
#
#   deepseek              대화 시작
#   deepseek -c           지난 대화 이어가기
#   deepseek -p "질문"     한 번만 묻고 답 받기
#   deepseek balance      남은 잔액 확인
#   deepseek key          API 키 등록 또는 변경
#
# 그 밖의 옵션은 claude 명령에 그대로 전달됩니다.
# 아래 환경 변수는 여기서 실행한 프로세스에만 적용되므로 평소 쓰는 claude 명령에는 영향이 없습니다.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$ApiUrl    = 'https://api.deepseek.com'
$DataDir   = Join-Path $env:USERPROFILE '.deepseek'    # 키와 대화 기록은 항상 이 폴더에만 저장합니다.
$KeyFile   = Join-Path $DataDir 'api-key.txt'
$ConfigDir = Join-Path $DataDir 'claude-config'

function ConvertTo-PlainText([Security.SecureString]$Secure) {
    (New-Object Net.NetworkCredential('', $Secure)).Password
}

# 키 파일은 Windows가 현재 사용자 계정으로 암호화(DPAPI)하므로 다른 계정이나 PC에서는 풀 수 없습니다.
function Read-SavedKey {
    if (-not (Test-Path -LiteralPath $KeyFile)) { return $null }
    try {
        ConvertTo-PlainText (ConvertTo-SecureString (Get-Content -LiteralPath $KeyFile -Raw).Trim())
    } catch {
        $null
    }
}

function Save-Key([string]$Key) {
    New-Item -ItemType Directory -Force -Path $DataDir | Out-Null
    ConvertTo-SecureString $Key -AsPlainText -Force |
        ConvertFrom-SecureString |
        Set-Content -LiteralPath $KeyFile -Encoding ASCII
}

function Get-Balance([string]$Key) {
    Invoke-RestMethod -Uri "$ApiUrl/user/balance" -Headers @{ Authorization = "Bearer $Key" } -TimeoutSec 10
}

function Get-HttpStatus($ErrorRecord) {
    $response = $ErrorRecord.Exception.Response
    if ($response) { [int]$response.StatusCode } else { 0 }
}

function Show-Balance($Balance) {
    foreach ($info in $Balance.balance_infos) {
        Write-Host ('남은 잔액: {0} {1}' -f $info.total_balance, $info.currency)
    }
    if (-not $Balance.is_available) {
        Write-Host '잔액이 부족해서 지금은 사용할 수 없습니다. 충전: https://platform.deepseek.com/top_up' -ForegroundColor Yellow
    }
}

function Register-Key {
    if ([Console]::IsInputRedirected) {
        Write-Host '여기서는 API 키를 입력할 수 없습니다. 새 PowerShell 창을 열고 deepseek key 를 실행하세요.' -ForegroundColor Yellow
        exit 1
    }

    Write-Host ''
    Write-Host 'DeepSeek API 키 등록' -ForegroundColor Cyan
    Write-Host '  1. https://platform.deepseek.com/api_keys 에서 키를 만들어 복사합니다.'
    Write-Host '  2. 아래에 마우스 오른쪽 클릭으로 붙여넣고 Enter를 누릅니다. (화면에는 * 로 표시됩니다)'
    Write-Host ''

    while ($true) {
        $key = (ConvertTo-PlainText (Read-Host 'API 키' -AsSecureString)).Trim()
        if (-not $key) {
            Write-Host '키를 입력하지 않아 종료합니다. 나중에 deepseek key 로 등록할 수 있습니다.'
            exit 1
        }
        if ($key -match '[^\x21-\x7e]') {
            # 구형 콘솔 창에서는 Ctrl+V가 붙여넣기 대신 제어 문자로 들어옵니다.
            Write-Host '붙여넣기가 제대로 되지 않았습니다. Ctrl+V 대신 마우스 오른쪽 클릭으로 붙여넣으세요.' -ForegroundColor Yellow
            continue
        }

        $balance = $null
        try {
            $balance = Get-Balance $key
        } catch {
            if ((Get-HttpStatus $_) -eq 401) {
                Write-Host 'DeepSeek가 이 키를 거부했습니다. 키 전체를 복사했는지 확인하고 다시 입력하세요.' -ForegroundColor Yellow
                continue
            }
            Write-Host "키를 확인하지는 못했지만 저장하고 계속합니다. ($($_.Exception.Message))" -ForegroundColor Yellow
        }

        Save-Key $key
        Write-Host '키를 암호화해서 저장했습니다.' -ForegroundColor Green
        if ($balance) { Show-Balance $balance }
        return $key
    }
}

$command = if ($args.Count -eq 1) { [string]$args[0] }
$key = Read-SavedKey
$balance = $null

if ($command -eq 'print-key') {    # Claude Code가 호출합니다. (아래 apiKeyHelper)
    [Console]::Out.Write($key)
    exit 0
}

# 키가 무효이면 Claude Code가 몇 분 동안 재시도하므로 시작하기 전에 키와 잔액을 확인합니다.
# 인터넷 문제 등으로 확인할 수 없을 때는 그대로 진행합니다.
if ($key -and $command -ne 'key') {
    try {
        $balance = Get-Balance $key
    } catch {
        if ((Get-HttpStatus $_) -eq 401) {
            Write-Host '저장된 API 키가 더 이상 유효하지 않습니다.' -ForegroundColor Yellow
            $key = $null
        } elseif ($command -eq 'balance') {
            Write-Host "잔액을 확인하지 못했습니다. ($($_.Exception.Message))" -ForegroundColor Yellow
            exit 1
        }
    }
}

if (-not $key -or $command -eq 'key') {
    $key = Register-Key    # 등록할 때 잔액도 보여 줍니다.
    if ($command -in 'key', 'balance') { exit 0 }
} elseif ($command -eq 'balance') {
    Show-Balance $balance
    exit 0
} elseif ($balance -and -not $balance.is_available) {
    Show-Balance $balance
}

$claude = (Get-Command claude -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $claude) {
    Write-Host 'Claude Code를 찾을 수 없습니다. PowerShell에서 다음 명령으로 설치하세요: irm https://claude.ai/install.ps1 | iex' -ForegroundColor Red
    exit 1
}

# DeepSeek 공식 가이드의 설정값: https://api-docs.deepseek.com/quick_start/agent_integrations/claude_code/
$env:ANTHROPIC_BASE_URL              = "$ApiUrl/anthropic"
$env:ANTHROPIC_MODEL                 = 'deepseek-flash[1m]'
$env:ANTHROPIC_DEFAULT_OPUS_MODEL    = 'deepseek-flash[1m]'
$env:ANTHROPIC_DEFAULT_SONNET_MODEL  = 'deepseek-flash[1m]'
$env:ANTHROPIC_DEFAULT_HAIKU_MODEL   = 'deepseek-flash'
$env:CLAUDE_CODE_SUBAGENT_MODEL      = 'deepseek-flash'
$env:CLAUDE_CODE_EFFORT_LEVEL        = 'max'
$env:CLAUDE_CODE_AUTO_COMPACT_WINDOW = '786432'

# 여기부터는 이 실행기가 추가한 설정입니다.
# /model 메뉴에서 상위 모델도 고를 수 있게 합니다. (Flash보다 요금이 비쌉니다)
$env:ANTHROPIC_CUSTOM_MODEL_OPTION      = 'deepseek-v4-pro[1m]'
$env:ANTHROPIC_CUSTOM_MODEL_OPTION_NAME = 'DeepSeek V4 Pro'
# 로그인, 설정, 대화 기록을 평소 쓰는 claude(~/.claude)와 분리합니다.
$env:CLAUDE_CONFIG_DIR = $ConfigDir

# API 키는 환경 변수에 넣지 않습니다. 넣으면 AI가 실행하는 모든 명령과 프로그램에 키가 그대로 전달됩니다.
# 대신 Claude Code가 필요할 때 이 스크립트를 print-key로 호출해 키를 받아 갑니다.
$env:ANTHROPIC_AUTH_TOKEN = $null
$env:ANTHROPIC_API_KEY = $null
$helper = '{0}\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File "{1}" print-key' -f $env:SystemRoot, $PSCommandPath
$settings = @{ apiKeyHelper = $helper } | ConvertTo-Json -Compress

# Windows PowerShell 5.1은 따옴표와 공백이 섞인 인수를 잘못 전달하므로 명령줄을 직접 만들어 실행합니다.
$commandLine = (@('--settings', $settings) + $args | ForEach-Object {
    '"' + ($_ -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"'
}) -join ' '
$start = New-Object Diagnostics.ProcessStartInfo $claude, $commandLine
$start.UseShellExecute = $false
$process = [Diagnostics.Process]::Start($start)
$process.WaitForExit()
exit $process.ExitCode
