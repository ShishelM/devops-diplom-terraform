variable "sa_key_file" {
  type        = string
  description = "Путь к JSON ключу сервисного аккаунта"
  default     = "../authorized_key.json"
}

variable "cloud_id" {
  type        = string
  description = "ID облака Yandex Cloud"
}

variable "folder_id" {
  type        = string
  description = "ID каталога Yandex Cloud"
}

variable "ssh_user" {
  type        = string
  description = "Имя пользователя на создаваемых ВМ"
  default     = "ubuntu"
}

variable "ssh_public_key_path" {
  type        = string
  description = "Путь к публичному SSH ключу"
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ansible_inventory_path" {
  type        = string
  description = "Путь для сохранения сгенерированного hosts.yaml для Kubespray"
  default     = "../../devops-diplom-ansible/inventory/mycluster/hosts.yaml"
}

variable "preemptible" {
  type        = bool
  description = "Использовать ли прерываемые ВМ"
  default     = false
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
