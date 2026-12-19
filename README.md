# app-team-infra-pipeline

Thin application-team configuration repository for provisioning Azure infrastructure using the **Two-Repository Platform Engineering Model**.

## 1. Repository Purpose

This repository gives the application team a simple, declarative entry point to request environment changes without managing Terraform code, provider blocks, Azure authentication, or deployment scripts. All infrastructure definitions and execution logic live in the companion platform repository (`azure-platform-infra`).

## 2. Application Team Responsibilities

**Owned by this repository:**

- Maintaining non-sensitive environment parameters in `configs/dev.tfvars` and `configs/prod.tfvars`.
- Opening pull requests to review planned infrastructure changes.
- Triggering deployments intentionally through `pipeline.yaml` (with reviewer approval for `prod`).

**Not in this repository (owned by `azure-platform-infra`):**

- Terraform resources, reusable modules, provider configuration, and remote backend settings.
- Azure OIDC login steps, Terraform CLI commands, validation, testing, and destroy workflows.

## 3. Folder Structure

```text
app-team-infra-pipeline/
├── README.md
├── .gitignore
├── configs/
│   ├── dev.tfvars          # Development parameters (eastus, 10.10.0.0/16)
│   └── prod.tfvars         # Production parameters (eastus, 10.20.0.0/16)
└── .github/
    └── workflows/
        └── pipeline.yaml   # Thin caller invoking azure-platform-infra reusable workflow
```

`.gitignore` blocks ad-hoc `*.tfvars`, state files, and private keys while explicitly allowing `configs/dev.tfvars` and `configs/prod.tfvars`.

## 4. `dev.tfvars` and `prod.tfvars` Explanation

Both files supply the same parameter interface to the matching environment root in `azure-platform-infra`:

| Variable | `dev.tfvars` | `prod.tfvars` | Purpose |
| --- | --- | --- | --- |
| `project_name` | `ordersvc` | `ordersvc` | Project prefix for naming and tagging |
| `environment` | `dev` | `prod` | Must match the target environment root |
| `location` / `region_short` | `eastus` / `eus` | `eastus` / `eus` | Azure region and naming code |
| `owner` | `checkout-team` | `checkout-team` | Mandatory `Owner` tag |
| `vnet_address_space` | `10.10.0.0/16` | `10.20.0.0/16` | Non-overlapping VNet CIDR |
| `subnets` / `app_subnet_name` | `10.10.1.0/24` / `app-subnet` | `10.20.1.0/24` / `app-subnet` | Subnet layout and VM NIC subnet |
| `enable_nsg` | `true` | `true` | NSG toggle (`prod` requires `true`) |
| `allowed_ssh_cidrs` | `[]` | `[]` | Trusted SSH CIDRs (`0.0.0.0/0` rejected) |
| `vm_size` | `Standard_B1s` | `Standard_B2s` | Linux VM SKU |
| `admin_username` | `azureuser` | `azureuser` | Non-reserved Linux admin username |
| `ssh_public_key` | Placeholder (replace) | Placeholder (replace) | OpenSSH **public** key only |
| `storage_account_prefix` | `ordsvc` | `ordsvc` | 3–12 lowercase alphanumeric prefix |
| `storage_replication_type` | `LRS` | `ZRS` | Storage Account replication SKU |
| `tags` | `CostCenter`, `Service` | `CostCenter`, `Service` | Extra tags merged with mandatory tags |

## 5. How to Update Environment Configuration

1. Create a feature branch from `main`.
2. Edit only `configs/dev.tfvars` or `configs/prod.tfvars`.
   - Before your first deployment, replace the placeholder `ssh_public_key` with your real OpenSSH public key (`~/.ssh/id_ed25519.pub` — never commit a private key) and adjust `storage_account_prefix` if the computed Storage Account name is already taken in Azure.
   - Do not store secrets or passwords in `.tfvars` files.
3. Open a pull request targeting `main`.

## 6. Reusable Workflow Integration

`.github/workflows/pipeline.yaml` contains no `steps:` block — it only calls the platform reusable workflow with `secrets: inherit` so the called workflow's environment-bound jobs can resolve GitHub Environment secrets:

```yaml
jobs:
  dev:
    uses: rahulxduo/azure-platform-infra/.github/workflows/terraform-deploy.yml@main
    with:
      environment: dev
      tfvars_path: configs/dev.tfvars
      infra_ref: main
      operation: ${{ github.event_name == 'workflow_dispatch' && inputs.operation || 'plan' }}
    secrets: inherit
```

The `prod` job pins both `uses:` and `infra_ref` to an immutable release tag (`v1.0.1`); bump the tag after validating changes in `dev`.

## 7. How to Trigger Terraform Plan

A **plan-only** run happens automatically in two ways:

1. **Pull request** to `main` modifying `configs/**` or `.github/workflows/pipeline.yaml` (runs `plan` for both `dev` and `prod`).
2. **Push** to `main` modifying `configs/**` or `.github/workflows/pipeline.yaml` (runs `plan` for `dev` only — safe default, no automatic apply).

You can also run a manual plan via **Actions → Azure Infrastructure Pipeline → Run workflow**, choosing `environment` (`dev` or `prod`) and `operation: plan`.

Inspect plan output in the workflow run's **Step Summary** or download the redacted `tfplan-summary-<env>-<run_id>` artifact.

## 8. How to Request Deployment

1. Confirm the plan on your pull request looks correct and merge to `main`.
2. Go to **Actions → Azure Infrastructure Pipeline → Run workflow**.
3. Select:
   - `environment`: `dev` or `prod`
   - `operation`: `apply`
4. `dev` runs apply directly. `prod` pauses at the `prod` GitHub Environment gate until a required reviewer approves it.

Destructive cleanup is managed exclusively from `azure-platform-infra` via its manual `Controlled Terraform Destroy` workflow.

## 9. GitHub Actions Execution Flow

```mermaid
flowchart LR
  TR["PR / push / workflow_dispatch"] --> P["pipeline.yaml (Repo 2)"]
  P -->|"uses: workflow_call"| V["validate-inputs (Repo 1)"]
  V --> PL["plan (dev or read-only prod-plan)"]
  PL --> ART["Step Summary + tfplan-summary artifact"]
  PL -->|"operation=apply & trusted ref"| AP["apply (dev or reviewer-gated prod)"]
```

Required GitHub Environments in this repository (see the platform repository's `docs/deployment-guide.md` for Azure OIDC setup):

- `dev` — no reviewer gate; dev OIDC identity + backend secrets
- `prod-plan` — no reviewer gate; read-only prod OIDC identity + backend secrets
- `prod` — **Required reviewers enabled**; prod write OIDC identity + backend secrets

## 10. Link to Platform Infrastructure Repository

Companion repository: [https://github.com/rahulxduo/azure-platform-infra](https://github.com/rahulxduo/azure-platform-infra)
