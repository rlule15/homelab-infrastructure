data "proxmox_vm" "ubuntu_template" {
  id        = var.ubuntu_template_vm_id
  node_name = var.proxmox_node_name

  lifecycle {
    postcondition {
      condition     = self.template
      error_message = "The specified Ubuntu VM is not a Proxmox template."
    }
  }
}

# data "proxmox_vm" "rhel10_template" {
#   id        = var.rhel10_template_vm_id
#   node_name = var.proxmox_node_name

#   lifecycle {
#     postcondition {
#       condition     = self.template
#       error_message = "The specified RHEL 10 VM is not a Proxmox template."
#     }
#   }
# }
