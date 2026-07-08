# Pet Again — 기능 검증 체크리스트

> 자동 테스트: `flutter test`  
> 전체 점검: `flutter analyze && flutter test`

---

## 자동 검증 매핑

| 기획 Phase | 기능 | 자동 테스트 |
|-----------|------|------------|
| 0 | JSON 저장/복원 | `pet_storage_test.dart` |
| 0 | PetData 직렬화 | `pet_data_test.dart` |
| 2 | 온보딩 프로필 저장 | `pet_controller_test.dart` → Memorial onboarding |
| 4 | 쓰다듬기/간식/놀기 | `pet_controller_test.dart` → Home interactions |
| 4 | 기분(mood) 계산 | `pet_controller_test.dart` → mood reflects |
| 5 | 편지 전송/필터/삭제/위로 | `pet_controller_test.dart` → Letters |
| 5 | 편지 UI 필터 | `screens_widget_test.dart` → Letters screen |
| 6 | 추억 추가/삭제 | `pet_controller_test.dart` → Memories |
| 6 | 추억 타임라인 UI | `screens_widget_test.dart` → Memories screen |
| 7 | 체크인/7일 차트 | `pet_controller_test.dart` → Check-ins |
| 7 | 마일스톤 자동 해금 | `pet_controller_test.dart` → Healing milestones |
| 7 | 여정 화면 섹션 | `screens_widget_test.dart` → Journey screen |
| 4/7 | 기일 다이얼로그 플래그 | `pet_controller_test.dart` → Special days |
| 8 | 프로필 수정/코기 변형 | `pet_controller_test.dart` → Profile & settings |
| 9 | 오프라인 스탯 감소 | `pet_controller_test.dart` → offline decay |
| 9 | 앱 부트스트랩 | `screens_widget_test.dart` + `widget_test.dart` |
| 1 | 8종 애니메이션 설정 | `pet_controller_test.dart` → Animation config |

---

## 수동 검증 (실기기/에뮬레이터)

에셋이 없으면 코기가 안 보일 수 있습니다. 먼저 실행:

```bash
python tool/generate_placeholders.py
flutter run
```

### Phase 2 — 온보딩
- [ ] 5단계 모두 스와이프/다음으로 진행
- [ ] 이름·날짜·사진·추억·간식·산책 코스 입력 후 완료
- [ ] 앱 재시작 시 온보딩 건너뛰고 홈 진입

### Phase 4 — 홈
- [ ] 코기 스프라이트 애니메이션 재생
- [ ] 간식 → Walk → Sniff 순서
- [ ] 쓰다듬기 → Jump
- [ ] 뛰어놀기 → Run (친밀도 40+)
- [ ] 편지 버튼 → 작성 시트
- [ ] 오늘의 위로 문구 카드 표시
- [ ] 기일 당일 배너 (날짜 맞춰 테스트)
- [ ] 설정 시트 열림

### Phase 5 — 편지
- [ ] 4카테고리 작성 + 추천 문구
- [ ] 필터 칩 동작
- [ ] 편지 탭 → 상세 → 복사 → 삭제
- [ ] 전송 후 위로 답장 다이얼로그

### Phase 6 — 추억
- [ ] FAB로 추억 추가 (사진 포함)
- [ ] 타임라인 탭 → 상세 → 삭제
- [ ] 온보딩 사진·한 줄 표시

### Phase 7 — 여정
- [ ] 감정 체크인 5단계
- [ ] 7일 감정 차트 갱신
- [ ] 마일스톤 달성 축하 다이얼로그
- [ ] 기록 요약 숫자 일치

### Phase 8 — 설정
- [ ] 추모 프로필 수정 저장
- [ ] 꼬리 O/X 전환 + 코기 변경
- [ ] itch.io 링크 열림

---

## 알려진 제한

| 항목 | 상태 |
|------|------|
| 코기 PNG 에셋 | placeholder 또는 itch.io 구매본 필요 |
| 푸시 알림 | 미구현 (기획 범위 외) |
| 클라우드 백업 | 미구현 |
| 설정 내 8종 애니메이션 전체 목록 UI | 홈 칩만 표시 |

---

## 검증 명령어

```bash
# 1. placeholder 에셋 생성 (최초 1회)
python tool/generate_placeholders.py

# 2. 정적 분석
flutter analyze

# 3. 전체 자동 테스트 (현재 40+ 케이스)
flutter test

# 4. 상세 로그
flutter test --reporter expanded
```

*마지막 실행: `flutter analyze` + `flutter test` 통과 시 이 문서와 동기화*
