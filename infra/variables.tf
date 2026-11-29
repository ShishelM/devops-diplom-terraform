variable "sa_key_file" {
  type        = string
  description = "Путь к JSON ключу сервисного аккаунта"
  default     = "../authorized_key.json"
}

variable "cloud_id" {
  type        = string
  default     = "b1gj3qbamvs4h8r8keio"
}

variable "folder_id" {
  type        = string
  default     = "b1g9af9fe1gsnt7r0n36"
}

variable "ssh_public_key_path" {
  type        = string
  description = "Путь к публичному SSH ключу"
  default     = "~/.ssh/id_ed25519.pub"
}

variable "subnets" {
  type = map(object({
    zone = string
    cidr = string
  }))
  default = {
    "subnet-a" = { zone = "ru-central1-a", cidr = "10.10.1.0/24" }
    "subnet-d" = { zone = "ru-central1-d", cidr = "10.10.3.0/24" }
    "subnet-e" = { zone = "ru-central1-e", cidr = "10.10.2.0/24" }
  }
}

variable "vms" {
  type = map(object({
    zone          = string
    subnet_key    = string
    cores         = number
    memory        = number
    core_fraction = number
    disk_size     = number
    role          = string
  }))
  default = {
    "master-1" = {
      zone          = "ru-central1-a"
      subnet_key    = "subnet-a"
      cores         = 2
      memory        = 4
      core_fraction = 20
      disk_size     = 20
      role          = "master"
    }
    "worker-1" = {
      zone          = "ru-central1-e"
      subnet_key    = "subnet-e"
      cores         = 2
      memory        = 4
      core_fraction = 20
      disk_size     = 20
      role          = "worker"
    }
    "worker-2" = {
      zone          = "ru-central1-d"
      subnet_key    = "subnet-d"
      cores         = 2
      memory        = 4
      core_fraction = 20
      disk_size     = 20
      role          = "worker"
    }
  }
}
