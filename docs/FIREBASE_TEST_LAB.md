# Firebase Test Lab 로보(Robo) 테스트 설정 가이드

Firebase Test Lab의 **무료(Spark) 플랜**으로 하루 최대 **가상 기기 10회 / 실물 기기 5회**까지 무료로 자동 랜덤 터치·크래시·ANR·스크린샷 검증을 실행할 수 있습니다.

## 1. 콘솔에서 바로 실행 (가장 빠른 방법, 코드 설정 불필요)
1. GitHub Actions `Build Android APK` 실행 결과에서 `metal-hero-adventure-apk`를 다운로드해 압축을 풉니다.
2. [Firebase 콘솔](https://console.firebase.google.com/) → 프로젝트 선택 → **Release & Monitor → Test Lab**으로 이동합니다.
3. **테스트 실행 → Robo 테스트** 선택 후 `metal-hero-adventure.apk`를 업로드합니다.
4. 테스트 기기에서 **가로(Landscape) 모드**, 스마트폰(6인치급) 1대 + 태블릿 1대를 선택해 실행합니다.
5. 결과 리포트에서 **크래시·ANR 유무, 화면 스크린샷, 성능(CPU/메모리/프레임)**을 확인합니다.

## 2. GitHub Actions 자동 연동 (`.github/workflows/firebase-robo-test.yml`)
1. Google Cloud 콘솔에서 `Cloud Testing API`와 `Cloud Tool Results API`를 활성화합니다.
2. 서비스 계정(역할: `Firebase Test Lab Admin`, `Storage Admin`)을 생성하고 JSON 키를 발급합니다.
3. GitHub 저장소 **Settings → Secrets and variables → Actions**에 아래 2개 시크릿을 등록합니다:
   - `FIREBASE_PROJECT_ID`: Firebase 프로젝트 ID
   - `GCP_SA_KEY`: 발급한 서비스 계정 JSON 키 전체 내용
4. GitHub **Actions → Firebase Test Lab Robo Test → Run workflow**를 눌러 실행합니다.
