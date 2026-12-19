locals {
  communication_service_names = toset(compact([
    for app in var.applications : app.communication_service
  ]))

  user_upns = toset(flatten([
    for app in var.applications : [
      for upn in concat(tolist(app.owner_upns), tolist(app.assigned_user_upns)) : lower(upn)
    ]
  ]))

  application_connections = {
    for key, app in var.applications : key => {
      hostname            = app.communication_service == null ? null : terraform_data.communication_service[app.communication_service].input.hostname
      owner_object_ids    = { for upn in app.owner_upns : upn => terraform_data.directory_user[lower(upn)].input }
      assigned_object_ids = { for upn in app.assigned_user_upns : upn => terraform_data.directory_user[lower(upn)].input }
    }
  }
}

# Real data source: azurerm_communication_service.
resource "terraform_data" "communication_service" {
  for_each = local.communication_service_names

  input = var.inventory.communication_services[each.key]
}

# Real data source: azuread_user.
resource "terraform_data" "directory_user" {
  for_each = local.user_upns

  input = var.inventory.user_object_ids[each.key]
}
