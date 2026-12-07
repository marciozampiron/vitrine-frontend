# vitrine-frontend

!!! tip "Em 30 segundos"
    O **vitrine-frontend** é a tela da aplicação **vitrine**: um React
    compilado pelo Vite e servido por nginx. O mesmo nginx encaminha `/api/*`
    para o [vitrine-bff](https://github.com/marciozampiron/vitrine-bff), então
    o navegador fala com um endereço só. Tudo nasceu de um formulário no
    Backstage: repositório, esteira, Ingress, catálogo e esta documentação.

## Ficha técnica

| | |
| --- | --- |
| **Sistema** | `vitrine` |
| **Tipo** | `website` |
| **Time dono** | `guests` |
| **Ciclo de vida** | `experimental` |
| **Versão no ar** | logs do nginx com frases de motivação |
| **Stack** | React 19 · Vite 8 · Vitest · nginx 1.29 (Alpine) |
| **Porta** | `8080` no container · `80` no Service |
| **Consome** | `vitrine-api` (fornecida pelo `vitrine-bff`) |
| **Endereço público** | <http://vitrine.localhost:8088> (Ingress `vitrine.localhost`) |
| **Repositório** | <https://github.com/marciozampiron/vitrine-frontend> |
| **Esteira** | <http://localhost:8080/job/poc-golden-path/job/vitrine-frontend/> |

## Visão em uma imagem

![Arquitetura: componentes da vitrine](diagramas/arquitetura.png)

??? note "Código do diagrama (Mermaid, em docs/diagramas/arquitetura.mmd)"
    ```mermaid
        flowchart LR
          user(["👤 Navegador"]) -->|"vitrine.localhost:8088"| ing["Ingress<br/>ingress-nginx<br/>host vitrine.localhost"]
          subgraph apps["namespace apps"]
            direction LR
            ing --> svcf["Service<br/>vitrine-frontend :80"]
            svcf --> fe["Pod vitrine-frontend<br/>nginx :8080<br/>React (Vite) estático"]
            fe -->|"/api/*<br/>proxy_pass"| svcb["Service<br/>vitrine-bff :3001"]
            svcb --> bff["Pod vitrine-bff<br/>Node 22 + Express :3001"]
          end
          subgraph plat["namespace platform-poc"]
            direction TB
            bs["Backstage<br/>portal + catálogo"]
            jk["Jenkins<br/>esteira como código"]
            reg[("Registry<br/>10.96.0.50:5000")]
          end
          jk -->|"push da imagem"| reg
          jk -->|"make deploy<br/>(kustomize)"| apps
          reg -.->|"pull"| apps
          bs -.->|"lê pods e logs<br/>escala · rollback · remove"| apps
    ```

Este repositório é dono do **Ingress**: é por ele que a vitrine ganha o
endereço `vitrine.localhost`. O BFF fica escondido atrás do nginx. Detalhes
em [Arquitetura](arquitetura.md).

## Onde cada informação aparece no Backstage

=== "Overview"

    Descrição, dono, links (**Abrir aplicacao** e **Esteira no Jenkins**),
    relações no **Catalog Graph** (consome `vitrine-api`, depende de
    `vitrine-bff`) e o card **Latest main build**.

=== "Jenkins"

    Histórico de builds da `main` e de cada pull request, com status e link
    para o log completo.

=== "Kubernetes"

    Deployment, Pods, Service e Ingress do frontend. Clique em um pod para ver
    os **logs do nginx**, com uma frase de motivação por acesso
    (veja [Logs](logs.md)).

=== "Docs"

    Esta documentação, gerada pelo TechDocs a partir de `docs/`.

## Ciclo de vida da aplicação

![Diagrama de estados: ciclo de vida da aplicação no golden path](diagramas/estado-ciclo-de-vida.png)

??? note "Código do diagrama (Mermaid, em docs/diagramas/estado-ciclo-de-vida.mmd)"
    ```mermaid
        stateDiagram-v2
          state "Criada" as Criada
          state "Na esteira" as Esteira
          state "Publicada" as Publicada
          state "Revertida" as Revertida
          state "Removida" as Removida
          [*] --> Criada: template "Aplicacao Full-stack"
          Criada --> Esteira: make scan-now
          Esteira --> Publicada: main verde → deploy em apps
          Esteira --> Criada: esteira quebrou (scan, teste)
          Publicada --> Esteira: PR mergeado (nova versão)
          note right of Publicada
            "Escalar aplicacao": 0 a 5 réplicas,
            sem sair do estado Publicada
          end note
          Publicada --> Revertida: "Rollback da aplicacao"
          Revertida --> Esteira: correção ou revert por PR
          Publicada --> Removida: "Remover aplicacao" (nome digitado)
          Removida --> [*]
    ```

## Mapa desta documentação

| Página | O que você encontra |
| --- | --- |
| [Arquitetura](arquitetura.md) | componentes, recursos Kubernetes e a sequência de uma requisição |
| [Tela e estados](estados.md) | estados da tela e do pod do nginx |
| [Logs](logs.md) | formato do access log, frases e heartbeat |
| [Desenvolvimento](desenvolvimento.md) | setup local, Makefile e fluxo de PR |
| [Esteira](esteira.md) | estágios, guardrails e build multi-stage |
| [Operação](operacao.md) | escalar, rollback, remover e troubleshooting |
| [Histórico](historico.md) | versões e pull requests |
| [Decisões](decisoes.md) | por que o frontend é assim |
