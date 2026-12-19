# aks-ingress-tls-rotation

Runnable Terraform example: cert-manager DNS-01 issuance on AKS with per-environment certificates, DNS child zones, and a scoped issuer identity.

No Azure credentials or subscription needed: Azure resources are played by `terraform_data` and locals, so `terraform plan` expands the full wiring locally. Cluster objects (`SecretProviderClass`, `ClusterIssuer`, `Certificate`, `Ingress` / `Gateway`) live as YAML under `k8s/`. The local plan models the migration stages.

## Run

```bash
terraform init
terraform plan -var='legacy_kv_csi={enabled=true}'
terraform plan
```

The first plan keeps Ingress on the CSI Secrets while cert-manager prepares replacements. The second switches to the new Secrets. Confirm both certificates are ready before switching.

## Files

| File | Contents |
|------|----------|
| `case.auto.tfvars` | dev `api-dev.crest.example.com` / prod `api.crest.example.com`, both in the `crest.example.com` child zone; `legacy_kv_csi.enabled = false`, `cert_manager.enabled = true` |
| `locals.tf` | `env_zones` and per-environment certificate/Secret names |
| `dns_zone.tf` | Child zone, parent NS delegation, `DNS Zone Contributor` scoped to the child zone |
| `identity.tf` | Issuer identity and federated credential (`system:serviceaccount:cert-manager:cert-manager`) |
| `cert_manager.tf` | `ClusterIssuer` (DNS-01, selector limited to the child zone) and per-environment `Certificate` |
| `ingress.tf` | One Ingress per environment; checks that the active Secret has a writer and writers use distinct Secrets |
| `k8s/` | YAML by mode: `retired/` (KV + CSI), `cert-manager/`, `ingress.yaml`, `future/gateway-tls-options.yaml` |
| `outputs.tf` | `secret` (per environment), `dns` (delegation and grants), `cert_manager` |
