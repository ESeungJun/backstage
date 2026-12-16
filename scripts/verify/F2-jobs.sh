#!/bin/bash
# 예약·상주 작업 표(F2, 실패한 작업이 골라진 상태) 이 예시 데이터로 그려지는지 확인한다. 시작 상태: 예시 데이터, 라이트 모드.
#   bash scripts/verify/F2-jobs.sh [캡처 폴더]
# 크기는 Sources/Backstage/App.swift 의 snapshot() 와 맞춘다.
cd "$(dirname "$0")/../.." || exit 1
bash scripts/verify/_snapshot.sh window.png 1240 720 "${1:-}"
