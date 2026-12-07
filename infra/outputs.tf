output "bastion_external_ip" {
  description = "Внешний IP-адрес Bastion-хоста"
  value       = yandex_compute_instance.bastion.network_interface[0].nat_ip_address
}

output "load_balancer_external_ip" {
  description = "Внешний IP-адрес сетевого балансировщика (порт 80 для приложения и Grafana)"
  value       = one(yandex_lb_network_load_balancer.diplom_nlb.listener[*].external_address_spec[*].address)[0]
}

output "nodes_internal_ips" {
  description = "Внутренние IP-адреса приватных нод кластера"
  value = {
    for k, v in yandex_compute_instance.k8s_nodes : k => v.network_interface[0].ip_address
  }
}
