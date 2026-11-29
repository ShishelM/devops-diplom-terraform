variable "yc_token" {
  type        = string
  description = "OAuth или IAM токен Yandex Cloud"
  sensitive   = true
}

variable "cloud_id" {
  type        = string
  description = "ID облака"
}

variable "folder_id" {
  type        = string
  description = "ID каталога"
}

variable "bucket_name" {
  type        = string
  description = "Уникальное имя S3 бакета для tfstate"
  default     = "shishelm-diplom-tfstate-2026"
}
