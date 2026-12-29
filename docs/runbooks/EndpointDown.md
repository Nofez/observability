# EndpointDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | HTTPS-проба blackbox через nginx (`https_2xx` / `https_401`) не проходит 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Синтетическая проверка с точки зрения клиента: blackbox ходит на `https://<сервис>.<LAB_DOMAIN>` через тот же nginx и TLS, что и браузер. Падает при недоступном upstream, ошибке TLS, таймауте или неожиданном коде ответа.

## Влияние

- Пользователь не может открыть UI/API (метка `instance` — какой URL).

## Диагностика

1. Что отвечает edge:

```bash
# [VM]
curl -sS -o /dev/null -w '%{http_code}\n' --cacert .generated/tls/ca.crt --resolve grafana.<LAB_DOMAIN>:443:<VM_IP> https://grafana.<LAB_DOMAIN>/api/health
docker compose logs --tail=50 nginx
```

2. Детали пробы (причина fail):

```bash
# [VM]
docker compose run --rm --no-deps -T toolbox -sS 'http://blackbox-exporter:9115/probe?module=https_2xx&target=https://grafana.<LAB_DOMAIN>/api/health&debug=true' | tail -n 30
```

3. Logs Explorer: `{service="nginx"} status:>=500` — 502 значит, что упал upstream.

## Устранение

- 502 — поднимите upstream-сервис (`docker compose ps`, `make up`).
- Ошибка TLS/истёк сертификат — [TlsCertExpiringSoon](TlsCertExpiringSoon.md), `make rotate-certs`.
- 403 — изменился allowlist: подсети Docker-сетей должны быть в `allowlist.conf` (рендерит Terraform).

## Связанные алерты

- [DemoAppDown](DemoAppDown.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)
- [TlsCertExpiringSoon](TlsCertExpiringSoon.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
