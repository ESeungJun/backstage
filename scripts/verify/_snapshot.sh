#!/bin/bash
# 기능 확인 스크립트가 함께 쓰는 도우미: 디버그 빌드의 `--snapshot`(예시 데이터)으로 화면 하나를 PNG 로 그려 확인한다.
#   bash scripts/verify/_snapshot.sh <파일 이름(popover.png|window.png|procs.png)> <기대 폭> <기대 높이> [캡처 폴더]
# 시작 상태: 예시 데이터(`--demo` 와 같음), 라이트 모드. 실제 launchd·ps 는 읽지 않는다. macOS 에서만 돈다.
# 결과: 성공 0, 실패면 실패한 단계와 기대·실제를 한 줄로 출력하고 1.
set -u
name="$1"; want_w="$2"; want_h="$3"; out="${4:-}"
cd "$(dirname "$0")/../.." || exit 1
[ "$(uname)" = Darwin ] || { echo "[verify] macOS 가 아니에요(기대: Darwin, 실제: $(uname))"; exit 1; }
swift build -q >/dev/null 2>&1 || { echo "[verify] 빌드 실패(기대: swift build 성공). Fix: swift build 출력을 보세요."; exit 1; }
shot=".work/verify/snapshot"; rm -rf "$shot"; mkdir -p "$shot"
.build/debug/Backstage --snapshot "$shot" >/dev/null 2>&1
png="$shot/$name"
[ -s "$png" ] || { echo "[verify] $name 이 만들어지지 않았어요(기대: $png)"; exit 1; }
w=$(sips -g pixelWidth "$png" 2>/dev/null | awk '/pixelWidth/ {print $2}')
h=$(sips -g pixelHeight "$png" 2>/dev/null | awk '/pixelHeight/ {print $2}')
# 레티나 화면이면 2배로 그려진다
if ! { [ "$w" = "$want_w" ] && [ "$h" = "$want_h" ]; } && ! { [ "$w" = $((want_w*2)) ] && [ "$h" = $((want_h*2)) ]; }; then
  echo "[verify] $name 크기가 달라요(기대: ${want_w}x${want_h} 또는 2배, 실제: ${w}x${h})"; exit 1
fi
size=$(wc -c < "$png" | tr -d ' ')
[ "$size" -gt 20000 ] || { echo "[verify] $name 이 거의 비었어요(기대: 20KB 넘음, 실제: ${size}B)"; exit 1; }
[ -n "$out" ] && { mkdir -p "$out"; cp "$png" "$out/"; }
echo "[verify] $name 통과 (${w}x${h}, ${size}B)"
