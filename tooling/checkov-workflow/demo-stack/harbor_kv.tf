# The sandbox Vault has two resource-specific exceptions.
resource "azurerm_resource_group" "harbor" {
  name     = "rg-harbor-eg-demo"
  location = "southeastasia"
}

resource "azurerm_key_vault" "harbor" {
  #checkov:skip=CKV_AZURE_189:Remove after the private endpoint and DNS are ready.
  #checkov:skip=CKV_AZURE_42:Use the sandbox retention window for this Vault.
  name                = "kv-harbor-eg-demo"
  location            = azurerm_resource_group.harbor.location
  resource_group_name = azurerm_resource_group.harbor.name
  tenant_id           = "11111111-1111-1111-1111-111111111111"
  sku_name            = "standard"

  rbac_authorization_enabled = false

  soft_delete_retention_days    = 7
  public_network_access_enabled = true
}
