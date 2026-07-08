# Pet Again — 제품 기획안 & 구현 체크리스트

> **한 줄 정의:** 떠난 반려견을 기억하고, 편지·추억·치유 여정을 통해 펫로스를 함께 걷는 앱  
> **에셋:** [Pixelcave Animated Welsh Corgi Sprites](https://pixelcave.itch.io/animated-corgi-sprite) (32×28px, 8종 애니메이션)

---

## Phase 0 — 프로젝트 기반

- [x] Flutter 프로젝트 구성
- [x] `shared_preferences` 로컬 저장
- [x] `image_picker` 사진 선택
- [x] 에셋 폴더 구조 (`with_tail` / `no_tail` / `sheets`)
- [x] 스프라이트 시트 슬라이스 스크립트 (`tool/slice_corgi_sheet.py`)

---

## Phase 1 — 코기 아바타 & 스프라이트 (다마고치 엔진)

- [x] `SpriteSheetAnimation` 위젯 (프레임 단위 재생)
- [x] `FilterQuality.none` 도트 선명도 유지
- [x] 8종 애니메이션 설정 (`CorgiAnimationConfig`)
  - [x] Jump (11f) — 1회 재생
  - [x] Idle1 (5f) — 기본 대기
  - [x] Idle2 (5f) — 대기 변형
  - [x] Sit (9f) — 1회 재생
  - [x] Walk (5f) — 이동
  - [x] Run (8f) — 이동
  - [x] Sniff (8f) — 1회 재생
  - [x] Sniff walk (8f) — 이동
- [x] 꼬리 O / 꼬리 X 변형
- [x] 좌우 반전 (`flipX`)
- [x] 잔디밭 위 좌우 이동 (`PetStage`)
- [x] 그림자 / 말풍선 / 하트 이펙트
- [x] `PetController` 상태 머신 (기분·방치·랜덤 행동)

---

## Phase 2 — 펫로스 온보딩

- [x] 5단계 PageView 온보딩
  - [x] Step 0: 환영 ("떠난 아이를 기억하는 공간")
  - [x] Step 1: 아이 이름
  - [x] Step 2: 태어난 날 / 떠난 날
  - [x] Step 3: 대표 사진 + 추억 한 줄 + 좋아하던 간식·산책 코스 (선택)
  - [x] Step 4: 코기 아바타 (꼬리 O/X) 미리보기
- [x] `completeMemorialOnboarding()` 저장
- [x] 함께한 날 / 떠난 지 N일 계산
- [x] 좋아하던 간식·산책 코스 입력 (선택)

---

## Phase 3 — 메인 네비게이션 (4탭)

- [x] `MainShell` 하단 탭
  - [x] 홈
  - [x] 편지
  - [x] 추억
  - [x] 여정

---

## Phase 4 — 홈 탭

- [x] 상단 `StatusBar` (사진, 이름, 날짜, 게이지, 기분)
- [x] 코기 무대 + 인터랙션
  - [x] 간식 (Walk → Sniff) — "좋아하던 간식"
  - [x] 쓰다듬기 (Jump)
  - [x] 뛰어놀기 (Run)
  - [x] 편지 (Sit)
- [x] 오늘 감정 체크인 배너
- [x] 시간대별 / 기일 배경
- [x] 설정 버튼
- [x] 오늘의 위로 문구 카드 (`DailyAffirmationCard`)
- [x] 기일 당일 홈 배너 (`MemorialDayBanner`)
- [x] 기일/생일 앱 진입 시 기념 다이얼로그 (`showMemorialDayDialog`)

---

## Phase 5 — 편지 탭 (무지개다리)

- [x] 카테고리 4종
  - [x] 그리움 / 미안함 / 고마움 / 일상
- [x] 카테고리별 추천 문구
- [x] 편지 작성 시트
- [x] 편지 목록
- [x] 첫 편지 마일스톤 연동
- [x] 카테고리 필터 (`FilterChip`)
- [x] 편지 상세 보기 (`letter_detail_sheet.dart`)
- [x] 편지 복사 (클립보드)
- [x] 편지 삭제
- [x] 전송 후 위로 답장 표시 (`showComfortReplyDialog`)

---

## Phase 6 — 추억 탭

- [x] 추억 추가 (제목, 내용, 날짜, 사진)
- [x] 온보딩 대표 사진·한 줄 표시
- [x] 함께한 N일 표시
- [x] 추억 목록
- [x] 추억 상세 보기 (`memory_detail_sheet.dart`)
- [x] 추억 삭제
- [x] 날짜순 타임라인 UI (세로 라인 + 도트)

---

## Phase 7 — 여정 탭 (치유)

- [x] 떠난 지 N일 표시
- [x] 치유 마일스톤 6단계
  - [x] 첫 편지 / 7일 / 30일 / 49일 / 100일 / 1주년
- [x] 달성 / 미달성 구분
- [x] 감정 체크인 (5단계)
- [x] 기일·생일 안내 카드
- [x] 기록 요약 (편지·추억·체크인 수)
- [x] 최근 7일 감정 차트 (`MoodChart`)
- [x] 체크인 히스토리 목록
- [x] 마일스톤 달성 축하 다이얼로그 (`showMilestoneCelebrationDialog`)

---

## Phase 8 — 설정 & 프로필

- [x] 코기 타입 변경
- [x] 애니메이션 목록 안내
- [x] 추모 프로필 수정 (이름·날짜·사진·추억·간식) (`memorial_profile_edit_sheet.dart`)
- [x] 에셋 크레딧 (Pixelcave itch.io)

---

## Phase 9 — 데이터 & 품질

- [x] `PetData` JSON 직렬화
- [x] 자동 저장 (debounce)
- [x] 오프라인 복귀 시 스탯 감소
- [x] 위젯 테스트
- [x] 기획안 체크리스트와 코드 동기화 (`docs/PLANNING.md`)

---

## 애니메이션 ↔ 기능 매핑 (참고)

| 애니메이션 | 트리거 |
|-----------|--------|
| Idle1/2 | 기본 대기, 12초 교대 |
| Jump | 쓰다듬기, 터치, 행복 시 랜덤 |
| Sit | 편지, 심심할 때 |
| Walk | 간식 |
| Run | 뛰어놀기, 행복 시 |
| Sniff | 배고픔, 간식 후 |
| Sniff walk | 배고픔·행복·평온 랜덤 |

---

## 향후 확장 (범위 외)

- [ ] 푸시 알림 (기일·체크인 리마인더)
- [ ] 클라우드 백업 / 계정 동기화
- [ ] 다국어 지원

---

*마지막 업데이트: 2026-07-07 — Phase 0~9 구현 완료*
