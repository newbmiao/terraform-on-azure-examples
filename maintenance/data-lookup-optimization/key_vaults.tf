locals {
  vault_policy_grants = {
    for key, grant in var.vault_policy_grants : key => grant
    if grant.enabled
  }

  vault_resource_groups = toset([
    for grant in local.vault_policy_grants : "${grant.subscription_key}/${grant.resource_group_name}"
  ])

  previous_vault_policy_targets = merge([
    for key, grant in local.vault_policy_grants : {
      for vault in var.inventory.vaults_by_resource_group["${grant.subscription_key}/${grant.resource_group_name}"] :
      "${key}/${vault.name}" => vault.id
      if !vault.rbac_authorization_enabled
    }
  ]...)

  vault_policy_assignments = merge([
    for key, grant in local.vault_policy_grants : {
      for vault in terraform_data.vaults_in_group["${grant.subscription_key}/${grant.resource_group_name}"].input :
      "${key}/${vault.name}" => {
        key_vault_id       = vault.id
        object_id          = grant.principal_id
        secret_permissions = grant.secret_permissions
      }
      if !vault.rbac_authorization_enabled
    }
  ]...)

  previous_secret_vault_ids = {
    for key, secret in var.secret_destinations :
    key => one([
      for vault in var.inventory.vaults_by_resource_group["${secret.subscription_key}/${secret.resource_group_name}"] :
      vault.id if vault.name == secret.vault_name
    ])
  }

  secret_vault_ids = {
    for key, secret in var.secret_destinations :
    key => "/subscriptions/${var.subscriptions[secret.subscription_key]}/resourceGroups/${secret.resource_group_name}/providers/Microsoft.KeyVault/vaults/${secret.vault_name}"
  }
}

# Real data source: azapi_resource_list for Microsoft.KeyVault/vaults.
resource "terraform_data" "vaults_in_group" {
  for_each = local.vault_resource_groups

  input = var.inventory.vaults_by_resource_group[each.key]
}

# Real resource: azurerm_key_vault_access_policy.
resource "terraform_data" "vault_policy" {
  for_each = local.vault_policy_assignments

  input = each.value
}

# Real resource: azurerm_key_vault_secret. Only destination metadata is modeled.
resource "terraform_data" "secret_destination" {
  for_each = var.secret_destinations

  input = {
    key_vault_id = local.secret_vault_ids[each.key]
    name         = each.value.secret_name
  }
}
