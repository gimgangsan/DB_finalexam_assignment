#!/bin/bash

# 1. 배치 파일이 위치한 현재 작업 디렉터리로 이동
cd "$(dirname "$0")"

echo "=========================================================="
echo "  🌌 AetherSpace 커뮤니티 원클릭 실행기 (macOS / Linux)"
echo "=========================================================="
echo

# 2. 가상환경(venv) 존재 여부 검사 및 활성화
if [ -d "venv" ]; then
    echo "[1/2] 가상환경(venv) 활성화 중..."
    source venv/bin/activate
elif [ -d ".venv" ]; then
    echo "[1/2] 가상환경(.venv) 활성화 중..."
    source .venv/bin/activate
else
    echo "[❌ 오류] venv 가상환경 폴더를 찾을 수 없습니다."
    echo "아래 명령어를 터미널에 입력하여 가상환경을 구축하고 라이브러리를 설치해 주세요."
    echo "--------------------------------------------------------"
    echo "  python3 -m venv venv"
    echo "  source venv/bin/activate"
    echo "  pip install -r requirements.txt"
    echo "--------------------------------------------------------"
    echo
    read -n 1 -s -r -p "계속하려면 아무 키나 누르십시오 . . ."
    exit 1
fi

# 3. Flask 웹 서버 구동
echo "[2/2] Flask 웹 서버 구동 중..."
echo
# macOS/Linux 환경에서는 파이썬 실행 명령어가 주로 python3 입니다.
python3 app.py

read -n 1 -s -r -p "계속하려면 아무 키나 누르십시오 . . ."
