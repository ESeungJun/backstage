# 코드 규칙표

이 저장소의 코드 규칙마다 무엇이 막는지 적는다. 장치가 없으면 `글` 이라고 그대로 적는다.
`scripts/harness/check-rules.sh` 가 적힌 장치·시험 파일이 실제로 있는지, 장치에 시험이 있는지 확인한다(CI 에서도 돈다).

규칙이 생기는 곳은 세 군데다.
- **설계서**: `docs/설계서.md` "구조 규칙" 표(`S1`, `S2` …: 의존 방향, 모듈 경계, 금지 API). 출처 칸에 `설계서 S1` 처럼 ID 를 적는다. 빠진 ID 가 있으면 check-rules 가 실패한다. 구현 하네스를 깔 때 몇 개를 바로 장치로 만든다.
- **리뷰 지적**: review-all·사람 리뷰에서 같은 지적이 두 번 나오면 여기에 올린다.
- **사용자 지적**: 사용자가 같은 실수를 두 번 짚으면 여기에 올린다.

경로는 백틱으로 감싸고 `/` 나 `.` 이 들어가게 쓴다(예: `lint.config.js`, `tests/rule1.test.ts`). 칸 안에 세로선을 쓰려면 `\|`.

장치로 만드는 순서: 코드 구조·타입으로 아예 못 하게 → 린트 규칙 → 테스트 → CI → 그래도 판단이 필요하면 글.
새 장치는 **과거 실수를 시험으로 먼저 넣어 실패하는 것을 확인한 뒤** 만든다.

| 번호 | 규칙 | 출처 | 장치 | 시험 | 메모 |
|---|---|---|---|---|---|
| 1 | `BackstageCore` 는 Foundation 만 import 한다 | 설계서 S1 | `scripts/harness/check-core-imports.sh` | `scripts/harness/tests/check-core-imports.test.sh` | 빨강 확인: Core 에 `import AppKit` 을 넣으면 실패(2026-12-16). 한 줄에 `;` 로 이은 `import AppKit; import Foundation` 도 잡아요(#4) |
| 2 | 색은 디자인 토큰으로만 쓴다(하드코딩 금지) | design-system 4절 | `scripts/harness/check-tokens.sh` | `scripts/harness/tests/check-tokens.test.sh` | 예외는 `scripts/harness/tokens.allow`. 지금 예외는 아이콘 그림 도구 `tools/make_icon.swift`(그림 색 원본)와 기준선 `Sources/Backstage/ProcsView.swift`(9곳, #4). 화면 색은 `docs/design/DESIGN_SYSTEM.md`. Swift 는 `"#hex"`·`Color(0x…)` 에 더해 색 생성자 `Color(red:/white:/hue:)`·`NSColor`·`UIColor`·`CGColor(srgbRed:/white:/gray:…)` 도 잡아요(이 저장소에서 `check-tokens.sh` 에 더함, #4). 못 보는 꼴: 이름표 없는 생성자(`Color(.sRGB, red:…)`)·`.init(red:…)` 줄임·에셋 카탈로그 색 |
| 3 | 기능 지도의 코드·확인 스크립트·시나리오가 실제로 있다 | qa-check | `scripts/harness/check-map.sh` | `scripts/harness/tests/check-map.test.sh` | 지도는 `docs/기능지도.md`, 확인 스크립트는 `scripts/verify/` |
| 4 | 문서가 코드 전환을 따라오고, 실수 기록이 멈추지 않는다(경고) | keel #108·#110 | `scripts/harness/check-drift.sh` | `scripts/harness/tests/check-drift.test.sh` | 문서를 고친 뒤 새 폴더, 규칙표 뒤 fix 커밋 10개 초과, 같은 범위 fix 3번을 알림. 관계없는 폴더는 `scripts/harness/drift.ignore`. review-all 이 리뷰 시작 때 돌림 |
| 5 | launchd 작업은 `launchctl print` 로 읽기만 한다 | 설계서 S2 | 글 | | 지금 호출은 모두 `print`. 쓰기 명령이 필요해지면 먼저 설계서를 고친다 |
| 6 | 끄기 전 PID 재확인, 시스템 프로그램·Backstage 자신은 끄지 않는다 | 설계서 S3 | `Sources/BackstageCore/AppGroups.swift` | `Tests/BackstageCoreTests/AppGroupTests.swift` | `canQuit`·`sameProgram` 을 `swift test` 가 확인 |
| 7 | `ps` 는 프로그램 화면이 보일 때만 돌고, 움직임은 Core Animation 이 그린다 | 설계서 S4 | 글 | | 앱 자체 CPU 는 `docs/QA체크.md` 측정값으로 본다 |
| 8 | CI 자리가 하네스 검사·시험을 다 부른다 | keel #121 | `scripts/harness/check-ci.sh` | `scripts/harness/tests/check-ci.test.sh` | CI 자리는 `.github/workflows/ci.yml`. 검사를 더하거나 CI 를 옮기면 같은 PR 에서 고친다 |

## keel 기본과 다른 점

- CI 는 기존 `.github/workflows/ci.yml`(이름 `CI`, `macos-latest` 기본 러너) 하나에 하네스 검사를 단계로 더했어요. main·develop push 와 PR 마다 돌아요. 외부 action 은 커밋 SHA 로 고정하고 checkout 은 토큰을 남기지 않아요(`persist-credentials: false`, #4). Swift 빌드에 macOS 가 필요해서 템플릿의 `ubuntu-latest` 대신 기존 러너를 그대로 써요. 공개 저장소라 기본 러너는 무료이고, artifact·로그 보관은 1일이에요.
- 린터(swiftlint 등)는 아직 없어요. 빌드 경고와 `swift test` 가 검사의 전부예요. 넣을지는 `docs/도구.md` 에서 정해요.

## 실수 기록

`mistake-guard` 스킬로 적는다. 같은 꼴이면 횟수만 올린다. 횟수가 2 이상이면 표 번호(위 표의 번호)나 `보류: 이유` 를 적는다. 비면 `check-rules.sh` 가 실패한다.

| 날짜 | 실수 | 어디서 발견 | 횟수 | 표 번호 |
|---|---|---|---|---|
