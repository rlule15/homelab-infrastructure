# homelab-infrastructure
A place to document my personal homelab services, and the IaC I use to set them up.

## Proxmox VM templates

The [Terraform configuration](terraform/) looks up two existing templates on
`proxmox_node_name`. Supply both numeric VM IDs through the private deployment
repository. Terraform checks that Proxmox marks each VM as a template. The
operator is responsible for matching each ID to the correct guest OS.

| Input | Purpose |
| --- | --- |
| `ubuntu_template_vm_id` | Source for the full clone `lx-test001` |
| `rhel10_template_vm_id` | RHEL 10 template lookup for future clones |

Both templates should configure a user with two authorized SSH keys and use
DHCP through cloud-init. The experimental `proxmox_cloned_vm` resource inherits
these settings. Keep credentials and environment-specific values outside this
public repository.
