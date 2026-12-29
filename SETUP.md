# DeepSeek CLI 상세 설치 가이드

이 문서 하나로 Windows PC에 `deepseek` 명령을 처음부터 설치할 수 있습니다. 필요한 스크립트 전체가 [부록](#부록-스크립트-전체)에 들어 있어 다른 파일은 필요 없습니다. 설치한 뒤의 사용법은 [README.md](README.md)를 보세요.

## 어떤 환경이 만들어지나

`deepseek`을 입력하면 다음 순서로 연결됩니다.

```text
deepseek
  └ %USERPROFILE%\.local\bin\deepseek.cmd     명령의 진입점
      └ %USERPROFILE%\.deepseek\deepseek.ps1  키와 잔액 확인, 설정 적용
          └ claude.exe                        Claude Code 화면
              └ api.deepseek.com/anthropic    DeepSeek 모델
```

| 저장 위치 | 내용 |
|---|---|
| `%USERPROFILE%\.local\bin\deepseek.cmd` | 명령의 진입점 |
| `%USERPROFILE%\.deepseek\deepseek.ps1` | 실행기 본체 |
| `%USERPROFILE%\.deepseek\api-key.txt` | 암호화된 API 키 |
| `%USERPROFILE%\.deepseek\claude-config\` | DeepSeek 전용 설정과 대화 기록 |

`%USERPROFILE%`은 `C:\Users\사용자이름` 폴더입니다. 탐색기 주소 표시줄에 그대로 입력해도 열립니다.

## 준비물

- 64비트 Windows 10(1809) 이상, 인터넷 연결
- DeepSeek 계정과 잔액: [가입](https://platform.deepseek.com), [충전](https://platform.deepseek.com/top_up)

관리자 권한, Claude 로그인, Node.js, Git은 필요 없습니다.

## 설치하기

### 1단계. 이 문서가 있는 폴더에서 PowerShell 열기

`SETUP.md`가 있는 폴더를 탐색기로 열고, 주소 표시줄에 `powershell`을 입력한 뒤 Enter를 누릅니다.

### 2단계. 설치 명령 실행하기

아래 전체를 복사해 PowerShell 창에 마우스 오른쪽 클릭으로 붙여넣고 Enter를 누릅니다. 이 문서의 부록에서 스크립트를 꺼내 설치합니다.

<!-- setup-command -->
```powershell
& {
    $ErrorActionPreference = 'Stop'
    $doc = [IO.File]::ReadAllText((Resolve-Path '.\SETUP.md').Path)
    $dir = Join-Path $env:TEMP 'deepseek-cli'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    foreach ($name in 'deepseek.ps1', 'deepseek.cmd', 'install.ps1') {
        $pattern = '(?s)<!-- file: ' + $name + ' -->\s*`{3}\w+\r?\n(.*?)\r?\n`{3}'
        $code = [regex]::Match($doc, $pattern).Groups[1].Value
        if (-not $code) { throw "SETUP.md에서 ${name} 내용을 찾지 못했습니다." }
        $text = ($code -replace '\r?\n', "`r`n") + "`r`n"
        [IO.File]::WriteAllText("$dir\$name", $text, (New-Object Text.UTF8Encoding($name -like '*.ps1')))
    }
    powershell -NoProfile -ExecutionPolicy Bypass -File "$dir\install.ps1"
    Remove-Item $dir -Recurse -Force
}
```

> 저장소 파일을 모두 내려받았다면 이 명령 대신 `powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1`을 실행해도 결과가 같습니다.

설치 스크립트는 다음 작업을 합니다.

1. Claude Code가 없으면 [공식 설치 프로그램](https://code.claude.com/docs/en/setup)으로 설치합니다.
2. 실행기 두 파일을 위 표의 위치에 저장합니다.
3. `%USERPROFILE%\.local\bin`이 PATH에 없으면 사용자 PATH에 추가합니다.
4. 등록된 API 키가 없으면 입력을 요청합니다.

### 3단계. API 키 등록하기

`API 키:`라고 나오면 다음과 같이 입력합니다.

1. [API 키 페이지](https://platform.deepseek.com/api_keys)에서 새 키를 만들어 복사합니다.
2. PowerShell 창에 마우스 오른쪽 클릭으로 붙여넣습니다. 화면에는 `*`로 표시됩니다.
3. Enter를 누릅니다.

아래처럼 나오면 성공입니다. 금액은 각자의 잔액입니다.

```text
키를 암호화해서 저장했습니다.
남은 잔액: 10.00 USD
==> 설치가 끝났습니다. 새 PowerShell 창을 열고 deepseek 를 입력하세요.
```

키를 메모장, 채팅, 문서에 적어 두지 마세요. 잃어버리면 새로 만들어 `deepseek key`로 등록하면 됩니다.

### 4단계. 처음 실행하기

**새 PowerShell 창**을 열고, 작업할 폴더로 이동해 실행합니다.

```powershell
cd C:\작업할\폴더
deepseek
```

| 처음 나오는 화면 | 누를 키 |
|---|---|
| `Choose the text style` (테마) | Enter |
| `Security notes` (보안 안내) | Enter |
| `Trust this folder?` (폴더 신뢰) | **↓ 키로 Yes를 고른 뒤** Enter. 그냥 Enter를 누르면 종료됩니다. |

화면 위쪽에 `deepseek-flash[1m]`이 보이면 DeepSeek에 연결된 것입니다.

### 5단계. 확인하기

| 명령 | 정상 결과 |
|---|---|
| `deepseek balance` | `남은 잔액: ...` |
| `deepseek -p "1 더하기 1은? 숫자만 답해줘."` | `2` |

두 번째 명령은 맨 위에 `[claude-code:unrecognized_model]`이 함께 나올 수 있습니다. Claude 모델이 아니라는 안내이며 문제가 아닙니다.

## 직접 설치하기

2단계 명령을 쓸 수 없을 때만 필요합니다.

1. Claude Code를 설치하고, 창을 새로 열어 `claude --version`으로 확인합니다.

   ```powershell
   irm https://claude.ai/install.ps1 | iex
   ```

2. `claude`를 찾을 수 없다고 나오면 PATH에 추가하고 창을 다시 엽니다.

   ```powershell
   $currentPath = [Environment]::GetEnvironmentVariable('PATH', 'User')
   [Environment]::SetEnvironmentVariable('PATH', ("$currentPath;$env:USERPROFILE\.local\bin" -replace ';+', ';').TrimStart(';'), 'User')
   ```

3. [부록](#부록-스크립트-전체)의 코드를 메모장에 붙여넣고 아래와 같이 저장합니다. 저장할 때 **파일 형식은 "모든 파일"**, **인코딩은 표의 값**을 고릅니다.

   | 파일 | 저장 위치 | 인코딩 |
   |---|---|---|
   | `deepseek.ps1` | `%USERPROFILE%\.deepseek\` | **UTF-8(BOM)** |
   | `deepseek.cmd` | `%USERPROFILE%\.local\bin\` | UTF-8 |

4. 새 창에서 `deepseek key`로 키를 등록합니다.

## 설정값 설명

`deepseek.ps1`이 실행할 때마다 적용하는 값입니다. PC에 영구 등록하지 않으므로 `deepseek`으로 실행한 창에만 적용됩니다.

### DeepSeek 공식 가이드의 값

[DeepSeek의 Claude Code 연결 가이드](https://api-docs.deepseek.com/quick_start/agent_integrations/claude_code/)와 같은 값입니다.

| 환경 변수 | 값 | 의미 |
|---|---|---|
| `ANTHROPIC_BASE_URL` | `https://api.deepseek.com/anthropic` | 요청을 DeepSeek로 보냅니다. |
| `ANTHROPIC_MODEL` | `deepseek-flash[1m]` | 시작할 때 쓰는 모델입니다. `[1m]`은 한 번에 100만 토큰까지 다룬다는 표시입니다. |
| `ANTHROPIC_DEFAULT_OPUS_MODEL` | `deepseek-flash[1m]` | Opus 대신 쓸 모델 |
| `ANTHROPIC_DEFAULT_SONNET_MODEL` | `deepseek-flash[1m]` | Sonnet 대신 쓸 모델 |
| `ANTHROPIC_DEFAULT_HAIKU_MODEL` | `deepseek-flash` | Haiku와 백그라운드 작업 대신 쓸 모델 |
| `CLAUDE_CODE_SUBAGENT_MODEL` | `deepseek-flash` | 하위 에이전트가 쓸 모델 |
| `CLAUDE_CODE_EFFORT_LEVEL` | `max` | 생각하는 강도. 대화 중 `/effort`로 바꾼 값보다 우선합니다. |
| `CLAUDE_CODE_AUTO_COMPACT_WINDOW` | `786432` | 대화가 이 토큰 수에 가까워지면 자동으로 요약합니다. |

### 이 설정에서 추가한 값

| 설정 | 의미 |
|---|---|
| `apiKeyHelper` | Claude Code가 키를 필요할 때만 받아 가게 합니다. 공식 가이드의 `ANTHROPIC_AUTH_TOKEN`을 대신합니다. |
| `ANTHROPIC_CUSTOM_MODEL_OPTION` | `/model` 메뉴에 `DeepSeek V4 Pro`를 추가합니다. |
| `CLAUDE_CONFIG_DIR` | 설정과 대화 기록을 평소 쓰는 `claude`와 분리합니다. |

## 이렇게 만든 이유

스크립트를 고칠 때 이 점을 지켜야 합니다.

- **키를 환경 변수에 넣지 않습니다.** 넣으면 AI가 실행하는 모든 명령과 프로그램에 키가 전달되고, 환경 변수를 출력하는 명령 하나로 대화 기록에 키가 남을 수 있습니다.
- **`CLAUDE_CODE_SUBPROCESS_ENV_SCRUB`을 켜지 않습니다.** 키를 가리는 공식 설정이지만, 켜면 자동 모드가 꺼지고 매번 확인하는 모드로 고정됩니다.
- **환경 변수를 `setx` 등으로 영구 등록하지 않습니다.** 평소 쓰는 `claude`까지 DeepSeek로 연결됩니다.
- **설정 폴더를 분리합니다.** `/model`에서 고른 모델이 기본값으로 저장되므로, 같은 폴더를 쓰면 `claude`에 DeepSeek 모델명이 섞입니다.
- **`deepseek.ps1`을 PATH에 두지 않고 `deepseek.cmd`로 부릅니다.** Windows 기본 설정에서는 `.ps1` 실행이 막힙니다. `.cmd`는 이 스크립트에만 실행을 허용하므로 PC 전체의 보안 설정은 바뀌지 않습니다.
- **`.ps1` 파일은 UTF-8(BOM)으로 저장합니다.** BOM이 없으면 Windows PowerShell 5.1이 한글을 잘못 읽어 문법 오류가 납니다.
- **시작할 때 키를 먼저 확인합니다.** 키가 무효이면 Claude Code가 몇 분 동안 재시도하기 때문입니다.

## 설정 바꾸기

### 기본 모델이나 생각 강도 바꾸기

`%USERPROFILE%\.deepseek\deepseek.ps1`을 메모장으로 열어 값을 바꾸고 저장합니다. `install.ps1`을 다시 실행하면 원래 값으로 돌아갑니다.

```powershell
$env:ANTHROPIC_MODEL                 = 'deepseek-v4-pro[1m]'
$env:CLAUDE_CODE_EFFORT_LEVEL        = 'low'
```

생각 강도는 `low`, `medium`, `high`, `xhigh`, `max` 중에서 고릅니다.

### 묻지 않고 계속 실행하기

지금은 자동 모드가 기본이라 따로 설정할 것이 없습니다. 2027년 2월 17일 오전 3시(한국 시간)부터는 DeepSeek 연결에서 자동 모드의 안전 검사가 중단되어, 무언가를 변경하는 명령은 확인을 요청합니다.

그 뒤에도 묻지 않게 하려면 `%USERPROFILE%\.deepseek\claude-config\settings.json`에 아래 내용을 저장합니다. 파일이 이미 있으면 `permissions` 부분만 추가합니다.

```json
{
  "permissions": {
    "defaultMode": "acceptEdits",
    "allow": ["PowerShell", "Bash"]
  }
}
```

> **주의**: 이 설정은 모든 명령을 **안전 검사 없이** 실행합니다. AI가 잘못 판단하거나 악성 문서에 속으면 파일이 지워지거나 정보가 유출될 수 있습니다. 백업이 있고 중요한 자료가 없는 폴더나 PC에서만 쓰세요.

## 문제 해결

| 증상 | 해결 방법 |
|---|---|
| `SETUP.md` 경로를 찾을 수 없다고 나옴 | `SETUP.md`가 있는 폴더에서 PowerShell을 다시 엽니다. |
| `Claude Code를 설치하지 못했습니다` | 인터넷 연결을 확인하고 [공식 설치 문서](https://code.claude.com/docs/en/setup)를 따라 설치한 뒤 2단계를 다시 실행합니다. |
| `deepseek`을 찾을 수 없다고 나옴 | PowerShell 창을 새로 엽니다. 편집기 안의 터미널이면 편집기도 다시 시작합니다. |
| 한글이 깨지거나 문법 오류가 남 | 파일 인코딩 문제입니다. 2단계를 다시 실행합니다. |
| `DeepSeek가 이 키를 거부했습니다` | 키를 끝까지 복사했는지 확인하고 다시 붙여넣습니다. |
| `붙여넣기가 제대로 되지 않았습니다` | Ctrl+V 대신 마우스 오른쪽 클릭으로 붙여넣습니다. |
| `키를 확인하지는 못했지만 저장하고 계속합니다` | 인터넷 연결을 확인한 뒤 `deepseek balance`로 다시 확인합니다. |
| `잔액이 부족해서 지금은 사용할 수 없습니다` | [충전 페이지](https://platform.deepseek.com/top_up)에서 충전합니다. |

## 제거하기

아래 명령은 API 키와 대화 기록까지 모두 삭제합니다. [API 키 페이지](https://platform.deepseek.com/api_keys)에서 쓰던 키도 삭제하세요.

```powershell
Remove-Item "$env:USERPROFILE\.local\bin\deepseek.cmd"
Remove-Item "$env:USERPROFILE\.deepseek" -Recurse -Force
```

Claude Code까지 제거하려면 [공식 문서의 제거 방법](https://code.claude.com/docs/en/setup)을 따르세요.

## 확인한 환경

2026년 12월 30일, Windows 11 Pro(빌드 26300), Windows PowerShell 5.1, Claude Code 2.1.358에서 확인했습니다.

## 부록: 스크립트 전체

2단계 명령이 아래 코드를 읽어 설치합니다. 코드 블록 바로 위에 있는 `file:` 주석은 지우지 마세요.

### deepseek.ps1

<!-- file: deepseek.ps1 -->
```powershell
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
```

### deepseek.cmd

<!-- file: deepseek.cmd -->
```bat
@echo off
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.deepseek\deepseek.ps1" %*
exit /b %ERRORLEVEL%
```

### install.ps1

<!-- file: install.ps1 -->
```powershell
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
```
