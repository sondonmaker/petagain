# Pet Again

떠난 반려견을 기억하고, 마음을 천천히 정리하는 Flutter 앱.

> 전체 기획안 및 구현 체크리스트: [`docs/PLANNING.md`](docs/PLANNING.md)  
> **v2 업그레이드 기획안 (펫로스 전문 관점):** [`docs/PLANNING_V2.md`](docs/PLANNING_V2.md)  
> 기능 검증 체크리스트: [`docs/VERIFICATION.md`](docs/VERIFICATION.md)

## 에셋

[Pixelcave — Animated Welsh Corgi Sprites](https://pixelcave.itch.io/animated-corgi-sprite)

코기 아바타는 추억 속 동반자로, 홈 화면에서 함께합니다.

## 핵심 기능

### 펫로스 온보딩
- 아이 이름, 태어난 날, 떠난 날
- 사진 & 추억 한 줄
- 코기 아바타 선택 (꼬리 O/X)

### 4개 탭
| 탭 | 기능 |
|----|------|
| **홈** | 코기 아바타, 간식·쓰다듬기·뛰어놀기·편지, 감정 체크인 배너 |
| **편지** | 그리움·미안함·고마움·일상 카테고리별 무지개다리 편지 |
| **추억** | 사진·에피소드 아카이브, 함께한 날 기록 |
| **여정** | 치유 마일스톤, 감정 체크인, 기일/생일 안내 |

### 치유 여정 마일스톤
첫 편지 → 7일 → 30일 → 49일 → 100일 → 1주년

## 실행

```bash
flutter pub get
flutter run
```
