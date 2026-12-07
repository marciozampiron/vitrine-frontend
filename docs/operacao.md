# Operação

Tudo pelo Backstage, sem `kubectl`.

| Preciso... | Onde |
| --- | --- |
| ver pods e o Ingress | aba **Kubernetes** |
| ver os logs com frases | aba **Kubernetes** → clique no pod |
| abrir a aplicação | link **Abrir aplicacao** → <http://vitrine.localhost:8088> |
| escalar | *Create → Escalar aplicacao* (System `vitrine`, **So o frontend**) |
| voltar a versão | *Create → Rollback da aplicacao* |
| remover tudo | *Create → Remover aplicacao* |

## Rollback do frontend

Escolhendo **Frontend e BFF** no rollback, este repositório volta para a
versão sem frases no log, e o BFF volta da v3 para a v2. Escolhendo só o BFF,
o frontend continua como está e apenas a mensagem da tela muda.

!!! warning "O Git continua sendo a verdade"
    O rollback troca a versão no cluster. O próximo merge na `main` publica
    de novo o que estiver lá. Para fixar uma versão, faça *revert* por PR.

## Troubleshooting

| Sintoma | Causa provável | O que fazer |
| --- | --- | --- |
| `vitrine.localhost:8088` não abre | port-forward do ingress parado | rode `make port-forward` na plataforma |
| Tela mostra **BFF indisponivel** | BFF sem pods prontos | aba **Kubernetes** do `vitrine-bff` |
| `404` em todas as rotas | Ingress ausente | confira o Ingress na aba **Kubernetes** |
| Log sem frases | versão anterior em execução (rollback) | normal após rollback; o próximo deploy da `main` traz de volta |
| Pod não fica pronto | nginx não subiu (config inválida) | logs do pod: as linhas do `docker-entrypoint` mostram o erro |
