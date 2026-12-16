# FuseForge

> **프론트엔드든 백엔드든 둘 다든, 명령은 한 벌이다.**

Forge를 처음 쓴다면 FuseForge부터 시작한다. FuseForge는 코딩 에이전트용 얇은
**실험적** 코디네이터다. 할 일을 말하면 프론트엔드는 Compforge에, 백엔드는
DomainForge에, 둘 다 필요하면 두 팩에 맡긴다.

새 풀스택 기능이면 두 쪽이 함께 쓸 API 계약을 먼저 고정하고, 실제 프론트엔드
클라이언트가 실행 중인 백엔드와 동작하는지 증명한 뒤에야 완료라고 말한다.
FuseForge 자신은 애플리케이션 코드를 쓰지 않는다. 각 전문 팩은 자기 규칙을
그대로 지킨다.

**Claude Code**, **Codex CLI**, **Antigravity**에 설치되고, 세 곳 모두 실제
활성화가 통과했다. 하니스별로 실제 실행된 범위는
[지원 범위](docs/reference/support-scope.md#harness-evidence)에 있다.

[English](./README.md) · [한국어](./README.ko.md)

## Forge 패밀리

| 팩 | 대상 | 스택 |
|---|---|---|
| [Compforge](https://github.com/LooSung/compforge) | 프론트엔드 | TypeScript + React |
| [DomainForge](https://github.com/LooSung/domainforge) | 백엔드 | Java Spring · Python FastAPI · Kotlin Spring·TypeScript NestJS·Rust Axum (실험적) |
| **FuseForge** (이 저장소) | 프론트엔드, 백엔드, 또는 둘 다 | 여기서 시작: 알맞은 팩을 골라 주는 명령 한 벌 (실험적) |

FuseForge는 두 전문 팩이 모두 필요하다. 아래 어느 방법으로든 셋 다 준비된다.

## 설치

**Claude Code**는 플러그인 마켓플레이스로 (실험적):

```text
/plugin marketplace add LooSung/fuseforge
/plugin install fuseforge@forge
```

FuseForge를 설치하면 Compforge와 DomainForge도 의존성으로 함께 설치된다.
다른 Forge 저장소에서 `forge`를 이미 추가했다면 첫 줄은 건너뛴다. 이 경로에서는
`doctor.sh`와 `bootstrap.sh`를 쓰지 않는다. 둘은 스크립트 설치만 확인한다.
플러그인 파일은 프로젝트 밖에 있으므로 한 번 읽기 허용이 필요하다:
[읽기 권한](docs/setup/claude-code.md#plugin-marketplace-experimental).

**Codex CLI, Antigravity**, 또는 플러그인 없이 Claude Code를 쓸 때는 설치
스크립트로:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/LooSung/fuseforge/main/scripts/setup/quickstart.sh)"
```

이 한 줄이 FuseForge를 발견한 하니스에 설치하고, Compforge와 DomainForge가 없으면
함께 추가한다. 이미 설치된 전문 팩은 갱신하거나 바꾸지 않는다. 결과는
`bash ~/.fuseforge/scripts/setup/doctor.sh`로 확인한다. 하니스마다 한 가지
경로만 쓴다. FuseForge만 설치하려면 `FUSEFORGE_SPECIALISTS=0`을 준다.
릴리스 고정 설치와 제거:
[설치 가이드](docs/setup/install.md) · [bootstrap 가이드](docs/setup/bootstrap.md).

나중에 세 팩을 업데이트할 때는 한 줄이면 된다:

```bash
bash ~/.fuseforge/scripts/setup/update-all.sh
```

설치된 팩마다 pull하고 다시 링크한 뒤 doctor로 확인한다. 로컬 수정이 있거나
릴리스에 고정된 팩은 다시 링크만 하고 pull하지 않는다. 파일이 없으면 먼저
quickstart를 한 번 다시 실행하거나, 릴리스에 고정한 체크아웃이면 새 릴리스를
checkout한다. 매번 치기 귀찮으면 `~/.zshrc`나 `~/.bashrc`에 이 줄을 넣고
`forge-update`로 부른다:

```bash
alias forge-update='bash ~/.fuseforge/scripts/setup/update-all.sh'
```

**Windows**는 관리자 Git Bash에서 한 번 확인했다. 문서 그대로 quickstart를
돌리면 실패하는데도 종료 코드 0으로 "installed"라고 나온다. 진짜 `python3`가
필요하고(Python 3를 설치하거나 `python3` 앱 실행 별칭을 끈다), 진짜 심볼릭
링크가 필요하다. 링크는 개발자 모드나 관리자 Git Bash에서만 만들어진다:

```bash
MSYS=winsymlinks:nativestrict bash -c "$(curl -fsSL https://raw.githubusercontent.com/LooSung/fuseforge/main/scripts/setup/quickstart.sh)"
```

PowerShell에서 업데이트하는 방법은 [Windows](docs/setup/install.md#windows)를
본다. Windows에서 Claude Code 활성화 프로브는 확인하지 못했다.

## 사용

내 프로젝트 폴더에서, 새 제품이면 빈 폴더에서 에이전트를 시작한다. 따로 있는 기존
저장소 두 개를 함께 쓰는 흐름은 아직 구현되지 않았다.

```text
/fuseforge:craft 로그인 폼에 비밀번호 보기 버튼을 추가해줘
/fuseforge:craft 사용자가 일정을 만들면 저장 후 월 보기에서 그 일정을 본다
/fuseforge:test 주문 취소 테스트를 보강해줘
/fuseforge:review 42번 PR 리뷰해줘
/fuseforge:refactor API는 그대로 두고 주문 폼과 주문 서비스를 정리해줘
/fuseforge:consult 에러 코드를 공유 계약에 넣어야 할까?
/fuseforge:jira DEMO-12의 프론트·백엔드 하위 작업을 써줘
/fuseforge:crucible 일정 생성 슬라이스를 계획부터 정리·테스트까지 진행해줘
/fuseforge:audit AGENTS.md와 CLAUDE.md를 코드와 대조해서 고쳐줘
```

| 하니스 | 호출 방법 |
|---|---|
| Claude Code | `/fuseforge:<명령> <요청>` |
| Codex CLI · Antigravity | `Use FuseForge <명령>: <요청>` |

| 명령 | 언제 쓰나 | 절대 하지 않는 것 |
|---|---|---|
| `craft` | 풀스택 기능 하나를 선택 게이트부터 연결 검증까지 | 지정하지 않은 스택을 몰래 고르기, 앱 코드 직접 작성 |
| `consult` | 질문, 비교, 리뷰, 계획 문서 1개 | 제품 동작 구현 |
| `crucible` | 슬라이스 하나를 계획 → 구현 → 전문 팩 리팩터 → 전문 팩 테스트 → 연결 검증까지 (아직 선택 게이트 이후는 실행 기록 없음) | 계획·`rev-2` 승인 생략, 앱 코드 직접 작성 |
| `jira` | 풀스택 Jira 카드 1개, 또는 에픽·스토리 하나의 `[F.E]`·`[B.E]` 하위 작업 | 해당 이슈 외의 변경, 자체 템플릿 복사 |
| `review` | 두 트랙에 걸친 변경 1건을 트랙별 전문 팩 리뷰 규칙으로, 그리고 두 쪽이 어긋난 곳까지 | 코드 변경, 다른 팩 규칙으로 트랙 판단 |
| `refactor` | 두 트랙의 동작 보존 정리, 트랙별 전문 팩 리팩터 규칙, 두 쪽 사이 API는 고정 | 승인 전 수정, 동작·API 변경 |
| `audit` | 저장소의 에이전트 지침 파일(`AGENTS.md`, `CLAUDE.md`, 규칙 파일)을 코드·문서와 대조해 고치고 커밋 두 개로 나눔 | 앱 코드·도구 설정 변경, 파일을 줄이려고 규칙 삭제 |
| `test` (Claude Code 전용) | 두 쪽의 테스트를 각 전문 팩의 테스트 규칙으로 | 테스트 직접 작성, 통과한 테스트를 두 쪽이 연결된다는 증거로 제시 |

Claude Code에서는 `audit`을 뺀 어느 명령이든 프론트엔드나 백엔드 한쪽만의 작업도 받아 해당 전문
팩의 같은 명령으로 넘긴다. Codex CLI와 Antigravity에서는 전문 팩을 직접 부른다.

### 여러 작업을 동시에

Claude Code에서 큰 일은 기능 하나를 통째로, 또는 여러 작업을 한 번에 맡기는 것을
권장한다:

```text
/fuseforge:craft 세 가지 해줘. 주문에 쿠폰 넣기, 회원 가입 폼 만들기, 로그인 다섯 번 틀리면 잠그기
```

FuseForge가 일을 어떻게 나눌지 보여 주고 한 번만 묻는다. 그다음 부분마다 에이전트가
하나씩 붙어 동시에 진행한다. 에이전트는 토큰을 더 쓰므로, 바뀔 파일이 열 개 안팎인
작은 일은 한 세션에서 차례로 한다([측정 기록](docs/verification/side-by-side-2026-12-11.md)).
직접 고르려면 "동시에"나 "하나씩"이라고 말한다. 머지와 push는 사용자가 정한다.

## 동작 방식

1. **선택 게이트.** 요청이 비워 둔 것을 묻는다: 프론트엔드·백엔드 스택,
   모노레포인지 저장소 분리인지, 데이터가 브라우저를 넘어 남아야 하는지.
2. **공유 계약.** 정확한 작업 경로를 확인받은 뒤 제품 의미 계약 `rev-1`을 쓴다.
3. **전문 팩의 Design, 그다음 Implement.** Compforge와 DomainForge가 각자
   설계하고, 사용자는 통합된 결과(`rev-2`) 하나를 승인한다. 이어서 각 전문 팩이
   자기 쓰기 범위 안에서 구현하고, FuseForge는 하지 않은 작업을 했다고 주장하는
   결과를 거절한다.
4. **연결 검증.** 실제 프론트엔드 클라이언트가 실행 중인 백엔드와 통과하고
   그 결과가 기록되어야만 슬라이스가 완료된다.

## 현재 상태: 증명된 것

2026-08-27에 전체 흐름을 한 번 끝까지 실행해 작동하는 기능을 만들었다:
*사용자가 일정을 만들면 저장 후 월 보기에서 그 일정을 본다.* 근거:
[calendar Slice 1](docs/verification/calendar-slice-1-2026-08-27.md).

이것은 **슬라이스 하나, 스택 조합 하나, 하니스 하나**다. 흐름이 작동한다는
증거이지, 다른 스택·하니스·이후 슬라이스를 약속하지 않는다. 무엇이든 의존하기
전에 [지원 범위](docs/reference/support-scope.md)를 읽는다.

현재 범위 밖: 자체 에이전트 런타임이나 데몬, 그리고 묻지 않고 하는 머지와 push.

## 더 보기

- 설정: [설치](docs/setup/install.md) · [Bootstrap](docs/setup/bootstrap.md) ·
  [Claude Code](docs/setup/claude-code.md) · [Codex](docs/setup/codex.md) ·
  [Antigravity](docs/setup/antigravity.md)
- [지원 범위](docs/reference/support-scope.md) ·
  [검증 기록](docs/verification/README.md) ·
  [한국어 방법론 가이드](docs/reference/methodology.ko.md) · [전체 문서](docs/README.md)
- 만들어진 과정: [승인된 체크포인트](docs/planning/checkpoints/README.md) ·
  [구현 슬라이스](docs/planning/implementation/README.md)
- [변경 이력](CHANGELOG.md) · [릴리스 절차](docs/reference/release-process.md) ·
  [기여 가이드](.github/CONTRIBUTING.md) · [메인테이너용 에이전트 노트](AGENTS.md)

과장된 지원 주장은 결함으로 취급한다.
[claim-gap 템플릿](.github/ISSUE_TEMPLATE/claim-gap.md)으로 제보한다.

## 라이선스

MIT
