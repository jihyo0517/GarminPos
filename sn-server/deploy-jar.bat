@echo off
rem 코드만 수정했을 때 빠른 배포: 컴파일 → jar → 실행중인 앱 종료 → jar 교체 → 재실행
rem (아이콘/JVM옵션/자바버전 변경 시에는 make-app.bat 사용)
cd /d "%~dp0"

if not exist build mkdir build
javac -encoding UTF-8 -cp "lib/*" -d build ScanFormat.java SnServer.java
if errorlevel 1 (
  echo Compile failed.
  pause
  exit /b 1
)
if not exist dist mkdir dist
jar cfe dist\SnServer.jar SnServer -C build ScanFormat.class -C build SnServer.class -C build "SnServer$1.class" -C build "SnServer$2.class" -C build "SnServer$3.class" -C build "SnServer$4.class" -C resources icons logback.xml
if errorlevel 1 (
  echo Jar failed.
  pause
  exit /b 1
)

taskkill /im SnServer.exe /f >nul 2>&1
timeout /t 2 /nobreak >nul
copy /y dist\SnServer.jar "C:\Users\SDF_GARMIN2\SnServer\app\SnServer.jar"
if errorlevel 1 (
  echo Jar copy failed. SnServer.exe still running?
  pause
  exit /b 1
)
start "" "C:\Users\SDF_GARMIN2\SnServer\SnServer.exe"
echo 배포 완료. SN 수신기 재시작됨.
pause
