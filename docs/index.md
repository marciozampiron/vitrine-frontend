# vitrine-frontend

Frontend React de **vitrine**: Aplicacao vitrine da apresentacao do golden path

| | |
| --- | --- |
| Aplicacao publicada | <http://vitrine.localhost:8088> |
| Repositorio | <https://github.com/marciozampiron/vitrine-frontend> |
| BFF | [vitrine-bff](https://github.com/marciozampiron/vitrine-bff) |
| Esteira | <http://localhost:8080/job/poc-golden-path/job/vitrine-frontend/> |

## Arquitetura

```
navegador -> Ingress (vitrine.localhost) -> vitrine-frontend (nginx)
                                                        |  /api/*
                                                        v
                                                 vitrine-bff (Node)
```

O nginx da imagem serve o build do Vite e encaminha `/api/` para o Service
`vitrine-bff`. A API consumida esta descrita na aba **API** do
catalogo (`vitrine-api`).

## Desenvolvimento local

```bash
make install
make dev      # http://localhost:5173 — /api vai para o BFF em localhost:3001
make test
make scan     # gitleaks + trivy
```
