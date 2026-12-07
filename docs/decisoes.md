# Decisões

## 1. Mesma origem para tela e API

O navegador só conhece `vitrine.localhost`. O nginx encaminha `/api/*` para o
BFF dentro do cluster. Sem CORS e sem URLs internas expostas.

## 2. nginx em vez de servidor Node

A tela é estática depois do `vite build`. O nginx serve arquivos, faz o
proxy e escreve o log, com uma imagem final sem Node.

## 3. Configuração por variável de ambiente

O destino do proxy vem de `BFF_HOST`, aplicado pelo `envsubst` da imagem
oficial. A mesma imagem serve qualquer ambiente.

## 4. Ingress no repositório do frontend

Quem publica o endereço é a peça que o usuário acessa. Remover a aplicação
pelo portal remove também o Ingress.

## 5. Logs úteis para a demo e para a operação

Uma linha por acesso com status e duração; o `kube-probe` fica de fora. As
frases de motivação dão vida à aba **Kubernetes** e somem com um rollback,
o que torna a troca de versão visível.
