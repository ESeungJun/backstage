#!/bin/bash
# check-core-imports.sh 시험: Foundation 만 있으면 통과, 다른 import 가 섞이면 실패. 저장소 루트에서 실행한다.
set -u
# 작업 폴더는 이 폴더 안 .work (임시 폴더를 쓰지 않는다)
t="$(cd "$(dirname "$0")" && pwd)"; here="$(dirname "$t")"
work="$t/.work/ci-$$"; rm -rf "$work"; mkdir -p "$work/ok" "$work/bad" "$work/attr"
trap 'rm -rf "$work"' EXIT
printf 'import Foundation\nstruct A {}\n' > "$work/ok/A.swift"
printf 'import Foundation // 주석\n' > "$work/ok/B.swift"
printf 'import Foundation\nimport AppKit\n' > "$work/bad/C.swift"
printf '@testable import SwiftUI\n' > "$work/attr/D.swift"
fail=0
bash "$here/check-core-imports.sh" "$work/ok" >/dev/null || { echo "실패: Foundation 만 있는데 막았어요"; fail=1; }
bash "$here/check-core-imports.sh" "$work/bad" >/dev/null && { echo "실패: AppKit import 를 통과시켰어요"; fail=1; }
bash "$here/check-core-imports.sh" "$work/attr" >/dev/null && { echo "실패: @속성 import 를 통과시켰어요"; fail=1; }
bash "$here/check-core-imports.sh" Sources/BackstageCore >/dev/null || { echo "실패: 지금 BackstageCore 가 통과하지 않아요"; fail=1; }
[ "$fail" = 0 ] && echo "check-core-imports 시험 4개 통과"
exit $fail
