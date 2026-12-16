#!/bin/bash
# 메뉴바 요약 패널(F1) 이 예시 데이터로 그려지는지 확인한다. 시작 상태: 예시 데이터, 라이트 모드.
#   bash scripts/verify/F1-popover.sh [캡처 폴더]
# 크기는 Sources/Backstage/PopoverView.swift 의 PopoverView.size 와 맞춘다.
cd "$(dirname "$0")/../.." || exit 1
bash scripts/verify/_snapshot.sh popover.png 420 520 "${1:-}"
