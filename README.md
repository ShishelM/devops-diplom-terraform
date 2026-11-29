# Облачная инфраструктура в Yandex Cloud (Terraform)

Репозиторий содержит конфигурацию Terraform для развертывания облачной инфраструктуры под кластер Kubernetes в Yandex Cloud.

## Структура репозитория

* `bootstrap/` — первичная инициализация: создание сервисного аккаунта `diplom-terraform-sa`, назначение минимально необходимых ролей (`vpc.admin`, `compute.admin`, `load-balancer.admin`, `storage.admin`, `iam.serviceAccounts.user`) и создание S3-бакета `shishelm-diplom-tfstate-2026` для хранения файла состояния.
* `infra/` — основная конфигурация инфраструктуры с удаленным S3-бэкендом:
  * VPC-сеть `diplom-vpc` и 3 подсети в разных зонах доступности (`ru-central1-a`, `ru-central1-d`, `ru-central1-e`).
  * 3 прерываемые виртуальные машины на базе Ubuntu 24.04 LTS (`standard-v3`, 2 vCPU, 20% core fraction, 4 GB RAM, 20 GB HDD):
    * `master-1` (`ru-central1-a`) — control-plane и etcd;
    * `worker-1` (`ru-central1-e`) — worker-нода;
    * `worker-2` (`ru-central1-d`) — worker-нода.
  * Автоматическая генерация файла инвентаря `hosts.yaml` для Kubespray по шаблону `hosts.tftpl`.
* `Makefile` — автоматизация локальных команд (`make init`, `make plan`, `make apply`, `make destroy`).
* `.github/workflows/terraform.yml` — CI/CD пайплайн: проверка (`validate` и `plan`) на Pull Request и автоматическое применение (`apply`) при коммите в ветку `main`.

## Инструкция по развертыванию с нуля

### 1. Подготовка S3-бэкенда и сервисного аккаунта (`bootstrap`)
```bash
export TF_VAR_yc_token=\$(yc iam create-token)
export TF_VAR_cloud_id=\$(yc config get cloud-id)
export TF_VAR_folder_id=\$(yc config get folder-id)

cd bootstrap
terraform init
terraform apply -auto-approve

# Сохраняем ключ сервисного аккаунта
yc iam key create --service-account-name diplom-terraform-sa -o ../authorized_key.json
```

### 2. Развертывание основной инфраструктуры (`infra`)
Создайте в корне репозитория файл `.env.s3` с ключами доступа к S3-бакету (`S3_ACCESS_KEY` и `S3_SECRET_KEY`), полученными из outputs этапа `bootstrap`, после чего выполните:

```bash
make init
make apply
```

Для полного удаления ресурсов инфраструктуры используйте:
```bash
make destroy
```

## CI/CD Pipeline
При каждом коммите в ветку `main` автоматически запускается GitHub Actions workflow (`Terraform CI/CD`), который инициализирует S3-бэкенд, проверяет конфигурацию и применяет изменения в Yandex Cloud.
