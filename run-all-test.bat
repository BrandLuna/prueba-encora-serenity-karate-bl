@echo off
cls
echo ========================================
echo   EJECUTANDO TESTS SERENITY + KARATE
echo ========================================
echo.

echo [INFO] Limpiando builds anteriores...
call mvn clean

echo.
echo [INFO] Ejecutando tests (Serenity primero, luego Karate)...
call mvn verify

if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Fallo en la ejecucion de tests
    pause
    exit /b 1
)

echo.
echo ========================================
echo      EJECUCION COMPLETADA
echo ========================================
echo.
echo Reportes generados:
echo.
echo [SERENITY] serenity-web-modules\target\site\serenity\index.html
echo [KARATE]   karate-api-module\target\karate-reports\karate-summary.html
echo.

echo Abriendo reportes...
start serenity-web-modules\target\site\serenity\index.html
timeout /t 2 /nobreak >nul
start karate-api-module\target\karate-reports\karate-summary.html

echo.
echo [INFO] Presiona cualquier tecla para salir...
pause >nul
