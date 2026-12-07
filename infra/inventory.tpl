all:
  hosts:
%{ for name, vm in vms ~}
    ${name}:
      ansible_host: ${vm.network_interface[0].ip_address}
      ip: ${vm.network_interface[0].ip_address}
      access_ip: ${vm.network_interface[0].ip_address}
      ansible_user: ${ssh_user}
      ansible_ssh_common_args: '-o ProxyJump=${ssh_user}@${bastion_ip} -o StrictHostKeyChecking=no'
%{ endfor ~}
  children:
    kube_control_plane:
      hosts:
        master-1:
    kube_node:
      hosts:
        worker-1:
        worker-2:
    etcd:
      hosts:
        master-1:
    k8s_cluster:
      children:
        kube_control_plane:
        kube_node:
    calico_rr:
      hosts: {}
