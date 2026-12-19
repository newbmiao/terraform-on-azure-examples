locals {
  repository_grants = {
    for key, grant in var.repository_grants : key => grant
    if grant.enabled
  }

  repository_lookup_names = toset([
    for grant in local.repository_grants : lower(grant.repository_name)
    if grant.repository_id == null
  ])

  previous_repository_ids = {
    for key, grant in local.repository_grants :
    key => (grant.repository_id != null ? grant.repository_id : one([
      for repo in var.inventory.project.repositories : repo.id
      if lower(repo.name) == lower(grant.repository_name)
    ]))
  }

  repositories_by_name = length(terraform_data.project_repositories) == 0 ? {} : {
    for repo in terraform_data.project_repositories[0].input.repositories :
    lower(repo.name) => repo.id
    if contains(local.repository_lookup_names, lower(repo.name))
  }

  repository_ids = {
    for key, grant in local.repository_grants :
    key => grant.repository_id != null ? grant.repository_id : local.repositories_by_name[lower(grant.repository_name)]
  }
}

# Real data source: azuredevops_git_repositories, scoped to one project.
resource "terraform_data" "project_repositories" {
  count = length(local.repository_lookup_names) > 0 ? 1 : 0

  input = {
    project_id   = var.inventory.project.id
    repositories = var.inventory.project.repositories
  }
}

# Real resource: azuredevops_git_permissions.
resource "terraform_data" "repository_acl" {
  for_each = local.repository_grants

  input = {
    project_id    = var.inventory.project.id
    repository_id = local.repository_ids[each.key]
    principal     = each.value.principal
    permissions   = each.value.permissions
  }
}
