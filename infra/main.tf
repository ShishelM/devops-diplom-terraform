# Актуальный образ Ubuntu 24.04 LTS
data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts"
}

# Сеть и 3 подсети в разных зонах доступности
resource "yandex_vpc_network" "diplom_vpc" {
  name = "diplom-vpc"
}

resource "yandex_vpc_subnet" "diplom_subnets" {
  for_each       = var.subnets
  name           = "diplom-${each.key}"
  zone           = each.value.zone
  network_id     = yandex_vpc_network.diplom_vpc.id
  v4_cidr_blocks = [each.value.cidr]
}

# Виртуальные машины для кластера Kubernetes
resource "yandex_compute_instance" "k8s_nodes" {
  for_each    = var.vms
  name        = each.key
  hostname    = each.key
  platform_id = "standard-v3"
  zone        = each.value.zone

  resources {
    cores         = each.value.cores
    memory        = each.value.memory
    core_fraction = each.value.core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = each.value.disk_size
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.diplom_subnets[each.value.subnet_key].id
    nat       = true
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    serial-port-enable = 1
    user-data = templatefile("${path.module}/cloud-init.yml", {
      ssh_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
    })
  }
}

# Генерация файла hosts.yaml для Ansible / Kubespray
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/hosts.tftpl", {
    vms = yandex_compute_instance.k8s_nodes
  })
  filename = "${path.module}/../../devops-diplom-ansible/inventory/mycluster/hosts.yaml"
}
