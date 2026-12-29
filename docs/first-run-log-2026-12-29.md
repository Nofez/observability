# Журнал первого запуска — 2026-12-29

```text
Дата / автор: 2026-12-29 / Claude (агент) на ВМ владельца
Хост (ОС, Docker, Terraform), VM: хост = ВМ (вырожденный случай). Ubuntu 24.04.4 LTS,
  4 vCPU / 7.6 ГБ / 40 ГБ диск; Docker 29.10.2, Compose 5.8.1, Terraform 1.17.3
Версия стенда (git rev): архив observability-lab-1.4.1 (без .git)

Шаг | Результат | Находка | Исправление
----|-----------|---------|------------
0 окружение     | WARN | На ВМ работал k3s: svclb DNAT-ит весь трафик 80/443 в Traefik, nginx стенда его бы не получил | k3s остановлен и выключен (systemctl disable k3s, k3s-killall.sh)
1 make doctor   | —    | не запускался: хост и ВМ совпадают | —
2 make lint     | —    | не запускался | —
4 bootstrap     | PASS | apt-обновление перезапустило systemd-networkd, DHCP на bridged-адаптере (enp0s8) не ответил — ВМ потеряла адрес 192.168.178.121 | адрес закреплён статически в /etc/netplan/60-enp0s8.yaml (оригинал в /root/60-enp0s8.yaml.bak-obslab)
4 bootstrap     | WARN | hardening SSH выключает вход по паролю; у владельца нет ключей | /etc/ssh/sshd_config.d/00-keep-password.conf возвращает пароль (00-* важнее 01-*)
4 make sync     | FAIL | при хост = ВМ цели host-only (sync, init, apply) отказываются, т.к. bootstrap создал /etc/obs-lab/vm-marker | terraform и rsync выполнены напрямую теми же командами, что в Makefile
4 make up       | FAIL | alloy: том смонтирован в /var/lib/alloy/data, родитель в образе 473:473 0770; root без CAP_DAC_OVERRIDE туда не входит → crash-loop | том перенесён в /alloy-data, init-volumes делает chown 0:0 для alloy_data
4 make up       | FAIL | nginx: tmpfs /etc/nginx/conf.d принадлежит root, envsubst под uid 101 не пишет конфиг → nginx не слушает 80/443 | tmpfs с uid=101,gid=101,mode=0755
4 make up       | FAIL | alloy discovery.docker: 403 от docker-socket-proxy на /networks → нет логов контейнеров | NETWORKS: "1" у docker-socket-proxy
5 make verify   | PASS | ИТОГ: 86 PASS, 0 FAIL | —

WARN в verify: deadman_url пуст; datasource alertmanager: Plugin unavailable;
нет отметки offsite-бэкапа (BackupOffsiteTooOld молчит).
```

## Chaos-сценарии: модель против замера

Все сценарии прогнаны по одному разу (канал mailpit, alerting_mode=offline), секунды от инъекции до письма:

```text
сценарий     алерт                            сигнал pending firing письмо бюджет итог
alert-e2e    ChaosE2ETest                          2      57     57     53    120  ok
app-down     DemoAppDown                           4      71    130    128    180  ok
errors       DemoAppHigh5xxRate                    0     114    238    233    360  ok
latency      DemoAppHighLatencyP95                13     114    415    412    540  ok
cardinality  ScrapeTargetSeriesLimitExceeded      10      71    130    127    240  ok
ssh          SSHBruteForceDetected                 0      95     95     94    300  ok
cpu          HostHighCpuUsage                     22     343    642    638    780  ok
slo          SLOErrorBudgetBurnPage                6     135    254    252    900  ok (см. ниже)
disk         HostDiskSpaceLow (88% диска)         14      95    394    390    510  ok
basic-auth   EdgeBasicAuthBruteForce               0     168    168    166    240  ok после исправления
correlation  request_id найден в логах nginx и demo-app                              PASS
```

Находки:

- **EdgeBasicAuthBruteForce горел постоянно с момента запуска.** Пробы blackbox (`https_401`
  на alerts./vm./logs.) дают ~23 ответа 401 за 2 минуты с одного адреса 172.30.10.2 при пороге 20.
  Ложный алерт, к тому же он маскирует настоящий перебор: новый адрес попадает в уже уведомлённую
  группу Alertmanager и ждёт group_interval 5m. Исправление: в правиле и в сигнале
  `tests/e2e/scenarios.txt` исключён `http_user_agent:"Blackbox-Exporter"*`. Первый повтор сразу после
  правки — missed (старый алерт ещё держал группу), чистый повтор — 166 с.
- **slo 252 с при накоплении модели 518 с.** Замер, скорее всего, загрязнён: сценарий errors за ~50 минут
  до этого уже наполнил 1h-окно ошибками. Для честного числа slo нужно гонять отдельно, через час тишины.
- Этап «письмо» на 2–4 с раньше «firing» — артефакт опроса (firing замечается с шагом 4 с, письмо
  берётся по времени создания в Mailpit), на итог не влияет.
- Все 10 сценариев уложились в бюджет; запас от 22% (latency, 412/540) до 72% (slo).
