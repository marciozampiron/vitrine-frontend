FROM node:22-alpine AS build
WORKDIR /app
# Manifests primeiro (cache de camada): so reinstala se dependencias mudarem.
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

FROM nginx:1.29-alpine
# Vai para templates/: a imagem nginx roda envsubst e gera conf.d/default.conf.
COPY nginx.conf /etc/nginx/templates/default.conf.template
ENV BFF_HOST=vitrine-bff
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
