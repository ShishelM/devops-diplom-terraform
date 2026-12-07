data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts"
}

# 1. VPC-сеть, NAT-шлюз и таблица маршрутизации для приватных нод
resource "yandex_vpc_network" "diplom_vpc" {
  name = "diplom-vpc"
}

resource "yandex_vpc_gateway" "nat_gateway" {
  name = "diplom-nat-gateway"
  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "private_rt" {
  name       = "diplom-private-rt"
  network_id = yandex_vpc_network.diplom_vpc.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat_gateway.id
  }
}

resource "yandex_vpc_subnet" "diplom_subnets" {
  for_each       = var.subnets
  name           = "diplom-${each.key}"
  zone           = each.value.zone
  network_id     = yandex_vpc_network.diplom_vpc.id
  v4_cidr_blocks = [each.value.cidr]
  route_table_id = yandex_vpc_route_table.private_rt.id
}

# 2. Выделенный Bastion-хост с публичным IP
resource "yandex_compute_instance" "bastion" {
  name        = "bastion"
  hostname    = "bastion"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = 10
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.diplom_subnets["subnet-a"].id
    nat       = true
  }

  scheduling_policy {
    preemptible = var.preemptible
  }

  metadata = {
    serial-port-enable = 1
    user-data = templatefile("${path.module}/cloud-init.yml", {
      ssh_user = var.ssh_user
      ssh_key  = trimspace(file(pathexpand(var.ssh_public_key_path)))
    })
  }
}

# 3. Приватные ноды кластера Kubernetes (без публичных IP: nat = false)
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
    nat       = false
  }

  scheduling_policy {
    preemptible = var.preemptible
  }

  metadata = {
    serial-port-enable = 1
    user-data = templatefile("${path.module}/cloud-init.yml", {
      ssh_user = var.ssh_user
      ssh_key  = trimspace(file(pathexpand(var.ssh_public_key_path)))
    })
  }
}

# 4. Целевая группа и Network Load Balancer для доступа на 80 порт воркеров
resource "yandex_lb_target_group" "k8s_workers_tg" {
  name = "diplom-workers-tg"

  dynamic "target" {
    for_each = { for k, v in yandex_compute_instance.k8s_nodes : k => v if var.vms[k].role == "worker" }
    content {
      subnet_id = target.value.network_interface[0].subnet_id
      address   = target.value.network_interface[0].ip_address
    }
  }
}

resource "yandex_lb_network_load_balancer" "diplom_nlb" {
  name = "diplom-nlb"

  listener {
    name        = "http-listener"
    port        = 80
    target_port = 80
    protocol    = "tcp"
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.k8s_workers_tg.id

    healthcheck {
      name                = "tcp-80-check"
      interval            = 5
      timeout             = 2
      unhealthy_threshold = 2
      healthy_threshold   = 2
      tcp_options {
        port = 80
      }
    }
  }
}

# 5. Генерация hosts.yaml для Kubespray с пробросом через Bastion
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/inventory.tpl", {
    vms        = yandex_compute_instance.k8s_nodes
    ssh_user   = var.ssh_user
    bastion_ip = yandex_compute_instance.bastion.network_interface[0].nat_ip_address
  })
  filename = var.ansible_inventory_path
}
