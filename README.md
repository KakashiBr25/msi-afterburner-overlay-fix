# MSI Afterburner Overlay Fix

Arquivo `.bat` que faz o overlay do **MSI Afterburner / RivaTuner (RTSS)** voltar a aparecer no **Counter-Strike 2** e em outros jogos DirectX 11 quando o RivaTuner os confunde com DirectX 10.

> **English:** one-click `.bat` that fixes the invisible MSI Afterburner / RivaTuner (RTSS) overlay in CS2 and other DirectX 11 games that RTSS wrongly detects as D3D10. Download the ZIP, open Afterburner and RivaTuner once, then run `corrigir-overlay.bat` as administrator. Messages are in Portuguese.

## Como usar

1. Instale o MSI Afterburner junto com o RivaTuner e abra os dois uma vez.
2. Baixe o projeto em **Code → Download ZIP** e extraia a pasta inteira.
3. Dê dois cliques em `corrigir-overlay.bat` e aceite a permissão de administrador.
4. Feche e abra de novo o jogo. Espere cerca de 1 minuto no menu.

No CS2, confira também se as opções de inicialização da Steam têm `-allow_third_party_software`. Essa opção pode reduzir o fator de confiança da conta.

## O que ele muda

| Ajuste | Onde |
|---|---|
| Desliga o modo DirectX 10 do RivaTuner (a correção principal) | `Profiles\Global` |
| Liga a exibição do overlay | `Profiles\Config` |
| Impede o overlay de aparecer no Hydra | `Profiles\Hydra Neo.exe.cfg` |
| Põe a tecla **Insert** para mostrar e esconder, se não houver outro atalho | `MSIAfterburner.cfg` |
| Restaura um layout pronto, **só se nenhuma informação estiver marcada** para aparecer | `MSIAfterburner.cfg` |
| Junto com o layout, usa uma letra equivalente a zoom 1,5, se o tamanho ainda for o de fábrica | `Profiles\Global` |

O Afterburner e o RivaTuner são fechados e reabertos. Antes de mudar algo, o `.bat` copia as configurações para `Documentos\Backup overlay Afterburner`. Para desfazer, feche os dois programas e copie os arquivos de volta.

## Limites

- Jogos que usam DirectX 10 de verdade podem ficar sem overlay.
- O overlay pode sumir por outros motivos; este projeto corrige só os casos acima.
- Feito com RivaTuner 7.3.7, Afterburner 4.6.7 Beta 2, Windows 11 e uma Radeon RX 7900 XTX.
- Use por sua conta e risco, principalmente em jogos com anti-cheat.

## Testes

`testes\testar.ps1` (PowerShell 7) roda o `.bat` em cópias temporárias das configurações. Precisa do Afterburner e do RivaTuner instalados e já corrigidos.

## Fluxo de desenvolvimento

`feature/US-XXX` → Pull Request → `develop` (HMG) → Pull Request → `main` (PROD). Detalhes em [docs/fluxo.md](docs/fluxo.md) e escolhas técnicas em [docs/decisoes.md](docs/decisoes.md).

## Licença

[MIT](LICENSE). Projeto independente, sem ligação com MSI, Guru3D, Valve ou Hydra. Nenhum programa deles é distribuído aqui.
