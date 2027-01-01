# Decisões

Registro das decisões técnicas e organizacionais relevantes. Copie o modelo para cada nova decisão.

## DEC-XXX — Nome da decisão

**Data:** DD/MM/AAAA

**Responsáveis:** Nome(s)

**Contexto:** Qual problema precisávamos resolver?

**Decisão:** O que foi escolhido?

**Motivo:** Por que escolhemos isso?

**Alternativas consideradas:** Quais outras possibilidades existiam?

**Impacto:** O que muda no projeto?

## DEC-001 — Desligar o modo DirectX 10 do RivaTuner

**Data:** 30/12/2026

**Contexto:** O RivaTuner contava os quadros do CS2, mas o identificava como D3D10 e nada aparecia na tela.

**Decisão:** Usar `Enable=0` em `[RendererDirect3D10]` no perfil `Global`.

**Motivo:** O jogo passou a ser identificado como D3D11 e o overlay apareceu. Há um relato parecido, ligado ao overlay da Steam, no [fórum da Steam](https://steamcommunity.com/groups/SteamClientBeta/discussions/0/570429562442478775/).

**Alternativas consideradas:** Vector 3D e Microsoft Detours não resolveram. Desligar o overlay da Steam não foi testado.

**Impacto:** Jogos DirectX 10 de verdade podem ficar sem overlay.

## DEC-002 — Layout pronto só em instalação nova

**Data:** 01/01/2027

**Decisão:** `MSIAfterburner.cfg` só é usado quando nenhuma informação está marcada para aparecer. Nele, o desbloqueio de controle de voltagem fica desligado.

**Motivo:** Sem informações marcadas, o overlay ficaria vazio; mas a configuração de quem já usa o programa não deve ser trocada.
