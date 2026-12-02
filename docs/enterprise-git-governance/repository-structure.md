# Enterprise Repository Structure and Naming Standard

## Reference structure

```text
enterprise-platform/
├── .github/
│   ├── workflows/
│   │   ├── _master-template.yml
│   │   ├── 01-infra-terraform.yml
│   │   ├── 02-deploy-containerapp.yml
│   │   ├── 03-deploy-webapp.yml
│   │   ├── 04-deploy-function.yml
│   │   └── drift-detect.yml
│   ├── ISSUE_TEMPLATE/
│   │   ├── config.yml
│   │   └── gear-stage-gate-intake.yml
│   ├── instructions/
│   │   ├── terraform.instructions.md
│   │   ├── application.instructions.md
│   │   └── workflows.instructions.md
│   ├── CODEOWNERS
│   ├── copilot-instructions.md
│   └── PULL_REQUEST_TEMPLATE.md
├── infra/
│   ├── bootstrap/terraform-state/
│   ├── modules/
│   │   ├── networking/
│   │   ├── identity/
│   │   ├── ai-foundry/
│   │   └── container-apps/
│   └── environments/
│       ├── dev/
│       ├── staging/
│       └── prod/
├── apps/
│   ├── mcp-rag-server/
│   ├── portal-webapp/
│   ├── doc-chunker-func/
│   └── prompts/
├── apim/
├── evals/
├── policies/
├── docs/
│   ├── architecture/
│   ├── adr/
│   └── runbooks/
├── diagrams/
├── gear-manifest.yaml
├── CONTRIBUTING.md
├── SECURITY.md
├── README.md
└── .gitignore
```

## Folder responsibilities

| Path | Responsibility | Owner |
|---|---|---|
| `.github/` | Workflow and collaboration governance | Platform engineering |
| `infra/bootstrap/` | State storage and identity bootstrap | Cloud platform |
| `infra/modules/` | Reusable infrastructure building blocks | Cloud architecture |
| `infra/environments/` | Root configurations and environment-specific state | Cloud operations |
| `apps/` | Independently buildable workloads | Application teams |
| `apps/prompts/` | Versioned prompt-as-code, if applicable | AI/model risk |
| `apim/` | API gateway policies and APIs | API platform |
| `evals/` | Golden datasets and model evaluations | AI quality/model risk |
| `policies/` | Policy-as-code guardrails | Security/platform |
| `docs/adr/` | Architecture decisions | Enterprise Architecture |
| `docs/runbooks/` | Deployment, incident, restore and rollback | Service owner/SRE |

## GitHub-reserved paths vs organisation conventions

| Path | GitHub behaviour | Naming |
|---|---|---|
| `.github/workflows/` | Actions workflow discovery | Folder fixed; YAML filenames custom |
| `.github/ISSUE_TEMPLATE/` | Issue form/template discovery | Folder fixed; form filenames custom |
| `.github/CODEOWNERS` | Recognised ownership file | Exact uppercase name, no extension |
| `.github/copilot-instructions.md` | Repository-wide Copilot guidance | Exact filename |
| `.github/instructions/` | Path-specific Copilot guidance | Folder fixed; files and `applyTo` custom |
| `.github/PULL_REQUEST_TEMPLATE.md` | PR template location | Exact name in this standard |
| `.github/dependabot.yml` | Dependabot config | Exact path |
| `gear-manifest.yaml`, `infra/`, `apps/`, `apim/`, `evals/` | No special GitHub semantics | Organisation conventions |

Do not put `.github/workflows` under `infra/` or `apps/`; GitHub will not discover workflows there.

## Terraform roots vs modules
- Root configs under `infra/environments/<env>/` own providers, backend, module composition, variables and outputs.
- Child modules under `infra/modules/<module>/` expose inputs and outputs; they do not configure their own backend.
- Separate state keys by environment and root stack.
- Commit safe `.tfvars.example` files, not secret values.
- Commit `.terraform.lock.hcl` for root configurations.
- Do not create empty folders merely to match the diagram.
