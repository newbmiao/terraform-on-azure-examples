subscriptions = {
  dev  = "00000000-0000-0000-0000-000000000001"
  prod = "00000000-0000-0000-0000-000000000002"
}

resource_group_grants = {
  relay_read = {
    subscription_key    = "dev"
    resource_group_name = "RG-RELAY-DEV-SEA"
    role_name           = "Reader"
    principal_id        = "00000000-0000-0000-0000-000000000101"
  }
  relay_monitor = {
    subscription_key    = "dev"
    resource_group_name = "RG-RELAY-DEV-SEA"
    role_name           = "Monitoring Reader"
    principal_id        = "00000000-0000-0000-0000-000000000101"
  }
  pulse_read = {
    subscription_key    = "prod"
    resource_group_name = "RG-PULSE-PRD-SEA"
    role_name           = "Reader"
    principal_id        = "00000000-0000-0000-0000-000000000102"
  }
}

repository_grants = {
  relay_dev = {
    repository_name = "Relay-App"
    principal       = "relay-developers"
    permissions     = { GenericRead = "Allow", GenericContribute = "Allow" }
  }
  relay_release = {
    repository_name = "relay-app"
    principal       = "relay-release"
    permissions     = { GenericRead = "Allow" }
  }
  pulse_ops = {
    repository_name = "Pulse-Runbooks"
    principal       = "pulse-operators"
    permissions     = { GenericRead = "Allow" }
  }
  archived = {
    repository_name = "Legacy-Reports"
    repository_id   = "00000000-0000-0000-0000-000000000205"
    principal       = "report-readers"
    permissions     = { GenericRead = "Allow" }
  }
  paused = {
    repository_name = "Retired-App"
    principal       = "relay-developers"
    permissions     = { GenericRead = "Allow" }
    enabled         = false
  }
}

vault_policy_grants = {
  relay_team = {
    subscription_key    = "dev"
    resource_group_name = "RG-RELAY-DEV-SEA"
    principal_id        = "00000000-0000-0000-0000-000000000101"
    secret_permissions  = ["Get", "List", "Set"]
  }
  relay_deployer = {
    subscription_key    = "dev"
    resource_group_name = "RG-RELAY-DEV-SEA"
    principal_id        = "00000000-0000-0000-0000-000000000103"
    secret_permissions  = ["Get", "List"]
  }
  pulse_team = {
    subscription_key    = "prod"
    resource_group_name = "RG-PULSE-PRD-SEA"
    principal_id        = "00000000-0000-0000-0000-000000000102"
    secret_permissions  = ["Get", "List"]
  }
}

secret_destinations = {
  relay_deploy = {
    subscription_key    = "dev"
    resource_group_name = "RG-RELAY-DEV-SEA"
    vault_name          = "kv-relay-dev-rbac"
    secret_name         = "deployment-reference"
  }
  pulse_report = {
    subscription_key    = "prod"
    resource_group_name = "RG-PULSE-PRD-SEA"
    vault_name          = "kv-pulse-prd"
    secret_name         = "report-reference"
  }
}

applications = {
  relay_portal = {
    communication_service = "eg-relay-mail"
    owner_upns            = ["lee.relay@example.com"]
    assigned_user_upns    = ["bob.pulse@example.com"]
  }
  pulse_portal = {
    communication_service = "eg-relay-mail"
    owner_upns            = ["lee.relay@example.com"]
  }
  reporting = {
    assigned_user_upns = ["bob.pulse@example.com"]
  }
}

inventory = {
  resource_group_ids = {
    "dev/RG-RELAY-DEV-SEA"  = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/RG-RELAY-DEV-SEA"
    "prod/RG-PULSE-PRD-SEA" = "/subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/RG-PULSE-PRD-SEA"
  }

  project = {
    id = "00000000-0000-0000-0000-000000000200"
    repositories = [
      {
        name = "Relay-App"
        id   = "00000000-0000-0000-0000-000000000201"
      },
      {
        name = "Pulse-Runbooks"
        id   = "00000000-0000-0000-0000-000000000202"
      },
    ]
  }

  vaults_by_resource_group = {
    "dev/RG-RELAY-DEV-SEA" = [
      {
        name                       = "kv-relay-dev-policy"
        id                         = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/RG-RELAY-DEV-SEA/providers/Microsoft.KeyVault/vaults/kv-relay-dev-policy"
        rbac_authorization_enabled = false
      },
      {
        name                       = "kv-relay-dev-rbac"
        id                         = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/RG-RELAY-DEV-SEA/providers/Microsoft.KeyVault/vaults/kv-relay-dev-rbac"
        rbac_authorization_enabled = true
      },
    ]
    "prod/RG-PULSE-PRD-SEA" = [
      {
        name                       = "kv-pulse-prd"
        id                         = "/subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/RG-PULSE-PRD-SEA/providers/Microsoft.KeyVault/vaults/kv-pulse-prd"
        rbac_authorization_enabled = false
      },
    ]
  }

  communication_services = {
    eg-relay-mail = {
      id       = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/RG-RELAY-DEV-SEA/providers/Microsoft.Communication/communicationServices/eg-relay-mail"
      hostname = "eg-relay-mail.example.com"
    }
  }
  user_object_ids = {
    "lee.relay@example.com" = "00000000-0000-0000-0000-000000000301"
    "bob.pulse@example.com" = "00000000-0000-0000-0000-000000000302"
  }
}
