# 사다리 게임 (Ladder Game)

한국 전통 사다리 게임을 Flutter로 구현한 앱입니다.

## 기능

- **인원 설정**: 2~8명 참가 가능
- **이름 입력**: 참가자 이름과 결과 직접 입력
- **랜덤 사다리 생성**: 매 게임마다 새로운 사다리 생성
- **애니메이션**: 사다리 경로를 따라 이동하는 애니메이션
- **결과 확인**: 개별 또는 전체 공개 모드
- **결과 화면**: 모든 참가자의 최종 결과 요약

## 화면 구성

```
홈 화면 → 설정 화면 → 게임 화면 → 결과 화면
```

## 게임 방법

1. **설정 화면**에서 참가 인원(2~8명)을 선택합니다
2. 각 참가자 이름과 결과를 입력합니다
3. **시작!** 버튼을 눌러 게임을 시작합니다
4. **게임 화면**에서 원하는 참가자 이름을 탭합니다
5. 사다리 경로 애니메이션이 실행되고 결과가 표시됩니다
6. **전체 공개** 버튼으로 모든 결과를 한번에 확인할 수 있습니다
7. **결과 보기**로 최종 결과 화면으로 이동합니다

## 실행 방법

```bash
flutter pub get
flutter run
```

## 기술 스택

- Flutter 3.x
- Dart 3.x
- `CustomPainter` 기반 사다리 렌더링
- `AnimationController` + `CurvedAnimation`으로 경로 애니메이션
- Material Design 3

## 프로젝트 구조

```
lib/
├── main.dart              # 앱 진입점
├── models/
│   └── ladder_model.dart  # 사다리 생성 및 경로 계산 로직
├── screens/
│   ├── home_screen.dart   # 홈 화면
│   ├── setup_screen.dart  # 설정 화면
│   ├── game_screen.dart   # 게임 화면
│   └── result_screen.dart # 결과 화면
└── widgets/
    └── ladder_painter.dart # CustomPainter 사다리 그리기
```
