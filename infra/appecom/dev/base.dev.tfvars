organization_name = "contoso-bsi"
project_name      = "contoso-bsi"
environment       = "dev"
location          = "indonesiacentral"
#this must be same as in platform

# Azure authentication context (recommended)
#subscription_id = "5a7c13bd-9a15-4380-ba67-4d972838bc0b" # Replace with your Azure subscription ID
#tenant_id       = "020201e2-0ae9-446c-8981-55a2bdecc00d" # Replace with your Azure tenant ID

##cost_center    = "Basemultie-Dev"
#owner_email    = "asemultie@contoso.com"
#repository_url = "https://dev.azure.com/contoso/terraform-infrastructure"

aks_node_count      = 1
aks_node_size       = "Standard_D2s_v3"
enable_auto_scaling = false

cosmosdb_backup_storage_redundancy = "Local"

# PostgreSQL Configuration
postgresql_version               = "16"
postgresql_sku_name              = "B_Standard_B1ms"
postgresql_storage_mb            = 32768
postgresql_backup_retention_days = 7

# Base defaults: all app toggles OFF
enable_ecommerce_aks        = false
enable_ecommerce_cosmosdb   = false
enable_ecommerce_postgresql = false

# separate folder/project
#enable_crm_aks              = false
#enable_crm_cosmosdb         = false
#enable_crm_postgresql       = false
