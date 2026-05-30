@echo off
:: 한글이 깨지지 않도록 UTF-8 인코딩 설정
chcp 65001 >nul
title AetherSpace 커뮤니티 원클릭 실행 및 자동 설치기

echo ==========================================================
echo   🌌 AetherSpace 커뮤니티 자동 실행 프로그램 (원클릭)
echo ==========================================================
echo.

:: 1. 배치 파일이 있는 현재 디렉터리로 자동으로 이동 (%~dp0 은 배치파일 경로)
cd /d "%~dp0"

:: 2. 가상환경(venv) 미설치 시 자동 구축 시퀀스 작동
if not exist "venv\Scripts\activate.bat" (
    echo [ℹ️ 안내] 최초 실행 감지: 가상환경(venv) 및 패키지를 자동으로 설치합니다.
    echo.
    
    :: 파이썬 존재 여부 확인
    where python >nul 2>nul
    if errorlevel 1 (
        echo [❌ 오류] PC에 Python이 설치되어 있지 않거나 환경 변수(PATH) 등록이 안 되어 있습니다.
        echo Python 3.10 이상을 설치하신 후 다시 실행해 주세요.
        pause
        exit /b
    )
    
    echo 1. 가상환경(venv) 폴더 생성 중...
    python -m venv venv
    if errorlevel 1 (
        echo [❌ 오류] 가상환경 생성 실패!
        pause
        exit /b
    )
    
    echo.
    echo 2. 필요 패키지 설치 진행 중 (Flask, psycopg2 등)...
    echo.
    call venv\Scripts\activate.bat
    python -m pip install --upgrade pip
    pip install -r requirements.txt
    
    :: .env 파일이 없으면 템플릿 복사 생성
    if not exist ".env" (
        copy .env.example .env >nul
        echo.
        echo 3. 설정 파일 생성 완료: .env 파일이 생성되었습니다.
    )
    
    echo.
    echo ==========================================================
    echo  🎉 필수 프로그램 설치가 완료되었습니다!
    echo.
    echo  [⚠️ 중요 - 데이터베이스 설정 단계]
    echo  폴더 안에 새로 생성된 '.env' 파일을 메모장 등으로 여신 후,
    echo  본인의 PostgreSQL 접속 정보(Neon DB 주소 또는 로컬 DB 비번 등)를 입력해 주세요.
    echo.
    echo  데이터베이스 설정을 완료하셨다면, 초기 테이블 생성을 위한
    echo  DB 초기화 스크립트(db_init.py)를 실행하시겠습니까?
    echo ==========================================================
    
    set /p init_db="👉 DB 초기화를 진행하시겠습니까? (Y / N): "
    if /i "%init_db%"=="Y" (
        echo.
        echo ⏳ 데이터베이스 초기화 진행 중...
        python db_init.py
    ) else (
        echo.
        echo ⚠️ DB 초기화를 건너뜁니다. 수동으로 'python db_init.py'를 실행하셔야 연동됩니다.
    )
    echo.
    echo 🚀 이제 모든 준비가 끝났습니다! 서버를 가동합니다.
    echo.
)

:: 3. 가상환경 활성화 및 웹 서버 실행
echo 🚀 가상환경 활성화 및 Flask 백엔드 서버를 구동합니다...
echo.
call venv\Scripts\activate.bat
python app.py

pause
