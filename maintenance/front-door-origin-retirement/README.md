# front-door-origin-retirement

Compare three Front Door origin retirement plans using synthetic state and Terraform 1.4 or later.

## Run

```bash
terraform init
terraform plan -state=synthetic-state.json
terraform plan -state=synthetic-state.json -destroy -target='terraform_data.origin["relay-old"]'
terraform plan -state=synthetic-state.json -var='retire_relay_old=true'
```

Expected deletions for the baseline, targeted destroy preview, and configuration-based retirement are **0**, **5**, and **1**, respectively.

## Files

| File | Contents |
| --- | --- |
| `case.auto.tfvars` | Sets the sample input values. |
| `front_door.tf` | Defines the origins, routes, and security policy models. |
| `synthetic-state.json` | Contains the sample Terraform state. |
