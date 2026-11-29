# Облачная инфраструктура в Yandex Cloud (Terraform)

Репозиторий содержит конфигурацию Terraform для автоматического развертывания облачной инфраструктуры под кластер Kubernetes в Yandex Cloud.

## Состав репозитория и инструкция
* **`bootstrap/`** — инициализация S3-бакета и сервисного аккаунта `diplom-terraform-sa`.
* **`infra/`** — развертывание VPC, подсетей и 3 виртуальных машин (`master-1`, `worker-1`, `worker-2`) на Ubuntu 24.04 LTS.
* **`Makefile`** — управление жизненным циклом (`make bootstrap`, `make init`, `make plan`, `make apply`, `make destroy`).
* **`.github/workflows/terraform.yml`** — CI/CD пайплайн в GitHub Actions с настройкой секретов доступа к Yandex Cloud и S3.

### Быстрый старт
1. Настройте переменные окружения и выполните bootstrap:
   ```bash
   export TF_VAR_yc_token=$(yc iam create-token)
   export TF_VAR_cloud_id=$(yc config get cloud-id)
   export TF_VAR_folder_id=$(yc config get folder-id)
   export TF_VAR_bucket_name="<имя-вашего-s3-бакета>"
   make bootstrap
   ```
2. Разверните инфраструктуру:
   ```bash
   make init && make plan && make apply
   ```
3. Для удаления ресурсов используйте:
   ```bash
   make destroy
   ```
