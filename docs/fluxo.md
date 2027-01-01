# Fluxo de desenvolvimento

## Fases

```text
Backlog → Ready → In Progress → Code Review → HMG → PROD → Done
```

| Fase | O que acontece | Para avançar |
|---|---|---|
| Backlog | A ideia vira uma issue (User Story) | Descrição clara |
| Ready | Critérios de aceite definidos | Pronta para começar |
| In Progress | Desenvolvimento na branch da US | Critérios atendidos e commits feitos |
| Code Review | Pull Request para `develop` revisado | Apontamentos corrigidos |
| HMG | Testes de qualidade na `develop` | Testes aprovados |
| PROD | Pull Request de `develop` para `main` | Aprovação e merge do responsável pelo projeto |
| Done | Publicado e issue concluída | Definition of Done completa |

A fase atual fica registrada na issue, em uma etiqueta `fase: ...`.

## Branches

| Ambiente | Branch | Finalidade |
|---|---|---|
| Desenvolvimento | `feature/US-XXX-descricao` ou `fix/descricao` | Uma mudança por branch, criada a partir da `develop` |
| Homologação (HMG) | `develop` | Integração e testes |
| Produção (PROD) | `main` | Versão estável e aprovada |

Nada é desenvolvido diretamente na `main`. Problemas achados em Code Review ou HMG são corrigidos em branch e passam de novo pelo fluxo.

As User Stories são numeradas por sprint: US-101 é a primeira da Sprint 1, US-201 a primeira da Sprint 2.

## Commits

Pequenos, objetivos e com prefixo:

```text
feat: nova funcionalidade
fix: correção
style: visual
docs: documentação
refactor: reorganização sem mudar o comportamento
test: testes
```

Evitar mensagens genéricas, como `ajuste`, `teste` ou `alteracao`.

## Code Review

- **Estrutura:** organização, semântica, consistência e manutenção.
- **Estilo:** identidade visual, tipografia, espaçamento e responsividade.
- **Qualidade:** critérios de aceite, funcionamento e possíveis erros.

## Homologação

- **Técnico:** navegação, links, console, JavaScript e responsividade.
- **Usabilidade e acessibilidade:** critérios de aceite, legibilidade, teclado e contraste.

## Definition of Done

- [ ] Critérios de aceite atendidos
- [ ] Pull Request para `develop` revisado e com merge
- [ ] Testes em HMG aprovados, sem erros críticos
- [ ] Documentação atualizada quando necessário
- [ ] Pull Request para `main` aprovado pelo responsável
- [ ] Issue concluída
