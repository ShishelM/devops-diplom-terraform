output "nodes_external_ips" {
  description = "Внешние IP-адреса нод кластера"
  value = {
    for k, v in yandex_compute_instance.k8s_nodes : k => v.network_interface[0].nat_ip_address
  }
}

output "nodes_internal_ips" {
  description = "Внутренние IP-адреса нод кластера"
  value = {
    for k, v in yandex_compute_instance.k8s_nodes : k => v.network_interface[0].ip_address
  }
}
