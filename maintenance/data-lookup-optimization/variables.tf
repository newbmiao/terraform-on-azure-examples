variable "subscriptions" {
  type = map(string)
}

variable "resource_group_grants" {
  type = map(object({
    subscription_key    = string
    resource_group_name = string
    role_name           = string
    principal_id        = string
    enabled             = optional(bool, true)
  }))
}

variable "repository_grants" {
  type = map(object({
    repository_name = string
    repository_id   = optional(string)
    principal       = string
    permissions     = map(string)
    enabled         = optional(bool, true)
  }))
}

variable "vault_policy_grants" {
  type = map(object({
    subscription_key    = string
    resource_group_name = string
    principal_id        = string
    secret_permissions  = set(string)
    enabled             = optional(bool, true)
  }))
}

variable "secret_destinations" {
  type = map(object({
    subscription_key    = string
    resource_group_name = string
    vault_name          = string
    secret_name         = string
  }))
}

variable "applications" {
  type = map(object({
    communication_service = optional(string)
    owner_upns            = optional(set(string), [])
    assigned_user_upns    = optional(set(string), [])
  }))
}

variable "inventory" {
  type = object({
    resource_group_ids = map(string)
    project = object({
      id = string
      repositories = list(object({
        name = string
        id   = string
      }))
    })
    vaults_by_resource_group = map(list(object({
      name                       = string
      id                         = string
      rbac_authorization_enabled = bool
    })))
    communication_services = map(object({
      id       = string
      hostname = string
    }))
    user_object_ids = map(string)
  })
}
