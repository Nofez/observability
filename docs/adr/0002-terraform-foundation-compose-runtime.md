# ADR-0002. Terraform — фундамент, Docker Compose — контейнеры

* **Статус:** принят (v1.0)
* **Дата:** 2026-12-19

## Контекст

Нужен IaC «от первой команды», но контейнеры удобнее описывать Compose (healthchecks, профили,
`depends_on`), а Terraform-провайдер Docker для 18+ сервисов многословен и хуже читается.
Данные не должны пропадать при `docker compose down -v`.

## Решение

Terraform (на хосте) владеет **фундаментом**: локальный Root CA и SAN-сертификат, пароли, `.env`,
htpasswd, allowlist, Docker-сети и тома на VM (провайдер `kreuzwerker/docker` по `ssh://`), проверка
готовности VM и передача артефактов (`terraform_data` + provisioners). Docker Compose (на VM) владеет
контейнерами и подключается к сетям/томам как `external: true`.

## Последствия

* (+) У каждого объекта один владелец; `terraform destroy` не трогает контейнеры, `compose down -v` — данные.
* (+) Секреты не попадают в `.env` и репозиторий: Terraform пишет файлы, Compose монтирует их как Docker secrets.
* (−) Terraform state содержит все секреты — его нужно хранить как секрет (`make backup-host-secrets`, remote state с шифрованием).
* (−) После пересоздания VM триггеры provisioners не меняются — нужен явный `make repush`.
* Тесты логики Terraform выполняются без VM: `terraform test` с `mock_provider "docker"` (ADR-0008).

## Альтернативы

* Только Compose + shell — нет декларативного PKI/секретов и плана изменений.
* Только Terraform (`docker_container`) — тяжело читать и поддерживать 18+ сервисов.
* Ansible — уместен для N хостов (раздел 10.3 README), для одной VM избыточен.
