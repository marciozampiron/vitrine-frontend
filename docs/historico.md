# Histórico

![Histórico de versões do frontend](diagramas/historico-frontend.png)

??? note "Código do diagrama (Mermaid, em docs/diagramas/historico-frontend.mmd)"
    ```mermaid
        gitGraph
          commit id: "v1: initial commit"
          branch feat/logs-motivacao
          commit id: "logs do nginx"
          checkout main
          merge feat/logs-motivacao id: "PR #1 → logs"
          branch docs/documentacao-detalhada
          commit id: "docs + diagramas"
          checkout main
          merge docs/documentacao-detalhada id: "PR #2 docs"
    ```

| Versão | Quando | Como entrou | O que mudou |
| --- | --- | --- | --- |
| **v1** | 06/12/2026 | template *Aplicacao Full-stack* no Backstage | tela React, nginx, Ingress, esteira, catálogo e docs |
| **logs** | 06/12/2026 | [PR #1](https://github.com/marciozampiron/vitrine-frontend/pull/1) | access log do nginx com frases, boas-vindas e heartbeat |
| docs | 07/12/2026 | [PR #2](https://github.com/marciozampiron/vitrine-frontend/pull/2) | esta documentação detalhada, com diagramas de sequência e estados |
