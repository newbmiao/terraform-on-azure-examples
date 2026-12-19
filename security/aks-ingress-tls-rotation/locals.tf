locals {
  # One child zone can be shared by multiple environments; for per-environment isolation, give each a different zone in tfvars
  env_zones = distinct([for name, env in var.environments : env.zone])

  zone_layout = {
    for zone in local.env_zones : zone => {
      delegation_label = split(".", zone)[0] # crest.example.com → crest under the parent zone
      parent_zone      = var.tls.dns.parent_zone
      environments     = [for name, env in var.environments : name if env.zone == zone]
    }
  }

  environment_certificates = {
    for name, env in var.environments : name => {
      certificate    = env.certificate
      hostname       = env.hostname
      zone           = env.zone
      legacy_secret  = "${var.tls.secret_name}-${name}"
      managed_secret = "${var.tls.secret_name}-${name}-cm"
    }
  }

  # Model both writers while keeping the live Ingress on its current Secret.
  routes = {
    for name, cert in local.environment_certificates : name => {
      active = var.legacy_kv_csi.enabled ? cert.legacy_secret : cert.managed_secret
      writers = merge(
        var.legacy_kv_csi.enabled ? { (cert.legacy_secret) = "secrets-store-csi" } : {},
        var.cert_manager.enabled ? { (cert.managed_secret) = "cert-manager" } : {}
      )
    }
  }

  writer_targets = concat(
    var.legacy_kv_csi.enabled ? [for c in local.environment_certificates : c.legacy_secret] : [],
    var.cert_manager.enabled ? [for c in local.environment_certificates : c.managed_secret] : []
  )
}
