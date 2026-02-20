variable "organization_name" {
  description = "Organization name"
  type        = string
  default     = "contoso"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "contoso"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "indonesiacentral"
}

variable "subscription_id" {
  description = "Azure subscription ID (recommended to avoid wrong default subscription context)"
  type        = string
  default     = ""
}

variable "tenant_id" {
  description = "Azure tenant ID"
  type        = string
  default     = ""
}

variable "cost_center" {
  description = "Cost center"
  type        = string
  default     = "Engineering-Dev"
}

variable "owner_email" {
  description = "Owner email"
  type        = string
  default     = "devops@contoso.com"
}

variable "repository_url" {
  description = "Repository URL"
  type        = string
  default     = "https://dev.azure.com/contoso/terraform-infrastructure"
}

variable "aks_node_count" {
  description = "AKS node count"
  type        = number
  default     = 1
}

variable "aks_node_size" {
  description = "AKS node size"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "enable_auto_scaling" {
  description = "Enable AKS autoscaling"
  type        = bool
  default     = false
}

variable "cosmosdb_backup_storage_redundancy" {
  description = "Cosmos DB backup storage redundancy"
  type        = string
  default     = "Local"
}

# Team-level toggles (Pattern 1 centralized, but multi-app)
variable "enable_ecommerce_aks" {
  description = "Deploy AKS for Ecommerce team"
  type        = bool
  default     = false
}

variable "enable_ecommerce_cosmosdb" {
  description = "Deploy Cosmos DB for Ecommerce team"
  type        = bool
  default     = false
}

variable "enable_crm_aks" {
  description = "Deploy AKS for CRM team"
  type        = bool
  default     = false
}

variable "enable_crm_cosmosdb" {
  description = "Deploy Cosmos DB for CRM team"
  type        = bool
  default     = false
}

variable "enable_ecommerce_postgresql" {
  description = "Deploy PostgreSQL for Ecommerce team"
  type        = bool
  default     = false
}

variable "enable_crm_postgresql" {
  description = "Deploy PostgreSQL for CRM team"
  type        = bool
  default     = false
}

variable "postgresql_admin_login" {
  description = "PostgreSQL administrator login"
  type        = string
  default     = "pgadmin"
  sensitive   = true
}

variable "postgresql_admin_password" {
  description = "PostgreSQL administrator password"
  type        = string
  default     = "P@ssw0rd123!ChangeMe"
  sensitive   = true
}

variable "postgresql_version" {
  description = "PostgreSQL version"
  type        = string
  default     = "16"
}

variable "postgresql_sku_name" {
  description = "PostgreSQL SKU name (e.g., B_Standard_B1ms, GP_Standard_D2s_v3)"
  type        = string
  default     = "B_Standard_B1ms"
}

variable "postgresql_storage_mb" {
  description = "PostgreSQL storage size in MB"
  type        = number
  default     = 32768
}

variable "postgresql_backup_retention_days" {
  description = "PostgreSQL backup retention period in days (7-35)"
  type        = number
  default     = 7
}
