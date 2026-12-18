resource "proxmox_cloned_vm" "test_vm" {
  node_name = var.proxmox_node_name
  name      = "lx-test001"

  clone = {
    source_vm_id = data.proxmox_vm.ubuntu_template.id
    full         = true
  }

  cpu = {
    cores   = 2
    sockets = 1
  }

  memory = {
    size = 2048
  }
}
