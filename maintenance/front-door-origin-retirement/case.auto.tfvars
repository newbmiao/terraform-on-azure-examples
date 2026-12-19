origins = {
  relay-old = {
    origin_group_key = "relay-legacy"
    host_name        = "relay-legacy.example.com"
  }
  relay-current = {
    origin_group_key = "relay-current"
    host_name        = "relay-current.example.com"
  }
  pulse-current = {
    origin_group_key = "pulse-current"
    host_name        = "pulse-current.example.com"
  }
}

routes = {
  relay-api = {
    origin_group_key  = "relay-current"
    custom_domain     = "relay.example.com"
    patterns_to_match = ["/api/*"]
  }
  pulse-web = {
    origin_group_key  = "pulse-current"
    custom_domain     = "pulse.example.com"
    patterns_to_match = ["/*"]
  }
}

security_policies = {
  relay = {
    domains = ["relay.example.com"]
  }
  pulse = {
    domains = ["pulse.example.com"]
  }
}
