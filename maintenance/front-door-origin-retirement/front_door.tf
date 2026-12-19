locals {
  origins = {
    for key, config in var.origins : key => config
    if key != "relay-old" || !var.retire_relay_old
  }
}

# Real resource: azurerm_cdn_frontdoor_origin
resource "terraform_data" "origin" {
  for_each = local.origins

  input = jsonencode(each.value)
}

# Real resource: azurerm_cdn_frontdoor_route
resource "terraform_data" "route" {
  for_each = var.routes

  input = jsonencode(merge(each.value, {
    origin_ids = [
      for key, config in local.origins : terraform_data.origin[key].id
      if config.origin_group_key == each.value.origin_group_key
    ]
  }))

  depends_on = [terraform_data.origin]
}

# Real resource: azurerm_cdn_frontdoor_security_policy
resource "terraform_data" "security_policy" {
  for_each = var.security_policies

  input = jsonencode(each.value)

  depends_on = [terraform_data.route]
}
