-- 테스트용 초기 데이터 삽입 스크립트 (DML)

-- 1. 기존 데이터 초기화 (초기화 테스트를 원할 때 실행)
-- TRUNCATE TABLE comments, posts, users RESTART IDENTITY CASCADE;

-- 2. 테스트 사용자 생성 (비밀번호: admin123, user123, user222)
-- 각 사용자의 비밀번호는 werkzeug.security의 generate_password_hash를 통해 생성한 해시값입니다.
INSERT INTO users (username, password_hash) VALUES
('admin', 'scrypt:32768:8:1$tfEag0S8f0Tea7XJ$c5f3e4168c991668f254847a2e50bd950c8d5050920d5f92dcd2a1b7af0da7ac07757e7af487e2abdbffd37c6857eb74807a777c8c090d8d2be223b07441e0ae'),
('user1', 'scrypt:32768:8:1$GTndVqm5Uqxdx4B0$cb26aa543cf86e9d75e90e3e0b479114caff868a7afc6a5ac5e5120d10a826f261d60dcb5a2d715b3123ff18be898467e345ea6812e3f63ed7d98d47ed5be6ac'),
('user2', 'scrypt:32768:8:1$479hjkgkFKPPpJOg$70d36b96e15bea8647b3aca8fa6056420ef4ed894831b206a6ba15133b3b5eb91821432c36295e33b2d0224cf8b609f842341640df14ee0b2f08a4d9f1b0e44c');

-- 3. 테스트용 게시글 생성 (10개 이상 생성하여 페이지네이션 테스트가 가능하도록 구성)
INSERT INTO posts (title, content, image_filename, user_id, created_at) VALUES
('첫 번째 아름다운 우주 풍경', '우주 망원경으로 관측한 밤하늘의 가스 성운 모습입니다. 참 신비롭네요.', 'space1.jpg', 1, CURRENT_TIMESTAMP - INTERVAL '10 hour'),
('오늘 아침 한강 산책길', '아침 일찍 한강에 나가서 러닝을 했습니다. 날씨가 무척 선선하네요.', 'river.jpg', 2, CURRENT_TIMESTAMP - INTERVAL '9 hour'),
('맛있는 수제 버거 맛집 방문기', '유명한 수제 버거 집에서 시그니처 더블 치즈 버거를 먹었습니다. 강추합니다!', 'burger.jpg', 3, CURRENT_TIMESTAMP - INTERVAL '8 hour'),
('조용한 카페에서 독서하기', '오랜만에 주말에 여유롭게 책 한 권 읽으며 커피 한 잔 마셨습니다.', NULL, 1, CURRENT_TIMESTAMP - INTERVAL '7 hour'),
('봄날의 활짝 핀 벚꽃길', '지난 봄에 찍었던 활짝 핀 벚꽃 축제 길입니다. 벌써 그리워지네요.', 'cherry.jpg', 2, CURRENT_TIMESTAMP - INTERVAL '6 hour'),
('귀여운 아기 고양이 사진', '길가다 만난 귀여운 노랑이 길고양이 사진입니다. 개냥이인지 먼저 다가오네요.', 'cat.jpg', 3, CURRENT_TIMESTAMP - INTERVAL '5 hour'),
('제주도 푸른 바다의 해변', '제주도 협재 해수욕장의 에메랄드빛 바다입니다. 힐링이 됩니다.', 'jeju.jpg', 1, CURRENT_TIMESTAMP - INTERVAL '4 hour'),
('파이썬 플라스크 웹 개발 공부 중', '데이터베이스 과제 덕분에 Flask와 PostgreSQL 연동을 제대로 공부하고 있습니다.', NULL, 2, CURRENT_TIMESTAMP - INTERVAL '3 hour'),
('캠핑장에서 구워 먹는 고기 바베큐', '주말에 글램핑 다녀왔습니다. 숯불에 구운 삼겹살은 정말 천국의 맛이었습니다.', 'bbq.jpg', 3, CURRENT_TIMESTAMP - INTERVAL '2 hour'),
('가볍게 떠난 동해 바다 드라이브', '가슴이 답답해서 무작정 동해 바다로 드라이브를 다녀왔습니다. 파도 소리가 좋네요.', 'sea.jpg', 1, CURRENT_TIMESTAMP - INTERVAL '1 hour'),
('포근하고 따뜻한 이불 속 고양이', '날이 쌀쌀해지니까 고양이가 이불 속으로 쏙 들어와서 나오지를 않네요.', 'sleepy_cat.jpg', 2, CURRENT_TIMESTAMP - INTERVAL '30 minute'),
('여름 휴가 계획 짜는 중', '벌써부터 여름 휴가를 갈 생각에 설레네요. 다들 휴가 계획은 어디로 잡으셨나요?', NULL, 3, CURRENT_TIMESTAMP - INTERVAL '10 minute');

-- 4. 게시글에 달린 테스트용 댓글 생성 (특정 게시글에 10개 이상 작성하여 스크롤 작동 테스트 가능하도록 함)
-- 첫 번째 우주 풍경 게시글(id = 1)에 여러 댓글 달기
INSERT INTO comments (content, user_id, post_id, created_at) VALUES
('와, 우주 사진 정말 신비로워요! 고화질로 다운로드받고 싶네요.', 2, 1, CURRENT_TIMESTAMP - INTERVAL '9 hour 50 minute'),
('진짜 멋지네요. 가보고 싶지만 갈 수 없는 곳...', 3, 1, CURRENT_TIMESTAMP - INTERVAL '9 hour 40 minute'),
('우주는 넓고 알아갈 것은 많네요.', 1, 1, CURRENT_TIMESTAMP - INTERVAL '9 hour 30 minute'),
('우와!! 배경화면으로 쓰기 딱 좋습니다.', 2, 1, CURRENT_TIMESTAMP - INTERVAL '9 hour 20 minute'),
('이거 망원경 기종이 어떻게 되나요?', 3, 1, CURRENT_TIMESTAMP - INTERVAL '9 hour 10 minute'),
('엄청나네요... 자연의 신비란!', 1, 1, CURRENT_TIMESTAMP - INTERVAL '9 hour 00 minute'),
('SF 영화의 한 장면 같네요.', 2, 1, CURRENT_TIMESTAMP - INTERVAL '8 hour 50 minute'),
('저도 나중에 망원경 사서 별자리 찍어보고 싶어요.', 3, 1, CURRENT_TIMESTAMP - INTERVAL '8 hour 40 minute'),
('우주의 끝은 어디일까요? 철학적인 생각을 하게 하네요.', 1, 1, CURRENT_TIMESTAMP - INTERVAL '8 hour 30 minute'),
('10번째 댓글! 스크롤이 드디어 생기겠군요.', 2, 1, CURRENT_TIMESTAMP - INTERVAL '8 hour 20 minute'),
('오, 11번째 댓글로 스크롤 영역이 작동하는지 직접 눈으로 확인해 봅시다!', 3, 1, CURRENT_TIMESTAMP - INTERVAL '8 hour 10 minute'),
('우주 최고입니다! 좋은 사진 공유해 주셔서 정말 감사합니다.', 1, 1, CURRENT_TIMESTAMP - INTERVAL '8 hour 00 minute');

-- 다른 게시글에도 기본 댓글 달아주기
INSERT INTO comments (content, user_id, post_id, created_at) VALUES
('러닝 코스가 너무 예쁘네요. 한강 어디쯤인가요?', 1, 2, CURRENT_TIMESTAMP - INTERVAL '8 hour 30 minute'),
('맛있어 보여요!! 매장 상호명 좀 알 수 있을까요?', 2, 3, CURRENT_TIMESTAMP - INTERVAL '7 hour 45 minute'),
('오 역시 치즈버거는 더블이 진리죠!', 1, 3, CURRENT_TIMESTAMP - INTERVAL '7 hour 30 minute'),
('어떤 책 읽고 계신가요? 추천 부탁드려요.', 3, 4, CURRENT_TIMESTAMP - INTERVAL '6 hour 20 minute'),
('벚꽃 진짜 너무 탐스럽게 예쁘네요.', 1, 5, CURRENT_TIMESTAMP - INTERVAL '5 hour 15 minute'),
('크아, 고양이 젤리 만지고 싶네요... 심쿵!', 2, 6, CURRENT_TIMESTAMP - INTERVAL '4 hour 40 minute'),
('바다 색깔 실화인가요? 당장 떠나고 싶네요.', 3, 7, CURRENT_TIMESTAMP - INTERVAL '3 hour 50 minute'),
('열공하십쇼! 파이썬 플라스크 화이팅!', 1, 8, CURRENT_TIMESTAMP - INTERVAL '2 hour 45 minute');
