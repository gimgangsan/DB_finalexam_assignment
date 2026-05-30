import os
import math
from datetime import datetime
from flask import Flask, render_template, request, redirect, url_for, session, flash
import psycopg2
from psycopg2.extras import DictCursor
from werkzeug.security import generate_password_hash, check_password_hash
from werkzeug.utils import secure_filename
from dotenv import load_dotenv

# .env 환경변수 로드
load_dotenv()

app = Flask(__name__)
# Flask 세션을 구동하기 위한 암호화 키 설정 (.env에서 읽거나 기본값 사용)
app.secret_key = os.getenv("SECRET_KEY", "aether-community-secret-key-123456789")

# 사진 업로드를 저장할 static/uploads 폴더 경로 설정 및 자동 생성
UPLOAD_FOLDER = os.path.join(app.root_path, 'static', 'uploads')
os.makedirs(UPLOAD_FOLDER, exist_ok=True)
app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER
app.config['MAX_CONTENT_LENGTH'] = 16 * 1024 * 1024  # 최대 파일 업로드 크기: 16MB

# 허용하는 이미지 확장자 검사
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'webp'}

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

# 데이터베이스 연결 커넥션 헬퍼 함수
def get_db_connection():
    database_url = os.getenv("DATABASE_URL")
    if database_url:
        # 클라우드 PostgreSQL (Neon, Supabase 등) 연결
        return psycopg2.connect(database_url)
    else:
        # 로컬 PostgreSQL 연결
        return psycopg2.connect(
            host=os.getenv("DB_HOST", "localhost"),
            port=os.getenv("DB_PORT", "5432"),
            database=os.getenv("DB_NAME", "postgres"),
            user=os.getenv("DB_USER", "postgres"),
            password=os.getenv("DB_PASSWORD", "postgres")
        )

# ----------------------------------------------------
# 1. 로그인 및 회원가입 라우트 (요구사항 1, 2)
# ----------------------------------------------------
@app.route('/login', methods=['GET', 'POST'])
def login():
    # 이미 로그인한 상태라면 메인 게시글 목록으로 리다이렉트
    if 'user_id' in session:
        return redirect(url_for('index'))

    if request.method == 'POST':
        action = request.form.get('action') # 'login' 또는 'register' 구분
        username = request.form.get('username', '').strip()
        password = request.form.get('password', '')

        if not username or not password:
            flash("아이디와 비밀번호를 모두 입력해 주세요.", "error")
            return render_template('login.html')

        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=DictCursor)

        if action == 'register':
            # [회원가입 처리]
            try:
                # 아이디 중복 여부 확인
                cur.execute("SELECT id FROM users WHERE username = %s", (username,))
                if cur.fetchone():
                    flash("이미 존재하는 아이디입니다.", "error")
                    return render_template('login.html')

                # 비밀번호 해시 암호화 (요구사항 1: 비밀번호는 해시로 저장)
                hashed_pw = generate_password_hash(password)
                
                # 회원 등록 쿼리 (단일 트랜잭션 수행)
                cur.execute(
                    "INSERT INTO users (username, password_hash) VALUES (%s, %s)",
                    (username, hashed_pw)
                )
                conn.commit()
                flash("회원가입이 완료되었습니다! 로그인해 주세요.", "success")
            except Exception as e:
                conn.rollback()
                flash(f"회원가입 오류: {str(e)}", "error")
            finally:
                cur.close()
                conn.close()
            
            return render_template('login.html')

        else:
            # [로그인 처리] (요구사항 1: 아이디는 플레인 텍스트, 비밀번호는 해시 검증)
            cur.execute("SELECT id, username, password_hash FROM users WHERE username = %s", (username,))
            user = cur.fetchone()
            cur.close()
            conn.close()

            if user and check_password_hash(user['password_hash'], password):
                # 로그인 성공 시 세션 저장
                session['user_id'] = user['id']
                session['username'] = user['username']
                return redirect(url_for('index'))
            else:
                flash("아이디 또는 비밀번호가 올바르지 않습니다.", "error")

    return render_template('login.html')

@app.route('/logout')
def logout():
    session.clear()
    flash("로그아웃되었습니다.", "success")
    return redirect(url_for('login'))

# ----------------------------------------------------
# 2. 게시글 목록 라우트 (요구사항 2, 3 - 목록 조회 및 페이지네이션)
# ----------------------------------------------------
@app.route('/')
def index():
    # 로그인 체크: 로그인되어 있지 않다면 로그인 화면으로 리다이렉트 (요구사항 2)
    if 'user_id' not in session:
        return redirect(url_for('login'))

    # 페이지네이션 변수 파싱 (요구사항 3: 10, 30, 50개 단위 페이징)
    try:
        page = int(request.args.get('page', 1))
        if page < 1: page = 1
    except ValueError:
        page = 1

    try:
        per_page = int(request.args.get('per_page', 10))
        if per_page not in [10, 30, 50]:
            per_page = 10  # 유효하지 않은 값이면 기본 10개로 설정
    except ValueError:
        per_page = 10

    conn = get_db_connection()
    cur = conn.cursor(cursor_factory=DictCursor)

    try:
        # 게시글 총 개수 카운트 (전체 페이지 수 계산 목적)
        cur.execute("SELECT COUNT(*) FROM posts")
        total_posts = cur.fetchone()[0]
        total_pages = math.ceil(total_posts / per_page)
        if total_pages == 0:
            total_pages = 1

        # 현재 페이지 번호가 총 페이지 수를 초과하지 않도록 안전장치 설정
        if page > total_pages:
            page = total_pages

        # OFFSET 계산
        offset = (page - 1) * per_page

        # 게시글 및 작성자 정보 조회 (JOIN 연산 수행) (요구사항 3: 제목, 작성자 아이디, 작성시간)
        # 데이터베이스의 핵심 개념인 JOIN을 활용합니다.
        cur.execute("""
            SELECT p.id, p.title, p.created_at, u.username 
            FROM posts p
            JOIN users u ON p.user_id = u.id
            ORDER BY p.created_at DESC
            LIMIT %s OFFSET %s
        """, (per_page, offset))
        posts = cur.fetchall()

    except Exception as e:
        posts = []
        total_pages = 1
        flash(f"게시글 조회 중 오류가 발생했습니다: {str(e)}", "error")
    finally:
        cur.close()
        conn.close()

    return render_template(
        'index.html',
        posts=posts,
        page=page,
        per_page=per_page,
        total_pages=total_pages,
        total_posts=total_posts
    )

# ----------------------------------------------------
# 3. 게시글 작성 라우트 (요구사항 4 - 제목, 내용, 사진 업로드)
# ----------------------------------------------------
@app.route('/post/new', methods=['GET', 'POST'])
def create_post():
    if 'user_id' not in session:
        return redirect(url_for('login'))

    if request.method == 'POST':
        title = request.form.get('title', '').strip()
        content = request.form.get('content', '').strip()
        
        if not title or not content:
            flash("제목과 내용을 모두 입력해 주세요.", "error")
            return render_template('create_post.html')

        # 사진 파일 처리 (요구사항 4: 사진 업로드)
        image_filename = None
        if 'image' in request.files:
            file = request.files['image']
            if file and file.filename != '' and allowed_file(file.filename):
                # 안전한 파일명 생성 및 고유 이름 설정을 위해 타임스탬프 결합
                original_filename = secure_filename(file.filename)
                timestamp = datetime.now().strftime("%Y%m%d%H%M%S")
                image_filename = f"{timestamp}_{original_filename}"
                
                # 파일 저장
                file.save(os.path.join(app.config['UPLOAD_FOLDER'], image_filename))

        # 데이터베이스 삽입
        conn = get_db_connection()
        cur = conn.cursor()
        try:
            cur.execute("""
                INSERT INTO posts (title, content, image_filename, user_id)
                VALUES (%s, %s, %s, %s)
            """, (title, content, image_filename, session['user_id']))
            conn.commit()
            flash("게시글이 성공적으로 작성되었습니다!", "success")
            return redirect(url_for('index'))
        except Exception as e:
            conn.rollback()
            flash(f"게시글 저장 오류: {str(e)}", "error")
        finally:
            cur.close()
            conn.close()

    return render_template('create_post.html')

# ----------------------------------------------------
# 4. 게시글 상세 및 댓글 라우트 (요구사항 4, 5 - 상세조회 및 댓글 목록)
# ----------------------------------------------------
@app.route('/post/<int:post_id>')
def post_detail(post_id):
    if 'user_id' not in session:
        return redirect(url_for('login'))

    conn = get_db_connection()
    cur = conn.cursor(cursor_factory=DictCursor)

    try:
        # 1. 게시글 상세 내용과 작성자 가져오기 (JOIN 사용)
        cur.execute("""
            SELECT p.id, p.title, p.content, p.image_filename, p.created_at, p.user_id, u.username
            FROM posts p
            JOIN users u ON p.user_id = u.id
            WHERE p.id = %s
        """, (post_id,))
        post = cur.fetchone()

        if not post:
            flash("해당 게시글이 존재하지 않습니다.", "error")
            return redirect(url_for('index'))

        # 2. 해당 게시글에 달린 댓글 목록 가져오기 (JOIN 사용) (요구사항 5: 내용, 작성자 아이디, 작성시간)
        cur.execute("""
            SELECT c.id, c.content, c.created_at, u.username
            FROM comments c
            JOIN users u ON c.user_id = u.id
            WHERE c.post_id = %s
            ORDER BY c.created_at ASC
        """, (post_id,))
        comments = cur.fetchall()

    except Exception as e:
        flash(f"데이터 로딩 중 오류가 발생했습니다: {str(e)}", "error")
        return redirect(url_for('index'))
    finally:
        cur.close()
        conn.close()

    return render_template('post_detail.html', post=post, comments=comments)

# ----------------------------------------------------
# 5. 댓글 작성 라우트 (요구사항 6)
# ----------------------------------------------------
@app.route('/post/<int:post_id>/comment', methods=['POST'])
def create_comment(post_id):
    if 'user_id' not in session:
        return redirect(url_for('login'))

    content = request.form.get('content', '').strip()

    if not content:
        flash("댓글 내용을 입력해 주세요.", "error")
        return redirect(url_for('post_detail', post_id=post_id))

    conn = get_db_connection()
    cur = conn.cursor()

    try:
        # 댓글 삽입 트랜잭션 수행 (요구사항 6)
        cur.execute("""
            INSERT INTO comments (content, user_id, post_id)
            VALUES (%s, %s, %s)
        """, (content, session['user_id'], post_id))
        conn.commit()
    except Exception as e:
        conn.rollback()
        flash(f"댓글 저장 중 오류가 발생했습니다: {str(e)}", "error")
    finally:
        cur.close()
        conn.close()

    return redirect(url_for('post_detail', post_id=post_id))


if __name__ == '__main__':
    # 디버그 모드를 사전 활성화하여 Werkzeug 환경변수 매핑이 정상 작동하도록 보장
    app.debug = True
    
    import webbrowser
    # Flask 디버그 모드의 오토 리로더 프로세스 이중 실행으로 인해 브라우저 창이 2개 뜨는 현상 방지
    # WERKZEUG_RUN_MAIN이 "true"인 실제 서버 구동 프로세스 시점에만 브라우저를 1회 안전하게 실행합니다.
    if os.environ.get("WERKZEUG_RUN_MAIN") == "true":
        webbrowser.open('http://localhost:5000')
        
    # Flask 서버 실행 (로컬호스트 5000번 포트)
    app.run(host='0.0.0.0', port=5000)
