# Corgi Sprite Assets

**Pixelcave — Animated Welsh Corgi Sprites**  
https://pixelcave.itch.io/animated-corgi-sprite

## 폴더 구조

```
assets/corgi/
├── corgi-asset.png              # 원본 시트 (꼬리 O, 탄색)
├── corgi-asset(notail).png      # 원본 시트 (꼬리 X)
├── tricolorcorgi-asset(tail).png
├── tricolorcorgi-asset(notail).png
├── corgi-asse_CellSize.png      # 셀 크기 참고용 (라벨 포함)
├── with_tail/                   # 앱 사용 — 슬라이스된 8종 애니메이션
├── no_tail/
├── tricolor/with_tail/          # 삼색 코기 (선택)
├── tricolor/no_tail/
└── sheets/                      # 이전 미리보기 시트 (참고용)
```

## 슬라이스 (선택)

앱은 **원본 시트 2장만**으로 애니메이션 재생합니다 (`CorgiAnimationConfig.useAtlas = true`).

별도 PNG가 필요하면:

```bash
python tool/slice_corgi_sheet.py
```

## 앱에서 사용하는 경로

| 설정 | 폴더 |
|------|------|
| 꼬리 O | `assets/corgi/with_tail/corgi_*.png` |
| 꼬리 X | `assets/corgi/no_tail/corgi_*.png` |

## 애니메이션 목록

| 파일 | 프레임 | 앱 동작 |
|------|--------|---------|
| corgi_jump.png | 11 | 쓰다듬기 |
| corgi_idle1.png | 5 | 기본 대기 |
| corgi_idle2.png | 5 | 대기 변형 |
| corgi_sit.png | 9 | 편지 |
| corgi_walk.png | 5 | 간식 |
| corgi_run.png | 8 | 뛰어놀기 |
| corgi_sniff.png | 8 | 킁킁 |
| corgi_sniff_walk.png | 8 | 킁킁 걷기 |

## 크레딧

Pixelcave / Miniyeti (Angry Elk Studio)
