# HostExporterDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `up{job="node"} == 0` 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

vmagent не может собрать метрики node_exporter. Экспортер слушает только на `172.17.0.1:9100` (docker0), доступ из Docker-сетей открывает правило ufw.

## Влияние

- Метрики хоста (CPU, RAM, диск, время, systemd, бэкапы через textfile) перестают обновляться.
- Остальные `Host*`-алерты подавлены inhibit-правилом — пока этот алерт горит, хост «слепой».

## Диагностика

1. Контейнер и его логи:

```bash
# [VM]
docker compose ps node-exporter
docker compose logs --tail=50 node-exporter
```

2. Слушает ли экспортер docker0 и открыт ли порт для Docker-сетей:

```bash
# [VM]
ss -ltnp | grep 9100
ip -4 addr show docker0
sudo ufw status | grep 9100
```

3. Доступность из сети стенда (как её видит vmagent):

```bash
# [VM]
docker compose run --rm --no-deps -T toolbox -fsS -m 5 http://host.docker.internal:9100/metrics | head -n 3
```

## Устранение

- Контейнер остановлен — `make up` (или `docker compose up -d node-exporter`).
- Сменился адрес docker0 (`bip` в `/etc/docker/daemon.json`) — верните `172.17.0.1/16` или задайте `docker_host_gateway_ip` в terraform.tfvars и `make apply && make up`.
- Нет правила ufw — перезапустите `make bootstrap` (идемпотентен) или добавьте правило из `scripts/vm-bootstrap.sh` вручную.

## Связанные алерты

- [HostRebooted](HostRebooted.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
