# 빌드 & 배포

## 프로그램 위치 한눈에

| 구분 | 경로 |
|---|---|
| **정본 저장소** (커밋은 여기서) | `C:\Users\SDF_GARMIN2\garmin-pos-system` |
| 안드로이드 앱 소스 (garminPos) | `garmin-pos-system\garminpos-app\app\src\main\java\com\example\garminpos\` |
| SN 수신기 소스 (정본) | `garmin-pos-system\sn-server\SnServer.java`, `ScanFormat.java` |
| SN 수신기 빌드 작업 폴더 | `C:\Users\SDF_GARMIN2\sn-capture\laptop\` |
| SN 수신기 설치본 (실제 실행되는 것) | `C:\Users\SDF_GARMIN2\SnServer\SnServer.exe` |
| ⚠️ `C:\Users\SDF_GARMIN2\garminPos` | 소스 없는 빈 껍데기 (옛 잔재) — 수정하지 말 것 |

> SN 수신기 소스는 **두 곳에 같은 파일**이 있다: 정본(`garmin-pos-system\sn-server`)과
> 빌드 작업 폴더(`sn-capture\laptop`). 수정하면 두 곳 모두 반영할 것 (커밋은 정본에서만).

---

## 1. SN 수신기 (자바 프로그램) 수정 → 배포

빌드 작업 폴더 `C:\Users\SDF_GARMIN2\sn-capture\laptop` 의 배치파일 3개:

| 스크립트 | 용도 |
|---|---|
| `run.bat` | 컴파일 + 즉시 실행 (배포 없이 동작 확인용) |
| `deploy-jar.bat` | **코드만 수정했을 때** — 컴파일 → jar → 실행중인 수신기 종료 → jar 교체 → 재시작. 이거 하나면 끝 |
| `make-app.bat` | **앱 전체 재빌드** (아이콘, JVM 옵션, 자바 버전 변경 시) — jpackage 로 `dist-app\SnServer` 생성 |

### 일반적인 수정 순서
1. `sn-capture\laptop\SnServer.java` 수정
2. `run.bat` 으로 동작 확인
3. `deploy-jar.bat` 실행 → 완료
4. 같은 수정을 `garmin-pos-system\sn-server\SnServer.java` 에도 반영하고 커밋

### make-app.bat 로 전체 재빌드했을 때 설치 방법
`SnServer.exe` 종료 후 PowerShell 에서:
```powershell
robocopy C:\Users\SDF_GARMIN2\sn-capture\laptop\dist-app\SnServer C:\Users\SDF_GARMIN2\SnServer /MIR /XD logs
```
(폴더 통째 rename 은 다른 프로그램이 잠궈서 실패할 수 있음 — robocopy 미러링이 안전. `/XD logs` 로 로그 보존)

### 아이콘
- exe 아이콘: `icon\SnServer.ico` (jpackage `--icon`, make-app.bat 에 포함됨)
- 창/작업표시줄 아이콘: `resources\icons\icon*.png` → jar 에 포함됨
- 아이콘 교체 시: 새 이미지로 ico/png 다시 만들어 위 두 위치에 넣고 `make-app.bat`

---

## 2. 안드로이드 앱 (garminPos) 수정 → 설치

소스: `garmin-pos-system\garminpos-app` (Android Studio 프로젝트, Kotlin)

### 방법 A — Android Studio (편한 방법)
1. Android Studio 에서 `garmin-pos-system\garminpos-app` 열기
2. 태블릿 USB 연결 후 Run ▶

### 방법 B — 명령행
```powershell
cd C:\Users\SDF_GARMIN2\garmin-pos-system\garminpos-app
.\gradlew.bat assembleDebug
# APK 위치: app\build\outputs\apk\debug\app-debug.apk

# 설치 (adb 는 PATH 에 없음 — 전체 경로 사용)
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r app\build\outputs\apk\debug\app-debug.apk
```

### ⚠️ 재설치 후 반드시 할 일
- **접근성 권한 리셋됨**: 설정 → 접근성 → garminPos → "키보드 입력 읽기" 다시 켜기
  (이거 안 켜면 스캔이 하나도 안 들어옴)
- 테스트는 **실제 스캐너로** 할 것 — adb 로 주입한 키 입력은 접근성 필터를 우회해서
  실제와 다르게 동작함

---

## 3. 커밋 규칙 (garmin-pos-system 에서)

```
git add -A
git commit -m "fix(sn-server): 한국어 제목"
```
- 형식: `type(scope): 한국어 제목` — type 은 feat/fix/refactor/docs/chore 등
- scope 는 `sn-server` 또는 `garminpos-app`
- **Co-Authored-By 절대 넣지 말 것** (단독 저자)

---

## 4. 참고 정보

- JDK: Adoptium 21 (`javac`, `jar`, `jpackage` 모두 PATH 에 있음)
- SN 수신기 포트: HTTP 8000 (`/scan`), UDP 자동탐색 8000 (`SN_DISCOVER_V1` → `SN_SERVER_V1`)
- 노트북 IP 는 DHCP 라 바뀔 수 있음 (태블릿은 UDP 자동탐색으로 찾으므로 무관)
- 로그: `C:\Users\SDF_GARMIN2\SnServer\logs\snserver.log` (레벨 조정: `app\logback.xml`, 재컴파일 불필요)
