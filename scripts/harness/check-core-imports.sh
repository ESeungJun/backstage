#!/bin/bash
# 설계서 S1: BackstageCore 는 Foundation 만 쓴다(화면 없이 테스트할 수 있게). 저장소 루트에서 실행한다.
#   bash scripts/harness/check-core-imports.sh [Core 폴더]
# Foundation 이 아닌 import 가 있으면 파일:줄과 Fix 를 출력하고 1로 끝난다. CI 가 돌린다.
dir="${1:-Sources/BackstageCore}"
[ -d "$dir" ] || { echo "[check-core-imports] $dir 이 없어요. Fix: 경로를 확인하세요."; exit 1; }
# 한 줄에 ; 로 여러 문장을 이어 쓸 수 있어서(`import AppKit; import Foundation`) 줄을 ; 로 나눠 import 마다 본다(#4).
# 줄 끝 // 주석은 먼저 떼어 낸다.
bad=$(grep -rnE '(^|;)[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*import[[:space:]]+' --include='*.swift' "$dir" \
  | awk '{
      loc = $0; sub(/:.*/, "", loc); rest = substr($0, length(loc) + 2)   # 파일:줄:내용 에서 파일 떼기
      ln = rest; sub(/:.*/, "", ln); code = substr(rest, length(ln) + 2)
      sub(/\/\/.*/, "", code)
      n = split(code, part, ";")
      for (i = 1; i <= n; i++)
        if (part[i] ~ /^[ \t]*(@[A-Za-z_]+[ \t]+)*import[ \t]+/ && part[i] !~ /^[ \t]*(@[A-Za-z_]+[ \t]+)*import[ \t]+Foundation[ \t]*$/) {
          print loc ":" ln ":" code; break
        }
    }')
if [ -n "$bad" ]; then
  printf '%s\n' "$bad" | sed 's/^/[check-core-imports] /'
  echo "[check-core-imports] BackstageCore 에 Foundation 밖 import 가 있어요. Fix: 화면·시스템 API(AppKit·SwiftUI·Darwin 등)는 Sources/Backstage 쪽으로 옮기세요(설계서 S1)."
  exit 1
fi
echo "[check-core-imports] 통과"
