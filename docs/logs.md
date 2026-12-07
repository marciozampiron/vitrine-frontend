# Logs

O nginx do frontend escreve uma linha por acesso, e cada linha termina com uma
**frase de motivação**. Um script de start escreve as boas-vindas e um
heartbeat periódico.

## Onde ver

=== "Backstage (recomendado)"

    Entidade `vitrine-frontend` → aba **Kubernetes** → clique no pod → **logs**.

=== "Terminal"

    ```bash
    kubectl -n apps logs deploy/vitrine-frontend -f
    ```

## Exemplos reais

```text
2026-12-06T22:04:08Z Frontend de vitrine no ar, porta 8080, BFF em vitrine-bff:3001
2026-12-06T22:04:08Z Criado pelo golden path: repositório, esteira e deploy sem ticket. | O jeito certo é o jeito mais fácil. 🛣️
2026-12-06T22:04:16+00:00 GET / 200 0.000s | Deploy feito pelo portal, sem ticket. Bora! 🚀
2026-12-06T22:04:16+00:00 GET /api/hello 200 0.001s | Automatize o chato e foque no que importa.
2026-12-06T22:04:39Z Tudo certo por aqui. | Deploy feito pelo portal, sem ticket. Bora! 🚀
2026-12-07T13:10:29+00:00 GET /api/hello 200 0.001s | Seu código está em produção. Respira e comemora! 🎉
```

## Como funciona

| Peça | Arquivo | O que faz |
| --- | --- | --- |
| Formato | `nginx.conf` (`log_format motivacao`) | `horário método caminho status duração \| frase` |
| Escolha da frase | `nginx.conf` (`map $request_id $frase`) | o `$request_id` é um hexadecimal aleatório; o 1º caractere escolhe uma de 16 frases |
| Sem ruído | `nginx.conf` (`map $http_user_agent $registrar`) | chamadas do `kube-probe` não entram no log |
| Acentos e emojis | `escape=none` | sem isso, `é` viraria `\xC3\xA9` |
| Boas-vindas e heartbeat | `motivacao.sh` → `/docker-entrypoint.d/90-motivacao.sh` | roda antes do nginx subir e mantém um loop em segundo plano |

```nginx
log_format motivacao escape=none '$time_iso8601 $request_method $request_uri $status ${request_time}s | $frase';
```

## Ajustes

| Variável | Padrão | Efeito |
| --- | --- | --- |
| `MOTIVACAO_INTERVALO_S` | `30` | intervalo do heartbeat em segundos; `0` desliga |

!!! note "Os dois lados registram"
    Um acesso à vitrine aparece aqui (`GET /` e `GET /api/hello`) **e** no
    log do `vitrine-bff` (`GET /api/hello`). Abrir os dois pods lado a lado é
    um bom jeito de mostrar o caminho da requisição na demo.
