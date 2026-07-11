# 코기 스프라이트 버그 — 원인 분석 & 수정

> 날짜: 2026-07-10 · 대상: `assets/corgi/corgi2/` + 렌더러

## 증상

| 동작 | 화면에서 보이던 것 |
|------|-------------------|
| 산책 / 뛰기 / 탐색 | 발·꼬리 조각이 얼굴 **앞**에 떠 있음 |
| 쓰다듬기(점프) | 몸통이 **앞·뒤로 갈라져** 보임 |
| 방향 전환 | 몸이 한 칸 **튀는** 느낌 |
| 전반 | 흐릿하거나 레이아웃이 어긋남 |

---

## 원인 (3겹)

### 1. 옆 프레임 bleed (발/꼬리 조각)

원본 시트의 오렌지 박스 간격이 정확히 64px가 아닌 프레임이 있다.  
고정 64px로 자르면 **다음 프레임의 픽셀 일부**가 현재 프레임 오른쪽 끝에 붙는다.

- sniff / sniff_walk 프레임 1·5: 오른쪽 x=57~63에 **~37px** 분리 덩어리
- 좌우 반전(`flipX`) 시 그 조각이 **왼쪽(얼굴 앞)** 으로 이동 → “발이 앞에 보임”

초기 bleed 제거는 **면적 ≤ 24px**만 지워서, 37px 조각은 살아남았다.

### 2. 64px 셀 안 왼쪽 정렬 + flip (몸이 튐)

walk/run/jump 등은 실제 몸 너비가 ~32~38px인데, 64px 셀에 **왼쪽 정렬**로 들어 있었다.

```
[몸통········][     빈 공간 ~30px     ]
0            35                      64
```

`flipX`하면 빈 공간이 왼쪽으로 가서, 화면에서 몸이 **옆으로 점프**한 것처럼 보인다.

### 3. 점프 중간 프레임은 원본이 갈라짐

Pixelcave 점프 시트 프레임 2~9는 공중 동작이라 **앞다리·머리**와 **엉덩이·꼬리**가 한 프레임 안에서 26~29px 떨어져 그려져 있다.  
슬라이스 버그가 아니라 **원본 아트** 특성. 쓰다듬기 반응용으로는 부적합.

### 4. (부가) Transform.scale 레이아웃

`Transform.scale(5)`는 **그리는 크기만** 키우고 레이아웃은 1×로 남긴다.  
말풍선·터치 영역·위치 계산이 어긋날 수 있다.

---

## 수정 방법

### A. 슬라이서 (`tool/slice_corgi2_from_cellsize.py`)

1. **프레임 너비** = 다음 오렌지 박스까지 실제 간격 (겹침 최소화)
2. **bleed 제거** = 본체(가장 큰 connected component)와 **떨어진 덩어리는 전부 삭제** (크기 무관)
3. **content trim** = 투명 여백을 잘라 실제 몸 너비만 스트립에 패킹 → flip 시 빈 공간 점프 제거
4. **점프** = 몸이 한 덩어리인 프레임만 사용 `[0, 1, 1, 10]` → 4프레임 짧은 호프

### B. Dart 설정 (`lib/models/corgi_animation_config.dart`)

재생된 `cell_layout.json`의 `frameWidths`와 동기화.

예: walk `[35,32,32,32,32]`, sniff `[38,37,37,38,37,37,38,38]`, jump `[32,32,32,25]`

### C. 렌더러 (`lib/widgets/sprite_sheet_animation.dart`)

- `frameStripWidths`로 프레임별 X 오프셋 읽기
- 레이아웃 박스 안에 프레임 **가운데 정렬**
- `displayScale`로 **페인트 + 레이아웃을 같이** 정수 배 확대 (`FilterQuality.none`)
- 배회 시 flip: 스프라이트 기본 왼쪽 향 → **오른쪽 이동일 때만** 반전

### D. 검증

- `tool/audit_corgi2_deep.py` — 전 스트립 multi-comp / shard / config 불일치 검사
- `test/corgi_strip_validation_test.dart` — Dart ↔ `cell_layout.json` 일치

---

## 재생성 명령

```bash
python tool/slice_corgi2_from_cellsize.py
python tool/audit_corgi2_deep.py
flutter test
```

앱에서 확인할 때는 **Hot Restart** 필수 (에셋·이미지 캐시).
