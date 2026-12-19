resource "terraform_data" "ingress" {
  # Kubernetes resource: networking.k8s.io/v1 Ingress (one per environment)
  for_each = local.environment_certificates

  input = {
    name               = "crest-api-${each.key}"
    namespace          = var.cluster.namespace
    ingress_class_name = var.cluster.ingress_class
    host               = each.value.hostname
    tls = {
      hosts       = [each.value.hostname]
      secret_name = local.routes[each.key].active
    }
    backend = "crest-api:80"
  }

  lifecycle {
    precondition {
      condition     = contains(keys(local.routes[each.key].writers), local.routes[each.key].active)
      error_message = "The selected Ingress Secret needs an enabled writer."
    }
    precondition {
      condition     = length(local.writer_targets) == length(distinct(local.writer_targets))
      error_message = "Two writers target the same Secret in the shared namespace."
    }
  }
}
