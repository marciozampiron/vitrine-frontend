# Esteira

O Jenkins descobre este repositório pelo tópico `golden-path` e roda o
`Jenkinsfile` em todo branch e pull request. O `Jenkinsfile` só chama alvos
do `Makefile`.

![Diagrama de sequência: do pull request ao deploy](diagramas/sequencia-esteira.png)

??? note "Código do diagrama (Mermaid, em docs/diagramas/sequencia-esteira.mmd)"
    ```mermaid
        sequenceDiagram
          autonumber
          participant D as 👩‍💻 Dev
          participant G as GitHub
          participant J as Jenkins
          participant R as Registry
          participant K as Kubernetes (apps)
          participant P as Backstage
          D->>G: push em um branch e abre o pull request
          D->>J: make scan-now (a POC não usa webhook)
          J->>G: descobre o PR (tópico golden-path)
          J->>J: Scan → Install → Test → Build
          J-->>G: status continuous-integration/jenkins/pr-merge ✅
          D->>G: merge na main (PR obrigatório)
          J->>J: Scan → Install → Test → Build na main
          J->>J: Image: docker build, tag = commit (12 caracteres)
          J->>R: Push vitrine-bff:‹commit›
          J->>K: kubectl apply -k (overlay) + rollout status
          K->>R: pull da imagem nova
          K-->>J: rollout concluído
          P->>J: aba Jenkins mostra o build
          P->>K: aba Kubernetes mostra pods novos e logs
    ```

| # | Estágio | Comando | Quando | Quebra se... |
| --- | --- | --- | --- | --- |
| 1 | **Scan** | `make scan` | todo branch e PR | segredo no histórico ou CVE HIGH/CRITICAL com correção |
| 2 | **Install** | `make install` | todo branch e PR | lockfile inconsistente |
| 3 | **Test** | `make test` | todo branch e PR | teste do Vitest falhar |
| 4 | **Build** | `make build` | todo branch e PR | o Vite não compilar |
| 5 | **Image** | `make image` | só `main` | o build da imagem falhar |
| 6 | **Push** | `make push` | só `main` | registry indisponível |
| 7 | **Deploy** | `make deploy` | só `main` | rollout não pronto em 180 s |

## Imagem multi-stage

```dockerfile
FROM node:22-alpine AS build      # instala e roda vite build
...
FROM nginx:1.29-alpine            # só o dist/ + nginx.conf + motivacao.sh
```

A imagem final não leva Node nem `node_modules`: só o nginx e os arquivos
estáticos. Menor, mais rápida para baixar e com menos superfície para CVEs.

!!! success "Guardrail, não portão"
    O scan quebra a esteira antes de virar imagem. Ninguém precisa lembrar de
    rodar: está no caminho.

## Onde acompanhar

| Lugar | O que mostra |
| --- | --- |
| Backstage → aba **Jenkins** | builds da `main` e dos PRs |
| Backstage → card **Latest main build** | último build da `main` |
| GitHub → pull request | status `continuous-integration/jenkins/pr-merge` |
