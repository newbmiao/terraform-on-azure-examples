# checkov-workflow

Checkov example: the skip list registers only CKVs that genuinely Fail in this directory — everything else must keep failing loudly.

## Run

```bash
checkov --config-file .checkov.yaml
```

## Files

| File | Contents |
|------|----------|
| `.checkov.yaml` | Directory-wide Queue logging exception |
| `demo-stack/relay_storage.tf` | Storage account with public access findings |
| `demo-stack/harbor_kv.tf` · `harbor_kv_secret.tf` | Resource-level exceptions for `CKV_AZURE_189`, `CKV_AZURE_42`, and `CKV_AZURE_41` |
| `demo-stack/harbor_blob.tf` | Team-level Blob; `CKV_AZURE_33` is held down by the skip |

## Skip ↔ file (only entries that actually hit)

| Kind | CKV | File |
|------|-----|------|
| Deferred | `CKV_AZURE_189` | `harbor_kv.tf` |
| Intentional | `CKV_AZURE_42` | `harbor_kv.tf` |
| Intentional | `CKV_AZURE_41` | `harbor_kv_secret.tf` |
| Deferred | `CKV_AZURE_33` | `harbor_blob.tf` (all Storage in the directory) |

The scan is expected to exit nonzero. For example, `CKV_AZURE_190` still flags public network access on `relay_storage.tf`.
