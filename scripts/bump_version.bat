@echo off
REM Script para incrementar versão do app (Windows CMD)
REM Uso: scripts\bump_version.bat [major|minor|patch|build]

setlocal enabledelayedexpansion

set TYPE=%1
if "%TYPE%"=="" set TYPE=build

if not "%TYPE%"=="major" if not "%TYPE%"=="minor" if not "%TYPE%"=="patch" if not "%TYPE%"=="build" (
    echo Uso: %0 [major^|minor^|patch^|build]
    exit /b 1
)

set PUBSPEC=%~dp0..\pubspec.yaml

if not exist "%PUBSPEC%" (
    echo Erro: pubspec.yaml nao encontrado em: %PUBSPEC%
    exit /b 1
)


REM Ler versão atual (corrigido para pegar tudo após 'version:' e remover espaços)
set VERSION=
for /f "tokens=1,* delims=:" %%a in ('findstr /b /c:"version:" "%PUBSPEC%"') do set VERSION=%%b
REM Remover espaços em branco extras do início e fim
for /f "tokens=*" %%v in ("%VERSION%") do set VERSION=%%v

REM Validar formato da versão
echo %VERSION% | findstr /r "^[ ]*[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\+[0-9][0-9]*[ ]*$" >nul
if errorlevel 1 (
    echo Erro: formato de versao invalido em pubspec.yaml: '%VERSION%'
    exit /b 1
)

REM Extrair componentes
for /f "tokens=1-4 delims=.+" %%a in ("%VERSION%") do (
    set MAJOR=%%a
    set MINOR=%%b
    set PATCH=%%c
    set BUILD=%%d
)

set OLD_VERSION=%MAJOR%.%MINOR%.%PATCH%+%BUILD%

REM Incrementar
if "%TYPE%"=="major" (
    set /a MAJOR+=1
    set MINOR=0
    set PATCH=0
    set /a BUILD+=1
) else if "%TYPE%"=="minor" (
    set /a MINOR+=1
    set PATCH=0
    set /a BUILD+=1
) else if "%TYPE%"=="patch" (
    set /a PATCH+=1
    set /a BUILD+=1
) else (
    set /a BUILD+=1
)

set NEW_VERSION=%MAJOR%.%MINOR%.%PATCH%+%BUILD%

REM Substituir no arquivo preservando formatação exata
powershell -NoProfile -Command "$content = [System.IO.File]::ReadAllText('%PUBSPEC%'); $content = $content -replace 'version:\s*\d+\.\d+\.\d+\+\d+', 'version: %NEW_VERSION%'; [System.IO.File]::WriteAllText('%PUBSPEC%', $content, [System.Text.UTF8Encoding]::new($false))"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo Versao atualizada: %OLD_VERSION% -^> %NEW_VERSION%
    echo.
    echo Proximos passos:
    echo   1. Commit: git add pubspec.yaml ^&^& git commit -m "chore: bump version to %NEW_VERSION%"
    echo   2. Tag:    git tag v%NEW_VERSION%
    echo   3. Push:   git push ^&^& git push --tags
    echo.
) else (
    echo Erro ao atualizar versao
    exit /b 1
)

endlocal
