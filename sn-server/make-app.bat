@echo off
rem SnServer 앱 이미지(jpackage) 빌드 스크립트
rem 사용법: run.bat 로 동작 확인 → make-app.bat 실행 → dist-app\SnServer 폴더를 설치 위치로 복사
cd /d "%~dp0"

rem 1) 컴파일 + jar (아이콘 리소스 포함)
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

rem 2) jpackage 입력 폴더 갱신
copy /y dist\SnServer.jar pkg\SnServer.jar >nul

rem 3) 앱 이미지 생성 (exe 아이콘 = icon\SnServer.ico)
if exist dist-app\SnServer rmdir /s /q dist-app\SnServer
jpackage --type app-image --name SnServer --input pkg ^
  --main-jar SnServer.jar --main-class SnServer ^
  --icon icon\SnServer.ico ^
  --java-options "-DSNSERVER_LOG_DIR=$APPDIR\..\logs" ^
  --dest dist-app
if errorlevel 1 (
  echo jpackage failed.
  pause
  exit /b 1
)
echo.
echo 완료: dist-app\SnServer
pause
