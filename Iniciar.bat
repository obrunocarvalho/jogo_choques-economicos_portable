@echo off
chcp 65001 >nul
setlocal
title Choque Econômico Portable
cd /d "%~dp0"

set "NODE_EXE=%~dp0runtime\node.exe"
set "EXPECTED_NODE_SHA256=58E74BF02FC5BBACC41DCB8BEF089961CD5BDDD37830B87784E4FC624D145D1F"

if not exist "%NODE_EXE%" (
  echo Node portatil nao encontrado em runtime\node.exe.
  echo Tentando usar Node.js instalado no Windows...
  echo.

  where node >nul 2>nul
  if errorlevel 1 (
    echo Node.js nao encontrado.
    echo Esta versao portatil precisa do arquivo runtime\node.exe.
    echo Copie novamente a pasta completa do pendrive.
    echo.
    pause
    exit /b 1
  )

  set "NODE_EXE=node"
  set "EXPECTED_NODE_SHA256="
)

if defined EXPECTED_NODE_SHA256 (
  powershell.exe -NoProfile -Command "$nodePath = '%NODE_EXE%'; $expectedHash = '%EXPECTED_NODE_SHA256%'; $signature = Get-AuthenticodeSignature -LiteralPath $nodePath; if ($signature.Status -ne 'Valid') { Write-Host 'A assinatura digital do runtime\node.exe nao esta valida.'; exit 10 }; if ($signature.SignerCertificate.Subject -notlike '*OpenJS Foundation*') { Write-Host 'O runtime\node.exe nao foi assinado pela OpenJS Foundation.'; exit 11 }; $actualHash = (Get-FileHash -LiteralPath $nodePath -Algorithm SHA256).Hash.ToUpperInvariant(); if ($actualHash -ne $expectedHash) { Write-Host 'O hash SHA-256 do runtime\node.exe nao confere.'; Write-Host 'Esperado:' $expectedHash; Write-Host 'Encontrado:' $actualHash; exit 12 }; exit 0"
  if errorlevel 1 (
    echo.
    echo Por seguranca, o jogo nao sera iniciado.
    echo O runtime portatil pode estar ausente, alterado ou bloqueado pela politica do Windows.
    echo.
    pause
    exit /b 1
  )
)

if not exist "%~dp0server.js" (
  echo O arquivo server.js nao foi encontrado.
  echo Copie novamente a pasta completa do jogo.
  echo.
  pause
  exit /b 1
)

if not exist "%~dp0dist\index.html" (
  echo A pasta dist nao parece estar completa.
  echo O arquivo dist\index.html nao foi encontrado.
  echo.
  pause
  exit /b 1
)

"%NODE_EXE%" "%~dp0server.js"
if errorlevel 1 (
  echo.
  echo Nao foi possivel iniciar o Choque Economico.
  echo Verifique as mensagens acima.
  echo.
  pause
  exit /b 1
)

endlocal
