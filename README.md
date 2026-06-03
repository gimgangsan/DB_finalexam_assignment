# 🌌 AetherSpace - PostgreSQL 연동 사진 공유 커뮤니티

본 프로젝트는 데이터베이스(DBMS)와 웹 서비스의 연동 메커니즘을 학습하기 위해 설계된 **PostgreSQL 기반의 사진 공유 커뮤니티(Photo Board with Comments)** 웹 서비스입니다.

---

## 🏃 퀵 스타트 가이드 (구동 방법)

> [!IMPORTANT]
> **[필수 요구사항]** 본 프로젝트를 정상 구동하기 위해서는 시스템에 **Python 3.10 이상**이 사전에 설치되어 있어야 하며 환경 변수(PATH)가 정상 등록되어 있어야 합니다.

조교님/교수님의 채점 편의성을 위해 **원클릭 구동기**가 운영체제별로 동봉되어 있습니다.

### 1. **본인 컴퓨터의 OS에 맞는 자동 실행 파일 작동**

#### 💻 Windows 사용자 (더블클릭 실행)
- 폴더 내부의 **[`run.bat`](run.bat)** 파일을 마우스로 **더블클릭**하여 실행합니다.
- 최초 실행 시 자동으로 가상환경(`venv`)을 생성하고 필요 패키지(`Flask`, `psycopg2-binary` 등)를 격리 설치해 줍니다.
- 실행 창의 안내에 따라 **`Y` 키**를 누르면 초기 샘플 데이터 구축(테이블 생성 및 테스트용 글/댓글 주입)까지 1초 만에 자동 세팅됩니다.
- 연동이 끝나는 즉시 기본 웹 브라우저가 자동으로 켜지며 `http://localhost:5000` 화면을 스스로 띄워줍니다.

#### 🍏 macOS / Linux 사용자 (터미널 실행)
- 터미널을 열고 본 과제 폴더 경로로 이동한 뒤, 아래 명령어를 실행하여 **[`run.sh`](run.sh)** 스크립트를 가동합니다.
  ```bash
  # 1. 실행 권한 부여 (최초 1회)
  chmod +x run.sh
  
  # 2. 스크립트 실행
  ./run.sh
  ```
  *(또는 단순히 `bash run.sh` 명령어를 입력해 가동하실 수도 있습니다.)*

---

### 2. **간단한 회원가입 또는 미리 만들어진 테스트 계정 로그인**
- 로그인 화면이 나타나면 즉석에서 회원가입을 하여 접속하거나, 아래의 미리 생성된 고품격 시연용 계정을 사용해 즉시 로그인하실 수 있습니다.
- **테스트 관리자 계정**: 아이디 `admin` / 비밀번호 `admin123`
- **테스트 일반 계정**: 아이디 `user1` / 비밀번호 `user123`
- *(시연 계정으로 접속하여 첫 번째 '우주 풍경' 게시글을 클릭하면 10개 이상의 댓글이 적재되어 우아하게 스크롤바가 도는 시연 화면을 즉시 보실 수 있습니다.)*

---

## 🛠️ 기술 스택 및 프로젝트 구성

- **Backend**: Python 3.14+ / Flask
- **Database**: PostgreSQL (Neon.tech 무료 클라우드 DB 연동 완료, `.env`에 내장)
- **Database Driver**: `psycopg2-binary` (과제 학습을 위해 ORM 없이 **Raw SQL** 직접 사용)
- **Frontend**: HTML5, Vanilla CSS (Glassmorphism, Neon Dark 테마), Vanilla JavaScript
- **구동 환경**: Windows 호환 배치 파일 (`run.bat`) 및 macOS/Linux 호환 쉘 스크립트 (`run.sh`) 동봉

### 📁 프로젝트 폴더 구조
```
데베과제/
│  app.py               # Flask 웹 애플리케이션 메인 백엔드 파일
│  db_init.py           # DB 테이블 생성 및 초기 데이터 삽입 자동화 스크립트
│  schema.sql           # 데이터베이스 테이블 DDL 정의서 (릴레이션 설계)
│  seed.sql             # 테스트 및 시연용 풍부한 샘플 데이터 (DML)
│  requirements.txt     # 설치가 필요한 파이썬 라이브러리 목록
│  .env                 # 데이터베이스 접속 정보 설정 파일 (깃허브 공유 포함)
│  .env.example         # .env 설정 가이드 파일
│  .gitignore           # 깃허브 업로드 제외 항목 (가상환경 venv 등 격리)
│  run.bat              # Windows용 원클릭 자동화 실행 배치 파일
│  run.sh               # macOS / Linux용 자동화 실행 쉘 스크립트
│  데베과제_발표자료.pptx  # 데이터베이스 과제용 고품격 발표 자료
├─static/
│  ├─css/
│  │    style.css       # 미려한 네온 퍼플 다크 테마 디자인 시트
│  └─uploads/           # 사용자가 업로드한 사진들이 저장되는 디렉터리
└─templates/
        base.html       # 웹 서비스 레이아웃 공통 뼈대 (Jinja2)
        login.html      # 로그인 / 회원가입 페이지 (첫 화면)
        index.html      # 게시판 목록 조회 및 페이지네이션 페이지
        create_post.html# 사진 및 게시글 등록 작성 폼 페이지
        post_detail.html# 게시글 상세 및 댓글 목록/작성 페이지
```

---

## 💾 데이터베이스 릴레이션 및 ERD

```
  [ users ] 1  ───  N [ posts ]
      │                   │
      │ 1                 │ 1
      └─────────┬─────────┘
                │ N
           [ comments ]
```

- **`users` (사용자)**: `id`(PK), `username`(UK), `password_hash`, `created_at`
- **`posts` (게시글)**: `id`(PK), `title`, `content`, `image_filename`, `created_at`, `user_id`(FK)
  - `user_id`를 통해 `users.id`를 참조하는 1:N 관계입니다.
- **`comments` (댓글)**: `id`(PK), `content`, `created_at`, `user_id`(FK), `post_id`(FK)
  - `user_id` -> `users.id`, `post_id` -> `posts.id`를 각각 참조하는 N:M 관계의 중개 역할을 겸하는 1:N 관계 구조입니다.
  - 작성자 탈퇴나 게시글 삭제 시 무결성을 위해 `ON DELETE CASCADE` 제약조건이 설정되어 데이터 정합성을 강제합니다.

---

## 💡 과제 평가 항목 대응 핵심 SQL 쿼리 목록

### A. 회원가입 및 패스워드 검증
```sql
-- 1. 회원 정보 등록 (비밀번호는 해시 변환 후 바인딩)
INSERT INTO users (username, password_hash) VALUES (%s, %s);

-- 2. 로그인 확인 시 아이디 조회
SELECT id, username, password_hash FROM users WHERE username = %s;
```

### B. 페이지네이션을 포함한 게시판 목록 조회 (INNER JOIN 및 페이징)
```sql
-- 1. 전체 게시물 개수 계산 (전체 페이지 수 산출용)
SELECT COUNT(*) FROM posts;

-- 2. LIMIT와 OFFSET 및 테이블 JOIN을 활용한 페이지별 조회
SELECT p.id, p.title, p.created_at, u.username 
FROM posts p
JOIN users u ON p.user_id = u.id
ORDER BY p.created_at DESC
LIMIT %s OFFSET %s;
```

### C. 게시물 상세 및 작성자 정보
```sql
SELECT p.id, p.title, p.content, p.image_filename, p.created_at, p.user_id, u.username
FROM posts p
JOIN users u ON p.user_id = u.id
WHERE p.id = %s;
```

### D. 1:N 관계 댓글 리스트 및 작성자 정보 결합 조회 (WHERE 필터와 정렬)
```sql
SELECT c.id, c.content, c.created_at, u.username
FROM comments c
JOIN users u ON c.user_id = u.id
WHERE c.post_id = %s
ORDER BY c.created_at ASC;
```
