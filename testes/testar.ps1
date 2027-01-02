# Roda o .bat em cópias das configurações; nunca toca nas instaladas.
$ErrorActionPreference = 'Stop'
$bat = Join-Path (Split-Path $PSScriptRoot) 'corrigir-overlay.bat'
$rtssReal = 'C:\Program Files (x86)\RivaTuner Statistics Server'
$abReal = 'C:\Program Files (x86)\MSI Afterburner'
$raiz = Join-Path ([IO.Path]::GetTempPath()) ("teste overlay " + [guid]::NewGuid().ToString('N').Substring(0, 8))
$enc = [Text.Encoding]::GetEncoding(28591)
$falhas = 0
function Test-Caso($nome, $ok) { if ($ok) { "  ok     $nome" } else { $script:falhas++; "  FALHOU $nome" } }
function Read-Txt($f) { [IO.File]::ReadAllText($f, $enc) }
function New-Cenario($nome) {
    $d = Join-Path $raiz $nome
    New-Item -ItemType Directory "$d\RivaTuner Statistics Server\Profiles", "$d\MSI Afterburner\Profiles" -Force | Out-Null
    Copy-Item "$rtssReal\Profiles\Global", "$rtssReal\Profiles\Config" "$d\RivaTuner Statistics Server\Profiles"
    Copy-Item "$abReal\Profiles\MSIAfterburner.cfg" "$d\MSI Afterburner\Profiles"
    $d
}
function Invoke-Bat($d, $arquivo = $bat) { $env:TESTE_RAIZ = $d; try { $script:saida = & cmd.exe /d /c "`"$arquivo`"" 2>&1 | Out-String; $script:codigo = $LASTEXITCODE } finally { $env:TESTE_RAIZ = $null } }
$antes = Get-ChildItem "$rtssReal\Profiles", "$abReal\Profiles" -File | Get-FileHash | ForEach-Object Hash
try {
    'Configuração quebrada'
    $d = New-Cenario 'quebrada'; $g = "$d\RivaTuner Statistics Server\Profiles\Global"; $c = "$d\RivaTuner Statistics Server\Profiles\Config"
    $a = "$d\MSI Afterburner\Profiles\MSIAfterburner.cfg"; $h = "$d\RivaTuner Statistics Server\Profiles\Hydra Neo.exe.cfg"
    $certoG = Read-Txt $g; $certoA = Read-Txt $a
    [IO.File]::WriteAllText($g, ($certoG -replace '(?m)(^\[RendererDirect3D10\]\r\n)Enable=0\r\n', '$1'), $enc)
    [IO.File]::WriteAllText($c, ((Read-Txt $c) -replace '(?m)^Flags=\w+', 'Flags=00000104'), $enc)
    [IO.File]::WriteAllText($a, ($certoA -replace 'OSDToggleHotkey=\w+', 'OSDToggleHotkey=00000000h'), $enc)
    Invoke-Bat $d; $saida
    Test-Caso 'código 0' ($codigo -eq 0)
    Test-Caso 'Global igual ao que funciona hoje' ((Read-Txt $g) -ceq $certoG)
    Test-Caso 'Afterburner igual ao que funciona hoje' ((Read-Txt $a) -ceq $certoA)
    Test-Caso 'exibição ligada' ((Read-Txt $c) -match '(?m)^Flags=00000105')
    Test-Caso 'Hydra só muda EnableHooking' ((Read-Txt $h) -ceq ($certoG -replace '(?m)^EnableHooking=1', 'EnableHooking=0'))
    Test-Caso 'backup criado' ((Get-ChildItem "$d\Backup overlay Afterburner" -Recurse -File).Count -eq 3)

    'Rodar de novo não muda nada'
    $x = Get-ChildItem "$d\RivaTuner Statistics Server", "$d\MSI Afterburner" -Recurse -File | Get-FileHash | ForEach-Object Hash
    Invoke-Bat $d
    $y = Get-ChildItem "$d\RivaTuner Statistics Server", "$d\MSI Afterburner" -Recurse -File | Get-FileHash | ForEach-Object Hash
    Test-Caso 'arquivos idênticos' (($x -join '') -eq ($y -join '') -and $codigo -eq 0 -and $saida -notmatch '\[corrigido\]')

    'Windows novo (modelo de fábrica, nada marcado)'
    $d = New-Cenario 'novo'; $g = "$d\RivaTuner Statistics Server\Profiles\Global"; $a = "$d\MSI Afterburner\Profiles\MSIAfterburner.cfg"
    Copy-Item "$rtssReal\ProfileTemplates\Global" $g -Force
    [IO.File]::WriteAllText($a, ((Read-Txt $a) -replace 'ShowInOSD=1', 'ShowInOSD=0' -replace 'OSDToggleHotkey=0008002Dh', 'OSDToggleHotkey=00000000h'), $enc)
    $semLayout = Join-Path $raiz 'sozinho'; New-Item -ItemType Directory $semLayout | Out-Null; Copy-Item $bat $semLayout
    Invoke-Bat $d "$semLayout\corrigir-overlay.bat"
    Test-Caso 'sem o layout ao lado, avisa' ($codigo -eq 0 -and $saida -match 'Nenhuma informação')
    Invoke-Bat $d
    $sec = [regex]::Match((Read-Txt $g), '(?ms)^\[RendererDirect3D10\].*?(?=^\[|\z)').Value
    Test-Caso 'DirectX 10 desligado, uma única chave' ([regex]::Matches($sec, '(?m)^Enable\s*=').Count -eq 1 -and $sec -match '(?m)^Enable=0')
    Test-Caso 'DirectX 11 continua ligado' ([regex]::Match((Read-Txt $g), '(?ms)^\[RendererDirect3D11\].*?(?=^\[|\z)').Value -notmatch '(?m)^Enable\s*=\s*0')
    Test-Caso 'informações restauradas' ([regex]::Matches((Read-Txt $a), '(?m)^ShowInOSD=1').Count -gt 0)
    Test-Caso 'Insert restaurado' ((Read-Txt $a) -match '(?m)^OSDToggleHotkey=0008002Dh')

    Test-Caso 'tamanho equivalente a 1,5' ((Read-Txt $g) -match '(?m)^ZoomRatio=1\r?$' -and (Read-Txt $g) -match '(?m)^Height=-14\r?$' -and [regex]::Matches((Read-Txt $g), '(?m)^(ZoomRatio|Height)\s*=').Count -eq 2)

    'Windows novo com tamanho já escolhido'
    $d = New-Cenario 'tamanho'; $g = "$d\RivaTuner Statistics Server\Profiles\Global"; $a = "$d\MSI Afterburner\Profiles\MSIAfterburner.cfg"
    [IO.File]::WriteAllText($g, ((Read-Txt $g) -replace '(?m)^ZoomRatio=\d+', 'ZoomRatio=3' -replace '(?m)^Height=-\d+', 'Height=-9'), $enc)
    [IO.File]::WriteAllText($a, ((Read-Txt $a) -replace 'ShowInOSD=1', 'ShowInOSD=0'), $enc)
    Invoke-Bat $d
    Test-Caso 'mantém o tamanho escolhido' ($codigo -eq 0 -and (Read-Txt $g) -match '(?m)^ZoomRatio=3' -and (Read-Txt $g) -match '(?m)^Height=-9')

    'Afterburner nunca aberto'
    $d = New-Cenario 'nunca'; Remove-Item "$d\RivaTuner Statistics Server\Profiles\Global"
    Invoke-Bat $d
    Test-Caso 'avisa e devolve erro' ($codigo -eq 1 -and $saida -match 'Abra os dois uma vez')
} finally {
    if (Test-Path $raiz) { Remove-Item $raiz -Recurse -Force }
}
$depois = Get-ChildItem "$rtssReal\Profiles", "$abReal\Profiles" -File | Get-FileHash | ForEach-Object Hash
Test-Caso 'configurações reais intactas' (($antes -join '') -eq ($depois -join ''))
"Falhas: $falhas"
exit $falhas
