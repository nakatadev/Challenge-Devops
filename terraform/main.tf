resource "local_file" "k8s_deployment" {
  content  = file("../k8s/deployment.yaml")
  filename = "${path.module}/tf-deployment.yaml"
}

resource "local_file" "k8s_service" {
  content  = file("../k8s/service.yaml")
  filename = "${path.module}/tf-service.yaml"
}

resource "local_file" "k8s_ingress" {
  content  = file("../k8s/ingress.yaml")
  filename = "${path.module}/tf-ingress.yaml"
}