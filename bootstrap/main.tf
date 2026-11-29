# 1. Сервисный аккаунт для Terraform
resource "yandex_iam_service_account" "tf_sa" {
  folder_id   = var.folder_id
  name        = "diplom-terraform-sa"
  description = "Сервисный аккаунт для управления инфраструктурой диплома"
}

# 2. Назначение ролей (без прав суперпользователя admin на каталог)
locals {
  sa_roles = [
    "vpc.admin",
    "compute.admin",
    "load-balancer.admin",
    "storage.admin",
    "iam.serviceAccounts.user"
  ]
}

resource "yandex_resourcemanager_folder_iam_member" "sa_roles" {
  for_each  = toset(local.sa_roles)
  folder_id = var.folder_id
  role      = each.value
  member    = "serviceAccount:${yandex_iam_service_account.tf_sa.id}"
}

# 3. Статический ключ доступа для S3 (Object Storage)
resource "yandex_iam_service_account_static_access_key" "sa_static_key" {
  service_account_id = yandex_iam_service_account.tf_sa.id
  description        = "Static key for Terraform S3 backend"
}

# 4. S3 бакет для хранения terraform.tfstate
resource "yandex_storage_bucket" "tfstate_bucket" {
  bucket     = var.bucket_name
  access_key = yandex_iam_service_account_static_access_key.sa_static_key.access_key
  secret_key = yandex_iam_service_account_static_access_key.sa_static_key.secret_key

  depends_on = [yandex_resourcemanager_folder_iam_member.sa_roles]
}

# 5. Автоматическая генерация .env.s3 для запуска основной инфраструктуры
resource "local_sensitive_file" "env_s3" {
  content  = <<-EOT
    S3_BUCKET=${yandex_storage_bucket.tfstate_bucket.bucket}
    S3_ACCESS_KEY=${yandex_iam_service_account_static_access_key.sa_static_key.access_key}
    S3_SECRET_KEY=${yandex_iam_service_account_static_access_key.sa_static_key.secret_key}
    TF_VAR_cloud_id=${var.cloud_id}
    TF_VAR_folder_id=${var.folder_id}
  EOT
  filename = "${path.module}/../.env.s3"
}