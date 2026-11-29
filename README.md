# Облачная инфраструктура в Yandex Cloud (Terraform)

Репозиторий предназначен для автоматического развертывания базовой инфраструктуры в Yandex Cloud с помощью Terraform и `Makefile`.

## Что делают скрипты и `Makefile`

* **`bootstrap/`**: Создает сервисный аккаунт, S3-бакет для стейта Terraform и генерирует `.env.s3`.
* **`infra/`**: Разворачивает VPC, подсети в зонах `ru-central1-a/d/e`, виртуальные машины на Ubuntu 24.04 LTS и файл инвентаря `hosts.yaml`.
* **`Makefile`**: Оборачивает команды Terraform (`make bootstrap`, `make init`, `make plan`, `make apply`, `make destroy`).

---

## Пошаговая инструкция по развертыванию

### Требования
* [Terraform](https://hashicorp.com) (>= 1.5.0) и [Yandex Cloud CLI (`yc`)](https://yandex.cloud).
* Авторизованный профиль `yc` и SSH-ключи (`~/.ssh/id_ed25519`).

### Шаг 1. Инициализация окружения (`bootstrap`)
```bash
export TF_VAR_yc_token=\$(yc iam create-token)
export TF_VAR_cloud_id=\$(yc config get cloud-id)
export TF_VAR_folder_id=\$(yc config get folder-id)
export TF_VAR_bucket_name="<уникальное-имя-вашего-s3-бакета>"

make bootstrap
```

### Шаг 2. Развертывание инфраструктуры (`infra`)
```bash
make init
make plan
make apply
```

### Шаг 3. Удаление ресурсов
```bash
make destroy
```

---

## CI/CD (GitHub Actions)

Автоматический пайплайн настроен в `.github/workflows/terraform.yml` (`terraform validate`, `terraform plan` в PR и `terraform apply` в `main`). Требуемые секреты настраиваются в `Settings → Secrets and variables → Actions`.
