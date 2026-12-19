# harbor · runtime secret in KV (no expiration_date) — Intentional skip, same convention as team PG/image secrets.
resource "azurerm_key_vault_secret" "harbor_runtime" {
  #checkov:skip=CKV_AZURE_41:Remove when callers support automatic secret rotation.
  name         = "harbor-runtime-config-demo"
  value        = "placeholder-not-a-real-secret"
  content_type = "text/plain"
  key_vault_id = azurerm_key_vault.harbor.id

  depends_on = [azurerm_key_vault.harbor]
}
