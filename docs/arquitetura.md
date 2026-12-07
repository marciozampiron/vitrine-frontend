# Arquitetura

## Componentes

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

| Peça | Papel |
| --- | --- |
| **Ingress** `vitrine-frontend` | publica `vitrine.localhost` no ingress-nginx do Minikube (criado por este repositório) |
| **Service** `vitrine-frontend` | `ClusterIP` porta `80` → container `8080` |
| **nginx** | serve os arquivos estáticos do Vite e faz *proxy* de `/api/*` |
| **React** | monta a tela e chama `/api/hello` |
| **vitrine-bff** | responde a API; alcançado pelo Service `vitrine-bff:3001` |

## A sequência de uma requisição

![Diagrama de sequência: uma requisição do navegador ao BFF](diagramas/sequencia-requisicao.png)

??? note "Código do diagrama (Mermaid, em docs/diagramas/sequencia-requisicao.mmd)"
    ```mermaid
        sequenceDiagram
          autonumber
          participant U as 👤 Usuário
          participant B as Navegador (React)
          participant I as Ingress (ingress-nginx)
          participant F as vitrine-frontend (nginx)
          participant S as vitrine-bff (Express)
          U->>B: abre http://vitrine.localhost:8088
          B->>I: GET / (Host: vitrine.localhost)
          I->>F: Service vitrine-frontend:80 → pod :8080
          F-->>B: index.html + bundle do Vite
          Note over F: log: GET / 200 0.000s | frase
          B->>B: React monta a tela: "Carregando..."
          B->>I: GET /api/hello
          I->>F: mesma regra do Ingress
          F->>S: proxy_pass http://vitrine-bff:3001/api/hello
          activate S
          S->>S: middleware mede o tempo da requisição
          S-->>F: 200 {"message": "Frontend conectado ao BFF de vitrine 🚀 — v3"}
          deactivate S
          Note over S: log: GET /api/hello 200 1.2ms | frase
          F-->>B: 200 (JSON repassado)
          B->>U: mostra a mensagem do BFF
          alt BFF fora do ar ou sem pods prontos
            F-->>B: 502 Bad Gateway (HTML)
            B->>U: "BFF indisponivel"
          end
    ```

1. O Ingress recebe tudo o que chega com `Host: vitrine.localhost` e entrega
   ao Service do frontend.
2. O nginx serve o `index.html` e o bundle. Rotas desconhecidas também caem
   no `index.html` (`try_files $uri /index.html`), como toda SPA.
3. O React chama `/api/hello` no **mesmo domínio**. O nginx reconhece o
   prefixo `/api/` e repassa para `http://vitrine-bff:3001`.
4. A resposta volta pelo mesmo caminho e a tela troca **Carregando...** pela
   mensagem do BFF.

## Configuração do nginx

O arquivo `nginx.conf` vira `/etc/nginx/templates/default.conf.template` na
imagem. No start, a imagem oficial roda `envsubst` e troca **só** variáveis
de ambiente definidas, como `${BFF_HOST}`; variáveis do nginx como `$uri`
ficam intactas.

```nginx
server {
  listen 8080;
  access_log /dev/stdout motivacao if=$registrar;
  location / { root /usr/share/nginx/html; try_files $uri /index.html; }
  location /api/ { proxy_pass http://${BFF_HOST}:3001; }
}
```

| Variável | Valor | Definida em |
| --- | --- | --- |
| `BFF_HOST` | `vitrine-bff` | `Dockerfile` (padrão) e Deployment (`env`) |
| `MOTIVACAO_INTERVALO_S` | `30` (padrão) | intervalo do heartbeat no log; `0` desliga |

## Recursos no Kubernetes

Todos com o label `backstage.io/kubernetes-id: vitrine`.

| Recurso | Detalhes |
| --- | --- |
| Deployment `vitrine-frontend` | sem `replicas` (a escala do portal sobrevive aos deploys) |
| Readiness probe | `GET /` na porta `8080` |
| Recursos | requests `50m` CPU / `32Mi` · limit `128Mi` |
| Service `vitrine-frontend` | porta `80` → `8080` |
| Ingress `vitrine-frontend` | classe `nginx`, host `vitrine.localhost`, caminho `/` |

??? example "Manifest completo (k8s/base/workload.yaml)"
    ```yaml
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: vitrine-frontend
      labels: {backstage.io/kubernetes-id: "vitrine"}
    spec:
      selector: {matchLabels: {app: "vitrine-frontend"}}
      template:
        metadata:
          labels: {app: "vitrine-frontend", backstage.io/kubernetes-id: "vitrine"}
        spec:
          containers:
            - name: frontend
              image: vitrine-frontend
              imagePullPolicy: IfNotPresent
              env: [{name: BFF_HOST, value: "vitrine-bff"}]
              ports: [{containerPort: 8080}]
              readinessProbe: {httpGet: {path: /, port: 8080}}
              resources: {requests: {cpu: 50m, memory: 32Mi}, limits: {memory: 128Mi}}
    ---
    apiVersion: v1
    kind: Service
    metadata:
      name: vitrine-frontend
      labels: {backstage.io/kubernetes-id: "vitrine"}
    spec:
      selector: {app: "vitrine-frontend"}
      ports: [{port: 80, targetPort: 8080}]
    ---
    apiVersion: networking.k8s.io/v1
    kind: Ingress
    metadata:
      name: vitrine-frontend
      labels: {backstage.io/kubernetes-id: "vitrine"}
    spec:
      ingressClassName: nginx
      rules:
        - host: vitrine.localhost
          http:
            paths:
              - path: /
                pathType: Prefix
                backend: {service: {name: "vitrine-frontend", port: {number: 80}}}
    ```

## No catálogo

| Campo | Valor | Efeito no Backstage |
| --- | --- | --- |
| `consumesApis` | `vitrine-api` | seta frontend → API no Catalog Graph |
| `dependsOn` | `component:default/vitrine-bff` | dependência explícita entre componentes |
| `jenkins.io/job-full-name` | `poc-golden-path/vitrine-frontend` | aba **Jenkins** |
| `backstage.io/kubernetes-id` | `vitrine` | aba **Kubernetes** |
| `backstage.io/techdocs-ref` | `dir:.` | aba **Docs** |
