-- 데이터베이스 스키마 정의 (DDL)

-- 1. 기존 테이블이 존재할 경우 삭제 (순서 주의: 외래키 의존성 때문에 comments -> posts -> users 순으로 삭제)
DROP TABLE IF EXISTS comments;
DROP TABLE IF EXISTS posts;
DROP TABLE IF EXISTS users;

-- 2. 사용자(users) 테이블 생성
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,      -- 사용자 로그인 아이디 (Plain Text 저장 및 고유값)
    password_hash TEXT NOT NULL,                -- 해싱된 비밀번호 저장
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 가입 일시
);

-- 3. 게시글(posts) 테이블 생성
CREATE TABLE posts (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,                -- 게시글 제목
    content TEXT NOT NULL,                      -- 게시글 내용
    image_filename VARCHAR(255),                -- 업로드된 이미지 파일명
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- 작성 일시
    user_id INTEGER NOT NULL,                   -- 작성자 ID (외래키)
    CONSTRAINT fk_post_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. 댓글(comments) 테이블 생성
CREATE TABLE comments (
    id SERIAL PRIMARY KEY,
    content TEXT NOT NULL,                      -- 댓글 내용
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- 작성 일시
    user_id INTEGER NOT NULL,                   -- 작성자 ID (외래키)
    post_id INTEGER NOT NULL,                   -- 게시글 ID (외래키)
    CONSTRAINT fk_comment_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_comment_post FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
);
