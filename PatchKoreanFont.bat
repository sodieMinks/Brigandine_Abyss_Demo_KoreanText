@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"

echo ============================================================
echo Brigandine Abyss Korean font patch
echo 브리간딘 어비스 한글 폰트 패치
echo ============================================================
echo.
echo How to use / 사용법
echo  1. Put this whole folder inside the Steam game directory:
echo     steamapps\common\HPN_NPJ
echo     이 폴더 전체를 Steam 게임 설치 폴더 안에 넣으세요.
echo  2. Double-click PatchKoreanFont.bat
echo     PatchKoreanFont.bat 을 더블클릭하세요.
echo  3. In Options, set language to Korean.
echo     게임 옵션에서 언어를 한국어로 설정하세요.
echo.
echo The folder name does not matter.
echo 폴더 이름은 상관없습니다.
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0PatchKoreanFont.ps1"
set ERR=%ERRORLEVEL%
echo.
if %ERR% neq 0 (
  echo Patch failed.
  echo 패치에 실패했습니다.
) else (
  echo Patch finished.
  echo 패치가 완료되었습니다.
)
pause
exit /b %ERR%
