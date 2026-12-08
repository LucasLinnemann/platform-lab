resource "helm_release" "argocd" {
  name             = "argocd"
  namespace        = "argocd"
  create_namespace = true

  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = "10.17.1"

  values = [file("${path.module}/../../cluster/argocd-values.yaml")]

  set_sensitive = [
    {
      name  = "configs.repositories.platform-lab-config.sshPrivateKey"
      value = file(pathexpand("~/.ssh/argocd-platform-lab-config"))
    }
  ]

  depends_on = [helm_release.lb_controller]
}

resource "helm_release" "argocd_apps" {
  name      = "argocd-apps"
  namespace = "argocd"

  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.8"

  values = [file("${path.module}/../../cluster/argocd-apps-values.yaml")]

  depends_on = [
    helm_release.lb_controller,
    helm_release.external_secrets,
    helm_release.metrics_server,
  ]
}