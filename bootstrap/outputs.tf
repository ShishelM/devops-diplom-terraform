output "service_account_id" {
  value = yandex_iam_service_account.tf_sa.id
}

output "bucket_name" {
  value = yandex_storage_bucket.tfstate_bucket.bucket
}

output "s3_access_key" {
  value     = yandex_iam_service_account_static_access_key.sa_static_key.access_key
  sensitive = true
}

output "s3_secret_key" {
  value     = yandex_iam_service_account_static_access_key.sa_static_key.secret_key
  sensitive = true
}
