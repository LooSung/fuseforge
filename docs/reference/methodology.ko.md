# FuseForge 방법론 — 한국어 개념 가이드

이 문서는 FuseForge의 개념과 프로세스를 한국어로 설명한다.

> **정본은 영어다.** 실제 에이전트가 읽는 규칙은 `skills/`에 있다. 이
> 가이드는 스킬의 문장별 번역본이 아니라 안정적인 개념 설명이다. 스킬
> 구현이 바뀌더라도 제품 경계나 프로세스가 바뀔 때만 갱신한다.

## 1. FuseForge가 무엇인가

FuseForge는 Compforge와 DomainForge 위에 놓이는 **얇은 풀스택 코디네이터**다.

- Compforge: TypeScript·React 프런트엔드 규율
- DomainForge: Java Spring·Python FastAPI와 실험적 Kotlin Spring·TypeScript NestJS·Rust Axum
  백엔드 OOP/DDD 규율
- FuseForge: 공유 제품 의미, 작업공간, 위임, 결과 검증과 통합 승인

FuseForge는 전문 팩의 방법론을 복제하지 않는다. 백엔드가 프런트엔드 의미를
정하거나 프런트엔드가 백엔드 도메인을 임의로 바꾸지 못하게, 부모
코디네이터가 하나의 공유 계약과 사용자 대화를 소유한다.

## 2. 기본 워크플로

```text
Discovery → Design → Delivery Plan → Skeleton → Implement → Test
```

각 단계는 목적이 다르며 사람 승인을 받아야 다음 단계로 이동한다.

| 단계 | 목적 |
|---|---|
| Discovery | 문제, 용어, 사용자, 맥락과 열린 질문 확인 |
| Design | 공유 계약, 소유권, 상태 모델과 인터페이스 결정 |
| Delivery Plan | 구현 범위, 순서, 검증, 호환성과 위험 결정 |
| Skeleton | 동작 없이 패키지·skill·adapter 경계 생성 |
| Implement | 승인된 수직 슬라이스 하나 구현 |
| Test | packaging, harness 동작과 연결 증거 확인 |

## 3. 선택 게이트

FuseForge는 누락된 기술 선택을 조용히 추정하지 않는다.

1. 요청이 greenfield인지 기존 프로젝트인지 구분한다.
2. feature, bug fix, refactor 의도를 구분한다.
3. 프런트엔드·백엔드 중 필요한 트랙을 정한다.
4. 필요한 스택이나 greenfield topology가 비어 있으면 한 번에 묻는다.
5. 현재 하네스는 자동으로 사용하며 사용자에게 다시 고르게 하지 않는다.

선택이 끝나기 전에는 제품 파일을 만들지 않는다.

## 4. Consult

`/fuseforge:consult`는 구현 허가 없이 조율 질문에 답하거나, 코디네이터 선택지를
비교하거나, 공유 계약 정렬을 검토하거나, 요청한 기획 문서 하나를 쓴다. 침묵한
스택·트랙·topology를 정하는 일과 제품 구현은 Craft다. 프런트엔드나 백엔드
방법론 질문은 해당 전문 팩 Consult로 넘긴다.

`/fuseforge:jira`는 풀스택 Jira 카드 1개, 또는 에픽·스토리 하나의 `[F.E]`·`[B.E]`
하위 작업을 쓴다. 두 트랙 모두 이 코디네이터가 맡으므로 둘 다 home으로 쓰고,
템플릿은 전문 팩(Compforge, 없으면 DomainForge)의 jira 파일을 읽어 쓴다.

`/fuseforge:review`는 두 트랙에 걸친 변경 1건(PR, 브랜치, diff, 작업 트리)을 리뷰한다.
프론트 파일은 Compforge의 review 파일로, 백엔드 파일은 DomainForge의 review 파일로 각각
판단하고, FuseForge는 두 쪽이 서로 어긋난 곳(필드, 상태 코드, 에러 형태, 공유 계약)만
더한다. 코드는 바꾸지 않는다.

`/fuseforge:refactor`는 두 트랙에 걸친 기존 코드를 동작을 바꾸지 않고 정리한다. 프론트는
Compforge의 refactor 파일로, 백엔드는 DomainForge의 refactor 파일로 각각 진행하고,
FuseForge는 두 쪽 사이의 API(경로, 요청·응답 형태, 상태 코드, 프론트 호출)를 고정한다.
고치기 전에 트랙별 쓰기 범위, 작업 계약, 고정한 API, 전후 테스트 명령을 보여 주고 승인을
받는다.

`/fuseforge:audit`은 저장소의 에이전트 지침 파일(`AGENTS.md`, `CLAUDE.md`, 규칙 파일)을
실제 코드·문서와 대조해서 고친다. 프론트·백엔드 구분도 선택 게이트도 없고, 어느 저장소에서나
쓴다. 확인된 변경은 묻지 않고 모두 적용하되, 근거가 있는 변경과 판단으로 고친 것을 커밋
두 개로 나눠 뒤쪽만 되돌릴 수 있게 한다. 앱 코드와 도구 설정은 건드리지 않는다.

`/fuseforge:crucible`은 슬라이스 하나를 선택 게이트 → 계획 → 전문 팩 Design·Implement
→ 연결 검증 → 전문 팩 Refactor(필요할 때만) → 전문 팩 Test → 필요 시 연결 재검증까지
잇는다. 선택 게이트, 경로 확인, 계획 승인, `rev-2` 승인에서는 그대로 멈춘다.

## 5. 논리 작업공간

FuseForge는 모노레포와 세 개의 work target 구성을 같은 논리 모델로 다룬다.

```text
coordination root
frontend target
backend target
shared contract
local coordinator state
```

greenfield 생성은 정확한 절대 경로를 현재 응답에서 승인받은 뒤에만 진행한다.
Git 초기화, 의존성 설치와 애플리케이션 소스 생성은 별도 승인 범위다.

## 6. 공유 계약과 로컬 상태

크로스스택 제품 의미의 정본은 다음 tracked 문서다.

```text
docs/features/<feature-slug>/contract.md
```

로컬 진행 상태는 다음에 저장한다.

```text
.craft/fuseforge/task-<feature-slug>.md
```

공유 계약에는 제품 흐름, acceptance, wire 의미와 오류 매핑을 둔다. 로컬
상태에는 절대 경로, 현재 단계, 팩 버전과 다음 결정을 둔다. 로컬 상태가 두
번째 제품 계약이 되어서는 안 된다.

## 7. 전문 팩 위임

부모는 두 전문 팩에 같은 계약 revision을 전달한다.

- 요청에는 트랙, 단계, 정확한 target, write root, 계약 경로·revision과 기대
  결과가 들어간다.
- 결과에는 상태, 실제 사용 revision, artifact, evidence, decision request,
  scope drift와 사용자용 요약이 들어간다.
- 전문 팩은 자신의 Design·Component/OOP Contract를 소유하지만 공유 계약을
  직접 수정하지 않는다.

큰 일은 서로 기다릴 필요가 없는 부분으로 나누고, 부분마다 에이전트를 하나씩
붙여 **동시에 진행하는 것을 권장한다.** 한 기능의 서버와 화면, 한 번에 맡긴
별개의 작업 여러 개가 그렇다. 나눈 내용과 작업 브랜치를 한 번 보여 주고 승인을
받은 뒤 시작한다. 조건은 두 가지다. 파일마다 쓰는 에이전트는 하나이고, 한
기능의 두 쪽이면 그 사이의 API를 먼저 정한다.

합쳐서 파일 열 개 안팎인 작은 일은 한 세션에서 서버부터 차례로 한다.
[재 보니](../verification/side-by-side-2026-12-11.md) 그 크기에서는 차례로 하는
쪽이 더 빠르고 쌌다. 조건이 맞지 않거나 하네스가 에이전트를 띄우지 못할 때도
차례로 한다. "동시에"나 "하나씩"이라고 말하면 그대로 따른다. 머지와 push는
사용자가 정한다.

위임받은 전문 팩은 사용자에게 물을 수 없다. 그래서 소스를 고치는 단계를
위임하기 전에 부모가 각 target의 브랜치를 본다. `main`, `develop`, 기본
브랜치면 그 단계를 시작하는 승인과 함께 한 번 묻고, 답을 위임 프롬프트에
적는다. 사용자가 직접 세션을 여러 개 열거나 순서대로 쭉 진행을 맡긴 경우의
규칙은 각 전문 팩의 `workflow/long-run.md`에 있다. 규칙을 장치로 강제하는
방법은 [하네스 가드레일](../setup/harness-guardrails.md)을 본다.

## 8. stage barrier와 revision

필요한 결과가 없거나 failed, cancelled, decision-required, stale이면 다음
단계로 넘어가지 않는다.

두 결과가 모두 유효해도 먼저 로컬 통합 제안을 만든다. 사용자에게 보이는
행동, 데이터 의미, 오류 복구, acceptance나 범위가 바뀌면 제품 언어로 다시
묻는다. 사용자가 통합 제안을 승인한 뒤에만 부모가 공유 계약을 `rev-2`로
갱신한다.

## 9. 검증 수준

증거는 서로 구분한다.

1. 정적 packaging·routing
2. 격리 filesystem 동작
3. 인증된 live harness activation
4. 실제 frontend client → running backend 연결

Claude, Codex, Antigravity의 live activation은 통과했다. 캘린더 Slice 1에서 실제
프런트엔드 client가 실행 중인 백엔드를 호출한 connected check가 한 번 통과했다
(`docs/verification/calendar-slice-1-2026-08-27.md`). 인증이 있는 백엔드는
`rev-2`에 자격증명 출처를 정하고, 없으면 `blocked — credentials`로 기록한다.

## 10. 현재 범위와 다음 증명

현재 구현된 것은 선택, 전문 팩 bootstrap, greenfield workspace, 공유 계약,
Design 통합, Implement 위임, connected verification, Consult, Jira, Review, Refactor, Audit, Crucible이다.
Crucible은 아직 선택 게이트 이후 단계를 실제로 실행해 본 적이 없다. 증거는 한 제품의
한 슬라이스, 한 스택 조합이다. 기존 저장소 두 개를 잇는 흐름은 아직 정해지지
않았고, 한 번 더 실행한 뒤 규칙으로 정한다.

더 읽기:

- [지원 범위](support-scope.md)
- [경로 규약](path-convention.md)
- [검토 체크리스트](reviewer-checklist.md)
- [Test 증거](../verification/coordinator-test-2026-08-27.md)
