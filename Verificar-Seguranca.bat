@echo off
chcp 65001 >nul
setlocal
title Verificar Seguranca - Choque Economico
cd /d "%~dp0"

set "NODE_EXE=%~dp0runtime\node.exe"
set "EXPECTED_NODE_SHA256=58E74BF02FC5BBACC41DCB8BEF089961CD5BDDD37830B87784E4FC624D145D1F"

if not exist "%NODE_EXE%" (
  echo ERRO: runtime\node.exe nao foi encontrado.
  echo.
  if "%CHOQUE_NO_PAUSE%"=="1" exit /b 1
  pause
  exit /b 1
)

echo Verificando assinatura digital e hash SHA-256...
echo.

powershell.exe -NoProfile -Command "$nodePath = '%NODE_EXE%'; $expectedHash = '%EXPECTED_NODE_SHA256%'; $signature = Get-AuthenticodeSignature -LiteralPath $nodePath; Write-Host 'Status da assinatura:' $signature.Status; Write-Host 'Assinante:' $signature.SignerCertificate.Subject; Write-Host 'Emissor:' $signature.SignerCertificate.Issuer; $actualHash = (Get-FileHash -LiteralPath $nodePath -Algorithm SHA256).Hash.ToUpperInvariant(); Write-Host 'SHA-256:' $actualHash; if ($signature.Status -ne 'Valid') { Write-Host ''; Write-Host 'FALHA: assinatura digital invalida.'; exit 10 }; if ($signature.SignerCertificate.Subject -notlike '*OpenJS Foundation*') { Write-Host ''; Write-Host 'FALHA: assinante diferente de OpenJS Foundation.'; exit 11 }; if ($actualHash -ne $expectedHash) { Write-Host ''; Write-Host 'FALHA: hash SHA-256 diferente do esperado.'; Write-Host 'Esperado:' $expectedHash; exit 12 }; Write-Host ''; Write-Host 'OK: runtime portatil verificado com sucesso.'; exit 0"
if errorlevel 1 (
  echo.
  echo A verificacao encontrou problema.
  echo.
  if "%CHOQUE_NO_PAUSE%"=="1" exit /b 1
  pause
  exit /b 1
)

echo.
if "%CHOQUE_NO_PAUSE%"=="1" exit /b 0
pause
endlocal
