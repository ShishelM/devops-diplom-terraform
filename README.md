# Облачная инфраструктура в Yandex Cloud (Terraform)

> **Главный репозиторий дипломного проекта:** [ShishelM/devops-diplom](https://github.com/ShishelM/devops-diplom)

Репозиторий содержит Terraform-конфигурацию для автоматического развертывания отказоустойчивой инфраструктуры кластера Kubernetes в Yandex Cloud с приватной сетью, Bastion-хостом, NAT-шлюзом и сетевым балансировщиком.

---

## 1. Архитектура развёртываемой инфраструктуры

* **Сеть (`VPC`):** частная сеть с подсетями в зонах `ru-central1-a`, `ru-central1-d`, `ru-central1-e`.
* **Выход в интернет (`NAT Gateway`):** облачный шлюз и таблица маршрутизации для приватных узлов.
* **Публичный контур:**
  * **`bastion`** (публичный IP для SSH-доступа через `ProxyJump` и работы Self-Hosted GitHub Runner).
  * **`diplom-nlb`** (сетевой балансировщик с единым внешним IP на порту `80`).
* **Приватный контур (`nat = false`):**
  * Control-plane узел (`master-1`) и worker-узлы (`worker-1`, `worker-2`).
* **Интеграция с Ansible:** автоматическая генерация файла `hosts.yaml` с настройкой `ProxyJump` через Bastion-хост для развертывания через Kubespray.

---

## 2. Структура репозитория

* `.github/workflows/terraform.yml` — CI/CD пайплайн (validate, plan, apply).
* `bootstrap/` — инициализация S3-бакета и сервисного аккаунта.
* `infra/` — основная инфраструктура (VPC, ВМ, NLB, Ansible inventory).
* `Makefile` — автоматизация управления жизненным циклом инфраструктуры.

---

## 3. Предварительные требования

* [Terraform](https://hashicorp.com) (`>= 1.5.0`)
* [Yandex Cloud CLI (`yc`)](https://yandex.cloud) с настроенным профилем
* Пара SSH-ключей (`~/.ssh/id_ed25519` и `~/.ssh/id_ed25519.pub`)

---

## 4. Пошаговая инструкция по развертыванию

1. **Инициализация (`bootstrap`)**: экспортируйте переменные окружения и выполните `make bootstrap`:
   ```bash
   export TF_VAR_yc_token=$(yc iam create-token)
   export TF_VAR_cloud_id=$(yc config get cloud-id)
   export TF_VAR_folder_id=$(yc config get folder-id)
   export TF_VAR_bucket_name="<имя-вашего-s3-бакета>"
   make bootstrap
   ```
2. **Развертывание (`infra`)**: выполните последовательно `make init`, `make plan` и `make apply`.
3. **Удаление**: для очистки ресурсов выполните `make destroy`.

---

## 5. Настройка CI/CD (GitHub Actions)

Пайплайн `.github/workflows/terraform.yml` автоматически выполняет проверку и применение конфигураций. В настройках репозитория (`Settings → Secrets and variables → Actions`) необходимо задать секреты Yandex Cloud (`YC_CLOUD_ID`, `YC_FOLDER_ID`, `YC_SA_KEY`), S3-хранилища (`S3_BUCKET`, `S3_ACCESS_KEY`, `S3_SECRET_KEY`) и SSH (`SSH_PUBLIC_KEY`).
