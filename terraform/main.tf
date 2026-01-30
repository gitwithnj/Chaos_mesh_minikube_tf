# Terraform configuration to deploy all applications to Minikube
# Consumes: namespaces, shopping-site, resume, resume-app, Chaos Mesh, RBAC

locals {
  # Path to YAML manifests (parent directory)
  manifests_path = "${path.module}/.."
}

# Kubernetes provider - explicitly use kubeconfig so we connect to Minikube (not in-cluster localhost:80)
provider "kubernetes" {
  config_path = pathexpand(var.kube_config_path)
}

# Helm provider for Chaos Mesh
provider "helm" {
  kubernetes {
    config_path = pathexpand(var.kube_config_path)
  }
}
