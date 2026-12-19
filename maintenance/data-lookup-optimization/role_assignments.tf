locals {
  resource_group_grants = {
    for key, grant in var.resource_group_grants : key => grant
    if grant.enabled
  }

  previous_group_scopes = {
    for key, grant in local.resource_group_grants :
    key => var.inventory.resource_group_ids["${grant.subscription_key}/${grant.resource_group_name}"]
  }

  group_scopes = {
    for key, grant in local.resource_group_grants :
    key => "/subscriptions/${var.subscriptions[grant.subscription_key]}/resourceGroups/${grant.resource_group_name}"
  }
}

# Real resource: azurerm_role_assignment.
resource "terraform_data" "group_assignment" {
  for_each = local.resource_group_grants

  input = {
    scope                = local.group_scopes[each.key]
    role_definition_name = each.value.role_name
    principal_id         = each.value.principal_id
  }
}
