output "resource_group_name" {
  description = "Resource group for multi-team app layer"
  value       = azurerm_resource_group.main.name
}

output "deployed_services" {
  description = "What got deployed in this run"
  value = {
    ecommerce_aks        = var.enable_ecommerce_aks
    ecommerce_cosmosdb   = var.enable_ecommerce_cosmosdb
    ecommerce_postgresql = var.enable_ecommerce_postgresql
    crm_aks              = var.enable_crm_aks
    crm_cosmosdb         = var.enable_crm_cosmosdb
    crm_postgresql       = var.enable_crm_postgresql
  }
}

output "aks_names" {
  description = "AKS names if created"
  value = {
    ecommerce = try(module.aks_ecommerce[0].cluster_name, null)
    crm       = try(module.aks_crm[0].cluster_name, null)
  }
}

output "cosmosdb_names" {
  description = "CosmosDB account names if created"
  value = {
    ecommerce = try(module.cosmosdb_ecommerce[0].account_name, null)
    crm       = try(module.cosmosdb_crm[0].account_name, null)
  }
}

output "postgresql_servers" {
  description = "PostgreSQL server details if created"
  value = {
    ecommerce = var.enable_ecommerce_postgresql ? {
      server_name = try(module.postgresql_ecommerce[0].server_name, null)
      server_fqdn = try(module.postgresql_ecommerce[0].server_fqdn, null)
      databases   = try(module.postgresql_ecommerce[0].database_ids, null)
    } : null
    crm = var.enable_crm_postgresql ? {
      server_name = try(module.postgresql_crm[0].server_name, null)
      server_fqdn = try(module.postgresql_crm[0].server_fqdn, null)
      databases   = try(module.postgresql_crm[0].database_ids, null)
    } : null
  }
}
