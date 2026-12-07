# Desenvolvimento

## Pré-requisitos

| Ferramenta | Versão | Para quê |
| --- | --- | --- |
| Node.js | 22.12 ou mais nova | Vite, testes e build |
| GNU Make | qualquer | o contrato de comandos |
| gitleaks e trivy | recentes | `make scan` |
| vitrine-bff rodando | opcional | para a tela mostrar a mensagem em `make dev` |

## Rodando local

```bash
make install
make dev      # http://localhost:5173
```

O `vite.config.js` encaminha `/api` para `http://localhost:3001`. Suba o BFF
em outro terminal (`make dev` no repositório `vitrine-bff`) e a tela mostra a
mensagem; sem ele, mostra **BFF indisponivel**.

## Estrutura do repositório

```text
vitrine-frontend/
├── src/
│   ├── main.jsx         # App: Carregando → mensagem do BFF
│   ├── config.js        # nome e descrição vindos do formulário do Backstage
│   ├── config.test.js   # Vitest
│   └── style.css
├── index.html
├── vite.config.js       # proxy /api → localhost:3001 em dev
├── nginx.conf           # SPA + proxy /api + log com frases
├── motivacao.sh         # boas-vindas e heartbeat no log
├── Dockerfile           # build Node → runtime nginx (multi-stage)
├── k8s/base/            # Deployment, Service e Ingress
├── docs/ + mkdocs.yml   # esta documentação
├── catalog-info.yaml
├── Jenkinsfile
└── Makefile
```

## Alvos do Makefile

| Alvo | O que faz |
| --- | --- |
| `make install` | `npm ci` |
| `make dev` | Vite em modo dev com proxy para o BFF |
| `make test` | `vitest run` |
| `make build` | `vite build` → `dist/` |
| `make scan` | gitleaks + trivy (HIGH/CRITICAL com correção) |
| `make image` | build multi-stage, tag = commit |
| `make push` / `make deploy` | registry e namespace `apps` |

## Fluxo de contribuição

- [x] branch novo, `make test` e `make build` locais
- [x] atualize `docs/` no mesmo pull request
- [x] abra o PR: o Jenkins valida o `PR-N`
- [x] merge com status verde: a `main` publica sozinha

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
