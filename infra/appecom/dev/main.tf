terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.45.0"
    }
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id != "" ? var.subscription_id : null
  tenant_id       = var.tenant_id != "" ? var.tenant_id : null

  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}

provider "azuread" {
  tenant_id = var.tenant_id != "" ? var.tenant_id : null
}

# This is a separate experimental Pattern 1 root module for multi-team onboarding.
# Existing infra/envs/dev remains unchanged.
# devops for devops demo
# changes on network and analytic -devops

resource "azurerm_resource_group" "main" {
  name     = "devops-apps-multi-rg-${var.environment}"
  location = var.location
  tags     = module.global_standards.common_tags
}

module "global_standards" {
  source = "../../global"

  organization_name = var.organization_name
  project_name      = var.project_name
  environment       = var.environment
  location          = var.location
  cost_center       = var.cost_center
  owner_email       = var.owner_email
  repository_url    = var.repository_url
}

# ============================================================
# Platform Data Sources
# ============================================================

# [FIXED] Renamed from "platform" to "ecommerce" for clarity.
# This data source reads the Ecommerce VNet created by the platform layer.
data "azurerm_virtual_network" "ecommerce" {
  name                = "vnet-${var.project_name}-${var.environment}-ecommerce-001"
  resource_group_name = "devops-platform-rg-${var.environment}"
}

# [ADDED] New data source for the CRM VNet.
# The crm-app-subnet lives in the CRM VNet, NOT the Ecommerce VNet.
# This was the root cause of the original "Subnet was not found" error.
data "azurerm_virtual_network" "crm" {
  name                = "vnet-${var.project_name}-${var.environment}-crm-001"
  resource_group_name = "devops-platform-rg-${var.environment}"
}

# [FIXED] Changed reference from data.azurerm_virtual_network.platform
# to data.azurerm_virtual_network.ecommerce (same VNet, just renamed for clarity)
data "azurerm_subnet" "aks" {
  name                 = "ecom-aks-subnet"
  virtual_network_name = data.azurerm_virtual_network.ecommerce.name                # [FIXED] was: data.azurerm_virtual_network.platform.name
  resource_group_name  = data.azurerm_virtual_network.ecommerce.resource_group_name # [FIXED] was: data.azurerm_virtual_network.platform.resource_group_name
}

# [FIXED] Changed reference from data.azurerm_virtual_network.platform (ecommerce VNet)
# to data.azurerm_virtual_network.crm (CRM VNet).
# This was the MAIN BUG — crm-app-subnet does NOT exist in the ecommerce VNet,
# it exists in the CRM VNet (vnet-contoso-bsi-dev-crm-001).
data "azurerm_subnet" "crm" {
  name                 = "crm-app-subnet"
  virtual_network_name = data.azurerm_virtual_network.crm.name                # [FIXED] was: data.azurerm_virtual_network.platform.name
  resource_group_name  = data.azurerm_virtual_network.crm.resource_group_name # [FIXED] was: data.azurerm_virtual_network.platform.resource_group_name
}

# [RESTORED] This data source was accidentally deleted during the previous fix.
# It is required by aks_ecommerce, postgresql_ecommerce, aks_crm, and postgresql_crm modules.
# The resource "contoso-bsi-logs-dev" exists in Azure under devops-platform-rg-dev.
data "azurerm_log_analytics_workspace" "platform" {
  name                = "${var.project_name}-logs-${var.environment}"
  resource_group_name = "devops-platform-rg-${var.environment}"
}

# ---------------------------
# Team A: Ecommerce
# ---------------------------
module "aks_ecommerce" {
  count  = var.enable_ecommerce_aks ? 1 : 0
  source = "../../modules/aks"

  resource_group_name = azurerm_resource_group.main.name
  cluster_name        = "${var.project_name}-ecommerce-aks-${var.environment}"
  location            = var.location
  dns_prefix          = "${var.project_name}-ecommerce-${var.environment}"
  vnet_subnet_id      = data.azurerm_subnet.aks.id

  node_count          = var.aks_node_count
  vm_size             = var.aks_node_size
  enable_auto_scaling = var.enable_auto_scaling

  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.platform.id

  tags = merge(module.global_standards.common_tags, {
    Team        = "Ecommerce"
    Application = "ecommerce"
  })
}

module "cosmosdb_ecommerce" {
  count  = var.enable_ecommerce_cosmosdb ? 1 : 0
  source = "../../modules/cosmosdb"

  resource_group_name = azurerm_resource_group.main.name
  account_name        = "${var.project_name}ecommercecosmos${var.environment}"
  location            = var.location

  enable_automatic_failover       = false
  enable_multiple_write_locations = false
  public_network_access_enabled   = true
  backup_type                     = "Periodic"
  backup_storage_redundancy       = var.cosmosdb_backup_storage_redundancy

  tags = merge(module.global_standards.common_tags, {
    Team        = "Ecommerce"
    Application = "ecommerce"
  })
}

module "postgresql_ecommerce" {
  count  = var.enable_ecommerce_postgresql ? 1 : 0
  source = "../../modules/postgresql"

  resource_group_name    = azurerm_resource_group.main.name
  server_name            = "${var.project_name}-ecommerce-pg-${var.environment}"
  location               = var.location
  postgresql_version     = var.postgresql_version
  administrator_login    = var.postgresql_admin_login
  administrator_password = var.postgresql_admin_password

  sku_name                      = var.postgresql_sku_name
  storage_mb                    = var.postgresql_storage_mb
  backup_retention_days         = var.postgresql_backup_retention_days
  geo_redundant_backup_enabled  = false
  public_network_access_enabled = true

  databases = {
    ecommerce = {
      collation = "en_US.utf8"
      charset   = "UTF8"
    }
  }

  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.platform.id

  tags = merge(module.global_standards.common_tags, {
    Team        = "Ecommerce"
    Application = "ecommerce"
  })
}

# ---------------------------
# Team B: CRM
# ---------------------------
module "aks_crm" {
  count  = var.enable_crm_aks ? 1 : 0
  source = "../../modules/aks"

  resource_group_name = azurerm_resource_group.main.name
  cluster_name        = "${var.project_name}-crm-aks-${var.environment}"
  location            = var.location
  dns_prefix          = "${var.project_name}-crm-${var.environment}"
  vnet_subnet_id      = data.azurerm_subnet.crm.id

  node_count          = var.aks_node_count
  vm_size             = var.aks_node_size
  enable_auto_scaling = var.enable_auto_scaling

  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.platform.id

  tags = merge(module.global_standards.common_tags, {
    Team        = "CRM"
    Application = "crm"
  })
}

module "cosmosdb_crm" {
  count  = var.enable_crm_cosmosdb ? 1 : 0
  source = "../../modules/cosmosdb"

  resource_group_name = azurerm_resource_group.main.name
  account_name        = "${var.project_name}crmcosmos${var.environment}"
  location            = var.location

  enable_automatic_failover       = false
  enable_multiple_write_locations = false
  public_network_access_enabled   = true
  backup_type                     = "Periodic"
  backup_storage_redundancy       = var.cosmosdb_backup_storage_redundancy

  tags = merge(module.global_standards.common_tags, {
    Team        = "CRM"
    Application = "crm"
  })
}

module "postgresql_crm" {
  count  = var.enable_crm_postgresql ? 1 : 0
  source = "../../modules/postgresql"

  resource_group_name    = azurerm_resource_group.main.name
  server_name            = "${var.project_name}-crm-pg-${var.environment}"
  location               = var.location
  postgresql_version     = var.postgresql_version
  administrator_login    = var.postgresql_admin_login
  administrator_password = var.postgresql_admin_password

  sku_name                      = var.postgresql_sku_name
  storage_mb                    = var.postgresql_storage_mb
  backup_retention_days         = var.postgresql_backup_retention_days
  geo_redundant_backup_enabled  = false
  public_network_access_enabled = true

  databases = {
    crm = {
      collation = "en_US.utf8"
      charset   = "UTF8"
    }
  }

  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.platform.id

  tags = merge(module.global_standards.common_tags, {
    Team        = "CRM"
    Application = "crm"
  })
}
