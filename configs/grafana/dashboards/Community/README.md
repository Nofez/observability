# Community dashboards

Каталог наполняется скриптом `scripts/fetch-dashboards.sh` (дашборды с grafana.com
по ID с закреплёнными ревизиями). JSON-файлы здесь в `.gitignore` — у дашбордов
grafana.com разные лицензии, поэтому они скачиваются, а не хранятся в репозитории.

```bash
# [HOST] (нужны curl и jq), затем синхронизация на VM:
make dashboards && make sync
```

Grafana подхватывает новые файлы за ~60 секунд (updateIntervalSeconds) в папке **Community**.
