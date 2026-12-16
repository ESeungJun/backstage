#!/bin/bash
# 실행 중인 프로그램 캐릭터 무대(F6, 움직임 멈춘 그림) 이 예시 데이터로 그려지는지 확인한다. 시작 상태: 예시 데이터, 라이트 모드.
#   bash scripts/verify/F6-procs.sh [캡처 폴더]
# 크기는 Sources/Backstage/App.swift 의 snapshot() 와 맞춘다.
cd "$(dirname "$0")/../.." || exit 1
bash scripts/verify/_snapshot.sh procs.png 1240 720 "${1:-}"
