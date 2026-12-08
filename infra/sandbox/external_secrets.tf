# External Secrets Operator copies secrets from AWS Secrets Manager into
# Kubernetes Secrets. The cluster needs it to function, so Terraform installs it.
resource "helm_release" "external_secrets" {
  name             = "external-secrets"
  namespace        = "external-secrets"
  create_namespace = true

  repository = "https://charts.external-secrets.io"
  chart      = "external-secrets"
  version    = "2.15.0"

  depends_on = [helm_release.lb_controller]
}