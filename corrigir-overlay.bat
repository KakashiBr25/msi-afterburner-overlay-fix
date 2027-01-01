@echo off
rem Reaplica as correcoes do overlay do MSI Afterburner / RivaTuner.
rem A parte de cima so pede permissao de administrador; o trabalho fica no
rem PowerShell, depois da linha de marcacao.
setlocal
chcp 65001 >nul
title Corrigir overlay do MSI Afterburner
set "ARQUIVO_BAT=%~f0"
set "PASTA_BAT=%~dp0"

rem TESTE_RAIZ aponta para copias das pastas: nao pede administrador nem fecha programas.
if defined TESTE_RAIZ goto executar

net session >nul 2>&1
if not errorlevel 1 goto executar
echo Pedindo permissao de administrador. Clique em Sim na janela do Windows.
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Start-Process -FilePath $env:ARQUIVO_BAT -Verb RunAs -ErrorAction Stop } catch { exit 1 }"
if errorlevel 1 (
  echo.
  echo Sem a permissao de administrador nada foi alterado.
  pause
)
exit /b

:executar
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:ARQUIVO_BAT,[Text.Encoding]::UTF8); $m='#INICIO'+'_PS#'; & ([scriptblock]::Create($t.Substring($t.IndexOf($m)+$m.Length)))"
set "RESULTADO=%errorlevel%"
if not defined TESTE_RAIZ pause
exit /b %RESULTADO%

#INICIO_PS#
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$enc = [Text.Encoding]::GetEncoding(28591)   # preserva todos os bytes dos .cfg
$teste = [bool]$env:TESTE_RAIZ

function Read-Cfg($arquivo) { [IO.File]::ReadAllText($arquivo, $enc) }

# Muda (ou cria) uma chave dentro de uma seção, sem tocar no resto do arquivo.
function Set-CfgValor([string]$texto, [string]$secao, [string]$chave, [string]$valor) {
    $linhas = [Collections.Generic.List[string]]($texto -split "`r?`n")
    $inicio = -1
    for ($i = 0; $i -lt $linhas.Count; $i++) {
        if ($linhas[$i].Trim() -eq "[$secao]") { $inicio = $i; break }
    }
    if ($inicio -lt 0) {
        while ($linhas.Count -and -not $linhas[$linhas.Count - 1].Trim()) { $linhas.RemoveAt($linhas.Count - 1) }
        $linhas.Add("[$secao]"); $linhas.Add("$chave=$valor"); $linhas.Add('')
        return ($linhas -join "`r`n")
    }
    for ($i = $inicio + 1; $i -lt $linhas.Count -and $linhas[$i] -notmatch '^\s*\['; $i++) {
        if ($linhas[$i] -match ('^\s*' + [regex]::Escape($chave) + '\s*=')) {
            $linhas[$i] = "$chave=$valor"
            return ($linhas -join "`r`n")
        }
    }
    $linhas.Insert($inicio + 1, "$chave=$valor")
    return ($linhas -join "`r`n")
}

function Get-CfgValor([string]$texto, [string]$secao, [string]$chave) {
    $bloco = [regex]::Match($texto, '(?ms)^\[' + [regex]::Escape($secao) + '\].*?(?=^\[|\z)').Value
    [regex]::Match($bloco, '(?m)^' + [regex]::Escape($chave) + '[ \t]*=[ \t]*([^\r\n]*)').Groups[1].Value.Trim()
}

function Save-Cfg($arquivo, $novo, $descricao) {
    if ((Test-Path -LiteralPath $arquivo) -and (Read-Cfg $arquivo) -ceq $novo) {
        Write-Host "  [já estava certo] $descricao"
        return
    }
    [IO.File]::WriteAllText($arquivo, $novo, $enc)
    Write-Host "  [corrigido]       $descricao" -ForegroundColor Green
}

function Find-Pasta($exe, $nome, $chaveRegistro) {
    if ($teste) { return (Join-Path $env:TESTE_RAIZ $nome) }
    $candidatas = @()
    foreach ($base in 'HKLM:\SOFTWARE\WOW6432Node', 'HKLM:\SOFTWARE') {
        $u = (Get-ItemProperty "$base\Microsoft\Windows\CurrentVersion\Uninstall\$chaveRegistro" -ErrorAction SilentlyContinue).UninstallString
        if ($u) { $candidatas += Split-Path ($u.Trim('"')) }
    }
    $candidatas += "${env:ProgramFiles(x86)}\$nome", "$env:ProgramFiles\$nome"
    $candidatas | Where-Object { Test-Path -LiteralPath (Join-Path $_ $exe) } | Select-Object -First 1
}

$fechados = $false
$codigo = 0
$ab = $null
try {
    Write-Host ''
    Write-Host 'Corrigindo o overlay do MSI Afterburner / RivaTuner' -ForegroundColor Cyan
    Write-Host ''

    $rtss = Find-Pasta 'RTSS.exe' 'RivaTuner Statistics Server' 'RTSS'
    $ab = Find-Pasta 'MSIAfterburner.exe' 'MSI Afterburner' 'Afterburner'
    if (-not $ab) { throw 'Não achei o MSI Afterburner. Instale o programa e rode este arquivo de novo.' }
    if (-not $rtss) { throw 'Não achei o RivaTuner Statistics Server. Ele vem junto com o instalador do MSI Afterburner.' }

    $perfis = Join-Path $rtss 'Profiles'
    $cfgGlobal = Join-Path $perfis 'Global'
    $config = Join-Path $perfis 'Config'
    $cfgAb = Join-Path $ab 'Profiles\MSIAfterburner.cfg'
    if (-not (Test-Path -LiteralPath $cfgGlobal) -or -not (Test-Path -LiteralPath $cfgAb)) {
        throw 'O Afterburner e o RivaTuner ainda não criaram as configurações. Abra os dois uma vez, feche e rode este arquivo de novo.'
    }

    # Os programas regravam os .cfg ao fechar, então precisam estar fechados antes.
    if (-not $teste) {
        $fechados = $true
        Get-Process MSIAfterburner, RTSS, RTSSHooksLoader, RTSSHooksLoader64, EncoderServer, EncoderServer64 -ErrorAction SilentlyContinue |
            Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
    }

    $raizBackup = if ($teste) { $env:TESTE_RAIZ } else { [Environment]::GetFolderPath('MyDocuments') }
    $backup = Join-Path $raizBackup ('Backup overlay Afterburner\' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    New-Item -ItemType Directory -Path $backup -Force | Out-Null
    $hydra = Join-Path $perfis 'Hydra Neo.exe.cfg'
    foreach ($f in $cfgGlobal, $config, $cfgAb, $hydra) {
        if (Test-Path -LiteralPath $f) { Copy-Item -LiteralPath $f -Destination $backup }
    }
    Write-Host "Cópia das configurações atuais: $backup"
    Write-Host ''

    # 1. Correção principal: jogos DirectX 11 eram vistos como DirectX 10 e o overlay ficava invisível.
    $novo = Set-CfgValor (Read-Cfg $cfgGlobal) 'RendererDirect3D10' 'Enable' '0'
    Save-Cfg $cfgGlobal $novo 'Overlay invisível em jogos DirectX 11 (CS2)'

    # 2. Exibição ligada: bit mais baixo de Flags, em hexadecimal.
    if (Test-Path -LiteralPath $config) {
        $texto = Read-Cfg $config
        $m = [regex]::Match($texto, '(?m)^Flags=([0-9A-Fa-f]{1,8})')
        if ($m.Success) {
            $flags = [Convert]::ToUInt32($m.Groups[1].Value, 16) -bor 1
            Save-Cfg $config (Set-CfgValor $texto 'Shared' 'Flags' ('{0:X8}' -f $flags)) 'Exibição do overlay ligada'
        }
    }

    # 3. Hydra fora do overlay. Um perfil que já exista só tem essa chave alterada.
    $base = if (Test-Path -LiteralPath $hydra) { Read-Cfg $hydra } else { Read-Cfg $cfgGlobal }
    Save-Cfg $hydra (Set-CfgValor $base 'Hooking' 'EnableHooking' '0') 'Hydra fora do overlay'

    # 4. Windows novo: nenhuma informação marcada para aparecer. Usa o layout salvo ao lado deste arquivo.
    $texto = Read-Cfg $cfgAb
    $layout = Join-Path $env:PASTA_BAT 'MSIAfterburner.cfg'
    if ($texto -notmatch '(?m)^ShowInOSD=1') {
        if (Test-Path -LiteralPath $layout) {
            $texto = Read-Cfg $layout
            Save-Cfg $cfgAb $texto 'Informações na tela (GPU, CPU, RAM, FPS) restauradas'

            # Equivale a zoom 1,5: o zoom só aceita inteiros, então a fonte sobe de 9 para 14.
            # Só troca o tamanho de fábrica; um tamanho já escolhido é mantido.
            $g = Read-Cfg $cfgGlobal
            if ((Get-CfgValor $g 'OSD' 'ZoomRatio') -in '', '2' -and (Get-CfgValor $g 'Font' 'Height') -in '', '-9') {
                $g = Set-CfgValor $g 'OSD' 'ZoomRatio' '1'
                Save-Cfg $cfgGlobal (Set-CfgValor $g 'Font' 'Height' '-14') 'Tamanho do overlay (equivale a zoom 1,5)'
            }
        } else {
            Write-Host '  [atenção] Nenhuma informação está marcada para aparecer no Afterburner, e o arquivo' -ForegroundColor Yellow
            Write-Host '            MSIAfterburner.cfg não está ao lado deste .bat. Marque-as em Configurações > Monitoramento.' -ForegroundColor Yellow
        }
    } else {
        Write-Host '  [já estava certo] Informações na tela: mantive as que você já tem marcadas'
    }

    # 5. Insert mostra/esconde. Um atalho diferente escolhido pelo usuário é mantido.
    $m = [regex]::Match($texto, '(?m)^OSDToggleHotkey=([0-9A-Fa-f]+)h')
    if (-not $m.Success -or $m.Groups[1].Value -match '^0+$') {
        Save-Cfg $cfgAb (Set-CfgValor $texto 'Settings' 'OSDToggleHotkey' '0008002Dh') 'Tecla Insert mostra e esconde'
    } else {
        Write-Host '  [já estava certo] Atalho de mostrar e esconder'
    }

    Write-Host ''
    Write-Host 'Pronto! Feche e abra de novo os jogos e o Hydra.' -ForegroundColor Green
    Write-Host 'No CS2, confira na Steam se as opções de inicialização têm: -allow_third_party_software'
} catch {
    $codigo = 1
    Write-Host ''
    Write-Host "NÃO DEU CERTO: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    if ($fechados) {
        try {
            # A tarefa do Afterburner só existe com "Iniciar com o Windows" ligado.
            if (Get-ScheduledTask -TaskName 'MSIAfterburner' -ErrorAction SilentlyContinue) {
                Start-ScheduledTask -TaskName 'MSIAfterburner'
            } else {
                Start-Process -FilePath (Join-Path $ab 'MSIAfterburner.exe') -WorkingDirectory $ab
            }
        } catch {
            Write-Host 'Não consegui reabrir o Afterburner. Abra pelo menu Iniciar.' -ForegroundColor Yellow
        }
    }
    Write-Host ''
}
exit $codigo
