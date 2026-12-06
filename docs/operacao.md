# Operacao

Tudo pelo Backstage, sem `kubectl` na maquina do desenvolvedor.

| Acao | Onde |
| --- | --- |
| Ver pods, deployments e eventos | aba **Kubernetes** desta pagina |
| Ver logs (com frases de motivacao) | aba **Kubernetes** → clique no pod |
| Escalar | *Create → Escalar aplicacao* (System `vitrine`) |
| Voltar para a versao anterior | *Create → Rollback da aplicacao* |
| Remover aplicacao, repositorios e catalogo | *Create → Remover aplicacao* |

Os workloads levam o label `backstage.io/kubernetes-id: vitrine`:
e por ele que o portal encontra, escala, faz rollback e remove os recursos.
