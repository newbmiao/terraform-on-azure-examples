# data-lookup-optimization

A local model of Terraform lookups for Azure and Azure DevOps. No Azure subscription is required for the local plan.

`case.auto.tfvars` contains a fictional Azure and Azure DevOps inventory.

## Run

```bash
terraform init
terraform plan
```

## Files

| File | Contents |
| --- | --- |
| `case.auto.tfvars` | Sets the sample input values. |
| `role_assignments.tf` | Defines the resource group scopes and role assignments. |
| `repositories.tf` | Defines repository lookups and permission entries. |
| `key_vaults.tf` | Defines vault lookups and access policy entries. |
| `outputs.tf` | Declares the Terraform outputs. |
