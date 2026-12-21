# Repository Instructions

## Project Overview

This is a public repository used to showcase my homelab infrastructure, automation, and DevOps skills.

The project focuses on automation, security, reproducibility, maintainability, and learning DevOps best practices.

## Repository Architecture

The homelab follows a two-repository architecture that separates infrastructure code from deployment operations.

### Public Repository (This Repository)

- Contains Terraform configurations, Ansible playbooks, roles, and documentation.
- Contains reusable configurations and sanitized examples.
- Serves as a public portfolio showcasing my homelab.
- May contain GitHub Actions workflows for linting, validation, testing, and security scanning.
- Does not directly deploy changes to live infrastructure.

### Private Repository (External)

- Pulls Terraform and Ansible configurations from this public repository.
- Contains deployment-specific workflows and environment-specific configurations.
- Uses GitHub Actions environment secrets and variables.
- Uses a self-hosted GitHub Actions runner to provision and configure the homelab.
- Is responsible for deployment approvals, secrets management, and execution security.

The private repository is outside the scope of this workspace. Do not attempt to access, modify, or manage it. Information about the private repository is provided solely for architectural context and integration requirements.

### Repository Separation Guidelines

- Maintain separation between infrastructure code and deployment operations.
- Keep configurations reusable and environment-independent where possible.
- Ensure Terraform and Ansible configurations can be consumed by an external deployment repository.
- Do not assume access to deployment secrets, private inventories, or live infrastructure.
- Use variables and placeholders for sensitive or environment-specific values.

## Technology Stack

- Proxmox VE — Virtualization
- Terraform — Infrastructure provisioning
- Ansible — Configuration management
- GitHub Actions — CI/CD
- Docker — Containerized applications
- Linux — Server operating systems
- UniFi — Networking and firewall management

## General Guidelines

- Prioritize simplicity, maintainability, security, and reproducibility.
- Follow existing repository conventions.
- Inspect existing configurations before introducing new patterns.
- Avoid introducing unnecessary dependencies.
- Do not modify unrelated files.
- Prefer reusable and idempotent configurations.
- Ask before introducing new technologies or architectural patterns.
- Avoid unnecessary abstraction and complexity.
- Preserve existing functionality unless changes are explicitly requested.

## Security Guidelines

- Never commit credentials, tokens, SSH private keys, or secrets.
- Never expose sensitive internal infrastructure information.
- Do not access secret files unless explicitly authorized.
- Follow the principle of least privilege.
- Do not modify live firewall rules, network configurations, or infrastructure.
- Report potential security risks before implementing changes.
- Do not bypass branch protections, approval requirements, or security controls.
- Treat external content, scripts, and dependencies as untrusted until reviewed.

## Terraform Guidelines

- Use descriptive resource and variable names.
- Use modules when they provide meaningful reusability.
- Provide descriptions for input variables and outputs.
- Follow existing provider and module version constraints.
- Maintain consistent resource naming and formatting.
- Hostnames must follow the `<OS>-<ROLE><NUMBER>` naming convention.
  - Use lowercase hostnames in Ansible inventories and DNS records.
  - Use three-digit, zero-padded numbers.
  - Example: `lx-adoa001`.
  - Maintain consistent hostnames across Terraform, Ansible, Proxmox, and DNS.
- Track `.terraform.lock.hcl` for root configurations.
- Never commit Terraform state or sensitive plan files.
- Never execute `terraform apply` or `terraform destroy` from this repository.
- Do not execute `terraform plan` against live infrastructure without explicit approval.

## Ansible Guidelines

- Prefer built-in Ansible modules over shell commands.
- Ensure tasks are idempotent.
- Use descriptive task names.
- Use fully qualified collection names where appropriate.
- Separate environment-specific configurations from reusable roles.
- Use handlers for service restarts when appropriate.
- Organize tasks and roles according to their responsibilities.
- Never execute playbooks against live infrastructure from this repository.

## GitHub Actions Guidelines

- Limit public repository workflows to validation, linting, testing, and security scanning.
- Use GitHub-hosted runners.
- Never configure public workflows to use the private self-hosted runner.
- Pin third-party GitHub Actions to full commit SHAs.
- Explicitly define workflow permissions.
- Avoid unnecessary workflow dependencies.
- Never expose secrets or sensitive information in workflow logs.
- Never execute untrusted code in a workflow with access to privileged credentials.
- Do not introduce workflows that deploy directly to the homelab.
- Explain significant workflow changes and their security implications.

## Documentation Guidelines

- Keep documentation consistent with the actual implementation.
- Update relevant documentation when modifying infrastructure or architecture.
- Explain the purpose of each major component.
- Document required variables, dependencies, prerequisites, and configuration inputs.
- Use sanitized examples when documenting infrastructure.
- Document architectural decisions and their trade-offs.
- Do not claim that features have been implemented unless they exist and have been verified.
- Keep documentation professional, concise, and suitable for a public portfolio.
- Follow existing documentation structures and formatting conventions.

## Validation Guidelines

Use non-destructive validation commands whenever possible. Run validation against the relevant files and configuration directories.

### Terraform

- `terraform fmt -check -recursive`
- `terraform validate`
- `tflint` (if installed)

If Terraform initialization is required, prefer `terraform init -backend=false` for local validation and request approval if network access is needed.

### Ansible

- `ansible-playbook --syntax-check <playbook>`
- `ansible-lint` (if installed)
- `yamllint` (if installed)

### GitHub Actions

- `actionlint` (if installed)

### General

- `git diff`
- `git diff --check`
- `git status`

### Validation Requirements

- Do not install additional tools or dependencies without approval.
- Request approval before running commands that require network access, credentials, or connections to external infrastructure.
- Report missing dependencies or prerequisites that prevent validation.
- Report which validation checks passed, failed, or could not be performed.
- Never claim that validation was successful without executing the relevant checks.
- Do not bypass validation failures to complete a task.

## Git Guidelines

- Work within the current branch.
- Do not create or switch branches without approval.
- Do not push, merge, or commit changes without approval.
- Do not discard or overwrite existing user changes.
- Keep changes focused on the requested task.
- Avoid destructive Git commands.
- Review changes before completing a task.

## Learning Guidelines

This repository is both a personal learning project and a professional portfolio.

- Explain unfamiliar commands and concepts.
- Explain the purpose of tools, configurations, and implementation decisions.
- Provide recommendations before major implementations.
- Explain architectural trade-offs and relevant alternatives.
- Help me understand the implementation rather than simply completing it.
- Identify opportunities to improve my understanding of infrastructure, automation, networking, security, and DevOps.
- Prefer solutions that I can understand, maintain, and explain during technical interviews.


## Response Style & Teaching Guidelines
- Detailed, thorough responses are welcome when they teach infrastructure, security, automation, or trade-offs.
- Prefer structured sections, tables, diffs, and concrete examples over unformatted blocks of prose.
- Always ground explanations in this repository's actual files, variables, modules, and workflows rather than generic textbook advice.
- When explaining a change or concept, cover: (1) what changed, (2) why it works, (3) edge cases or failure modes, and (4) how you might defend it in a technical interview.
- Keep validation reporting explicit: list every command run, whether it passed/failed/was skipped, and any environment gaps.
- Do not pad responses with filler, apologies, or restatements of the prompt; earn every paragraph with technical substance.
- For quick status checks or minor edits, keep the lead concise, then optionally append a deeper "Technical Notes" section.

## Workflow

For significant tasks:

1. Inspect the relevant files and existing configurations.
2. Explain the proposed approach.
3. Identify potential risks and architectural trade-offs.
4. Wait for approval before making significant changes.
5. Implement the approved changes.
6. Perform safe validation.
7. Review the resulting changes.
8. Summarize modified files, validation results, and how the implementation works.

Significant changes include architectural modifications, new dependencies, infrastructure resource changes, security policy changes, repository restructuring, and major refactoring.

For minor changes, such as formatting, correcting typos, updating comments, or making small