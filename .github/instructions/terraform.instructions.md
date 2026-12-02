---
applyTo: "infra/**/*.tf"
---
# Terraform instructions
- Root configurations live under infra/environments/<environment>; reusable modules live under infra/modules.
- Root configurations own providers, backend, module composition, variables and outputs. Child modules must not configure backends.
- Pin Terraform and providers; commit .terraform.lock.hcl for each root configuration.
- Declare variable types, descriptions, validation and sensitive=true where appropriate.
- Do not commit secrets or state. Use approved secret injection and remote state.
- Use data sources only for deliberately pre-existing resources; resource blocks own lifecycle.
- Add consistent tags, diagnostics, encryption, network restrictions and backup settings.
- Run fmt, init, validate, static policy scan and plan.
- Never run apply from pull_request. Serialize applies per state and require protected production approval.
