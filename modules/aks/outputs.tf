output "clusters" {
  description = "The created AKS clusters."
  value       = azurerm_kubernetes_cluster.aks
  sensitive   = true
}

output "kubelet_identities" {
  description = "Map of cluster keys to their kubelet identity principal/object IDs for role assignments."
  value = {
    for k, v in azurerm_kubernetes_cluster.aks : k => v.kubelet_identity[0].object_id
  }
}

output "cluster_ids" {
  description = "Map of cluster keys to cluster IDs."
  value       = { for k, v in azurerm_kubernetes_cluster.aks : k => v.id }
}
