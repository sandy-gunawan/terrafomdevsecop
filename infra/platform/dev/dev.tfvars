# =============================================================================
# PLATFORM LAYER - Development Environment Values
# =============================================================================
# Philosophy: Simple networking, no expensive security features
# =============================================================================

organization_name = "demo-bsi"
project_name      = "contoso-bsi"
environment       = "dev"
location          = "indonesiacentral"






# Governance
cost_center    = "Platform-Dev"
owner_email    = "devops@contoso.com"
repository_url = "https://dev.azure.com/contoso/terraform-infrastructure"

# Platform features - Dev: minimal
enable_nat_gateway         = false
enable_key_vault           = true
key_vault_purge_protection = false
network_acl_default_action = "Allow"
log_retention_days         = 30
