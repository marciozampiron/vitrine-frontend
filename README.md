# vitrine-frontend

Frontend React de **vitrine**: Aplicacao vitrine da apresentacao do golden path

Depende do BFF em [vitrine-bff](https://github.com/marciozampiron/vitrine-bff).

## Desenvolvimento

```bash
make install
make dev      # http://localhost:5173 — /api vai para o BFF em localhost:3001
make test
make scan     # requer gitleaks e trivy instalados
```

Rode o BFF em paralelo (`make dev` no repositório dele) para a chamada `/api/hello` funcionar.

## Esteira (Jenkins)

Todo branch: `make scan install test build`. Na `main`, também `make image push deploy`:
imagem com tag do commit, push para o registry interno e deploy no namespace `apps`.

O nginx da imagem encaminha `/api/` para o Service `vitrine-bff`, criado pelo deploy do BFF.

Publicado em <http://vitrine.localhost:8088> (Ingress; requer `make port-forward` na plataforma).
A documentacao completa esta na aba **Docs** do Backstage.

## Deploy manual no Minikube

```bash
eval $(minikube -p platform-poc docker-env)
make image deploy
```
