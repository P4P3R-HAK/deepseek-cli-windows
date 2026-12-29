# DeepSeek CLI for Windows

터미널에서 `deepseek`만 입력하면 DeepSeek 모델을 쓸 수 있게 해 주는 Windows용 설정입니다.

화면과 기능은 [Claude Code](https://code.claude.com/docs/en/overview)를 그대로 쓰고, 답변은 DeepSeek API가 합니다. 요금은 DeepSeek 잔액에서 나가며, 평소 쓰는 `claude` 명령에는 영향을 주지 않습니다.

> 개인이 만든 비공식 설정입니다. DeepSeek, Anthropic과 관련이 없습니다.

## 준비물

- 64비트 Windows 10(1809) 이상
- [DeepSeek](https://platform.deepseek.com) 계정과 잔액

Claude 로그인, Node.js, Git은 없어도 됩니다.

## 설치

1. 이 페이지의 **Code → Download ZIP**으로 내려받아 압축을 풉니다.
2. `install.ps1`이 보이는 폴더를 열고, 탐색기 주소 표시줄에 `powershell`을 입력한 뒤 Enter를 누릅니다.
3. 아래 명령을 붙여넣고 실행합니다.

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
   ```

4. [API 키 페이지](https://platform.deepseek.com/api_keys)에서 키를 만들어 복사한 뒤, 마우스 오른쪽 클릭으로 붙여넣고 Enter를 누릅니다.

Claude Code가 없으면 공식 설치 프로그램으로 함께 설치합니다. 단계별 설명, 수동 설치, 설정값의 의미는 [SETUP.md](SETUP.md)에 있습니다.

## 시작하기

새 PowerShell 창에서 작업할 폴더로 이동한 뒤 실행합니다.

```powershell
cd C:\작업할\폴더
deepseek
```

처음 한 번은 설정 화면이 나옵니다.

1. **테마 선택, 보안 안내**: 각각 Enter를 누릅니다.
2. **Trust this folder?**: ↓ 키로 **Yes**를 고른 뒤 Enter를 누릅니다. 기본 선택이 No라서 그냥 Enter를 누르면 종료됩니다.

## 명령어

| 명령 | 기능 |
|---|---|
| `deepseek` | 대화 시작 |
| `deepseek -c` | 이 폴더의 마지막 대화 이어가기 |
| `deepseek -p "질문"` | 한 번만 묻고 답 받기 |
| `deepseek balance` | 남은 잔액 확인 |
| `deepseek key` | API 키 등록 또는 변경 |

다른 옵션은 `claude` 명령과 같습니다. 예: `deepseek --model deepseek-v4-pro[1m]`

### 대화 중에 쓰는 기능

| 입력 | 기능 |
|---|---|
| `/model` | 모델 선택. `DeepSeek V4 Pro` 외의 항목은 모두 Flash로 연결됩니다. 다음에 실행하면 다시 Flash로 시작합니다. |
| `/resume` | 지난 대화를 목록에서 골라 불러오기 |
| `/usage` | 이번 대화의 토큰 사용량. 표시되는 금액은 부정확하므로 실제 잔액은 `deepseek balance`로 확인하세요. |
| `Shift+Tab` | 권한 모드 전환 |
| `Esc` | 진행 중인 작업 중단 |
| `/exit` | 종료 |

종료할 때 `claude --resume ...`이라고 안내되지만, 대화 기록이 분리되어 있으므로 `claude` 대신 `deepseek`으로 실행해야 합니다.

## 자동 모드

파일 수정과 명령 실행을 **매번 묻지 않고 진행하는 자동 모드**가 기본입니다. 실행 전에 AI가 위험한 작업인지 검사해 막지만, 이 검사도 DeepSeek 모델이 하므로 완벽하지 않습니다. 중요한 폴더에서는 `Shift+Tab`으로 확인받는 모드(manual)로 바꾸세요.

- `We're changing auto mode...` 안내가 나오면 Enter를 누르세요. 24시간 동안 다시 나오지 않습니다.
- **2027년 2월 17일 오전 3시(한국 시간)부터** Claude가 아닌 모델에서는 이 검사가 중단되어, 무언가를 변경하는 명령은 실행 전에 확인을 요청합니다. ([공식 안내](https://code.claude.com/docs/en/auto-mode-classifier-billing)) 그 뒤에도 묻지 않게 하는 방법은 [SETUP.md](SETUP.md#묻지-않고-계속-실행하기)에 있습니다.
- `deepseek -p`는 허용되지 않은 작업을 거부합니다. 작업까지 맡기려면 `--permission-mode auto`를 붙이세요.

## 모델과 요금

100만 토큰당 요금이며, 2026년 12월 30일 기준입니다. 최신 요금은 [DeepSeek 요금표](https://api-docs.deepseek.com/quick_start/pricing)에서 확인하세요.

| 모델 | 시간대 | 입력 | 캐시된 입력 | 출력 |
|---|---|---:|---:|---:|
| Flash (기본) | 일반 | $0.15 | $0.003 | $0.60 |
| Flash (기본) | 피크 | $0.30 | $0.006 | $1.20 |
| V4 Pro | 일반 | $0.66 | $0.022 | $1.98 |
| V4 Pro | 피크 | $1.32 | $0.044 | $3.96 |

피크 시간은 한국 시간으로 평일 10~13시와 15~19시입니다. 중국 공휴일은 종일 일반 요금입니다.

## 보안

- **이 저장소에는 API 키가 없습니다.** 키는 설치할 때 각자 입력하며, `%USERPROFILE%\.deepseek\api-key.txt`에 Windows 암호화(DPAPI)로 저장됩니다. 다른 PC나 다른 Windows 계정에서는 풀 수 없습니다.
- **키를 환경 변수에 넣지 않습니다.** AI가 실행하는 명령이나 프로그램에 키가 자동으로 넘어가지 않습니다. 다만 같은 Windows 계정으로 실행되는 악성 프로그램이 키 파일을 직접 푸는 것까지 막지는 못합니다.
- **질문과 AI가 읽은 파일 내용은 DeepSeek 서버로 전송됩니다.** 비밀번호, 개인정보, 회사 기밀이 있는 폴더에서는 사용하지 마세요.
- **대화 기록은 암호화되지 않습니다.** `%USERPROFILE%\.deepseek\claude-config`에 저장되며 기본 보관 기간은 30일입니다.
- **키가 노출됐다면** [API 키 페이지](https://platform.deepseek.com/api_keys)에서 바로 삭제하고, 새 키를 만들어 `deepseek key`로 등록하세요. 채팅, 이슈, 스크린샷에 올린 키도 노출된 키입니다.

파일을 고쳐서 다시 올리기 전에는 키가 섞이지 않았는지 검사하세요. 아무것도 출력되지 않으면 정상입니다.

```powershell
Get-ChildItem -Recurse -File -Force | Select-String -Pattern 'sk-[A-Za-z0-9]{20,}'
```

## 문제 해결

| 증상 | 해결 방법 |
|---|---|
| `deepseek`을 찾을 수 없다고 나옴 | PowerShell 창을 새로 엽니다. 그래도 안 되면 `install.ps1`을 다시 실행합니다. |
| 실행하자마자 종료됨 | `Trust this folder?`에서 ↓ 키로 Yes를 고릅니다. |
| `저장된 API 키가 더 이상 유효하지 않습니다` | 새 키를 만들어 붙여넣습니다. |
| `잔액이 부족해서 지금은 사용할 수 없습니다` | [충전 페이지](https://platform.deepseek.com/top_up)에서 충전합니다. |
| `[claude-code:unrecognized_model]`이 나옴 | Claude 모델이 아니라는 안내입니다. 답변에는 영향이 없습니다. |

설치 중에 생기는 문제는 [SETUP.md](SETUP.md#문제-해결)를 보세요.

## 업데이트와 제거

**업데이트**: 새 파일을 내려받아 `install.ps1`을 다시 실행합니다. API 키와 대화 기록은 유지됩니다.

**제거**: 아래 명령은 API 키와 대화 기록까지 모두 삭제합니다. Claude Code는 그대로 남습니다.

```powershell
Remove-Item "$env:USERPROFILE\.local\bin\deepseek.cmd"
Remove-Item "$env:USERPROFILE\.deepseek" -Recurse -Force
```

## 파일 구성

| 파일 | 역할 |
|---|---|
| `install.ps1` | 설치 스크립트 |
| `deepseek.ps1` | 실행기 본체. 키를 확인하고 Claude Code를 DeepSeek에 연결합니다. |
| `deepseek.cmd` | `deepseek` 명령의 진입점 |
| `SETUP.md` | 상세 설치 가이드. 이 파일 하나만으로 설치할 수 있도록 위 세 파일의 사본이 들어 있습니다. |

스크립트를 고치면 `SETUP.md`에 있는 사본도 함께 바꿔야 합니다.
