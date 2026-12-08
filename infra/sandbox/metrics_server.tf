# metrics-server feeds CPU and memory numbers to the HorizontalPodAutoscaler.
# The cluster needs it to function, so Terraform installs it, not Argo CD.
resource "helm_release" "metrics_server" {
  name      = "metrics-server"
  namespace = "kube-system"

  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  version    = "3.14.0"

  depends_on = [helm_release.lb_controller]
}