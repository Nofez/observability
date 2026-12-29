# IcmpUnreachable

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | внутренняя ICMP-проба (`scope=internal`) не проходит 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Нет ответа на ping от внутреннего адреса (шлюз docker0 / VM). Обычно означает проблему сети Docker или правила ufw.

## Влияние

- Связность между контейнерами и хостом под вопросом — следом могут упасть scrape node_exporter и пробы.

## Диагностика

1. Проверка с VM и из контейнера blackbox:

```bash
# [VM]
ping -c 3 172.17.0.1
docker compose exec blackbox-exporter ping -c 3 host.docker.internal
sudo ufw status verbose | head -n 20
```

## Устранение

- `sudo systemctl restart docker` (Docker пересоздаст правила iptables).
- Проверьте, не включено ли блокирующее правило ufw для ICMP.

## Связанные алерты

- [TcpPortUnreachable](TcpPortUnreachable.md)
- [HostExporterDown](HostExporterDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
