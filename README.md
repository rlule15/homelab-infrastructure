# homelab-infrastructure
A place to document my personal homelab services, and the IaC I use to set them up.

## Terraform validation

[Terraform CI](.github/workflows/terraform-ci.yml) runs on pull requests targeting
`main` or `dev` and supports manual runs. It uses Terraform 1.17.3 and TFLint
0.66.0. The configuration requires Terraform 1.2 or newer for lifecycle
postconditions. To reproduce the checks locally, run these commands from
`terraform/` with access to the provider registry or a local mirror.

```sh
terraform fmt -check -recursive
terraform init -backend=false -input=false -lockfile=readonly
terraform validate -no-color
tflint --recursive
```

Initialization uses the committed provider lock file. These checks require
no Proxmox credentials and do not verify live template IDs or permissions.

## Proxmox VM templates

The [Terraform configuration](terraform/) looks up two existing templates on
`proxmox_node_name`. Supply both numeric VM IDs through the private deployment
repository. Terraform checks that Proxmox marks each VM as a template. The
operator is responsible for matching each ID to the correct guest OS.

| Input | Purpose |
| --- | --- |
| `ubuntu_template_vm_id` | Source for the full clone `lx-test001` |
| `rhel10_template_vm_id` | Source for the full clone `lx-test002` |

Both templates should configure a user with two authorized SSH keys and use
DHCP through cloud-init. The experimental `proxmox_cloned_vm` resource inherits
these settings. Keep credentials and environment-specific values outside this
public repository.

## Ansible playbooks and inventory

The [example inventory](ansible/inventory/example.yml) uses documentation
addresses. Ansible includes members of child groups in their parent groups.

| Playbook | Target | Example hosts |
| --- | --- | --- |
| [bootstrap.yml](ansible/playbooks/bootstrap.yml) | `linux_hosts` | `lx-test002` (skipped), `lx-test001`, `lx-trfk001`, `lx-web001` |
| [rhel_admin.yml](ansible/playbooks/rhel_admin.yml) | `rhel_hosts` | `lx-test002` |
| [docker.yml](ansible/playbooks/docker.yml) | `docker_hosts` | `lx-trfk001`, `lx-web001` |
| [site.yml](ansible/playbooks/site.yml) | Bootstrap followed by Docker | Both groups in order |

The example assumes both `traefik_hosts` and `website_hosts` use Docker.
These groups describe intended workloads. The playbooks install neither
application. The bootstrap and Docker roles skip hosts outside the Debian OS family.

Keep the same target group names in the private inventory. Store shared
settings in `group_vars/` and host exceptions in `host_vars/` beside that
inventory. Set the trusted SSH sources described below before bootstrap.
The example leaves them empty to stop bootstrap before changes. Running
`docker.yml` independently skips bootstrap and its SSH checks.

With Ansible and the [required collection](ansible/requirements.yml)
installed, run these checks from the repository root without connecting
to hosts. Changing into `ansible/` lets Ansible discover
[ansible.cfg](ansible/ansible.cfg), which points to the local `roles/` directory.

```bash
cd ansible
ansible-inventory -i inventory/example.yml --graph
ansible-playbook -i inventory/example.yml playbooks/site.yml --syntax-check
ansible-playbook -i inventory/example.yml playbooks/rhel_admin.yml --syntax-check
```

When running from another directory, set `ANSIBLE_CONFIG` to the absolute
path of `ansible/ansible.cfg` in the checkout.

## RHEL administrator for Cockpit

The standalone [rhel_admin playbook](ansible/playbooks/rhel_admin.yml) targets
`rhel_hosts` and is excluded from `site.yml`. It requires an existing connection
with privilege escalation. The [role](ansible/roles/rhel_admin/tasks/main.yml)
rejects non-RHEL hosts and adds a local user to `wheel`, preserving other groups.
Verify that the host grants password-authenticated sudo to `wheel`. This can
grant full root privileges. Cockpit must already be enabled and reachable.
The role leaves Cockpit, SSH daemon settings, sudo policy and the firewall unchanged.

- Set `rhel_admin_username` in private inventory, for example `opsadmin`.
  Use a new name. The role checks the account comment and UID on subsequent
  runs to avoid promoting unrelated users. Keep the managed comment intact.
- Generate a unique temporary password per account and host in 1Password.
  Save it there and enter it at the interactive `openssl passwd -6` prompt.
  Supply only the resulting SHA-512 crypt hash as `rhel_admin_password_hash`
  via private secrets during creation. Never commit either value.
- `rhel_admin_force_password_change` defaults to `true`. On creation the role
  runs `chage -d 0`. Sign in with the temporary password and set a personal
  password before requesting administrative access. Keep console access
  available if Cockpit cannot complete the change or SSH prompts for it.
  Later runs preserve the password. If provisioning stops between creation
  and expiration, verify expiration and enforce it manually before handoff.
  Changing the username does not remove the old account.

### Optional administrator SSH keys

Verify each public key fingerprint on its device with `ssh-keygen -lf <file.pub>`.
Supply the complete public lines through private inventory, for example:

```yaml
rhel_admin_ssh_public_keys:
  - "{{ laptop_ssh_public_key }}"
  - "{{ desktop_ssh_public_key }}"
```

Keep private keys on their devices or in 1Password. The controller needs
`ssh-keygen`. The remote automation user must be able to become the new
administrator (unprivileged task execution may require `setfacl`).
The role appends missing keys to `~/.ssh/authorized_keys` as that user.
An empty list (default) leaves access unchanged. Removing a key from the list
does not revoke it. Remove lost or retired keys from the host separately.
Check mode skips SSH file changes. SSH keys do not replace the Cockpit password.

## Debian and Ubuntu bootstrap

The [base_bootstrap role](ansible/roles/base_bootstrap/) upgrades packages,
configures UFW and installs baseline tools. Failures stop processing for the
affected host. Other OS families are skipped.

The role requires gathered facts, Python 3 on the target, permission to
use `become` and [community.general](ansible/requirements.yml) on the controller.
The controller needs `ansible-core` 2.19 or newer, Git and access to GitHub.
From the `ansible/` directory, run
`ansible-galaxy collection install --offline --no-deps -r requirements.yml`.
Git fetches the pinned `community.general` 14.1.0 commit. CI skips all transitive
dependencies to avoid Galaxy lookups and runs `ansible-lint --offline`.
The UFW tasks work without the inventory filtering library. Review dependencies
before adding new plugins or upgrading the collection.

Supply these settings in the private inventory. The example addresses are
reserved for documentation.

```yaml
base_bootstrap_ssh_port: 22
base_bootstrap_ssh_allowed_sources:
  - "{{ trusted_clients_cidr }}"
  - "{{ subnet_router_cidr }}"
```

Define the addresses once in private inventory group variables.

```yaml
trusted_clients_cidr: "192.0.2.0/24"
subnet_router_cidr: "198.51.100.10/32"
```

Alternatively, the private deployment workflow can supply both addresses
as a JSON array in the runner's `SSH_ALLOWED_SOURCES` environment variable.
For example, set a GitHub Actions variable named `SSH_ALLOWED_SOURCES` to
`["192.0.2.0/24","198.51.100.10/32"]` and map it into the deployment step.

```yaml
env:
  SSH_ALLOWED_SOURCES: ${{ vars.SSH_ALLOWED_SOURCES }}
```

For this option, replace the inventory list above with the following lookup.
It converts the environment string into the list expected by the role.

```yaml
base_bootstrap_ssh_allowed_sources: >-
  {{ lookup('ansible.builtin.env', 'SSH_ALLOWED_SOURCES') | default('[]', true) | from_json }}
```

The port defaults to 22 and must match the running SSH server. The source
list defaults to empty, which stops bootstrap before changes. Use canonical
IPv4 or IPv6 CIDRs, including /32 or /128 for individual hosts. Before running
the role, verify each CIDR and confirm the list covers your SSH client as
seen by the host. The role does not validate individual CIDRs or check the
active SSH connection. An incorrect list can block access or expose SSH.
Include the automation host when it starts managing VMs. With source NAT,
restrict individual remote clients through the VPN access policy.

UFW defaults to denying inbound and allowing outbound traffic. The role adds
SSH rules for the listed sources and leaves existing rules in place. Removing
a source from inventory does not revoke access. Review and remove obsolete or
unrestricted rules separately. SSH authentication and listening ports stay unchanged.

Test on a disposable VM with console access first. Keep the original session
open while checking a new SSH connection from each trusted path and verifying
that an untrusted client is blocked. A failed run can leave partial changes.

Bootstrap also installs QEMU Guest Agent and checks its service on every run.
Enable guest agent support in the Proxmox VM configuration before bootstrap.

## Docker on Debian and Ubuntu

The [Docker role](ansible/roles/infra_docker_install/) requires gathered facts
and permission to use `become`. It configures Docker's APT repository, installs
Docker Engine and the Buildx and Compose plugins, and enables the Docker service.
Hosts outside the Debian OS family skip the role.

Docker group membership grants root-level access to the host. The role adds
no users by default. To grant access, list existing accounts in private inventory.

```yaml
infra_docker_install_users:
  - example_operator
```

Start a new login session to pick up membership changes. Removing a name from
the list leaves existing membership intact. Revoke access separately.
