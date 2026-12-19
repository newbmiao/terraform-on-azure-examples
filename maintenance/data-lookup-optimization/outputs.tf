locals {
  previous_application_connections = {
    for key, app in var.applications : key => {
      hostname            = app.communication_service == null ? null : var.inventory.communication_services[app.communication_service].hostname
      owner_object_ids    = { for upn in app.owner_upns : upn => var.inventory.user_object_ids[lower(upn)] }
      assigned_object_ids = { for upn in app.assigned_user_upns : upn => var.inventory.user_object_ids[lower(upn)] }
    }
  }

  lookup_reads = {
    resource_groups = {
      before = length(local.resource_group_grants)
      after  = 0
    }
    repositories = {
      before = length([for grant in local.repository_grants : grant if grant.repository_id == null])
      after  = length(terraform_data.project_repositories)
    }
    key_vault = {
      before = (
        length(local.vault_resource_groups) + length(var.secret_destinations) +
        sum(concat([0], [
          for grant in local.vault_policy_grants :
          length(var.inventory.vaults_by_resource_group["${grant.subscription_key}/${grant.resource_group_name}"])
        ]))
      )
      after = length(terraform_data.vaults_in_group)
    }
    communication_services = {
      before = length([for app in var.applications : app if app.communication_service != null])
      after  = length(terraform_data.communication_service)
    }
    directory_users = {
      before = sum(concat([0], [
        for app in var.applications : length(app.owner_upns) + length(app.assigned_user_upns)
      ]))
      after = length(terraform_data.directory_user)
    }
  }

  lookup_results_match = (
    tomap(local.previous_group_scopes) == tomap(local.group_scopes) &&
    tomap(local.previous_repository_ids) == tomap(local.repository_ids) &&
    tomap(local.previous_vault_policy_targets) == tomap({ for key, policy in local.vault_policy_assignments : key => policy.key_vault_id }) &&
    tomap(local.previous_secret_vault_ids) == tomap(local.secret_vault_ids) &&
    local.previous_application_connections == local.application_connections
  )
}

output "lookup_reads" {
  description = "Modeled remote lookup counts per data source family."
  value = merge(local.lookup_reads, {
    total = {
      before = sum([for row in local.lookup_reads : row.before])
      after  = sum([for row in local.lookup_reads : row.after])
    }
  })
}

output "lookup_results_match" {
  description = "Whether both approaches resolve the same targets and application inputs."
  value       = local.lookup_results_match

  precondition {
    condition     = local.lookup_results_match
    error_message = "A resolved target changed. Compare the IDs and names, including their original casing."
  }
}

output "resolved" {
  description = "Targets resolved by the optimized lookups."
  value = {
    group_scopes            = local.group_scopes
    repository_ids          = local.repository_ids
    vault_policy_targets    = { for key, policy in local.vault_policy_assignments : key => policy.key_vault_id }
    secret_vault_ids        = local.secret_vault_ids
    application_connections = local.application_connections
  }
}
