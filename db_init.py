import os
import psycopg2
from dotenv import load_dotenv

# .env 파일 로드
load_dotenv()

def get_db_connection():
    database_url = os.getenv("DATABASE_URL")
    if database_url:
        # DATABASE_URL이 설정되어 있으면 URL 방식으로 접속 (Neon.tech, Supabase 등)
        return psycopg2.connect(database_url)
    else:
        # 개별 설정으로 접속 (로컬 PostgreSQL 등)
        return psycopg2.connect(
            host=os.getenv("DB_HOST", "localhost"),
            port=os.getenv("DB_PORT", "5432"),
            database=os.getenv("DB_NAME", "postgres"),
            user=os.getenv("DB_USER", "postgres"),
            password=os.getenv("DB_PASSWORD", "postgres")
        )

def init_db():
    print("🔄 데이터베이스 연결을 시작합니다...")
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        print("✅ 데이터베이스 연결 성공!")
        
        # 1. schema.sql 실행
        print("⏳ 스키마 생성 중 (schema.sql)...")
        if os.path.exists("schema.sql"):
            with open("schema.sql", "r", encoding="utf-8") as f:
                schema_sql = f.read()
                cursor.execute(schema_sql)
            print("✅ 테이블 생성 완료!")
        else:
            print("❌ schema.sql 파일을 찾을 수 없습니다.")
            return

        # 2. seed.sql 실행
        print("⏳ 초기 샘플 데이터 세팅 중 (seed.sql)...")
        if os.path.exists("seed.sql"):
            with open("seed.sql", "r", encoding="utf-8") as f:
                seed_sql = f.read()
                cursor.execute(seed_sql)
            print("✅ 초기 데이터 삽입 완료!")
        else:
            print("⚠️ seed.sql 파일을 찾을 수 없어 스키마만 생성되었습니다.")

        conn.commit()
        cursor.close()
        conn.close()
        print("🎉 데이터베이스 초기화 및 샘플 데이터 설정이 성공적으로 완료되었습니다!")
        
    except psycopg2.OperationalError as e:
        print("\n❌ 데이터베이스 연결 실패!")
        print("설명: PostgreSQL 서버가 켜져 있는지, 그리고 .env 파일의 정보(호스트, 포트, ID, PW, DB명)가 올바른지 확인해 주세요.")
        print(f"상세 에러 내용: {e}")
    except Exception as e:
        print(f"\n❌ 에러 발생: {e}")

if __name__ == "__main__":
    init_db()
