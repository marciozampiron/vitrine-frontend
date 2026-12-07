# Tela e estados

## Estados da tela

A tela tem três estados. O componente `App` (`src/main.jsx`) começa em
**Carregando...** e chama `/api/hello` assim que monta.

![Diagrama de estados: a tela da vitrine](diagramas/estado-tela.png)

??? note "Código do diagrama (Mermaid, em docs/diagramas/estado-tela.mmd)"
    ```mermaid
        stateDiagram-v2
          direction LR
          state "Carregando..." as Carregando
          state "Mensagem do BFF" as Conectado
          state "BFF indisponivel" as Indisponivel
          [*] --> Carregando: React monta o App
          Carregando --> Conectado: GET /api/hello → 200 JSON
          Carregando --> Indisponivel: erro de rede, 502 ou JSON inválido
          Indisponivel --> Carregando: usuário recarrega a página
          Conectado --> Carregando: usuário recarrega a página
          note right of Conectado
            "Frontend conectado ao
            BFF de vitrine 🚀 — v3"
          end note
    ```

| Estado | Quando | O usuário vê |
| --- | --- | --- |
| **Carregando...** | a página acabou de abrir | o texto `Carregando...` |
| **Mensagem do BFF** | `/api/hello` respondeu JSON | `Frontend conectado ao BFF de vitrine 🚀 — v3` |
| **BFF indisponivel** | erro de rede, `502` do nginx ou resposta que não é JSON | `BFF indisponivel` |

!!! tip "Use na demo"
    A mensagem mostra a versão do BFF. Depois de um *Rollback da aplicacao*
    só no BFF, recarregue a página: o texto muda de `— v3` para `— v2` sem
    nenhuma mudança neste repositório.

## Estados do pod do nginx

![Diagrama de estados: o pod do frontend](diagramas/estado-pod-frontend.png)

??? note "Código do diagrama (Mermaid, em docs/diagramas/estado-pod-frontend.mmd)"
    ```mermaid
        stateDiagram-v2
          state "Pending" as Pending
          state "Entrypoint da imagem nginx" as Entrypoint
          state "nginx rodando, fora do Service" as NaoPronto
          state "Pronto (recebe tráfego)" as Pronto
          state "Encerrando" as Encerrando
          [*] --> Pending: rollout, escala ou rollback cria o pod
          Pending --> Entrypoint: imagem baixada do registry
          state Entrypoint {
            direction LR
            state "envsubst" as Envsubst
            state "90-motivacao.sh" as Motivacao
            [*] --> Envsubst
            Envsubst --> Motivacao: default.conf com BFF_HOST
            Motivacao --> [*]: boas-vindas no log + loop de frases
          }
          Entrypoint --> NaoPronto: nginx escuta na porta 8080
          NaoPronto --> Pronto: readinessProbe GET / → 200 (kube-probe fora do log)
          note right of Pronto
            cada acesso vira 1 linha de log
            com uma frase de motivação
          end note
          Pronto --> Encerrando: sinal de parada (novo deploy, escala, remoção)
          Encerrando --> [*]
    ```

| Estado | O que acontece | Linha de log |
| --- | --- | --- |
| **Pending** | o Kubernetes baixa a imagem do registry | — |
| **Entrypoint** | `20-envsubst-on-templates.sh` gera o `default.conf` com `BFF_HOST`; depois `90-motivacao.sh` escreve as boas-vindas e inicia o heartbeat | `Frontend de vitrine no ar, porta 8080, BFF em vitrine-bff:3001` |
| **Fora do Service** | o nginx escuta na `8080`, a readiness probe ainda não passou | — |
| **Pronto** | `GET /` respondeu `200`; cada acesso vira uma linha de log | `GET / 200 0.000s \| frase` |
| **Encerrando** | novo deploy, escala para baixo ou remoção | — |
